class ShaderSlang < Formula
  desc "Official prebuilt Slang shading language compiler"
  homepage "https://shader-slang.org"
  license "Apache-2.0" => { with: "LLVM-exception" }

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/shader-slang/slang/releases/download/v2026.23.1/slang-2026.23.1-macos-aarch64.tar.gz"
      sha256 "34b09a55e2c3b1417e11846a259638f178b725c74613b04e863c095016fb21c6"
    end
    on_intel do
      url "https://github.com/shader-slang/slang/releases/download/v2026.23.1/slang-2026.23.1-macos-x86_64.tar.gz"
      sha256 "7133f615559b3ce894fbb38602c73754ab56dd219afad394d3196ff9f82115b5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/shader-slang/slang/releases/download/v2026.23.1/slang-2026.23.1-linux-aarch64.tar.gz"
      sha256 "a639419b4b4c3ec37e33841384f608a37967f2085b94d473ddbe41b7d77c7444"
    end
    on_intel do
      url "https://github.com/shader-slang/slang/releases/download/v2026.23.1/slang-2026.23.1-linux-x86_64.tar.gz"
      sha256 "2f62c0dec237609f810f9a0cdec8c1ee70e84c272a98d51f351773ff0657fdea"
    end
  end

  def install
    prefix.install "bin", "lib", "include", "share"
    prefix.install Dir["LICENSE*", "README.md", "third-party-notices"]
  end

  # Homebrew rewrites the dylib IDs, which breaks Slang's Developer ID signatures and their team check.
  post_install_steps do
    on_macos do
      run "/bin/sh", args: [
        "-c",
        'for f in "$1"/bin/* "$1"/lib/*; do ' \
        'if [ -f "$f" ] && [ ! -L "$f" ] && file -b "$f" | grep -q Mach-O; then ' \
        'codesign --force --sign - "$f" || exit 1; fi; done',
        "sh",
        "{{HOMEBREW_CELLAR}}/{{formula_name}}/{{version}}",
      ]
    end
  end

  def caveats
    <<~EOS
      To build crates that link Slang (shader-slang), set:
        export SLANG_DIR=#{opt_prefix}
    EOS
  end

  test do
    (testpath/"test.slang").write <<~SLANG
      [shader("compute")]
      [numthreads(1, 1, 1)]
      void main(uint3 id : SV_DispatchThreadID) {}
    SLANG
    system bin/"slangc", "test.slang", "-target", "spirv", "-o", "test.spv"
    assert_path_exists testpath/"test.spv"
  end
end
