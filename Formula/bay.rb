class Bay < Formula
  desc "Gives each agent task its own workspace of project checkouts"
  homepage "https://github.com/Errorific/Workbay"
  url "https://github.com/Errorific/Workbay/releases/download/v0.2.0/bay-0.2.0-aarch64-apple-darwin.tar.gz"
  sha256 "a6af3796f5d49a3910ee53202dc77b0716c0020f6e565f97da629d44a1bbe28e"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/Errorific/Workbay/releases/download/v0.2.0/bay-0.2.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "bd183757bacc6f4732538e480510a159431748f76fb2f94e384397178aaa3850"
    end

    on_arm do
      url "https://github.com/Errorific/Workbay/releases/download/v0.2.0/bay-0.2.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "213f8e2059321b82c35c3310f7ce53eb53b359a88b4b17026dd12e0a8cd65694"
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
