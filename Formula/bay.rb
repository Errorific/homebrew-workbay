class Bay < Formula
  desc "Gives each agent task its own workspace of project checkouts"
  homepage "https://github.com/Errorific/Workbay"
  url "https://github.com/Errorific/Workbay/releases/download/v0.4.0/bay-0.4.0-aarch64-apple-darwin.tar.gz"
  sha256 "0e400ed975f408bcdde70fc7e7ca80311be67f3a46dfa299608f90dae7d2a3ce"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/Errorific/Workbay/releases/download/v0.4.0/bay-0.4.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "09ba5351f7119b6afd8031bfe2a8db152b350964324ad7e1303606c339346e23"
    end

    on_arm do
      url "https://github.com/Errorific/Workbay/releases/download/v0.4.0/bay-0.4.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "24bd83b307a6674e261a47318a91144647f6d3b8fcfe33ff7b5e830179f88e87"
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
