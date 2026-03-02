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

Environment variables set by the flake and the shell hook:

- `GOPATH=$PWD/.cache/gopath` — module cache local to the project, keeps it isolated from the global user cache
- `GOCACHE=$PWD/.cache/gobuild` — build cache, also local to the project
- `GOFLAGS=-mod=mod` — allows adding dependencies without a manual `go mod tidy`
- `CGO_ENABLED=0` — pure Go builds by default; override per-call with `CGO_ENABLED=1 make ...` when needed.

Both cache directories are gitignored.

## Make targets

| Target          | Description                                          |
|-----------------|------------------------------------------------------|
| `make build`    | Build the binary for the native platform             |
| `make release`  | Optimised build with stripped debug info (`-s -w -trimpath`) |
| `make run`      | Run the project (`ARGS="..."` to pass flags)         |
| `make fmt`      | Format code with `gofmt` and `goimports`             |
| `make lint`     | Run `golangci-lint`                                  |
| `make tidy`     | Run `go mod tidy && go mod verify`                   |
| `make test`     | Run tests with `gotestsum` (race detector enabled)   |
| `make cover`    | Run tests and generate an HTML coverage report       |
| `make clean`    | Remove build artifacts and coverage files            |

## Updating

```bash
nix flake update
```

This bumps nixpkgs (and therefore the Go version) to the latest unstable
channel. To pin a specific Go version, override the package in `flake.nix`:

```nix
pkgs.go_1_22   # instead of pkgs.go
```
