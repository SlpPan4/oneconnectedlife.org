require "zip"

class ZoomRecordingDownloaderService
  DOWNLOAD_DIR = Rails.root.join("tmp", "zoom_recordings")

  Result = Data.define(:videos, :transcripts, :chat_files, :meeting_topic, :start_time, :participants)

  def initialize(meeting_id: nil, recording_data: nil, download_token: nil, client: ZoomClient.new)
    @meeting_id = meeting_id
    @recording_data = recording_data
    @download_token = download_token
    @client = client
  end

  def call
    data = @recording_data || @client.get_meeting_recordings(@meeting_id)
    files = data["recording_files"] || []
    topic = data["topic"]
    start_time = data["start_time"]
    participant_names = extract_participants(data)

    FileUtils.mkdir_p(DOWNLOAD_DIR)

    videos = []
    transcripts = []
    chat_files = []

    files.each do |file|
      next unless file["status"] == "completed"
      next unless file["download_url"].present?

      case file["file_type"]
      when "MP4"
        path = download(file)
        if zip_file?(path)
          extracted = extract_zip(path)
          videos.concat(extracted[:videos])
          transcripts.concat(extracted[:transcripts])
          FileUtils.rm_f(path)
        else
          videos << path
        end
      when "TRANSCRIPT"
        path = download(file, extension: ".vtt")
        transcripts << path
      when "CHAT"
        path = download(file, extension: ".txt")
        chat_files << path
      end
    end

    Result.new(
      videos: videos,
      transcripts: transcripts,
      chat_files: chat_files,
      meeting_topic: topic,
      start_time: start_time,
      participants: participant_names
    )
  end

  private

  def download(file, extension: nil)
    ext = extension || File.extname(file["file_name"].to_s).presence || ".mp4"
    filename = "#{file['id'] || SecureRandom.hex(8)}#{ext}"
    path = DOWNLOAD_DIR.join(filename)

    download_url = file["download_url"]
    content = if @download_token.present?
      download_with_token(download_url, @download_token)
    else
      @client.download_file(download_url)
    end
    File.binwrite(path, content)

    path.to_s
  end

  def download_with_token(url, token)
    uri = URI(url)
    uri.query = [ uri.query, "access_token=#{token}" ].compact.join("&")

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(Net::HTTP::Get.new(uri))
    end

    if response.is_a?(Net::HTTPRedirection)
      # Follow redirect (Zoom often redirects to CDN)
      redirect_uri = URI(response["Location"])
      redirect_response = Net::HTTP.start(redirect_uri.host, redirect_uri.port, use_ssl: true) do |http|
        http.request(Net::HTTP::Get.new(redirect_uri))
      end
      raise "Download failed: #{redirect_response.code}" unless redirect_response.is_a?(Net::HTTPSuccess)
      redirect_response.body
    elsif response.is_a?(Net::HTTPSuccess)
      response.body
    else
      raise "Download failed: #{response.code} #{response.message}"
    end
  end

  def zip_file?(path)
    File.open(path, "rb") { |f| f.read(4) } == "PK\x03\x04"
  end

  def extract_zip(zip_path)
    extract_dir = DOWNLOAD_DIR.join(SecureRandom.hex(8))
    FileUtils.mkdir_p(extract_dir)

    videos = []
    transcripts = []

    Zip::File.open(zip_path) do |zip|
      zip.each do |entry|
        next if entry.directory?
        next if entry.name.start_with?("__MACOSX")

        dest = File.join(extract_dir.to_s, File.basename(entry.name))
        File.binwrite(dest, entry.get_input_stream.read)

        case File.extname(entry.name).downcase
        when ".mp4", ".m4a"
          videos << dest
        when ".vtt", ".srt", ".txt"
          transcripts << dest
        end
      end
    end

    { videos: videos, transcripts: transcripts }
  end

  def extract_participants(data)
    participants = data["participant_audio_files"]&.map { |p| p["file_name"]&.gsub(/\.\w+$/, "") }
    participants ||= []
    participants.uniq.compact
  end
end
