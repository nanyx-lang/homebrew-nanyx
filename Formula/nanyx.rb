# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.73.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.73.0/nanyx-0.73.0-osx-arm64.tar.gz"
      sha256 "a5023af88a503bb886886423fe470e5e2bf2f772bfb6ad85d77b198823cdc79f"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.73.0/nanyx-0.73.0-osx-x64.tar.gz"
      sha256 "b69bc2314ae7418615b530801d5157536d5a4cabcc13d5fc5c7c8eda3fc79d5b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.73.0/nanyx-0.73.0-linux-arm64.tar.gz"
      sha256 "7cb925190bb741e3779fdafffff97808ce6fbc88a1ad034dc53eba6c54d463e8"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.73.0/nanyx-0.73.0-linux-x64.tar.gz"
      sha256 "8641f91716fb3866ee438f72cc59bcba909f4aaf68645e6847d1f9048e910102"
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
