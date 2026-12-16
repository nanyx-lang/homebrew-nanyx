# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.83.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.83.0/nanyx-0.83.0-osx-arm64.tar.gz"
      sha256 "546fba2db2db4cba68608b65f25628e63b06e8798726a6632ded419f9bb13b78"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.83.0/nanyx-0.83.0-osx-x64.tar.gz"
      sha256 "6a013bf370d28ce0b109f34c081a9976c9cd2a33c1520a683fe0c79aa5b68b0b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.83.0/nanyx-0.83.0-linux-arm64.tar.gz"
      sha256 "84d4c7e9e7b25c953d7fcf77e3122b520b464c54994917105cd1eb3cc6f8e502"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.83.0/nanyx-0.83.0-linux-x64.tar.gz"
      sha256 "bd700cff7bd4b1e985fde9d91e76889193ce0f1ef3f7ba0a9f78f3f2e00b18fe"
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
