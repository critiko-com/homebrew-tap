class Aegis < Formula
  desc "Security checks for the apps you own"
  homepage "https://github.com/critiko-com/homebrew-tap"
  version "0.4.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.4.0/aegis-aarch64-apple-darwin"
      sha256 "f1174624a80ebcc61b42321ffa71db946828f409dbe80a7ef9f661500a4bf144"
    elsif Hardware::CPU.intel?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.4.0/aegis-x86_64-apple-darwin"
      sha256 "29c345030f70025889cc104053d81f22d702a07135a95bbcc169bfee06177d94"
    else
      odie "Aegis supports arm64 and x86_64 macOS"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.4.0/aegis-aarch64-unknown-linux-musl"
      sha256 "bc243030a8f6a48845c1caae241b2e97422f79c0b48313501d70782e3460d786"
    elsif Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.4.0/aegis-x86_64-unknown-linux-musl"
      sha256 "9a4044f4cb258886bc9811a9ec077d9be23b5e500536c02416137a20ca33c61e"
    else
      odie "Aegis supports arm64 and x86_64 Linux"
    end
  end

  def install
    target =
      if OS.mac?
        Hardware::CPU.arm? ? "aegis-aarch64-apple-darwin" : "aegis-x86_64-apple-darwin"
      else
        Hardware::CPU.arm? ? "aegis-aarch64-unknown-linux-musl" : "aegis-x86_64-unknown-linux-musl"
      end
    bin.install target => "aegis"
  end

  test do
    assert_match "aegis #{version}", shell_output("#{bin}/aegis --version")
  end
end
