class Bay < Formula
  desc "Gives each agent task its own workspace of project checkouts"
  homepage "https://github.com/Errorific/Workbay"
  url "https://github.com/Errorific/Workbay/releases/download/v0.1.0/bay-0.1.0-aarch64-apple-darwin.tar.gz"
  sha256 "abe870bc17b6c74376942fc73c2110eb7904f00eb1f9dcd14966d8902c39733f"
  license "MIT"

  depends_on arch: :arm64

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
