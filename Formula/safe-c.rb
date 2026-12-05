# Safe C and Safe C++: clang with -fsafe-c and -fsafe-cxx, memory safety checked at compile time.
# Installs the prebuilt release package; `safecc` and `safec++` are the commands. clang itself
# stays in libexec so it never shadows the system clang.
class SafeC < Formula
  desc "Memory-safe C and C++ checked by clang (safecc, safec++)"
  homepage "https://safe-c-project.github.io"
  version "0.4.6"
  license "Apache-2.0" => { with: "LLVM-exception" }

  on_macos do
    depends_on "zstd"
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.4.6/safe-c-macos-arm64.tar.gz"
      sha256 "9775f8bfec66787a449b460f10ed210344e1d04c51bdf4eedd8a99785210879b"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.4.6/safe-c-linux-arm64.tar.gz"
      sha256 "9d1df5faf210853c6d1b99de21d430e87b1c7cdefd6cc60b138a1d7175660eec"
    end
    on_intel do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.4.6/safe-c-linux-x86_64.tar.gz"
      sha256 "9371764bef7ec6af21957a4fecf0d88687ef0dd39fbf7789a808c8ed5ebd1c02"
    end
  end

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/safecc"
    bin.install_symlink libexec/"bin/safec++"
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

    # Linux has libstdc++, whose containers Safe C++ is not tested against.
    return unless OS.mac?

    (testpath/"push_back.cpp").write <<~CPP
      #include <vector>
      int f() {
        std::vector<int> v{1};
        int &x = v[0];
        v.push_back(2);
        return x;
      }
    CPP
    assert_match "'x' points into 'v'",
                 shell_output("#{bin}/safec++ -fsyntax-only push_back.cpp 2>&1", 1)
  end
end
