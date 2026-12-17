# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.6.1"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.6.1-50065370199"
    sha256                               arm64_golden_gate: "ce98e9de412de2914eb86849bd2f5db3997226ae0f007023aa15c3beec6f1124"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "af1921f3302d506ccd6bcf3cb44ed7a72b593c3600faff849281b65a2824f1a4"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.6.1/opencode-darwin-x64.zip"
      sha256 "daba1bdcbd2c615c94c7ecba626ff6b08116db76a06c26ea7c97cb18873d1c50"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.6.1/opencode-darwin-arm64.zip"
      sha256 "9e7a7088b10584442031523d6881a105f9b8cf290ff2dab3bb1f28ee1876c7b9"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.1/opencode-linux-x64.tar.gz"
      sha256 "90802c57ae6c1aab322744314812c9ca4c9aee5ea994d3f79d55d48036e5ea02"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.1/opencode-linux-arm64.tar.gz"
      sha256 "cbd33246b6e4766fc9f0fc6eae5617fbe9dc926aac841d6e6c1090ad4f8925b1"
    end
  end

  class DevSnapshot < VCSDownloadStrategy
    # Track the commit of the published dev binary for brew upgrade --fetch-HEAD.
    def last_commit
      JSON.parse((cached_location/"snapshot.json").read).fetch("commit")
    end

    def fetch_last_commit
      snapshot.fetch("commit")
    end

    def stage(&block)
      resource = archive(JSON.parse((cached_location/"snapshot.json").read))
      resource.verify_download_integrity(resource.cached_download)
      resource.downloader.stage(&block)
    end

    private

    def cache_tag
      "dev-#{Hardware::CPU.arch}"
    end

    def repo_valid?
      (cached_location/"snapshot.json").file?
    end

    def snapshot
      return @snapshot if @snapshot

      data = JSON.parse(Utils.safe_popen_read("curl", "-fsSL", "--retry", "3", url))
      artifact = data.fetch("artifacts").find { |a| a["distribution"] == "opencode" && a["channel"] == "dev" }
      raise "Missing OpenCode dev snapshot" unless artifact

      metadata = artifact.fetch("metadata")
      commit = metadata.fetch("github").fetch("sha")
      release = artifact.fetch("version")
      raise "Invalid dev snapshot" unless commit.match?(/\A[0-9a-f]{40}\z/) && release.match?(/\A[0-9.]+-dev-\d+\z/)

      arch = Hardware::CPU.arm? ? "arm64" : "x64"
      file = OS.mac? ? "opencode-darwin-#{arch}.zip" : "opencode-linux-#{arch}.tar.gz"
      sha256 = metadata.fetch("files").fetch(file).fetch("sha256")
      raise "Invalid checksum for #{file}" unless sha256.match?(/\A[0-9a-f]{64}\z/)

      @snapshot = { "commit" => commit, "version" => release, "file" => file, "sha256" => sha256 }
    end

    def archive(info)
      resource = Resource.new("opencode-dev")
      resource.url "https://opencode.ai/files/bin/#{info.fetch("version")}/#{info.fetch("file")}"
      resource.sha256 info.fetch("sha256")
      resource
    end

    def clone_repo(timeout: nil)
      archive(snapshot).fetch(timeout: timeout && timeout - Time.now)
      cached_location.mkpath
      (cached_location/"snapshot.json").atomic_write(JSON.generate(snapshot))
    end

    alias update clone_repo
  end

  head "https://opencode.ai/update/api/dev/cli", using: DevSnapshot

  def install
    bin.install "opencode"
  end

  test do
    expected = version.head? ? /\bdev-\d+\z/ : version.to_s
    assert_match expected, shell_output("#{bin}/opencode --version").strip
  end
end
