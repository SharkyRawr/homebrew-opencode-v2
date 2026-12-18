# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.6.4"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.6.4-50287958535"
    sha256                               arm64_golden_gate: "f5afca46e5463b2bc1eba11eda8bc1b4e7b75210e8c268ce38aeecc27ee0fe14"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1edf2d9daa5531fbb2d7be6d8fcdb3fed8d567dfa332e2d57cd9670e50b36fc7"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.6.4/opencode-darwin-x64.zip"
      sha256 "f96d1a9c8db1c083edcff77414a8ff401449d66f388a817d3492eca99da63a18"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.6.4/opencode-darwin-arm64.zip"
      sha256 "48cf893a28a3df18c03a541a2174dfe35fd0cdb316ceb841544500bcfaafc197"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.4/opencode-linux-x64.tar.gz"
      sha256 "df2551f1e95cb7f2a2582643303693faf09d0cda16689d5f9f7b1ff380bdd170"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.4/opencode-linux-arm64.tar.gz"
      sha256 "14416c34a8b777a9f4f1631eb17b6c4d075c0c7b9a715d45eb7782217437af19"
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
