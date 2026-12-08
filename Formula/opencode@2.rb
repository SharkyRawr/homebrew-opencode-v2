# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.4.6"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.4.6-48116772618"
    rebuild 1
    sha256                               arm64_golden_gate: "6ae076396c530ec5d60bc93468f1f5d13dbcec35cc2698b456b1dbd81ff7b9be"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cd40bb95bf2b3d8b9b268f548c5019e25b7024176194d978a2040f5203ef1e3c"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.4.6/opencode-darwin-x64.zip"
      sha256 "ecf2329ac511fa2f70931035a0e978c599d0c5691bcc6151275af1899c727129"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.4.6/opencode-darwin-arm64.zip"
      sha256 "95a6c89aa5e6a73ba96ce74ac991c2a9069e15dee55b06abc3ef0b8c8bcc952e"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.6/opencode-linux-x64.tar.gz"
      sha256 "fea03236fe825c9fcdebe879dc227d88031580656769fb38742ccdd7cce90fa9"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.6/opencode-linux-arm64.tar.gz"
      sha256 "80cc40d5e38bdd55b70582cb640b94a2f66d336868d3683d1265304119df65b1"
    end
  end

  def install
    bin.install "opencode"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opencode --version")
  end
end
