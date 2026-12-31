#!/usr/bin/env bats
# diag.bats - Tests for .standards/scripts/docs/diag.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

DIAG_SH="$REPO_ROOT/.standards/scripts/docs/diag.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "diag.sh: has correct shebang" {
	run bash -c "head -1 '$DIAG_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "diag.sh: is executable" {
	[ -x "$DIAG_SH" ]
}

@test "diag.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: creates diag-bundle directory" {
	run bash -c "grep -q 'diag-bundle' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: writes OTel correlation manifest" {
	run bash -c "grep -q 'otel-correlation' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: checks for unredacted secrets" {
	run bash -c "grep -q 'sk_live_' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: checks for api_key secrets" {
	run bash -c "grep -q 'api_key' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: checks for secret patterns" {
	run bash -c "grep -q 'secret' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: checks for token patterns" {
	run bash -c "grep -q 'token=' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: cleans bundle on secret detection" {
	run bash -c "grep -q 'rm -rf' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: checks for jcmd collector" {
	run bash -c "grep -q 'jcmd' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: checks for Go pprof collector" {
	run bash -c "grep -q 'pprof' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}

@test "diag.sh: checks for BEAM crash dumps" {
	run bash -c "grep -q 'mix.exs' '$DIAG_SH'"
	[ "$status" -eq 0 ]
}
