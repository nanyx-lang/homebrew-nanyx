# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.76.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.76.0/nanyx-0.76.0-osx-arm64.tar.gz"
      sha256 "ce4ee30a960e64d3a021be8eb3fdf427c59e94061c75166c6a914f81c0225db6"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.76.0/nanyx-0.76.0-osx-x64.tar.gz"
      sha256 "2c555ee3e4d938fe4571ab2be1e6f848557506f46d535d351dc4c5475da74552"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.76.0/nanyx-0.76.0-linux-arm64.tar.gz"
      sha256 "1486315188d17ffbd5e10703a729d4ef8182cce2a997348d80e797acaec8b33e"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.76.0/nanyx-0.76.0-linux-x64.tar.gz"
      sha256 "12af4a63b27fd36835e8d7fef4b43bb001d5055da8aba318530547f44f259b26"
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
