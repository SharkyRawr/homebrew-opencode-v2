# typed: false
# frozen_string_literal: true

class OpencodeAT2 < Formula
  desc "The AI coding agent built for the terminal."
  homepage "https://github.com/anomalyco/opencode"
  version "2.5.0"

  depends_on "ripgrep"

  on_macos do
    if Hardware::CPU.intel?
      url "https://opencode.ai/files/bin/2.5.0/opencode-darwin-x64.zip"
      sha256 "521fc6ab35719bae8a7e2713f7ad990db857b1798b324dce88e49923890cbaf6"
    end
    if Hardware::CPU.arm?
      url "https://opencode.ai/files/bin/2.5.0/opencode-darwin-arm64.zip"
      sha256 "992307bd3be830513e7b4825865e2b73b26f246231aec5fe13f21f09297744e8"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.5.0/opencode-linux-x64.tar.gz"
      sha256 "2f98ccdfaeb230b02cefc2088cf550bd35bc4e25118d1e4def4da953acd3e128"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://opencode.ai/files/bin/2.5.0/opencode-linux-arm64.tar.gz"
      sha256 "23ca0076a63c187405eb16a659cb4de319200b16d022915baa84fda5f759836c"
    end
  end

  def install
    bin.install "opencode"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opencode --version")
  end
end
