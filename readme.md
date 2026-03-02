# go-flake-template

A Nix flake template for Go projects. Gets you a working dev shell with the
right toolchain, and a basic Makefile to simplify base actions.

## Requirements

- Nix with flakes enabled

## Usage

```bash
mkdir my-project && cd my-project
nix flake init -t github:germansc/go-flake
nix develop
```

## What's included

| Tool                 | Purpose                                  |
|----------------------|------------------------------------------|
| `go`                 | Compiler and standard toolchain          |
| `gopls`              | LSP server for editor integration        |
| `golangci-lint`      | Aggregated linter (used in CI)           |
| `go-critic`          | Additional opinionated linting checks    |
| `delve`              | Debugger (`dlv`)                         |
| `gotestsum`          | Better test output and CI reporting      |
| `gotools`            | `goimports`, `godoc`, and other extras   |
| `go-task`            | `Taskfile`-based task runner             |

Environment variables set by default:

- `GOPATH=$HOME/.cache/go`: keeps the module cache out of the project tree
- `GOFLAGS=-mod=mod`:  allows adding dependencies without manual `go mod tidy`
- `CGO_ENABLED=0`:  pure Go builds by default; override if needed

## Updating

```bash
nix flake update
```

This bumps nixpkgs (and therefore the Go version) to the latest unstable
channel. To pin a specific Go version, override the package in `flake.nix`:

```nix
pkgs.go_1_22   # instead of pkgs.go
```
