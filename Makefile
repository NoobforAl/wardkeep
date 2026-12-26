# On Windows, recipes run in Git's sh, never in WSL: a plain `bash` on PATH can be
# C:\Windows\System32\bash.exe, the WSL launcher, which fails with "execvpe(/bin/bash)".
ifeq ($(OS),Windows_NT)
GIT_SH := $(firstword $(wildcard C:/PROGRA~1/Git/usr/bin/sh.exe C:/PROGRA~2/Git/usr/bin/sh.exe $(subst \,/,$(USERPROFILE))/scoop/apps/git/current/usr/bin/sh.exe))
ifeq ($(GIT_SH),)
$(error Git for Windows (its sh.exe) is needed to run this Makefile; install it, or run make from Git Bash)
endif
SHELL := $(GIT_SH)
BASH := $(dir $(GIT_SH))bash.exe
BAT := .bat
else
BASH := bash
BAT :=
endif

# sing-box feature tags used by every Go build and test.
TAGS := with_gvisor,with_quic,with_wireguard,with_utls,with_clash_api,with_openvpn,with_openconnect,with_acme,badlinkname,tfogo_checklinkname0
LDFLAGS := -s -w -checklinkname=0
GOFLAGS_ALL := -tags "$(TAGS)" -ldflags "$(LDFLAGS)"

.PHONY: build test vet lint tor rvpn app-test server-release fix deploy dev-build dev-server dev-tui dev-web dev-android dev-clean clean help docker-e2e notices

# Every Go file of the repository, including new ones not yet added to git (a new file left unformatted would pass
# a local check and fail CI). Ignored files (caches, generated output) stay out.
GO_FILES = $$(git ls-files --cached --others --exclude-standard '*.go')

# The Rust crates; each has its own Cargo workspace, deny.toml and rust-toolchain.toml.
RUST_CRATES := tor rvpn

build:
	go build $(GOFLAGS_ALL) -o bin/ ./cmd/...

test:
	go test $(GOFLAGS_ALL) ./...

vet:
	go vet -tags "$(TAGS)" ./...

# The shell and Python scripts: shellcheck (warnings and errors) and ruff (ruff.toml).
SCRIPT_LINT = git ls-files -z '*.sh' ':!third_party' | xargs -0 shellcheck -S warning && ruff check .

# Linters for all languages (configs: .golangci.yml, tor/ and rvpn/ Cargo.toml [lints] and deny.toml,
# app/analysis_options.yaml, ruff.toml). Needs golangci-lint v2, govulncheck, cargo-deny, shellcheck and ruff on PATH.
lint:
	golangci-lint run --build-tags "$(TAGS)" ./...
	govulncheck -tags "$(TAGS)" ./...
	cd tor && cargo clippy --all-targets -- -D warnings && cargo deny check
	cd rvpn && cargo clippy --all-targets -- -D warnings && cargo deny check
	$(FLUTTER_SH); cd app && "$$FLUTTER" analyze
	$(SCRIPT_LINT)

tor:
	cd tor && cargo test

# The rVPN client (rvpn/, wardkeep-rvpn): its own Cargo workspace like tor/.
rvpn:
	cd rvpn && cargo test

app-test:
	cd app && flutter analyze && flutter test

# Static Linux server binaries (amd64, arm64) and SHA256SUMS in dist/.
server-release:
	$(BASH) scripts/build-server-release.sh

# Checks that every dependency that ships has a known license (CI also keeps the full list as an artifact).
# Run it after changing dependencies.
notices:
	python scripts/gen-notices.py --check

# Real clients (OpenVPN, WireGuard, AmneziaWG) against the Linux
# server, in Docker: one user at a time, three users at once through three
# protocols (own numbers each; one disabled, one reset), and IPv6 in the tunnels.
# Needs Docker; PROTO="wireguard amneziawg" picks protocols, E2E_ARGS="--only concurrent"
# (or single, ipv6; --quick; --keep) picks parts; PYTHON=python3 where `python`
# is missing (CI). Containers and networks are named $E2E_PREFIX-* (default e2e).
PYTHON ?= python
docker-e2e:
	$(PYTHON) tools/dockertest/run.py $(E2E_ARGS) $(PROTO)

# ---------------------------------------------------------------------------
# Development. `make help` lists these.
#
#   make dev-server    run a local server (creates .dev/server on first use, user "dev")
#   make dev-tui       the terminal UI of that server
#   make dev-web       the web API of that server (docs at http://127.0.0.1:<port>/docs)
#   make dev-android   build the core for the connected phone, then run the app on it
#   make clean         delete build output and caches (Go, Rust, Flutter, Gradle, Android core); keeps .dev and signing keys
#   make lint          linters: golangci-lint (with gosec), govulncheck, clippy, cargo-deny, flutter analyze
#   make fix           format and fix the code (gofmt, go fix, go vet, dart fix, cargo fmt)
#   make deploy        every check CI runs (format, vet, lint, Go/Rust/Flutter tests, licenses); run it before a push
#   make docker-e2e    real VPN clients against the Linux server in Docker (PROTO="wireguard amneziawg", E2E_ARGS="--only ipv6")
# ---------------------------------------------------------------------------

DEV_DATA ?= .dev/server
ifeq ($(OS),Windows_NT)
EXE := .exe
SDK := $(LOCALAPPDATA)/Android/Sdk
else
EXE :=
SDK := $(or $(ANDROID_HOME),$(HOME)/Android/Sdk)
endif
SERVER := bin/wardkeep-server$(EXE) --data $(DEV_DATA)
ADB := $(SDK)/platform-tools/adb$(EXE)
# Flutter: the one on PATH, else ~/flutter/bin (resolved by the shell, so Windows paths survive).
# flutter.bat / dart.bat on Windows: the extensionless flutter and dart are bash scripts (`env bash`), which can find WSL.
FLUTTER_SH := FLUTTER="$$(command -v flutter$(BAT) || echo "$$HOME/flutter/bin/flutter$(BAT)")"

help:
	@sed -n '/^# Development/,/^# -----/p' Makefile | sed 's/^# \{0,1\}//' | grep -v '^---'

dev-build:
	go build $(GOFLAGS_ALL) -o bin/wardkeep-server$(EXE) ./cmd/wardkeep-server

# The first run creates the dev server: all protocols on 127.0.0.1, a user called "dev".
$(DEV_DATA)/state.json:
	$(SERVER) init --host 127.0.0.1 --first-user dev

dev-server: dev-build $(DEV_DATA)/state.json
	@echo "Subscription of user dev:"; $(SERVER) link dev --sub
	$(SERVER) run

dev-tui: dev-build $(DEV_DATA)/state.json
	$(SERVER) tui

dev-web: dev-build $(DEV_DATA)/state.json
	$(SERVER) api enable
	$(SERVER) run

# Needs a phone with USB debugging (or an emulator). A release build, because the installed app
# is signed with the release key (a debug build cannot replace it).
dev-android:
	@"$(ADB)" devices | grep -w device >/dev/null || { echo "no Android device: connect a phone with USB debugging"; exit 1; }
	$(BASH) scripts/build-android-core.sh android/arm64
	$(FLUTTER_SH); cd app && "$$FLUTTER" run --release --target-platform android-arm64

dev-clean:
	rm -rf .dev

# Build output and caches, all of it regenerated by the build targets. Keeps .dev (make dev-clean),
# the signing keys and .env. The next build downloads and compiles everything again.
clean:
	rm -rf bin dist cache.db server/runtime/cache.db tools/dockertest/build
	rm -rf tor/target rvpn/target
	rm -rf app/build app/.dart_tool app/.flutter-plugins-dependencies
	rm -rf app/windows/flutter/ephemeral app/linux/flutter/ephemeral app/macos/Flutter/ephemeral app/ios/Flutter/ephemeral
	rm -rf app/android/.gradle app/android/.kotlin app/android/app/libs app/android/app/src/main/jniLibs
	go clean -cache -testcache

# Formats and fixes what tools can: Go (go fix, then gofumpt and import groups through golangci-lint fmt, go vet),
# Dart (dart fix, dart format at 120 columns, analyze), Rust (cargo fmt).
fix:
	go fix -tags "$(TAGS)" ./...
	gofmt -s -w $(GO_FILES)
	golangci-lint fmt ./...
	go vet -tags "$(TAGS)" ./...
	$(FLUTTER_SH); cd app && "$$FLUTTER" pub get >/dev/null && "$$(dirname "$$FLUTTER")/dart$(BAT)" fix --apply && $(BASH) ../scripts/dart-format.sh && "$$FLUTTER" analyze --no-fatal-infos
	-cd tor && cargo fmt
	-cd rvpn && cargo fmt

# Everything CI checks, run here before a push, so that a red pipeline is found on this machine and not after a
# 15-minute wait. It changes no file (run `make fix` first for what can be fixed) and stops at the first failure.
# Same steps as .github/workflows/ci.yml: formatting, go vet, golangci-lint + govulncheck, the Go tests, per Rust
# crate fmt/tests/clippy/cargo-deny (on the Rust version of its rust-toolchain.toml, which CI uses too), flutter
# analyze + tests, and the license check. On this Windows machine add with_external_windivert to TAGS (see CLAUDE.md).
deploy:
	@echo "== Go formatting"; out=$$(gofmt -s -l $(GO_FILES)); if [ -n "$$out" ]; then echo "not gofmt'ed (run make fix):"; echo "$$out"; exit 1; fi
	@echo "== Rust version: workflows = rust-toolchain.toml"; \
	  want=$$(sed -n 's/^channel = "\(.*\)"/\1/p' tor/rust-toolchain.toml); \
	  for c in $(RUST_CRATES); do [ "$$(sed -n 's/^channel = "\(.*\)"/\1/p' $$c/rust-toolchain.toml)" = "$$want" ] || { echo "$$c/rust-toolchain.toml differs from tor/"; exit 1; }; done; \
	  if grep -n 'toolchain: "' .github/workflows/*.yml | grep -v "toolchain: \"$$want\""; then echo "a workflow installs another Rust than $$want"; exit 1; fi
	@echo "== Workflows (actionlint, when installed)"; if command -v actionlint >/dev/null; then actionlint; else echo "actionlint not installed: skipped (go install github.com/rhysd/actionlint/cmd/actionlint@latest)"; fi
	@echo "== go vet"; go vet -tags "$(TAGS)" ./...
	@echo "== golangci-lint"; golangci-lint run --build-tags "$(TAGS)" ./...
	@echo "== govulncheck"; govulncheck -tags "$(TAGS)" ./...
	@echo "== Go tests (a failed package is run once more; one that then passes is named as flaky)"; $(BASH) scripts/go-test-retry.sh $(GOFLAGS_ALL) -- ./...
	@for c in $(RUST_CRATES); do \
	  echo "== Rust: $$c"; \
	  (cd $$c && cargo fmt --check && cargo test && cargo clippy --all-targets -- -D warnings && cargo deny check) || exit 1; \
	done
	@echo "== Scripts"; $(SCRIPT_LINT)
	@echo "== Flutter"; $(FLUTTER_SH); cd app && "$$FLUTTER" pub get --enforce-lockfile >/dev/null && $(BASH) ../scripts/dart-format.sh --check && "$$FLUTTER" analyze && "$$FLUTTER" test
	@echo "== Licenses"; python scripts/gen-notices.py --check
	@echo "== All checks passed."; if [ -n "$$(git status --porcelain)" ]; then echo "(note: the working tree has uncommitted changes; CI checks what you commit)"; fi

# The mesh (Tailscale/Headscale) client in Docker: two of our cores and a stock Tailscale
# client against a Headscale server; they list and reach each other, and one is used as an
# exit. Builds the core with the with_tailscale tag. Needs Docker; MESH_ARGS=--keep leaves it up.
.PHONY: docker-mesh
docker-mesh:
	python tools/dockertest/mesh.py $(MESH_ARGS)
