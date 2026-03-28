desc "Show deploy history (parsed from Kamal audit log)"
task :deploys do
  require "open3"
  require "time"

  output, status = Open3.capture2("bin/kamal audit")
  abort "Failed to fetch audit log" unless status.success?

  lines = output.lines

  # Extract boot attempts and which versions got tagged as latest (with timestamps)
  boots = lines.filter_map do |line|
    if line =~ /\[(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z)\].*Booted app version (\w+)/
      { time: Time.parse($1), sha: $2 }
    end
  end

  tagged = lines.filter_map do |line|
    if line =~ /\[(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z)\].*Tagging.*:(\w+) as the latest/
      { time: Time.parse($1), sha: $2 }
    end
  end

  # Index tagged by sha for quick lookup — use last tag if duplicates
  tagged_by_sha = tagged.each_with_object({}) { |t, h| h[t[:sha]] = t[:time] }

  if boots.empty?
    puts "No deploys found."
    next
  end

  # Find the pull timestamp before each boot as the deploy start time
  pulls = lines.filter_map do |line|
    if line =~ /\[(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z)\].*Pulled image with version (\w+)/
      { time: Time.parse($1), sha: $2 }
    end
  end

  # For each boot, find the most recent pull of the same sha before or at boot time
  deploys = boots.map do |boot|
    pull = pulls.select { |p| p[:sha] == boot[:sha] && p[:time] <= boot[:time] }.last
    start_time = pull ? pull[:time] : boot[:time]
    end_time = tagged_by_sha[boot[:sha]]
    ok = !end_time.nil?
    duration = if ok
      secs = (end_time - start_time).to_i
      "#{secs / 60}m%02ds" % (secs % 60)
    else
      "-"
    end

    { boot: boot, ok: ok, duration: duration }
  end

  puts "%-4s %-8s %-8s %-20s %-12s %s" % ["#", "Status", "Time", "Deployed at", "Commit", "Message"]
  puts "-" * 96

  deploys.reverse.each_with_index do |d, i|
    boot = d[:boot]
    short_sha = boot[:sha][0..6]
    time = boot[:time].getlocal.strftime("%Y-%m-%d %H:%M %Z")
    status = d[:ok] ? "OK" : "FAIL"
    message = `git log --format=%s -1 #{short_sha} 2>/dev/null`.strip
    message = "(unknown commit)" if message.empty?
    puts "%-4d %-8s %-8s %-20s %-12s %s" % [i + 1, status, d[:duration], time, short_sha, message]
  end
end
