{
  description = "Go project template";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            # Compiler and core toolchain
            pkgs.go
            pkgs.gopls
            pkgs.golangci-lint
            pkgs.go-critic
            pkgs.gofumpt

            # Debugger and Test helper
            pkgs.delve
            pkgs.gotestsum

            # Dependency and build tools
            pkgs.gotools

            # Native build dependencies common to cgo projects
            pkgs.gnumake
            pkgs.pkg-config
            pkgs.gcc
          ];

          GOFLAGS = "-mod=mod";
          CGO_ENABLED = "0";

          shellHook = ''
            # Keep the module cache and build cache local to the project.
            export GOPATH="$PWD/.cache/gopath"
            export GOCACHE="$PWD/.cache/gobuild"
            export PATH="$GOPATH/bin:$PATH"
          '';
        };
      }
    ) // {
      templates.default = {
        path = ./.;
        description = "Go development environment";
      };
    };
}
