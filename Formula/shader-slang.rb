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
      url "https://github.com/shader-slang/slang/releases/download/v2026.24/slang-2026.24-macos-aarch64.tar.gz"
      sha256 "6cff7c443e2e670bf166d300501c9061ce7627685046be6951aecd22098c284b"
    end
    on_intel do
      url "https://github.com/shader-slang/slang/releases/download/v2026.24/slang-2026.24-macos-x86_64.tar.gz"
      sha256 "e6e072cb2eb208015ffad53522459516b08d56e7869d1f2a751da6b21dd9421d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/shader-slang/slang/releases/download/v2026.24/slang-2026.24-linux-aarch64.tar.gz"
      sha256 "d4512f1f9edf939980dd46dd42489aa60b7bce0bf8c93622922aab73108d06d3"
    end
    on_intel do
      url "https://github.com/shader-slang/slang/releases/download/v2026.24/slang-2026.24-linux-x86_64.tar.gz"
      sha256 "3fca796a0b71bee278f1cde48fd8fb4e3d18033dd62cd3e556a2661377dc5b47"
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
