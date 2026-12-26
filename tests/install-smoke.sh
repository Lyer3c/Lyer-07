#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

home="$tmp/home"
codex_target="$home/.codex/AGENTS.md"
backup_root="$tmp/backups"
expected="$tmp/expected.md"

fail() {
	printf 'install smoke test failed: %s\n' "$1" >&2
	exit 1
}

ASTER_ACME_ROOT='D:\AsterACME' sh "$repo_dir/scripts/render-entry.sh" >"$expected"
if grep -F '{{ASTER_ACME_ROOT}}' "$expected" >/dev/null 2>&1; then
	fail 'rendered entry still contains an unresolved placeholder'
fi

mkdir -p "$home/.codex"
printf 'legacy entry\n' >"$codex_target"

if HOME="$home" LYER_BACKUP_ROOT="$backup_root" ASTER_ACME_ROOT='D:\AsterACME' \
	sh "$repo_dir/scripts/install.sh" >/dev/null 2>&1; then
	fail 'install should refuse to overwrite an existing different entry without --replace'
fi

HOME="$home" LYER_BACKUP_ROOT="$backup_root" ASTER_ACME_ROOT='D:\AsterACME' \
	sh "$repo_dir/scripts/install.sh" --replace >/dev/null
cmp -s "$codex_target" "$expected" || fail 'installed entry differs from render output'

HOME="$home" LYER_BACKUP_ROOT="$backup_root" ASTER_ACME_ROOT='D:\AsterACME' \
	sh "$repo_dir/scripts/install.sh" --check >/dev/null
cmp -s "$codex_target" "$expected" || fail '--check changed the installed entry'

backup_file=
for candidate in "$backup_root"/*/.codex/AGENTS.md; do
	if [ -f "$candidate" ]; then
		backup_file=$candidate
		break
	fi
done
[ -n "$backup_file" ] || fail 'replacement did not create a backup'
[ "$(cat "$backup_file")" = 'legacy entry' ] || fail 'backup content is wrong'

printf '# drift\n' >>"$codex_target"
if HOME="$home" LYER_BACKUP_ROOT="$backup_root" ASTER_ACME_ROOT='D:\AsterACME' \
	sh "$repo_dir/scripts/install.sh" --check >/dev/null 2>&1; then
	fail '--check did not detect drift'
fi

HOME="$home" LYER_BACKUP_ROOT="$backup_root" ASTER_ACME_ROOT='D:\AsterACME' \
	sh "$repo_dir/scripts/install.sh" --replace >/dev/null
cmp -s "$codex_target" "$expected" || fail '--replace did not repair drift'

rm -f "$codex_target"
if HOME="$home" LYER_BACKUP_ROOT="$backup_root" ASTER_ACME_ROOT='D:\AsterACME' \
	sh "$repo_dir/scripts/install.sh" >/dev/null 2>&1; then
	fail 'first-time install should require --approve'
fi

HOME="$home" LYER_BACKUP_ROOT="$backup_root" ASTER_ACME_ROOT='D:\AsterACME' \
	sh "$repo_dir/scripts/install.sh" --approve >/dev/null
cmp -s "$codex_target" "$expected" || fail 'first-time install with --approve failed'

printf 'install smoke test passed.\n'
