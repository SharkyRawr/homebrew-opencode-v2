# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.6.0"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.6.0-50047546408"
    sha256                               arm64_golden_gate: "14bff86cb1884016010abc139fd3e8b34323d0d3e30829cc0ccdbd7615f101e2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c2aff6c422b6b62007cd78694b55b3e63c3a2c30331adc0f9fd59119a7931d2e"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.6.0/opencode-darwin-x64.zip"
      sha256 "c3cbd90451155d45bef3cc5f3ff55bc40d7c3fded988ef08dfc3a0a1b2256f31"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.6.0/opencode-darwin-arm64.zip"
      sha256 "e77676b026cac06f8a9866ba9dbc60faaf6146320113cffb173e966a2f4c2ea5"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.0/opencode-linux-x64.tar.gz"
      sha256 "140fc95561a32f527cd2508b5e4929df080c218d49865e8b87e11676e0d54541"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.6.0/opencode-linux-arm64.tar.gz"
      sha256 "0a0429ab94b2a9ad398f1ebfbf55fc764a0d6ac885cb2ea113833cb823ed0b3d"
    end
  end

  def install
    bin.install "opencode"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opencode --version")
  end
end
