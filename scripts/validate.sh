#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_dir"

fail() {
	printf 'validation failed: %s\n' "$1" >&2
	exit 1
}

required_files='README.md AGENTS.md bootstrap.md identity.md collaboration-preferences.md engineering-contract.md engineering-workflow.md project-rules/aster-acme.md scripts/render-entry.sh scripts/install.sh scripts/sync.sh scripts/validate.sh tests/install-smoke.sh experience/README.md experience/template.md experience/candidates/.gitkeep .gitignore .gitattributes .github/workflows/validate.yml'
for file in $required_files; do
	[ -s "$file" ] || fail "missing or empty file: $file"
done

for script in scripts/*.sh tests/*.sh; do
	[ -f "$script" ] || continue
	sh -n "$script" || fail "invalid shell syntax: $script"
	if ! head -n 1 "$script" | grep -F '#!/bin/sh' >/dev/null; then
		fail "shell script is missing #!/bin/sh: $script"
	fi
done

for source in identity.md engineering-contract.md engineering-workflow.md; do
	grep -F "$source" README.md >/dev/null || fail "README.md does not mention $source"
	grep -F "$source" AGENTS.md >/dev/null || fail "AGENTS.md does not mention $source"
	grep -F "$source" scripts/render-entry.sh >/dev/null || fail "render-entry.sh does not mention $source"
done

for heading in '## 状态' '## 适用范围' '## 观察到的问题' '## 证据' '## 根因' '## 建议改进' '## 目标事实源' '## 验证方式'; do
	tr -d '\r' < experience/template.md | grep -Fx "$heading" >/dev/null || fail "experience template is missing: $heading"
	for candidate in experience/candidates/*.md; do
		[ -f "$candidate" ] || continue
		tr -d '\r' < "$candidate" | grep -Fx "$heading" >/dev/null || fail "$candidate is missing: $heading"
	done
done

grep -F '.local-backups/' .gitignore >/dev/null || fail '.gitignore must exclude .local-backups/'
grep -F 'local.conf' .gitignore >/dev/null || fail '.gitignore must exclude local.conf'
grep -F 'local-rules.md' .gitignore >/dev/null || fail '.gitignore must exclude local-rules.md'
grep -F 'local-rules.md' README.md >/dev/null || fail 'README.md must document local-rules.md'
grep -F 'local-rules.md' AGENTS.md >/dev/null || fail 'AGENTS.md must document local-rules.md'
grep -F '{{ASTER_ACME_ROOT}}' project-rules/aster-acme.md >/dev/null || fail 'project rule placeholder is missing'
if grep -F 'extract_custom_tail' scripts/install.sh >/dev/null 2>&1; then
	fail 'installer must not preserve an unmanaged trailing block'
fi

if grep -F 'D:\AsterACME' project-rules/aster-acme.md >/dev/null 2>&1; then
	fail 'project rule template must not contain the machine-specific D:\AsterACME path'
fi

for rule_file in bootstrap.md identity.md collaboration-preferences.md engineering-contract.md engineering-workflow.md project-rules/aster-acme.md; do
	if grep -F '/c/Users/' "$rule_file" >/dev/null 2>&1 || grep -F 'C:\Users\' "$rule_file" >/dev/null 2>&1; then
		fail "canonical rule contains a machine-specific user path: $rule_file"
	fi
done

if grep -F '全局工作流维护' README.md AGENTS.md collaboration-preferences.md >/dev/null 2>&1; then
	fail 'local-only global workflow section leaked into public tracked files'
fi

if git -C "$repo_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	if git -C "$repo_dir" ls-files local.conf local-rules.md .local-backups | grep . >/dev/null 2>&1; then
		fail 'local.conf, local-rules.md, and .local-backups must not be tracked'
	fi
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

ASTER_ACME_ROOT='D:\AsterACME' sh "$repo_dir/scripts/render-entry.sh" >"$tmp/entry.md"
grep -F 'lyer-07-bootstrap:start' "$tmp/entry.md" >/dev/null || fail 'rendered entry lacks bootstrap start marker'
grep -F 'lyer-07-adapter:end' "$tmp/entry.md" >/dev/null || fail 'rendered entry lacks adapter end marker'
grep -F "$repo_dir/identity.md" "$tmp/entry.md" >/dev/null || fail 'rendered entry lacks identity pointer'
grep -F "$repo_dir/engineering-contract.md" "$tmp/entry.md" >/dev/null || fail 'rendered entry lacks contract pointer'
grep -F "$repo_dir/engineering-workflow.md" "$tmp/entry.md" >/dev/null || fail 'rendered entry lacks workflow pointer'
grep -F 'D:\AsterACME' "$tmp/entry.md" >/dev/null || fail 'rendered entry lacks resolved project root'

if grep -F '{{' "$tmp/entry.md" >/dev/null 2>&1; then
	fail 'rendered entry contains an unresolved placeholder'
fi

printf '# local test\n\n- local-rule-sentinel\n' >"$tmp/local-rules.md"
LYER_LOCAL_RULES_FILE="$tmp/local-rules.md" ASTER_ACME_ROOT='D:\AsterACME' sh "$repo_dir/scripts/render-entry.sh" >"$tmp/entry-local.md"
grep -F 'local-rule-sentinel' "$tmp/entry-local.md" >/dev/null || fail 'local-rules.md was not appended to rendered entry'

sh "$repo_dir/tests/install-smoke.sh"
printf 'Lyer（07） repository validation passed.\n'
