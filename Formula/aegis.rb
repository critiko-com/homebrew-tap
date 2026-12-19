class Aegis < Formula
  desc "Security checks for the apps you own"
  homepage "https://github.com/critiko-com/homebrew-tap"
  version "0.3.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.3.0/aegis-aarch64-apple-darwin"
      sha256 "7666e10a4b3bc13085f091b3aed8c9e684bc2fb9a6d7a3872cb9442fd7bf31ef"
    elsif Hardware::CPU.intel?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.3.0/aegis-x86_64-apple-darwin"
      sha256 "ea5bd8605a851113455deb645945d5f01e3ed31dc7d5b5b162abe58251e2e4cf"
    else
      odie "Aegis supports arm64 and x86_64 macOS"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.3.0/aegis-aarch64-unknown-linux-musl"
      sha256 "2f7b424db65cad81589bc1481c1f96d4b7330332f0a639143e2a957e32a06c5d"
    elsif Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/critiko-com/homebrew-tap/releases/download/v0.3.0/aegis-x86_64-unknown-linux-musl"
      sha256 "7b275e77b2c5dd1d72a68f6fec75a421fba936e5d83ec8017ee9479ae4b5dfb5"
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
