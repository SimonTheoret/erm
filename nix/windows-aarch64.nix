{ pkgs }:
# The overrides below would silently miss another LLVM version.
assert pkgs.lib.versions.major pkgs.llvmPackages.release_version == "21";
# Nixpkgs cannot build this toolchain without these overrides.
pkgs.pkgsCross.mingw-ucrt-aarch64.extend (
  _final: prev:
  pkgs.lib.optionalAttrs prev.stdenv.hostPlatform.isMinGW {
    # compiler-rt's atomics include pthread.h, which mingw-w64 only provides later.
    # Rust has its own atomics.
    llvmPackages_21 = prev.llvmPackages_21.overrideScope (
      _: llvm: {
        compiler-rt-libc = llvm.compiler-rt-libc.override { withAtomics = false; };
        compiler-rt-no-libc = llvm.compiler-rt-no-libc.override { withAtomics = false; };
        # Otherwise erm.exe needs libunwind.dll, which Windows lacks.
        libunwind = llvm.libunwind.override {
          enableShared = false;
          doFakeLibgcc = false;
        };
      }
    );
    # llvm-windres, unlike GNU windres, does not find the Windows headers.
    windows = prev.windows.overrideScope (
      _: windows: {
        pthreads = windows.pthreads.overrideAttrs {
          env.RCFLAGS = "-I${windows.mingw_w64_headers}/include";
        };
      }
    );
  }
)
