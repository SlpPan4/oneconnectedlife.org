#!/usr/bin/env python3
"""
Parse Mihai's poetry journal PDF and generate Ruby seed data.

Usage:
  python3 lib/tasks/import_poems.py /path/to/pdf > db/seeds/original_poems_generated.rb

The PDF uses a 2-column layout. Poems start with a bold "NUMBER. Title" header
and end with a date line + location line before the next poem.
"""

import sys
import re
import pdfplumber
import json

DATE_RE = re.compile(
    r'^(?:Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday),\s+'
    r'(?:January|February|March|April|May|June|July|August|September|October|November|December)\s+'
    r'\d{1,2},\s+\d{4}$'
)
POEM_HEADER_RE = re.compile(r'^(\d{1,3})\.\s+(.+)$')
# Location patterns - city/state or just a place name
LOCATION_RE = re.compile(
    r'^[A-Z][a-zA-Z\s\'-]+,\s*[A-Z]{2}$|'  # City, ST
    r'^[A-Z][a-zA-Z\s\'-]+,\s*[A-Z][a-zA-Z\s]+$|'  # City, State/Country
    r'^[A-Z][a-zA-Z\s\'-]+$'  # Just a place name
)
# Time pattern like "3:40am" or "5:13am"
TIME_RE = re.compile(r'^\d{1,2}:\d{2}\s*(?:am|pm)$', re.IGNORECASE)


def extract_columns(pdf, skip_toc_pages=2):
    """Extract text from both columns of each page, concatenated in reading order."""
    all_text_lines = []
    mid = pdf.pages[0].width / 2

    for i, page in enumerate(pdf.pages):
        if i < skip_toc_pages:
            continue

        # Extract left column, then right column
        for crop_box in [(0, 0, mid - 5, page.height), (mid + 5, 0, page.width, page.height)]:
            cropped = page.crop(crop_box)
            text = cropped.extract_text()
            if text:
                for line in text.split('\n'):
                    all_text_lines.append(line)

    return all_text_lines


def parse_poems(lines):
    """Parse extracted text lines into poem dictionaries."""
    poems = []
    current_poem = None

    i = 0
    while i < len(lines):
        line = lines[i].strip()

        # Check for poem header
        header_match = POEM_HEADER_RE.match(line)
        if header_match:
            # Save previous poem
            if current_poem:
                finalize_poem(current_poem)
                poems.append(current_poem)

            current_poem = {
                'number': int(header_match.group(1)),
                'title': header_match.group(2).strip(),
                'lines': [],
                'date': None,
                'location': None,
            }
            i += 1
            continue

        if current_poem is None:
            i += 1
            continue

        # Check for date line
        if DATE_RE.match(line):
            current_poem['date'] = line
            # Next line might be location
            if i + 1 < len(lines):
                next_line = lines[i + 1].strip()
                next_header = POEM_HEADER_RE.match(next_line)
                if not next_header and next_line and not DATE_RE.match(next_line):
                    # Check if it looks like a location (not a poem line)
                    if LOCATION_RE.match(next_line) and not TIME_RE.match(next_line):
                        current_poem['location'] = next_line
                        i += 2
                        continue
            i += 1
            continue

        # Regular poem line
        current_poem['lines'].append(line)
        i += 1

    # Don't forget the last poem
    if current_poem:
        finalize_poem(current_poem)
        poems.append(current_poem)

    return poems


def finalize_poem(poem):
    """Clean up poem text, removing trailing location/date lines that got mixed in."""
    # Join lines and clean up
    text_lines = poem['lines']

    # Remove trailing empty lines
    while text_lines and not text_lines[-1].strip():
        text_lines.pop()

    # If the last line looks like a location and we didn't capture it yet
    if text_lines and not poem['location']:
        last = text_lines[-1].strip()
        if LOCATION_RE.match(last) and len(last) < 50:
            # Check if second-to-last is a date
            if len(text_lines) >= 2 and DATE_RE.match(text_lines[-2].strip()):
                poem['location'] = last
                poem['date'] = text_lines[-2].strip()
                text_lines = text_lines[:-2]
            elif not any(c.islower() for c in last[1:5] if c.isalpha()):
                # Might just be a location without date captured
                pass

    poem['text'] = '\n'.join(text_lines).strip()


def parse_date(date_str):
    """Convert date string to Ruby Date.new() format."""
    if not date_str:
        return None
    from datetime import datetime
    try:
        dt = datetime.strptime(date_str, "%A, %B %d, %Y")
        return f"Date.new({dt.year}, {dt.month}, {dt.day})"
    except ValueError:
        return None


def escape_ruby_string(s):
    """Escape a string for Ruby heredoc."""
    return s.replace('\\', '\\\\').replace('#{', '\\#{')


def generate_ruby(poems):
    """Generate Ruby seed file content."""
    print("# Auto-generated from Angels, Earthworms & Guitars PDF")
    print("# Run: python3 lib/tasks/import_poems.py /path/to/pdf > db/seeds/original_poems_generated.rb")
    print()
    print("ORIGINAL_POEMS_FROM_PDF = [")

    # Sort by number
    poems.sort(key=lambda p: p['number'])

    for poem in poems:
        if not poem['text'].strip():
            continue

        date_ruby = parse_date(poem['date'])
        text = escape_ruby_string(poem['text'])

        print("  {")
        print(f'    poem_type: "original",')
        print(f"    number: {poem['number']},")
        print(f'    title: {json.dumps(poem["title"])},')
        if date_ruby:
            print(f"    date_written: {date_ruby},")
        if poem['location']:
            print(f'    location: {json.dumps(poem["location"])},')
        print(f'    collection_name: "Angels, Earthworms & Guitars",')
        print(f"    tags: [],")
        print(f"    full_text: <<~POEM.strip")
        for line in text.split('\n'):
            print(f"      {line}")
        print("    POEM")
        print("  },")

    print("].freeze")
    print()
    print("ORIGINAL_POEMS_FROM_PDF.each do |attrs|")
    print('  Poem.find_or_create_by!(number: attrs[:number], poem_type: "original") do |p|')
    print("    attrs.each { |k, v| p.send(:\"#{k}=\", v) unless k.in?([:number, :poem_type]) }")
    print("  end")
    print("end")
    print()
    print('puts "  Seeded #{ORIGINAL_POEMS_FROM_PDF.size} original poems from PDF"')


def main():
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <pdf_path>", file=sys.stderr)
        sys.exit(1)

    pdf_path = sys.argv[1]
    pdf = pdfplumber.open(pdf_path)

    print(f"# Extracting from {pdf_path} ({len(pdf.pages)} pages)", file=sys.stderr)

    lines = extract_columns(pdf)
    print(f"# Extracted {len(lines)} text lines", file=sys.stderr)

    poems = parse_poems(lines)
    print(f"# Found {len(poems)} poems", file=sys.stderr)

    generate_ruby(poems)


if __name__ == "__main__":
    main()
