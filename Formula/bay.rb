class Bay < Formula
  desc "Gives each agent task its own workspace of project checkouts"
  homepage "https://github.com/Errorific/Workbay"
  url "https://github.com/Errorific/Workbay/releases/download/v0.1.0/bay-0.1.0-aarch64-apple-darwin.tar.gz"
  sha256 "abe870bc17b6c74376942fc73c2110eb7904f00eb1f9dcd14966d8902c39733f"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/Errorific/Workbay/releases/download/v0.1.0/bay-0.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "3d59601e0438e412527dcfefce8432d244f6ab9177f3571a0638f7c1b4a7eba9"
    end

    on_arm do
      url "https://github.com/Errorific/Workbay/releases/download/v0.1.0/bay-0.1.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8267b78da73eecb94e0708bf3d878e5dcfbf81b201a9f36d48b51938b1f83c3d"
    end
  end

  def install
    bin.install "bay"
  end

  def caveats
    <<~EOS
      Install the bundled agent skills into ~/.agents with:
        bay skills install
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bay --version")
  end
end
