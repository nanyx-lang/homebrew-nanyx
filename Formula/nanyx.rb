# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "0.80.0"

  on_macos do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.80.0/nanyx-0.80.0-osx-arm64.tar.gz"
      sha256 "d1d9732f1339f9226111e35f8d263a48adff922a86e37aec937cdd12c51ecdde"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.80.0/nanyx-0.80.0-osx-x64.tar.gz"
      sha256 "b18e160ffc195236a69415712ecdcb8c3f2c746e560130f919e9432f27078382"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.80.0/nanyx-0.80.0-linux-arm64.tar.gz"
      sha256 "22475ec267ff25f2ccb414901f1e5307dcdb527758b6ee0dcbbcccdb68b4396d"
    end
    on_intel do
      url "https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F0.80.0/nanyx-0.80.0-linux-x64.tar.gz"
      sha256 "8df421ae1177a3dae695538902569f7b8496d0d97326addf69ea4360a414f862"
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
