# Safe C and Safe C++: clang with -fsafe-c and -fsafe-cxx, memory safety checked at compile time.
# Installs the prebuilt release package; `safecc` and `safec++` are the commands. clang itself
# stays in libexec so it never shadows the system clang.
class SafeC < Formula
  desc "Memory-safe C and C++ checked by clang (safecc, safec++)"
  homepage "https://safe-c-project.github.io"
  version "0.5.30"
  license "Apache-2.0" => { with: "LLVM-exception" }

  on_macos do
    depends_on macos: :tahoe
    depends_on "zstd"
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.5.30/safe-c-macos-arm64.tar.gz"
      sha256 "ea1f9c88249f408522cb8a37e2254f63d3541d119023b27d5e322c0c7c786287"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.5.30/safe-c-linux-arm64.tar.gz"
      sha256 "9643894a44b05ba9479d1fa9d7fe0ee0b0042fa53f945147860e5acb68f631ba"
    end
    on_intel do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.5.30/safe-c-linux-x86_64.tar.gz"
      sha256 "9abda62eb30050fc2ce8b544c6718f4f579d7ea0302af3efa472628f5555b0fe"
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
                 shell_output("#{bin}/safecc -fsyntax-only -fsafe-c-bounds=runtime move.c 2>&1", 1)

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
                 shell_output("#{bin}/safec++ -fsyntax-only -fsafe-c-bounds=runtime push_back.cpp 2>&1", 1)
  end
end
