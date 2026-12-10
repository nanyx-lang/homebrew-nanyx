# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.81.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.81.0/nanyx-0.81.0-osx-arm64.tar.gz"
      sha256 "6e60ca6e4ab1b747740bb00955c926275b2ad98b66b2167610aad1b9523c9b3d"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.81.0/nanyx-0.81.0-osx-x64.tar.gz"
      sha256 "958de62ec42374a9067308934f7468fd9cd856c9aa1a40b4c359e975109012a8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.81.0/nanyx-0.81.0-linux-arm64.tar.gz"
      sha256 "012cc032b5ebb61063c36220f62428e8469ca205eebf009259233e7d038ae1c8"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.81.0/nanyx-0.81.0-linux-x64.tar.gz"
      sha256 "f447fa2c02fcfb0b601aaefd2d7bd9a26aeec0403d5362f1990d74a20753cf51"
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
