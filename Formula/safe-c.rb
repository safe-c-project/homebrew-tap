# Safe C: clang with -fsafe-c, a borrow checker and bounds checks for C.
# Installs the prebuilt release package; `safecc` is the command. clang itself
# stays in libexec so it never shadows the system clang.
class SafeC < Formula
  desc "C with a borrow checker and bounds checks, in clang (safecc)"
  homepage "https://safe-c-project.github.io"
  version "0.2.1"
  license "Apache-2.0" => { with: "LLVM-exception" }

  on_macos do
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.2.1/safe-c-macos-arm64.tar.gz"
      sha256 "3f55dab663de2d5dfe02c057d833de62b414c43ad47166eee4944d0717f1e55a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.2.1/safe-c-linux-x86_64.tar.gz"
      sha256 "4e735f41be81740307bc07b6d7d831423cdd7bfd598575f2b6f3a338f0447f46"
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
