# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.4.5"

  bottle do
    root_url "https://github.com/SharkyRawr/homebrew-opencode-v2/releases/download/bottles-2.4.5-47493350518"
    rebuild 1
    sha256                               arm64_golden_gate: "8b2bd0057625c8e22a5c9ff1af78f4c82667079f7cc9434491678b64157fd95f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "02cbb6240acf235c030789808e6db59ac889e91253d414e952346f184ca84dcb"
  end

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.4.5/opencode-darwin-x64.zip"
      sha256 "22dd67fc7d02acae1e9d0a3241fc39212aad43357bfee97bd2344f8da2bf1c86"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.4.5/opencode-darwin-arm64.zip"
      sha256 "97077ee772f5ec5f6a5ab9c8365b1022c3fe83368f4aec83d38eb544dfb3400e"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.5/opencode-linux-x64.tar.gz"
      sha256 "51a439e5522d4dd05c2ac8e97cf3cfddeffdc3d4116f644acb901741d940fdff"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.4.5/opencode-linux-arm64.tar.gz"
      sha256 "d9728b00903624972871c9c19d5c66a1851f8499d532c93666acf5a465454a5e"
    end
  end

  def install
    bin.install "opencode"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opencode --version")
  end
end
