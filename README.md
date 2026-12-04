# Homebrew tap for Nanyx

The [Nanyx](https://nanyx.dev) compiler and tools, for macOS (Apple silicon and Intel) and Linux (x64 and arm64):

```sh
brew install nanyx-lang/nanyx/nanyx
```

`brew upgrade nanyx` moves to the newest release once the tap has it.

The formula installs the binaries the compiler's own releases publish
([nanyx-lang/nanyx](https://github.com/nanyx-lang/nanyx/releases?q=compiler)). The **Update** workflow keeps it in
step: each day it writes `Formula/nanyx.rb` for the newest `compiler/<version>` release with `update-formula.sh`,
installs nanyx from it and runs a program on macOS and Linux, and commits it only if that passes. To run it now:

```sh
gh workflow run Update --repo nanyx-lang/homebrew-nanyx
```
