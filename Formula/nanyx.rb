# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.87.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.87.0/nanyx-0.87.0-osx-arm64.tar.gz"
      sha256 "4651a7dc5f5a5e3d25b751a710814b1612ae27a8412e24f53ee2a88815eaf65b"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.87.0/nanyx-0.87.0-osx-x64.tar.gz"
      sha256 "aa82fa3fd77317608e09d86b759ee92ed2d6dcdfe3daf5d80560c6329355d8fa"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.87.0/nanyx-0.87.0-linux-arm64.tar.gz"
      sha256 "337fa3f9625da03f8be1987ac2211b59d0c30e29633dde6855983fa6528c763f"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.87.0/nanyx-0.87.0-linux-x64.tar.gz"
      sha256 "eb253c9410dd067f27a6e11004ea5c59b019cb38c721b6bc97471c7ae887f430"
    end
  end

  def install
    # The binary finds the packages it ships, and the official linter's lint build, beside itself, so the archive is
    # kept whole in libexec and bin has a script that runs it there.
    libexec.install Dir["*"]
    chmod 0755, libexec/"nanyx"
    # The archives are built on Linux, which can't sign a macOS binary, and Apple silicon runs no unsigned code.
    system "codesign", "--force", "--sign", "-", libexec/"nanyx" if OS.mac?
    bin.write_exec_script libexec/"nanyx"
  end

  test do
    # Compiles and runs a program the compiler carries, with the packages it ships.
    assert_match "Hello", shell_output("#{bin}/nanyx hello")
  end
end
