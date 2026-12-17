# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.6.3"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.6.3-50162970108"
    sha256                               arm64_golden_gate: "cedc2f558bb219bbeef205bfa1f94bb1e5795d97e53bfaa11828f9228755cf2d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a8c19c52d0e62b9287429c5c5fb662e7b92877a5d85ae1dce9a9756460191748"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.6.3/opencode-darwin-x64.zip"
      sha256 "d02e6f8c0ef9df4e7d057c62942a11d8c8a864cb38f310a62146b5e72ba14f37"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.6.3/opencode-darwin-arm64.zip"
      sha256 "71c7051112ad19fe2d4ed7c4351fe5c77180a74cbe69372ab43ab3c65dfedf4e"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.3/opencode-linux-x64.tar.gz"
      sha256 "26959fd66d96c5d9241d308725a98abfdece1937174198f5a400418b2f4a7d30"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.3/opencode-linux-arm64.tar.gz"
      sha256 "f540910c70ee7c5e2cc866c2bf7c2877a1f53bdf40e2b110ec0fdc8c643915b0"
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
