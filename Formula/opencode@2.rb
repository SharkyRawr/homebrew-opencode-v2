# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.4.3"

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.4.3/opencode-darwin-x64.zip"
      sha256 "59b31589021b96f6817e04c6e4d0ca5ee929233a39e11aec35f1fb89b8277aac"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.4.3/opencode-darwin-arm64.zip"
      sha256 "81a7abcf4587e2d48ff814206a41ae9ff3937efec155eb4e74d4ba034e678233"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.3/opencode-linux-x64.tar.gz"
      sha256 "1bf509e8055b00693bf14d1623fd74712a7c6c107565e2acf38044944e7535d7"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.3/opencode-linux-arm64.tar.gz"
      sha256 "6c7390a391917b0c241a1530b2efb40ac7255d9a2c49dd363f5c7dc8178adaeb"
    end
  end

  def install
    bin.install "opencode"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opencode --version")
  end
end
