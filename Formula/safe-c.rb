# Safe C and Safe C++: clang with -fsafe-c and -fsafe-cxx, memory safety checked at compile time.
# Installs the prebuilt release package; `safecc` and `safec++` are the commands. clang itself
# stays in libexec so it never shadows the system clang.
class SafeC < Formula
  desc "Memory-safe C and C++ checked by clang (safecc, safec++)"
  homepage "https://safe-c-project.github.io"
  version "0.5.28"
  license "Apache-2.0" => { with: "LLVM-exception" }

  on_macos do
    depends_on macos: :tahoe
    depends_on "zstd"
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.5.28/safe-c-macos-arm64.tar.gz"
      sha256 "c64cad3563cfeef4e0037fb28497de57b04e3acc2f8656c22a0543531d05c146"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.5.28/safe-c-linux-arm64.tar.gz"
      sha256 "0cdf41f97e1ec01fa5d4fabe89421373f5fd54e89bd1dee6f716acb4b59967d4"
    end
    on_intel do
      url "https://github.com/safe-c-project/safe-c/releases/download/safe-c-v0.5.28/safe-c-linux-x86_64.tar.gz"
      sha256 "fd9e2c510a9ffe645ed4ce8303629964668b6ac8c43f24ecd3c8aceb23ab3494"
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
