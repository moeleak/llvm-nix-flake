{
  description = "Development shell for llvm";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        llvmPackages = pkgs.llvmPackages;
      in
      {
        devShells.default = pkgs.mkShell {
          name = "llvmta-mbta-mvp";

          packages = with pkgs; [
            cmake
            ninja
            python3
            git
            pkg-config
            llvmPackages.clang-tools
            llvmPackages.clang
            llvmPackages.llvm
            llvmPackages.lld
          ];

          CMAKE_EXPORT_COMPILE_COMMANDS = "1";

          shellHook = ''
            export LLVM_DIR=${llvmPackages.llvm}/lib/cmake/llvm
            export CMAKE_PREFIX_PATH=${llvmPackages.llvm}:$CMAKE_PREFIX_PATH
            export PATH=${llvmPackages.clang}/bin:${llvmPackages.llvm}/bin:$PATH
            # ln -sf build/compile_commands.json .
          '';
        };
      }
    );
}
