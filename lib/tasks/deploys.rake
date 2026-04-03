desc "Show deploy history (parsed from Kamal audit log)"
task :deploys do
  require "open3"
  require "time"
  require "set"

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

  # Extract issue numbers between consecutive deploy SHAs
  shas = deploys.map { |d| d[:boot][:sha] }

  puts "%-4s %-8s %-8s %-20s %-12s %-40s %s" % [ "#", "Status", "Time", "Deployed at", "Commit", "Message", "Issues" ]
  puts "-" * 120

  deploys.reverse.each_with_index do |d, i|
    boot = d[:boot]
    short_sha = boot[:sha][0..6]
    time = boot[:time].getlocal.strftime("%Y-%m-%d %H:%M %Z")
    status = d[:ok] ? "OK" : "FAIL"
    message = `git log --format=%s -1 #{short_sha} 2>/dev/null`.strip
    message = "(unknown commit)" if message.empty?

    # Find issues included in this deploy (commits between previous deploy and this one)
    deploy_index = deploys.length - 1 - i
    issues = issues_between_deploys(deploys, deploy_index)
    issues_str = issues.empty? ? "" : issues.map { |n| "##{n}" }.join(", ")

    puts "%-4d %-8s %-8s %-20s %-12s %-40s %s" % [ i + 1, status, d[:duration], time, short_sha, message.slice(0, 38), issues_str ]
  end
end

def issues_between_deploys(deploys, index)
  current_sha = deploys[index][:boot][:sha]
  prev_sha = index > 0 ? deploys[index - 1][:boot][:sha] : nil

  range = if prev_sha
    "#{prev_sha}..#{current_sha}"
  else
    current_sha # first deploy — just show issues from that commit
  end

  log = `git log --format=%s #{range} 2>/dev/null`
  issues = Set.new
  log.scan(/#(\d+)/) { |m| issues.add(m[0].to_i) }
  issues.sort
end
