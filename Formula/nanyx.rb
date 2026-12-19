# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.86.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.86.0/nanyx-0.86.0-osx-arm64.tar.gz"
      sha256 "f2965db2e8f50a2efaa371f568816d6d8e834b954ecba355dd58cec19614c674"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.86.0/nanyx-0.86.0-osx-x64.tar.gz"
      sha256 "c25957c5882d3917bf8d93a65855f6058ac01601b8683d194a4939fb5e68f362"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.86.0/nanyx-0.86.0-linux-arm64.tar.gz"
      sha256 "97854928c64248818e88779910d92565641aa46d5df72d2b70b150bdd770594a"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.86.0/nanyx-0.86.0-linux-x64.tar.gz"
      sha256 "e53ad04c4ce12c98b55b08a4cdbdabac1d98ea90f55dd961598f4352f1c35e1d"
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
