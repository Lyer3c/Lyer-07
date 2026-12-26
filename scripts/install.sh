#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
mode=${1:-install}

case "$mode" in
	install | --check | --replace) ;;
	*)
		printf 'usage: %s [--check|--replace]\n' "$0" >&2
		exit 2
		;;
esac

codex_target=${LYER_CODEX_TARGET:-"$HOME/.codex/AGENTS.md"}
backup_root=${LYER_BACKUP_ROOT:-"$repo_dir/.local-backups"}
codex_tmp="${codex_target}.lyer-install.$$"

cleanup() {
	rm -f "$codex_tmp"
}
trap cleanup EXIT HUP INT TERM

mkdir -p "$(dirname -- "$codex_target")"
sh "$repo_dir/scripts/render-entry.sh" >"$codex_tmp"

if [ "$mode" = "--check" ]; then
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

if [ -f "$codex_target" ] && [ "$mode" != "--replace" ]; then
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
