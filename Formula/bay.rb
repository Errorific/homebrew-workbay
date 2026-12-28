class Bay < Formula
  desc "Gives each agent task its own workspace of project checkouts"
  homepage "https://github.com/Errorific/Workbay"
  url "https://github.com/Errorific/Workbay/releases/download/v0.5.0/bay-0.5.0-aarch64-apple-darwin.tar.gz"
  sha256 "6c9c2f48885082825d2e7b052a0b0371624ff4cae33497f0782970dd536fee98"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/Errorific/Workbay/releases/download/v0.5.0/bay-0.5.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "8f387e73680f9849ee903de9ad34c86055b23c54df453ec2888695c092777ecb"
    end

    on_arm do
      url "https://github.com/Errorific/Workbay/releases/download/v0.5.0/bay-0.5.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "fb62632798c0d93c4918db879d0489d14e2d36a7f7ce9567dbeafd99b8b768d0"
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
