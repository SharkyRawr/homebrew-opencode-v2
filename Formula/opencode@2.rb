# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.6.6"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.6.6-50618166499"
    sha256                               arm64_golden_gate: "13d6240547e5282d48b1abe5a2cc63fb0fc73c7458f920222704d728e08e24d3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "845ea128e9168152bd380764e8c8d7f01347c4169e5a829d26ef160364b71b6b"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.6.6/opencode-darwin-x64.zip"
      sha256 "2a428599e550cfd22b70a761c16d06b83f3e77f60ff6e136457e9bff33131caa"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.6.6/opencode-darwin-arm64.zip"
      sha256 "bb743972e90a818371c432e7076646b7fb2872b94c8b3ebd31717de4c636253d"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.6/opencode-linux-x64.tar.gz"
      sha256 "66c939505a2f03124afbe472501be419ab12c41458563ae09932c8bc6aa5072e"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.6/opencode-linux-arm64.tar.gz"
      sha256 "503b9673ef2d38ff0ac9253388b9eb51a239d7d11af2fc8388d9872e0a67bba2"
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
