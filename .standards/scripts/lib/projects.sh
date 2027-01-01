#!/usr/bin/env bash

find_project_files() {
	local root="$1"
	local name="$2"

	find "$root" \
		\( -type d \( \
		-name .git -o \
		-name .standards -o \
		-name node_modules -o \
		-name vendor -o \
		-name target -o \
		-name dist -o \
		-name build -o \
		-name .venv -o \
		-name deps -o \
		-name _build \
		\) -prune \) -o \
		\( -type f -name "$name" -print0 \) |
		sort -zu
}

has_node_test_script() {
	local package_json="$1"
	grep -Eq '"test"[[:space:]]*:' "$package_json"
}

node_package_manager() {
	local package_dir="$1"
	local root_dir="$2"
	local current_dir="$package_dir"

	while :; do
		if [ -f "$current_dir/pnpm-lock.yaml" ]; then
			printf 'pnpm'
			return 0
		elif [ -f "$current_dir/yarn.lock" ]; then
			printf 'yarn'
			return 0
		elif [ -f "$current_dir/bun.lock" ] || [ -f "$current_dir/bun.lockb" ]; then
			printf 'bun'
			return 0
		elif [ -f "$current_dir/package-lock.json" ]; then
			printf 'npm'
			return 0
		fi
		[ "$current_dir" != "$root_dir" ] || break
		current_dir="$(dirname "$current_dir")"
	done
	return 1
}
