# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.90.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.90.0/nanyx-0.90.0-osx-arm64.tar.gz"
      sha256 "1f3e5de85b731b4ccd8525e80cd7c5f67ad96713a79bd46f0e85f969b90f8bc5"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.90.0/nanyx-0.90.0-osx-x64.tar.gz"
      sha256 "15fa4fe8051e6efff306ecdb9916e977fe3175913ee4a442fd79f84a3bffcb44"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.90.0/nanyx-0.90.0-linux-arm64.tar.gz"
      sha256 "22e614c0f3295325d1005d8e83b4017ffd12d90988a50d547e3d32e40f7c92f7"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.90.0/nanyx-0.90.0-linux-x64.tar.gz"
      sha256 "c6ddc06da3bff5b0939715e6ab8bbf0fc04945b7384b969b33aba1481d25affa"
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
