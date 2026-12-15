class Aegis < Formula
  desc "Security checks for the apps you own"
  homepage "https://github.com/critiko-com/homebrew-tap"
  version "0.1.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.1.0/aegis-aarch64-apple-darwin"
      sha256 "55581b75484de90abde926f66496697bcfc8a82874c8817d47fb9ed1179c39b6"
    elsif Hardware::CPU.intel?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.1.0/aegis-x86_64-apple-darwin"
      sha256 "306b1ab897508f72d2e89051d9383636d065cd04bb8ae8c089f6d8c76c70d3a4"
    else
      odie "Aegis supports arm64 and x86_64 macOS"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.1.0/aegis-aarch64-unknown-linux-musl"
      sha256 "4f11d808a2473a405f8f3b2d243cfe5ee4b7b9a7f56acae7b75c4e9650caa2ec"
    elsif Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.1.0/aegis-x86_64-unknown-linux-musl"
      sha256 "858d8744f2c4c6da4ea7dfee414c2c1bb907fa24b52ebdb0daae8f9a7dfa56a3"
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
