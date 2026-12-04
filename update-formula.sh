#!/usr/bin/env bash
# Writes Formula/nanyx.rb for the newest `compiler/<version>` release of nanyx-lang/nanyx, with the SHA-256 of each
# archive as the GitHub releases API gives it, so nothing is downloaded. Prints the version it wrote.
#
# The releases page doesn't list releases in version order, so the newest is the highest version among the
# `compiler/` tags, as the Scoop bucket's checkver picks it.
set -euo pipefail

api="https://api.github.com/repos/nanyx-lang/nanyx/releases?per_page=100"
auth=()
if [ -n "${GITHUB_TOKEN:-}" ]; then auth=(-H "Authorization: Bearer $GITHUB_TOKEN"); fi
releases="$(curl -sSfL "${auth[@]}" -H "Accept: application/vnd.github+json" "$api")"

version="$(jq -r '[.[] | select(.draft | not) | select(.prerelease | not) | .tag_name
                   | select(test("^compiler/[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("compiler/")]
                  | sort_by(split(".") | map(tonumber)) | last' <<< "$releases")"
if [ -z "$version" ] || [ "$version" = "null" ]; then
  echo "error: no compiler/<version> release found" >&2
  exit 1
fi

sha() {
  local name="nanyx-$version-$1.tar.gz"
  local digest
  digest="$(jq -r --arg tag "compiler/$version" --arg name "$name" \
    '.[] | select(.tag_name == $tag) | .assets[] | select(.name == $name) | .digest' <<< "$releases")"
  if [[ "$digest" != sha256:* ]]; then
    echo "error: compiler/$version has no SHA-256 for $name" >&2
    exit 1
  fi
  echo "${digest#sha256:}"
}

osx_arm64="$(sha osx-arm64)"
osx_x64="$(sha osx-x64)"
linux_arm64="$(sha linux-arm64)"
linux_x64="$(sha linux-x64)"
base="https://github.com/nanyx-lang/nanyx/releases/download/compiler%2F$version"

mkdir -p Formula
cat > Formula/nanyx.rb <<EOF
# Written by update-formula.sh, which the Update workflow runs each day: don't edit it by hand.
class Nanyx < Formula
  desc "Compiler and tools for the Nanyx programming language"
  homepage "https://nanyx.dev"
  version "$version"

  on_macos do
    on_arm do
      url "$base/nanyx-$version-osx-arm64.tar.gz"
      sha256 "$osx_arm64"
    end
    on_intel do
      url "$base/nanyx-$version-osx-x64.tar.gz"
      sha256 "$osx_x64"
    end
  end

  on_linux do
    on_arm do
      url "$base/nanyx-$version-linux-arm64.tar.gz"
      sha256 "$linux_arm64"
    end
    on_intel do
      url "$base/nanyx-$version-linux-x64.tar.gz"
      sha256 "$linux_x64"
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
    (testpath/"hello.nyx").write "println(\"Hello, Nanyx!\")\n"
    assert_equal "Hello, Nanyx!", shell_output("#{bin}/nanyx run #{testpath}/hello.nyx").strip
  end
end
EOF

echo "$version"
