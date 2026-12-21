# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.88.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.88.0/nanyx-0.88.0-osx-arm64.tar.gz"
      sha256 "fa77d9ad716eaad6c89eacaa1a6ee63c6e5f5138d531a5fba753ef05a81d1d31"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.88.0/nanyx-0.88.0-osx-x64.tar.gz"
      sha256 "963bb7bf66d92ee779548d90d2de973924b8f49764bcac1fc7446d18c1a8354c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.88.0/nanyx-0.88.0-linux-arm64.tar.gz"
      sha256 "7f13bdfa20da1687c247b337e0eb69711e1e88834bd4a334d87a96abe78036c5"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.88.0/nanyx-0.88.0-linux-x64.tar.gz"
      sha256 "b312ae63f162a2f77b9f68ffe43266a7b30ed90a7fa7be8e06f57fb439f5b1f1"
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
