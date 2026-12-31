#!/usr/bin/env bash

# output - Shared CLI output trimming and tool checks for standards scripts

TRIM_HEAD_LINES="${TRIM_HEAD_LINES:-20}"
TRIM_TAIL_LINES="${TRIM_TAIL_LINES:-20}"

_glob_to_regex() {
	local glob="$1"
	local regex=""
	local character
	local index

	for ((index = 0; index < ${#glob}; index++)); do
		character="${glob:index:1}"
		case "$character" in
		\*) regex+=".*" ;;
		\?) regex+="." ;;
		. | + | \( | \) | \[ | \] | \{ | \} | ^ | \$ | \| | \\)
			regex+="\\$character"
			;;
		*) regex+="$character" ;;
		esac
	done
	printf '^%s$' "$regex"
}

_rg_fallback() {
	local argument glob glob_regex file basename include_match skip_file
	local found_pattern=false fixed=false hidden=false follow=false
	local -a grep_args=() pattern_args=() patterns=() paths=()
	local -a include_globs=() exclude_globs=() exclude_dirs=() candidates=() files=()
	local -a find_args=()

	if [ "${_RG_FALLBACK_NOTICE:-0}" != "1" ]; then
		echo "WARN: rg unavailable; using grep/find fallback" >&2
		_RG_FALLBACK_NOTICE=1
	fi

	while [ "$#" -gt 0 ]; do
		argument="$1"
		case "$argument" in
		-e)
			if [ "$#" -lt 2 ]; then
				echo "ERROR: rg fallback requires a pattern after -e" >&2
				return 2
			fi
			patterns+=("$2")
			found_pattern=true
			shift 2
			;;
		--glob)
			if [ "$#" -lt 2 ]; then
				echo "ERROR: rg fallback requires a pattern after --glob" >&2
				return 2
			fi
			glob="$2"
			shift 2
			if [[ "$glob" == !* ]]; then
				glob="${glob#!}"
				if [[ "$glob" == */** ]]; then
					exclude_dirs+=("${glob%/**}")
				else
					exclude_globs+=("${glob##*/}")
				fi
			else
				include_globs+=("${glob##*/}")
			fi
			;;
		--fixed-strings)
			fixed=true
			shift
			;;
		--files-with-matches)
			grep_args+=(-l)
			shift
			;;
		--hidden)
			hidden=true
			shift
			;;
		--follow)
			follow=true
			shift
			;;
		--no-heading)
			shift
			;;
		--)
			shift
			while [ "$#" -gt 0 ]; do
				if [ "$found_pattern" = false ]; then
					patterns+=("$1")
					found_pattern=true
				else
					paths+=("$1")
				fi
				shift
			done
			;;
		-*)
			if [[ "$argument" =~ ^-[A-Za-z]+$ ]]; then
				local index flag
				for ((index = 1; index < ${#argument}; index++)); do
					flag="${argument:index:1}"
					case "$flag" in
					F) fixed=true ;;
					P | E) ;;
					*) grep_args+=("-$flag") ;;
					esac
				done
			else
				grep_args+=("$argument")
			fi
			shift
			;;
		*)
			if [ "$found_pattern" = false ]; then
				patterns+=("$argument")
				found_pattern=true
			else
				paths+=("$argument")
			fi
			shift
			;;
		esac
	done

	if [ "${#patterns[@]}" -eq 0 ]; then
		echo "ERROR: rg fallback requires a search pattern" >&2
		return 2
	fi
	for pattern in "${patterns[@]}"; do
		pattern_args+=(-e "$pattern")
	done
	if [ "$fixed" = true ]; then
		grep_args+=(-F)
	else
		grep_args+=(-E)
	fi

	for path in "${paths[@]}"; do
		if [ -d "$path" ]; then
			local -a walk_args=()
			[ "$follow" = true ] && walk_args+=(-L)
			walk_args+=("$path")
			if [ "$hidden" = false ]; then
				walk_args+=(\( -type d -name '.*' '!' -path "$path" -prune \) -o)
			fi
			for glob in "${exclude_dirs[@]}"; do
				walk_args+=(\( -type d -name "$glob" -prune \) -o)
			done
			if [ "$hidden" = true ]; then
				walk_args+=(-type f -print0)
			else
				walk_args+=(-type f '!' -name '.*' -print0)
			fi
			while IFS= read -r -d '' file; do
				candidates+=("$file")
			done < <(find "${walk_args[@]}")
		elif [ -f "$path" ]; then
			candidates+=("$path")
		fi
	done

	for file in "${candidates[@]}"; do
		basename="${file##*/}"
		skip_file=false
		if [ "${#include_globs[@]}" -gt 0 ]; then
			include_match=false
			for glob in "${include_globs[@]}"; do
				glob_regex="$(_glob_to_regex "$glob")"
				if [[ "$basename" =~ $glob_regex ]]; then
					include_match=true
					break
				fi
			done
			[ "$include_match" = true ] || continue
		fi
		for glob in "${exclude_globs[@]}"; do
			glob_regex="$(_glob_to_regex "$glob")"
			if [[ "$basename" =~ $glob_regex ]]; then
				skip_file=true
				break
			fi
		done
		if [ "$skip_file" = false ]; then
			for glob in "${exclude_dirs[@]}"; do
				case "$file" in
				*/"$glob"/*) skip_file=true ;;
				esac
				[ "$skip_file" = true ] && break
			done
		fi
		[ "$skip_file" = false ] && files+=("$file")
	done

	if [ "${#paths[@]}" -gt 0 ] && [ "${#files[@]}" -eq 0 ]; then
		return 1
	fi
	[ "${#paths[@]}" -gt 0 ] && grep_args+=(-H)
	command grep "${grep_args[@]}" "${pattern_args[@]}" -- "${files[@]}"
}

if ! command -v rg >/dev/null 2>&1 && command -v grep >/dev/null 2>&1; then
	rg() {
		_rg_fallback "$@"
	}
fi

_fd_fallback() {
	local argument extension exclude glob_regex pattern file basename skip_file
	local found_pattern=false hidden=false follow=false null_output=false
	local -a extensions=() excludes=() paths=() files=() find_args=()

	if [ "${_FD_FALLBACK_NOTICE:-0}" != "1" ]; then
		echo "WARN: fd unavailable; using find fallback" >&2
		_FD_FALLBACK_NOTICE=1
	fi

	while [ "$#" -gt 0 ]; do
		argument="$1"
		case "$argument" in
		--type)
			if [ "$#" -lt 2 ] || [ "$2" != "f" ]; then
				echo "ERROR: find fallback only supports fd --type f" >&2
				return 2
			fi
			shift 2
			;;
		--extension)
			if [ "$#" -lt 2 ]; then
				echo "ERROR: fd fallback requires an extension after --extension" >&2
				return 2
			fi
			extensions+=("$2")
			shift 2
			;;
		--exclude)
			if [ "$#" -lt 2 ]; then
				echo "ERROR: fd fallback requires a pattern after --exclude" >&2
				return 2
			fi
			excludes+=("$2")
			shift 2
			;;
		--hidden)
			hidden=true
			shift
			;;
		--follow)
			follow=true
			shift
			;;
		-0)
			null_output=true
			shift
			;;
		--)
			shift
			while [ "$#" -gt 0 ]; do
				if [ "$found_pattern" = false ]; then
					pattern="$1"
					found_pattern=true
				else
					paths+=("$1")
				fi
				shift
			done
			;;
		-*)
			echo "ERROR: unsupported fd fallback option: $argument" >&2
			return 2
			;;
		*)
			if [ "$found_pattern" = false ]; then
				pattern="$argument"
				found_pattern=true
			else
				paths+=("$argument")
			fi
			shift
			;;
		esac
	done

	[ "$found_pattern" = true ] || pattern='.'
	[ "${#paths[@]}" -gt 0 ] || paths=(.)

	for path in "${paths[@]}"; do
		[ -d "$path" ] || continue
		find_args=()
		[ "$follow" = true ] && find_args+=(-L)
		find_args+=("$path")
		if [ "$hidden" = false ]; then
			find_args+=(\( -type d -name '.*' '!' -path "$path" -prune \) -o)
		fi
		for exclude in "${excludes[@]}"; do
			find_args+=(\( -type d -name "$exclude" -prune \) -o)
		done
		find_args+=(-type f)
		[ "$hidden" = false ] && find_args+=('!' -name '.*')
		if [ "${#extensions[@]}" -gt 0 ]; then
			find_args+=(\()
			for ((i = 0; i < ${#extensions[@]}; i++)); do
				extension="${extensions[i]}"
				find_args+=(-name "*.$extension")
				[ "$i" -lt $((${#extensions[@]} - 1)) ] && find_args+=(-o)
			done
			find_args+=(\))
		fi
		find_args+=(-print0)
		while IFS= read -r -d '' file; do
			basename="${file##*/}"
			[[ "$basename" =~ $pattern ]] || continue
			skip_file=false
			for exclude in "${excludes[@]}"; do
				glob_regex="$(_glob_to_regex "$exclude")"
				[[ "$basename" =~ $glob_regex ]] && skip_file=true
				case "$file" in
				*/"$exclude"/*) skip_file=true ;;
				esac
				[ "$skip_file" = true ] && break
			done
			[ "$skip_file" = false ] && files+=("$file")
		done < <(find "${find_args[@]}")
	done

	for file in "${files[@]}"; do
		if [ "$null_output" = true ]; then
			printf '%s\0' "$file"
		else
			printf '%s\n' "$file"
		fi
	done
}

if ! command -v fd >/dev/null 2>&1 && command -v find >/dev/null 2>&1; then
	fd() {
		_fd_fallback "$@"
	}
fi

require_tool() {
	local tool="$1"
	local reason="$2"
	if ! command -v "$tool" >/dev/null 2>&1; then
		echo "FATAL: $tool not installed; $reason (run via mise)" >&2
		exit 1
	fi
}

show_trimmed_file() {
	local file="$1"
	local head_n="${2:-$TRIM_HEAD_LINES}"
	local tail_n="${3:-$TRIM_TAIL_LINES}"
	local total
	total="$(wc -l <"$file" | tr -d ' ')"
	if [ "$total" -le $((head_n + tail_n)) ]; then
		cat "$file"
		return 0
	fi
	head -n "$head_n" "$file"
	echo "... ($((total - head_n - tail_n)) lines omitted; showing first $head_n and last $tail_n of $total)"
	tail -n "$tail_n" "$file"
}

trim_text() {
	local text="$1"
	local head_n="${2:-$TRIM_HEAD_LINES}"
	local tail_n="${3:-$TRIM_TAIL_LINES}"
	local tmp
	tmp="$(mktemp)"
	printf '%s\n' "$text" >"$tmp"
	show_trimmed_file "$tmp" "$head_n" "$tail_n"
	rm -f "$tmp"
}
