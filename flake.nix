{
  description = "GPUI Issue example";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-utils.url  = "github:numtide/flake-utils";
    fenix.url = "github:nix-community/fenix";
  };

  outputs = { self, nixpkgs, flake-utils, fenix }:
  flake-utils.lib.eachDefaultSystem (system: let
    pkgs = nixpkgs.legacyPackages.${system};
    libDeps = with pkgs; [
      xorg.libxcb
      libxkbcommon
      wayland
      vulkan-loader
    ] ++ [
      fenix.packages.x86_64-linux.complete.toolchain
    ];
    libPath = pkgs.lib.makeLibraryPath libDeps;
  in {
    devShells.default = pkgs.mkShell {
      buildInputs = pkgs.zed-editor.buildInputs ++ libDeps;

      shellHook = ''
      # export RUSTFLAGS="-Clink-arg=-z -Clink-arg=nostart-stop-gc"
      export PATH="$HOME/.local/share/cargo/bin:$PATH"
      '';

      LD_LIBRARY_PATH = "${libPath}:/run/opengl-driver/lib";
      PROTOC = "${pkgs.protobuf}/bin/protoc";
    };

    packages.debug = pkgs.writeShellScriptBin "debug" ''
    WAYLAND_DEBUG=1 cargo run
    '';
  }
  );

}
