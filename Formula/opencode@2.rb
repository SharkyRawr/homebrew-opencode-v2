# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.6.7"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.6.7-51064423903"
    sha256                               arm64_golden_gate: "c3c2bad68ee9725eb7853f23951823262e0cad74024fcc568b348f745f806dc1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1056c705aa6714b100ed0042c4068fffa6aa76db4dfb14514a5f5cd7b2339c27"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.6.7/opencode-darwin-x64.zip"
      sha256 "b13e35a091aa5660a878ec47f572665c954259de610bdcbbe8377f2a6ee9350c"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.6.7/opencode-darwin-arm64.zip"
      sha256 "d9e33dc8611784f98bfdf290a43fa3cd08c6c3da81e241bea583fe09c728ce51"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.7/opencode-linux-x64.tar.gz"
      sha256 "528ca8f31e1260ac12e3a1898227637fec5254fd0286f0b56dbe740b8ba87217"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.7/opencode-linux-arm64.tar.gz"
      sha256 "0dfa90d9c80b232d017b6d14432306e47ed491eb9e99efdf2a8c2b4e261ee184"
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
