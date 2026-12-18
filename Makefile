# Version comes from the git tag (vX.Y.Z); untagged builds get 0.0.0-dev+<sha>.
GIT_TAG  := $(shell git describe --tags --exact-match --match 'v[0-9]*' 2>/dev/null)
COMMIT   := $(shell git rev-parse --short HEAD 2>/dev/null || echo none)
VERSION  ?= $(if $(GIT_TAG),$(patsubst v%,%,$(GIT_TAG)),0.0.0-dev+$(COMMIT))
DATE     := $(shell date -u +%Y-%m-%dT%H:%M:%SZ)

PKG      := github.com/anton2901/tuntop/internal/version
LDFLAGS  := -s -w -X $(PKG).Version=$(VERSION) -X $(PKG).Commit=$(COMMIT) -X $(PKG).Date=$(DATE)
BINARIES := tuntop tuntopd

.PHONY: all build build-linux build-darwin test lint fmt tidy clean print-version release release-dry-run release-check release-snapshot

all: lint test build

## build: build binaries for the host into bin/
build:
	@for b in $(BINARIES); do \
		CGO_ENABLED=0 go build -trimpath -ldflags "$(LDFLAGS)" -o bin/$$b ./cmd/$$b || exit 1; \
	done

## build-linux: cross-compile for linux/amd64 into bin/linux-amd64/
build-linux:
	@for b in $(BINARIES); do \
		CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags "$(LDFLAGS)" \
			-o bin/linux-amd64/$$b ./cmd/$$b || exit 1; \
	done

print-version:
	@printf '%s\n' "$(VERSION)"

## build-darwin: cross-compile for macOS (Apple Silicon and Intel) into bin/darwin-*/
build-darwin:
	@for arch in arm64 amd64; do for b in $(BINARIES); do \
		CGO_ENABLED=0 GOOS=darwin GOARCH=$$arch go build -trimpath -ldflags "$(LDFLAGS)" \
			-o bin/darwin-$$arch/$$b ./cmd/$$b || exit 1; \
	done; done

## test: run unit tests with the race detector
test:
	go test -race ./...

## lint: static analysis and formatting check, for this OS and for Linux
lint:
	golangci-lint run
	GOOS=linux golangci-lint run

## fmt: format sources
fmt:
	golangci-lint fmt

# GoReleaser runs from source at a pinned version; nothing to install.
GORELEASER := go run github.com/goreleaser/goreleaser/v2@v2.18.3

## release-dry-run: check TAG=vX.Y.Z against origin without writing refs
release-dry-run:
	@bash scripts/release.sh --dry-run "$$TAG"

## release: push only TAG=vX.Y.Z to start the draft release workflow
release:
	@bash scripts/release.sh --push "$$TAG"

## release-check: validate .goreleaser.yaml
release-check:
	$(GORELEASER) check

## release-snapshot: build every release artifact locally into dist/ (no upload)
release-snapshot:
	$(GORELEASER) release --snapshot --clean

tidy:
	go mod tidy

clean:
	rm -rf bin dist
