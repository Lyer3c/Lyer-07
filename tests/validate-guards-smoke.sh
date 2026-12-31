#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

fail() {
	printf 'validate guards smoke test failed: %s\n' "$1" >&2
	exit 1
}

make_copy() {
	mkdir -p "$1"
	cp -R "$repo_dir/." "$1"
	rm -rf "$1/.git" "$1/.local-backups"
}

run_guards() {
	ASTER_ACME_ROOT='D:\AsterACME' sh "$1/scripts/validate.sh" --guards-only >/dev/null 2>&1
}

expect_pass() {
	run_guards "$1" || fail "$2"
}

expect_fail() {
	if run_guards "$1"; then
		fail "$2"
	fi
}

make_copy "$tmp/base"
expect_pass "$tmp/base" 'baseline copy must pass the guards'

make_copy "$tmp/no-digest-end"
awk '
	/^<!-- digest:end -->$/ && !done { done = 1; next }
	{ print }
' "$tmp/no-digest-end/engineering-contract.md" >"$tmp/no-digest-end/engineering-contract.md.tmp"
mv "$tmp/no-digest-end/engineering-contract.md.tmp" "$tmp/no-digest-end/engineering-contract.md"
expect_fail "$tmp/no-digest-end" 'a missing digest:end marker must fail validation'

make_copy "$tmp/echo"
printf '\n一个缺陷一个 commit\n' >>"$tmp/echo/engineering-contract.md"
expect_fail "$tmp/echo" 'a singleton sentence copied into a second file must fail validation'

make_copy "$tmp/bad-ref"
printf '\n见 `engineering-workflow.md` 第 99 节「不存在的章节」。\n' >>"$tmp/bad-ref/engineering-contract.md"
expect_fail "$tmp/bad-ref" 'a reference to a missing heading must fail validation'

make_copy "$tmp/digest-edit"
awk '
	/^<!-- digest:end -->$/ && !done { print "- digest-smoke-sentinel"; done = 1 }
	{ print }
' "$tmp/digest-edit/identity.md" >"$tmp/digest-edit/identity.md.tmp"
mv "$tmp/digest-edit/identity.md.tmp" "$tmp/digest-edit/identity.md"
ASTER_ACME_ROOT='D:\AsterACME' sh "$tmp/digest-edit/scripts/render-entry.sh" >"$tmp/digest-edit-entry.md"
grep -F 'digest-smoke-sentinel' "$tmp/digest-edit-entry.md" >/dev/null || fail 'a digest block edit did not flow into the rendered entry'
expect_pass "$tmp/digest-edit" 'an edited digest block should still pass the guards'

make_copy "$tmp/missing-mode"
rm "$tmp/missing-mode/modes/end.md"
expect_fail "$tmp/missing-mode" 'a missing mode file must fail validation'

make_copy "$tmp/no-incidents"
rm "$tmp/no-incidents/incidents.md"
expect_fail "$tmp/no-incidents" 'a missing incidents.md must fail validation'

make_copy "$tmp/dangling-incident"
printf '\n悬空引用 [事故: no-such-incident]\n' >>"$tmp/dangling-incident/engineering-workflow.md"
expect_fail "$tmp/dangling-incident" 'a citation to an undefined incident must fail validation'

make_copy "$tmp/orphan-incident"
printf '\n- **orphan-slug**: 没有任何规则引用的事故条目。\n' >>"$tmp/orphan-incident/incidents.md"
expect_fail "$tmp/orphan-incident" 'an incident entry without a citing rule must fail validation'

make_copy "$tmp/duplicate-incident"
printf '\n- **plan-as-approval**: 重复的 slug。\n' >>"$tmp/duplicate-incident/incidents.md"
expect_fail "$tmp/duplicate-incident" 'a duplicate incident slug must fail validation'

make_copy "$tmp/new-incident"
printf '\n- **smoke-incident**: 冒烟用事故条目。\n' >>"$tmp/new-incident/incidents.md"
printf '\n- 冒烟引用 [事故: smoke-incident]\n' >>"$tmp/new-incident/engineering-workflow.md"
expect_pass "$tmp/new-incident" 'an incident defined and cited by a rule must pass the guards'

printf 'validate guards smoke test passed.\n'
