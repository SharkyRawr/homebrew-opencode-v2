# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.5.1"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.5.1-48430075760"
    sha256                               arm64_golden_gate: "8f0c5acad19f23f3d73040a5d51b868b5104189001ad58b8492a33699df0b28b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6b02e1f5c0a366e92c13a33f05412d27daec9d480e190b7b65c9b2c7543712b1"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.5.1/opencode-darwin-x64.zip"
      sha256 "efc0f085c91830c1de26c9022b1e0f4e620695a66f0ff4dc6070afa0236d14a2"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.5.1/opencode-darwin-arm64.zip"
      sha256 "f24bb17c7176a9064827b5098d953583aed4df89b01432ae99abfe3e6068e5ca"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.5.1/opencode-linux-x64.tar.gz"
      sha256 "44fb9fb3de611c98ea42a1f5b5fc016952044f69afafd392b86f867b64291def"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.5.1/opencode-linux-arm64.tar.gz"
      sha256 "6afc1b953127381518082622e338aec53d4f11f4840d99c3123e3b8845f23372"
    end
  end

  def install
    bin.install "opencode"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opencode --version")
  end
end
