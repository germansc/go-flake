# Makefile to simplify common Go development tasks.

PROJECT_NAME:=$(shell basename $(CURDIR))
DESCRIPTION:=Project Description
AUTHOR:=germansc
YEAR:=$(shell date +%Y)

# Variables
GOTOOL:=go
BIN_PATH:=$(CURDIR)/bin
COVERAGE_OUT:=$(CURDIR)/coverage.out
COVERAGE_HTML:=$(CURDIR)/coverage.html

# LDFLAGS — injected into internal/build at link time
DATE:=$(shell date -u '+%Y-%m-%dT%H:%M:%SZ')
GOVERSION:=$(shell $(GOTOOL) version | awk '{print $$3}')
VERSION:=$(shell git describe --tags --dirty --always 2>/dev/null || echo "dev")
PREFIX=$(PROJECT_NAME)/internal/buildmeta

LDFLAGS:=-X '$(PREFIX).Version=$(VERSION)'
LDFLAGS+=-X '$(PREFIX).GoVersion=$(GOVERSION)'
LDFLAGS+=-X '$(PREFIX).Date=$(DATE)'

# HELP =========================================================================
# https://marmelab.com/blog/2016/02/29/auto-documented-makefile.html
.PHONY: help
.DEFAULT_GOAL := help

help: ## Display this help screen
	@echo ""
	@echo "$(PROJECT_NAME) | $(DESCRIPTION)"
	@echo "---------------------------"
	@echo "$(YEAR) - $(AUTHOR)"
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)
	@echo ""

##@ Build

.PHONY: build
build: ## Build the project for the native platform
	@echo "Building $(PROJECT_NAME)..."
	@mkdir -p $(BIN_PATH)
	$(GOTOOL) build -ldflags "$(LDFLAGS)" -o $(BIN_PATH)/$(PROJECT_NAME) ./cmd/$(PROJECT_NAME)

.PHONY: release
release: ## Build with optimisations and stripped debug info
	@echo "Building $(PROJECT_NAME) (release)..."
	@mkdir -p $(BIN_PATH)
	$(GOTOOL) build -ldflags "-s -w $(LDFLAGS)" -trimpath -o $(BIN_PATH)/$(PROJECT_NAME) ./cmd/$(PROJECT_NAME)

##@ Development

# Example: make run ARGS="-flag1 -flag2"
.PHONY: run
run: ## Run the project (set ARGS="-flag1 -flag2" to pass options)
	$(GOTOOL) run ./cmd/$(PROJECT_NAME) $(ARGS)

.PHONY: fmt
fmt: ## Format source code with gofmt and goimports
	$(GOTOOL) fmt ./...
	goimports -l -w .

.PHONY: lint
lint: ## Run golangci-lint
	@echo "Linting $(PROJECT_NAME)..."
	golangci-lint run -c .golangci.yml

.PHONY: tidy
tidy: ## Tidy and verify go modules
	$(GOTOOL) mod tidy
	$(GOTOOL) mod verify

##@ Testing

.PHONY: test
test: ## Run tests with gotestsum
	CGO_ENABLED=1 gotestsum --format pkgname -- -race -coverprofile=$(COVERAGE_OUT) ./...

.PHONY: cover
cover: test ## Run tests and open HTML coverage report
	$(GOTOOL) tool cover -html=$(COVERAGE_OUT) -o $(COVERAGE_HTML)
	@echo "Coverage report: $(COVERAGE_HTML)"

##@ Maintenance

.PHONY: clean
clean: ## Remove build artifacts and coverage files
	@echo "Cleaning $(PROJECT_NAME)..."
	@rm -rf $(BIN_PATH) $(COVERAGE_OUT) $(COVERAGE_HTML)
