# == Schema Information
#
# Table name: poems
#
#  id                   :integer          not null, primary key
#  collection_name      :string
#  date_written         :date
#  epigraph             :text
#  epigraph_attribution :string
#  featured_lines       :text
#  full_text            :text             not null
#  location             :string
#  number               :integer
#  poem_type            :string           not null
#  poet_name            :string
#  position             :integer
#  rhyme_and_meter      :string
#  slug                 :string           not null
#  tags                 :json
#  title                :string           not null
#  year_written         :integer
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#
# Indexes
#
#  index_poems_on_number     (number) UNIQUE WHERE number IS NOT NULL
#  index_poems_on_poem_type  (poem_type)
#  index_poems_on_poet_name  (poet_name)
#  index_poems_on_slug       (slug) UNIQUE
#
class Poem < ApplicationRecord
  TYPES = %w[original curated].freeze

  validates :title, :slug, :full_text, :poem_type, presence: true
  validates :slug, uniqueness: true
  validates :poem_type, inclusion: { in: TYPES }
  validates :number, uniqueness: true, allow_nil: true

  scope :originals, -> { where(poem_type: "original") }
  scope :curated, -> { where(poem_type: "curated") }
  scope :ordered, -> { order(Arel.sql("COALESCE(position, 9999), number DESC, title ASC")) }
  scope :tagged, ->(tag) { where("EXISTS (SELECT 1 FROM json_each(poems.tags) WHERE json_each.value = ?)", tag) }

  before_validation :generate_slug, if: -> { slug.blank? }

  def to_param
    slug
  end

  def original?
    poem_type == "original"
  end

  def curated?
    poem_type == "curated"
  end

  def author_display
    original? ? "Mihai Banulescu" : poet_name
  end

  def tag_list
    tags || []
  end

  def first_line
    full_text.to_s.lines.map(&:strip).find(&:present?)
  end

  private

  def generate_slug
    base = if original? && number.present?
      "#{number}-#{title}"
    elsif curated? && poet_name.present?
      "#{poet_name}-#{title}"
    else
      title.to_s
    end
    self.slug = base.parameterize
  end
end
