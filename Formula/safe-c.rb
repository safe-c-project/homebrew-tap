# Safe C and Safe C++: clang with -fsafe-c and -fsafe-cxx, memory safety checked at compile time.
# Installs the prebuilt release package; `safecc` and `safec++` are the commands. clang itself
# stays in libexec so it never shadows the system clang.
class SafeC < Formula
  desc "Memory-safe C and C++ checked by clang (safecc, safec++)"
  homepage "https://safe-c-project.github.io"
  version "0.4.5"
  license "Apache-2.0" => { with: "LLVM-exception" }

  on_macos do
    depends_on "zstd"
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.4.5/safe-c-macos-arm64.tar.gz"
      sha256 "191ad3ec88ebc4c4449d225785ec1e24b7ee1e4bde36533fe907ea75a9a9c209"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.4.5/safe-c-linux-arm64.tar.gz"
      sha256 "702a12d011e230233bb60fc0bf6f5148cb20e940296fee451d25891f25d5570b"
    end
    on_intel do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.4.5/safe-c-linux-x86_64.tar.gz"
      sha256 "fffce1e7aa4b099364cd0ac1f2bab7857b8f6a2b48a63d72024a90dd8483e6d7"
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
    assert_match "is later invalidated",
                 shell_output("#{bin}/safec++ -fsyntax-only push_back.cpp 2>&1", 1)
  end
end
