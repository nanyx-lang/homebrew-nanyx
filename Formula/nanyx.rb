# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.84.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.84.0/nanyx-0.84.0-osx-arm64.tar.gz"
      sha256 "f13a9facb167261816598f8c5cb9c8972d633111c18fcad0204b3aef6e5dfc3d"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.84.0/nanyx-0.84.0-osx-x64.tar.gz"
      sha256 "027e925837557151c29e1b02df0c9a60e71ada6b906e5bfbf9928081be6e320e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.84.0/nanyx-0.84.0-linux-arm64.tar.gz"
      sha256 "1309bcd8656e997df3a68f74386567b50c55d17664a5ace6620f5bb055898e20"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.84.0/nanyx-0.84.0-linux-x64.tar.gz"
      sha256 "3f1cde9085f69c3083505ef722b95f19d1922109473620df17c2c5f0650268d8"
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
