# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.82.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.82.0/nanyx-0.82.0-osx-arm64.tar.gz"
      sha256 "ba596b62636c43390b0fa4056f94a5ac4665e8564bbcfa182d43206d9217566b"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.82.0/nanyx-0.82.0-osx-x64.tar.gz"
      sha256 "4c996bc7282564f278a6cc49fe4c8a602d672b85c06b6eedfc97d9d84991afee"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.82.0/nanyx-0.82.0-linux-arm64.tar.gz"
      sha256 "d38ba05215159b4727b2f091af6c427a873464f6f762645e885716950008457b"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.82.0/nanyx-0.82.0-linux-x64.tar.gz"
      sha256 "0824162a8f49263957f922a62da6a941a4642df09073cb9d086dd285668564b7"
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
