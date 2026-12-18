# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.85.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.85.0/nanyx-0.85.0-osx-arm64.tar.gz"
      sha256 "8089ab5edc60445eaa56d8b36807b1ae42a7a17f1af9eac8cb403b70ec19e51d"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.85.0/nanyx-0.85.0-osx-x64.tar.gz"
      sha256 "0fa9f573922a6842620c0526dfa17deb7b2eb488c6008d195ff87a66ce7800ab"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.85.0/nanyx-0.85.0-linux-arm64.tar.gz"
      sha256 "245b1cd544dc42907c5d3daa2da3d49428c16a44ee892067abc923dff6285850"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.85.0/nanyx-0.85.0-linux-x64.tar.gz"
      sha256 "5a1167680712ff951f05d774cb75035741d47de0f99850a61f08434d9a8eee67"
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
