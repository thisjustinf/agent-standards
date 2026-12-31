#!/usr/bin/env bats
# skills.bats - Tests for .standards/scripts/skills/skills.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
SKILLS_SH="$REPO_ROOT/.standards/scripts/skills/skills.sh"

# --- check_foundation_skills ---

@test "check_foundation_skills returns 0 when all foundation skills are present" {
	# In this repo, foundation skills should exist
	run bash -c "source '$SKILLS_SH' && check_foundation_skills"
	[ "$status" -eq 0 ]
	[[ "$output" == *"Foundation skills: OK"* ]]
}

@test "check_foundation_skills returns 1 when a foundation skill is missing" {
	# Temporarily rename a known skill directory to simulate it missing
	local skills_dir="$REPO_ROOT/.standards/skills"
	local skill_name="adr-author"
	local skill_path="$skills_dir/$skill_name"
	local backup_path="$skill_path.bats-backup"

	# Only test if the skill exists
	if [ ! -d "$skill_path" ]; then
		skip "Foundation skill $skill_name not present to test removal"
	fi

	mv "$skill_path" "$backup_path"

	run bash -c "source '$SKILLS_SH' && check_foundation_skills"
	[ "$status" -ne 0 ]
	[[ "$output" == *"Foundation skills: MISSING"* ]]

	# Restore
	mv "$backup_path" "$skill_path"
}

@test "check_foundation_skills lists missing skills by name" {
	local skills_dir="$REPO_ROOT/.standards/skills"
	local skill_name="diff-audit"
	local skill_path="$skills_dir/$skill_name"
	local backup_path="$skill_path.bats-backup"

	if [ ! -d "$skill_path" ]; then
		skip "Foundation skill $skill_name not present to test removal"
	fi

	mv "$skill_path" "$backup_path"

	run bash -c "source '$SKILLS_SH' && check_foundation_skills"
	[[ "$output" == *"Foundation skill missing: $skill_name"* ]]

	mv "$backup_path" "$skill_path"
}

# --- check_pstack_cli ---

@test "check_pstack_cli reports not found when skills CLI is absent" {
	run bash -c "source '$SKILLS_SH' && check_pstack_cli"
	[[ "$output" == *"pstack skills CLI: not found"* ]]
}

# --- verify_pstack_integration ---

@test "verify_pstack_integration returns 0 when foundation skills are present" {
	run bash -c "source '$SKILLS_SH' && verify_pstack_integration"
	# Returns 0 if foundation skills are OK (even if pstack CLI is not installed)
	[ "$status" -eq 0 ]
}

@test "verify_pstack_integration returns 1 when foundation skills are missing" {
	local skills_dir="$REPO_ROOT/.standards/skills"
	local skill_name="perf-bisect"
	local skill_path="$skills_dir/$skill_name"
	local backup_path="$skill_path.bats-backup"

	if [ ! -d "$skill_path" ]; then
		skip "Foundation skill $skill_name not present to test removal"
	fi

	mv "$skill_path" "$backup_path"

	run bash -c "source '$SKILLS_SH' && verify_pstack_integration"
	[ "$status" -ne 0 ]

	mv "$backup_path" "$skill_path"
}

# --- main entry point (usage) ---

@test "main prints usage for unknown subcommand" {
	run bash -c "source '$SKILLS_SH' && main '__unknown_subcommand_xyz__'"
	[ "$status" -eq 0 ]
	[[ "$output" == *"Usage"* ]]
	[[ "$output" == *"status"* ]]
	[[ "$output" == *"install"* ]]
	[[ "$output" == *"verify"* ]]
}

@test "main status subcommand works when skills are present" {
	run bash -c "source '$SKILLS_SH' && main status"
	[ "$status" -eq 0 ]
	[[ "$output" == *"Repository:"* ]]
}
