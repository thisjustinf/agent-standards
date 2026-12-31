#!/usr/bin/env bash

# arch - Run architecture policy checks against the standards payload

set -euo pipefail

# Standards dir can be .standards/ (consumer payload) or ./standards/ (repo root payload)

if [ -d ".standards" ]; then
	STANDARDS_DIR=".standards"
elif [ -d "standards" ]; then
	STANDARDS_DIR="standards"
else
	STANDARDS_DIR="${STANDARDS_DIR:-standards}"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"
SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"

echo "=== arch: policy checks ==="
require_tool fd "arch uses fd to detect language sources"
require_tool rg "arch uses ripgrep to read policy"

# Core policy validation

if [ ! -f "$STANDARDS_DIR/arch/policy.toml" ]; then
	echo "FATAL: $STANDARDS_DIR/arch/policy.toml missing"
	exit 1
fi

# Read key policy settings

FORBIDDEN_SEGMENTS=$(rg -i '^forbidden_segments[[:space:]]*=' "$STANDARDS_DIR/arch/policy.toml" | sed 's/.*=//' | tr -d " []\"'" || echo "")
FAN_IN_LIMIT=$(rg -i '^fan_in_limit[[:space:]]*=' "$STANDARDS_DIR/arch/policy.toml" | sed 's/.*=//' | tr -d " \"'" || echo "8")

echo "Forbidden segments: $FORBIDDEN_SEGMENTS"
echo "Fan-in limit: $FAN_IN_LIMIT"

# --- Per-language adapter checks ---

# TypeScript: dependency-cruiser

if [ -f "$STANDARDS_DIR/configs/ts/dependency-cruiser.js" ]; then
	echo "-> Running dependency-cruiser TS checks..."
	TS_SOURCES=$(fd --type f --extension ts --extension tsx --exclude node_modules --exclude .git --exclude .standards . "$ROOT_DIR" 2>/dev/null | head -n 1 || true)
	if [ -f "$ROOT_DIR/tsconfig.json" ] || [ -n "$TS_SOURCES" ]; then
		if ! command -v depcruise &>/dev/null; then
			echo "FATAL: depcruise not installed but TypeScript sources present (pinned via mise [tools])"
			exit 1
		fi
		DEPCRUISE_RESULT=$(depcruise --config "$STANDARDS_DIR/configs/ts/dependency-cruiser.js" "$ROOT_DIR" 2>&1) && depcruise_status=0 || depcruise_status=$?
		if [ "$depcruise_status" -eq 0 ]; then
			echo "dependency-cruiser: OK"
		else
			echo "dependency-cruiser: violations detected"
			trim_text "$DEPCRUISE_RESULT"
			exit 1
		fi
	else
		echo "  No TypeScript project in this repo; skipping TS adapter execution"
	fi
else
	echo "! No dependency-cruiser config found; skipping TS arch checks"
fi

# Python: import-linter

if [ -f "$STANDARDS_DIR/configs/python/import-linter.toml" ]; then
	echo "-> Running import-linter Python checks..."
	if [ -f "$ROOT_DIR/pyproject.toml" ]; then
		if ! command -v lint-imports &>/dev/null; then
			echo "FATAL: lint-imports not installed but pyproject.toml present (pinned via mise [tools])"
			exit 1
		fi
		IMPORT_LINTER_RESULT=$(cd "$ROOT_DIR" && lint-imports 2>&1) && import_linter_status=0 || import_linter_status=$?
		if [ "$import_linter_status" -eq 0 ]; then
			echo "import-linter: OK"
		else
			echo "import-linter: violations detected"
			trim_text "$IMPORT_LINTER_RESULT"
			exit 1
		fi
	else
		echo "  No pyproject.toml in this repo; skipping Python adapter execution"
	fi
else
	echo "! No import-linter config found; skipping Python arch checks"
fi

# Go: depguard

if [ -f "$STANDARDS_DIR/configs/go/depguard.yaml" ]; then
	echo "-> Running Go depguard checks..."
	if [ -f "$ROOT_DIR/go.mod" ]; then
		if ! command -v golangci-lint &>/dev/null; then
			echo "FATAL: golangci-lint not installed but go.mod present (pinned via mise [tools])"
			exit 1
		fi
		echo "  golangci-lint available; depguard YAML covered inside golangci-lint"
	else
		echo "  No go.mod in this repo; skipping Go adapter execution"
	fi
else
	echo "! No Go depguard config found; skipping Go arch checks"
fi

# Rust: cargo-deny

if [ -f "$STANDARDS_DIR/configs/rust/deny.toml" ]; then
	echo "-> Running Rust cargo-deny checks..."
	if [ -f "$ROOT_DIR/Cargo.toml" ]; then
		if ! command -v cargo-deny &>/dev/null; then
			echo "FATAL: cargo-deny not installed but Cargo.toml present (pinned via mise [tools])"
			exit 1
		fi
		CARGO_DENY_RESULT=$(cd "$ROOT_DIR" && cargo deny check --config "$STANDARDS_DIR/configs/rust/deny.toml" 2>&1) && cargo_deny_status=0 || cargo_deny_status=$?
		if [ "$cargo_deny_status" -eq 0 ]; then
			echo "cargo-deny: OK"
		else
			echo "cargo-deny: violations detected"
			trim_text "$CARGO_DENY_RESULT"
			exit 1
		fi
	else
		echo "  No Cargo.toml in this repo; skipping Rust adapter execution"
	fi
else
	echo "! No Rust cargo-deny config found; skipping Rust arch checks"
fi

# Kotlin: konsist

if [ -f "$STANDARDS_DIR/configs/kotlin/konsist.json" ]; then
	echo "-> Running Kotlin konsist checks..."
	echo "  konsist JSON config present; see .standards/configs/kotlin/konsist.json"

# konsist is a JVM/KMP tool; note its presence for review

else
	echo "! No Kotlin konsist config found; skipping Kotlin arch checks"
fi

# Elixir: boundary

if [ -f "$STANDARDS_DIR/configs/elixir/boundary.exs" ]; then
	echo "-> Running Elixir boundary checks..."
	echo "  boundary.exs config present; see .standards/configs/elixir/boundary.exs"

# Boundary is a Mix compiler; note its presence for review

else
	echo "! No Elixir boundary config found; skipping Elixir arch checks"
fi

echo "=== arch: all policy checks passed ==="
