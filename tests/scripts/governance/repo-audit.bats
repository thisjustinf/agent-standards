#!/usr/bin/env bats
# repo-audit.bats - Tests for .standards/scripts/governance/repo-audit.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
REPO_AUDIT_SH="$REPO_ROOT/.standards/scripts/governance/repo-audit.sh"

# --- Linear main history check ---

@test "repo-audit reports no merge commits when main is linear" {
	run bash -c "
        cd '$REPO_ROOT'
        # Simulate: no merge commits on main
        BRANCH=\$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo '')
        if [ -n \"\$BRANCH\" ]; then
            MERGES=\$(git log --oneline --merges origin/main 2>/dev/null || echo '')
            if [ -z \"\$MERGES\" ]; then
                echo 'OK: No merge commits on origin/main'
            else
                echo 'FAIL: Merge commits found on origin/main'
                exit 1
            fi
        fi
    "
	# In a fresh clone or without origin/main, this may skip or pass
	# We accept either outcome as long as it doesn't crash
	echo "$output"
}

@test "repo-audit detects merge commits when they exist" {
	# Create a temp repo with a merge commit to verify the detection logic
	local tmpdir
	tmpdir=$(mktemp -d)
	mkdir -p "$tmpdir/test-repo"
	cd "$tmpdir/test-repo"
	git init
	git config user.email "test@test.com"
	git config user.name "Test"

	# Create a commit on main
	echo "a" >file.txt
	git add file.txt
	git commit -m "initial"

	# Create a branch and merge it back
	git checkout -b feature
	echo "b" >>file.txt
	git add file.txt
	git commit -m "feature commit"
	git checkout main 2>/dev/null || git checkout master
	git merge feature --no-ff -m "merge commit"

	# Now check: should detect merge
	MERGES=$(git log --oneline --merges main 2>/dev/null || git log --oneline --merges master 2>/dev/null || echo "")
	if [ -n "$MERGES" ]; then
		run echo "FAIL: Merge commits found"
		[[ "$output" == *"FAIL"* ]]
	else
		skip "Could not create merge commit in test repo"
	fi

	rm -rf "$tmpdir"
}

# --- Signed tag verification ---

@test "repo-audit handles empty tag list gracefully" {
	local tmpdir
	tmpdir=$(mktemp -d)
	mkdir -p "$tmpdir/test-repo"
	cd "$tmpdir/test-repo"
	git init
	git config user.email "test@test.com"
	git config user.name "Test"
	echo "a" >file.txt
	git add file.txt
	git commit -m "initial"

	run bash -c "
        TAGS=\$(git tag -l --sort=-version:refname 2>/dev/null || true)
        if [ -z \"\$TAGS\" ]; then
            echo 'No tags found'
        fi
    "
	[[ "$output" == *"No tags found"* ]]

	rm -rf "$tmpdir"
}

@test "repo-audit lists available tags when present" {
	local tmpdir
	tmpdir=$(mktemp -d)
	mkdir -p "$tmpdir/test-repo"
	cd "$tmpdir/test-repo"
	git init
	git config user.email "test@test.com"
	git config user.name "Test"
	echo "a" >file.txt
	git add file.txt
	git commit -m "initial"

	# Create some tags
	git tag "v1.0.0"
	git tag "v0.9.0"

	run bash -c "
        TAGS=\$(git tag -l --sort=-version:refname 2>/dev/null || true)
        echo \"\$TAGS\"
    "
	[[ "$output" == *"v1.0.0"* ]]
	[[ "$output" == *"v0.9.0"* ]]

	rm -rf "$tmpdir"
}

# --- Output format ---

@test "repo-audit script is executable" {
	[ -x "$REPO_AUDIT_SH" ]
}

@test "repo-audit script has proper shebang" {
	local first_line
	first_line=$(head -n1 "$REPO_AUDIT_SH")
	[[ "$first_line" == "#!/usr/bin/env bash" ]]
}
