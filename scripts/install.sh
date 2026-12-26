#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
check=0
replace=0
approve=0

usage() {
	printf 'usage: %s [--check] [--replace] [--approve]\n' "$0"
}

for arg in "$@"; do
	case "$arg" in
		--check) check=1 ;;
		--replace) replace=1 ;;
		--approve) approve=1 ;;
		-h | --help)
			usage
			exit 0
			;;
		*)
			usage >&2
			exit 2
			;;
	esac
done

if [ "$check" -eq 1 ] && [ "$replace" -eq 1 ]; then
	usage >&2
	exit 2
fi
if [ "$check" -eq 1 ] && [ "$approve" -eq 1 ]; then
	usage >&2
	exit 2
fi

codex_target=${LYER_CODEX_TARGET:-"$HOME/.codex/AGENTS.md"}
backup_root=${LYER_BACKUP_ROOT:-"$repo_dir/.local-backups"}
codex_tmp="${codex_target}.lyer-install.$$"

cleanup() {
	rm -f "$codex_tmp"
}
trap cleanup EXIT HUP INT TERM

mkdir -p "$(dirname -- "$codex_target")"
sh "$repo_dir/scripts/render-entry.sh" >"$codex_tmp"

if [ "$check" -eq 1 ]; then
	if [ ! -f "$codex_target" ]; then
		printf 'missing Codex entry: %s\n' "$codex_target" >&2
		exit 1
	fi
	if ! cmp -s "$codex_tmp" "$codex_target"; then
		printf 'Codex entry is stale or differs from canonical output: %s\n' "$codex_target" >&2
		printf 'inspect the difference; use install.sh --replace to back up and update it\n' >&2
		exit 1
	fi
	printf 'Codex entry is current: %s\n' "$codex_target"
	exit 0
fi

if [ -f "$codex_target" ] && cmp -s "$codex_tmp" "$codex_target"; then
	printf 'Codex entry is already current: %s\n' "$codex_target"
	exit 0
fi

if [ ! -f "$codex_target" ] && [ "$approve" -ne 1 ]; then
	printf 'first-time install writes the global entry and requires explicit approval: %s\n' "$codex_target" >&2
	printf 'after Master authorization, rerun with install.sh --approve\n' >&2
	exit 1
fi

if [ -f "$codex_target" ] && [ "$replace" -ne 1 ]; then
	printf 'refusing to overwrite an existing entry that differs from canonical output: %s\n' "$codex_target" >&2
	printf 'review the difference, then run install.sh --replace (the old file is backed up)\n' >&2
	exit 1
fi

backup_dir=
if [ -f "$codex_target" ]; then
	timestamp=$(date '+%Y%m%d-%H%M%S')
	backup_dir="$backup_root/$timestamp"
	if [ -e "$backup_dir" ]; then
		backup_dir="$backup_dir.$$"
	fi
	mkdir -p "$backup_dir/.codex"
	cp -p "$codex_target" "$backup_dir/.codex/AGENTS.md"
fi

mv "$codex_tmp" "$codex_target"
trap - EXIT HUP INT TERM

printf 'Installed Lyer（07） Codex entry: %s\n' "$codex_target"
if [ -n "$backup_dir" ]; then
	printf 'Backup: %s\n' "$backup_dir/.codex/AGENTS.md"
fi
