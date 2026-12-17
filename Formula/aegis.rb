class Aegis < Formula
  desc "Security checks for the apps you own"
  homepage "https://github.com/critiko-com/homebrew-tap"
  version "0.2.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.2.0/aegis-aarch64-apple-darwin"
      sha256 "ec2311aba263e4406b0c9bb07434331d2d333973ec88e47b7a4c554306a068cc"
    elsif Hardware::CPU.intel?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.2.0/aegis-x86_64-apple-darwin"
      sha256 "eba9eaac8641f68efcaacb364c6f69b2d1d9cbf8f25fa225e20d84a75e238e8a"
    else
      odie "Aegis supports arm64 and x86_64 macOS"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.2.0/aegis-aarch64-unknown-linux-musl"
      sha256 "db5eed691a051a03f5f9e8b0bb51cbfbf3f8a4a5539a3d47e8a9b049d0798899"
    elsif Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.2.0/aegis-x86_64-unknown-linux-musl"
      sha256 "0ff8950a0401d9d8318c593afa813a0400aae62d4cc1bc0c415312a9b3aa65df"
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
