class Bay < Formula
  desc "Gives each agent task its own workspace of project checkouts"
  homepage "https://github.com/Errorific/Workbay"
  url "https://github.com/Errorific/Workbay/releases/download/v0.3.0/bay-0.3.0-aarch64-apple-darwin.tar.gz"
  sha256 "4996282f5ff44828f212d540343a4c064d80f7608ed73bd589b555c4c42a6d55"
  license "MIT"

  depends_on "git"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/Errorific/Workbay/releases/download/v0.3.0/bay-0.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "11b3d9485760e03ad720eda78ed6fbc8f3b280c89444cc445c840a9b489aefb8"
    end

    on_arm do
      url "https://github.com/Errorific/Workbay/releases/download/v0.3.0/bay-0.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "f84dc3ff0aff0ded4d6eab528c23283a58e3ee422e088351e1266f184442bb81"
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
