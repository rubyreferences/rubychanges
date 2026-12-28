require 'date'
require 'json'
require 'net/http'

STATUS_LINE = /^\* \*\*Status(?: \(as of [^)]+\))?:\*\* .+$/
DATE_FORMAT = '%b %d, %Y'

def fetch_version(version, pending: false)
  uri = URI("https://rubies.io/api/#{version}")
  response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 15) do |http|
    http.get(uri.request_uri)
  end
  return if pending && response.code == '404'

  response.value
  JSON.parse(response.body)
end

def branch_status(version, pending:, checked:)
  branch = fetch_version(version, pending: pending)
  return unless branch

  raise "Unexpected branch for Ruby #{version}" unless branch.fetch('branch') == version
  return if pending && branch.fetch('status') == 'preview'

  latest = branch.fetch('latest')
  unless /\A#{Regexp.escape(version)}\.\d+\z/.match?(latest)
    raise "Unexpected release for Ruby #{version}: #{latest.inspect}"
  end

  release = fetch_version(latest)
  unless release.fetch('release') == latest && release.fetch('latest') && !release.fetch('prerelease')
    raise "Unexpected release details for Ruby #{latest}"
  end
  released = Date.iso8601(release.fetch('release_date'))
  label = "#{latest} (#{released.strftime(DATE_FORMAT)})"

  maintenance = branch.fetch('status')
  description = case maintenance
                when 'normal'
                  if latest == "#{version}.0" && checked.between?(released, released >> 1)
                    'was just released'
                  else
                    'is the current _stable_ release'
                  end
                when 'security' then 'is in security maintenance (will EOL soon!)'
                when 'eol' then return "#{label} is EOL"
                else raise "Unknown status for Ruby #{version}: #{maintenance.inspect}"
                end
  %(<span title="Last checked #{checked.strftime(DATE_FORMAT)}">#{label} #{description}</span>)
end

checked = Date.today
updates = {}
Dir['_src/[0-9]*.[0-9]*.md'].each do |path|
  version = File.basename(path, '.md')
  source = File.read(path)
  pending = source.include?('* **Released at:** Pending')

  raise "Expected one status line in #{path}" unless source.scan(STATUS_LINE).size == 1

  status = branch_status(version, pending: pending, checked: checked)
  next unless status

  puts "#{version}: #{status}"
  updated = source.sub(STATUS_LINE, "* **Status:** #{status}")
  updates[path] = updated if updated != source
end

# Fetch and validate all branches before changing any chapter.
updates.each { |path, source| File.write(path, source) }
