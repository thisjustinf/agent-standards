#!/usr/bin/env bash

# skills.sh - Install and verify agent skills (foundation + pstack)

#

# This script

# 1. Ensures foundation skills are present (via .standards/)

# 2. Offers to install pstack skills via the open standard skills CLI

# 3. Verifies skill compatibility and prints status

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"

# Colors for output

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

log_info() {
	echo -e "  ${GREEN}[INFO]${NC} $1"
}

log_warn() {
	echo -e "  ${YELLOW}[WARN]${NC} $1"
}

log_error() {
	echo -e "  ${RED}[ERROR]${NC} $1"
}

# Check if foundation skills are present

check_foundation_skills() {
	local skills_dir="$REPO_ROOT/.standards/skills"
	local all_present=true

	for skill in adr-author spec-to-slices diff-audit runtime-triage incident-postmortem perf-bisect pr-author; do
		if [[ -f "$skills_dir/$skill/SKILL.md" ]]; then
			log_info "Foundation skill present: $skill"
		else
			log_error "Foundation skill missing: $skill"
			all_present=false
		fi
	done

	if $all_present; then
		echo "Foundation skills: OK"
		return 0
	else
		echo "Foundation skills: MISSING (run 'mise run bootstrap')"
		return 1
	fi
}

# Check if pstack CLI is available

check_pstack_cli() {
	if command -v skills &>/dev/null; then
		echo "pstack skills CLI: available"
		return 0
	else
		echo "pstack skills CLI: not found"
		return 1
	fi
}

# Install pstack skills

install_pstack_skills() {
	echo "Installing pstack skills via skills CLI..."
	echo ""
	echo "This will install 26+ AI agent workflow skills from backnotprop/pstack"
	echo "Compatible with: Cursor, Claude Code, Codex, Pi, OpenCode"
	echo ""

	if ! command -v skills &>/dev/null; then
		log_error "skills CLI not found; cannot install pstack skills"
		echo ""
		echo "Install the skills CLI first, then re-run: mise run skills -- install"
		return 1
	fi

	if skills add backnotprop/pstack 2>&1; then
		echo ""
		log_info "pstack skills installed successfully"
		echo ""
		echo "Installed pstack skills include:"
		echo "  /pstack:create-verification-skill"
		echo "  /pstack:unslop"
		echo "  /pstack:how, /pstack:why, /pstack:teach, /pstack:recall"
		echo "  And 22+ playbooks for bug fixes, features, refactoring, etc."
		echo ""
		echo "Recommendation: Restart your AI agent to reload the skill library."
	else
		log_error "Failed to install pstack skills"
		echo ""
		echo "Troubleshooting:"
		echo "  - Ensure you have an AI agent (Cursor, Claude Code, etc.) running"
		echo "  - Check network connectivity for GitHub packages"
		echo "  - Verify the skills CLI is: 'npm i -g @backnotprop/skills' or similar"
		return 1
	fi
}

# Verify pstack skills integration

verify_pstack_integration() {
	echo "Verifying pstack integration..."
	echo ""

	# Foundation skills are required; the pstack CLI is optional
	# (pinned external reference, vendored copy deferred).

	local foundation_ok=true
	if ! check_foundation_skills; then
		foundation_ok=false
	fi

	local cli_available=false
	if check_pstack_cli; then
		cli_available=true
	fi

	echo ""
	if $cli_available; then
		echo "Integration status: pstack skills CLI is installed"
		echo "Foundation skills: present"
		echo ""
		echo "Next steps:"
		echo "  1. Restart your AI agent to reload the skill library"
		echo "  2. Use '/poteto-mode' for playbook-based dispatch"
		echo "  3. Use individual '/pstack:skill-name' commands"
	else
		log_warn "pstack skills CLI not installed (optional)"
		echo ""
		echo "To install pstack skills: mise run skills -- install"
		echo "  (requires the skills CLI; installs: skills add backnotprop/pstack)"
	fi

	$foundation_ok
}

# Main entry point

main() {
	echo "=== agent-standards Skills Status ==="
	echo ""
	echo "Repository: $REPO_ROOT"
	echo ""

	case "${1:-status}" in
	status)
		local foundation_ok=true
		if ! check_foundation_skills; then
			foundation_ok=false
		fi
		if ! check_pstack_cli; then
			log_warn "pstack skills CLI not found (optional; foundation skills above are the requirement)"
			echo "  Install pstack skills later with: mise run skills -- install"
		fi
		$foundation_ok
		;;
	install)
		install_pstack_skills
		;;
	verify)
		verify_pstack_integration
		;;
	*)
		echo "Usage: $0 {status|install|verify}"
		echo ""
		echo "Commands:"
		echo "  status    - Check foundation skills (required) and pstack CLI (optional)"
		echo "  install   - Install pstack skills via skills CLI"
		echo "  verify    - Verify foundation + pstack integration status"
		echo ""
		echo "Or run: mise run skills -- status|install|verify"
		;;
	esac
}

main "$@"
