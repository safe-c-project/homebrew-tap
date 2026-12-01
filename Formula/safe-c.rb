# Safe C: clang with -fsafe-c, a borrow checker and bounds checks for C.
# Installs the prebuilt release package; `safecc` is the command. clang itself
# stays in libexec so it never shadows the system clang.
class SafeC < Formula
  desc "C with a borrow checker and bounds checks, in clang (safecc)"
  homepage "https://safe-c-project.github.io"
  version "0.3.4"
  license "Apache-2.0" => { with: "LLVM-exception" }

  on_macos do
    depends_on "zstd"
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.3.4/safe-c-macos-arm64.tar.gz"
      sha256 "1b2f0e42c7d3c6c76ac95df2be81dc9de5f29e8ddba905133c47d28b856a0bd2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.3.4/safe-c-linux-x86_64.tar.gz"
      sha256 "2d3bc849612c6a39c7b59154f5b34f963b84b145c2b081a3ff4c14c73ad2323a"
    end
  end

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/safecc"
  end

  test do
    (testpath/"move.c").write <<~C
      #include <stdlib.h>
      void consume(char *_Owned p);
      void f(void) {
        char *_Owned _Nullable s = malloc(16);
        if (!s) return;
        consume(s);
        s[0] = 'x';
      }
    C
    assert_match "is used after it was passed to 'consume'",
                 shell_output("#{bin}/safecc -fsyntax-only move.c 2>&1", 1)
  end
end
