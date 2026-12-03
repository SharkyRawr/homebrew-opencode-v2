# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.4.4"

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.4.4/opencode-darwin-x64.zip"
      sha256 "388128cce52ff78f4f28ec72a3d3e99b237c8c474b16bb7e406939d42035644b"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.4.4/opencode-darwin-arm64.zip"
      sha256 "c625fe4af6a9351b80f11eecb3932a58484bd3c83dd71dfe4428fbe327317b7b"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.4/opencode-linux-x64.tar.gz"
      sha256 "c70a43cb2fbbf9724aaba2c7fa47124f5af434f382083fab01508e08ed51c93c"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.4/opencode-linux-arm64.tar.gz"
      sha256 "dabc62db332545a43a8fa176fefd99294527ddf44d882772a6a9b527430a2e9a"
    end
  end

  def install
    bin.install "opencode"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opencode --version")
  end
end
