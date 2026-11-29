# homebrew-tap

Homebrew tap for [Safe C](https://safe-c-project.github.io): clang with `-fsafe-c`, a borrow checker and bounds checks for C.

```sh
brew install safe-c-project/tap/safe-c
safecc hello.c
```

`safecc` is `clang -fsafe-c` with the Safe C standard library headers and the macOS SDK set up. Prebuilt for macOS arm64 and Linux x86_64.
