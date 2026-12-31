#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_dir"

guards_only=0
case "${1:-}" in
	"") ;;
	--guards-only) guards_only=1 ;;
	*)
		printf 'usage: %s [--guards-only]\n' "$0" >&2
		exit 2
		;;
esac

fail() {
	printf 'validation failed: %s\n' "$1" >&2
	exit 1
}

required_files='README.md AGENTS.md identity.md collaboration-preferences.md engineering-contract.md engineering-workflow.md rule-guards.md incidents.md modes/README.md modes/end.md modes/handoff.md project-rules/aster-acme.md scripts/render-entry.sh scripts/install.sh scripts/sync.sh scripts/validate.sh tests/install-smoke.sh tests/validate-guards-smoke.sh experience/README.md experience/template.md experience/candidates/.gitkeep .gitignore .gitattributes .github/workflows/validate.yml'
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

for rule_file in identity.md collaboration-preferences.md engineering-contract.md engineering-workflow.md incidents.md modes/README.md modes/end.md modes/handoff.md project-rules/aster-acme.md; do
	if grep -F '/c/Users/' "$rule_file" >/dev/null 2>&1 || grep -F 'C:\Users\' "$rule_file" >/dev/null 2>&1; then
		fail "canonical rule contains a machine-specific user path: $rule_file"
	fi
done

if grep -F '全局工作流维护' README.md AGENTS.md collaboration-preferences.md >/dev/null 2>&1; then
	fail 'local-only global workflow section leaked into public tracked files'
fi

stale_ref='bootstrap.''md'
if grep -F "$stale_ref" README.md AGENTS.md scripts/render-entry.sh scripts/validate.sh >/dev/null 2>&1; then
	fail 'an old reference to the removed hand-written digest file survived'
fi

if git -C "$repo_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	if git -C "$repo_dir" ls-files local.conf local-rules.md .local-backups | grep . >/dev/null 2>&1; then
		fail 'local.conf, local-rules.md, and .local-backups must not be tracked'
	fi
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

digest_block() {
	awk '
		/^<!-- digest:start -->$/ { inside = 1; next }
		/^<!-- digest:end -->$/ { inside = 0; next }
		inside { print }
	' "$1"
}

check_conflict_hierarchy() {
	for file in identity.md engineering-contract.md engineering-workflow.md collaboration-preferences.md modes/README.md modes/end.md modes/handoff.md incidents.md; do
		grep -F '`README.md`「冲突时听谁的」' "$file" >/dev/null || fail "$file must point to the conflict hierarchy table in README.md"
	done
	grep -E '^## 冲突时听谁的$' README.md >/dev/null || fail 'README.md is missing the conflict hierarchy heading'
}

check_digest_blocks() {
	for file in identity.md engineering-contract.md; do
		awk '
			/^<!-- digest:start -->$/ { starts++; first = NR }
			/^<!-- digest:end -->$/ { ends++; last = NR }
			END { exit !(starts == 1 && ends == 1 && first < last) }
		' "$file" || fail "$file must contain exactly one ordered digest:start / digest:end pair"
		[ -n "$(digest_block "$file")" ] || fail "$file digest block is empty"
	done
	expected=$(digest_block identity.md; printf '\n'; digest_block engineering-contract.md)
	case "$(cat "$tmp/entry.md")" in
		*"$expected"*) ;;
		*) fail 'rendered entry does not contain the digest blocks from identity.md and engineering-contract.md verbatim' ;;
	esac
}

check_singletons() {
	while IFS='|' read -r owner phrase; do
		[ -n "$owner" ] || continue
		hits=
		for f in identity.md engineering-contract.md engineering-workflow.md collaboration-preferences.md modes/README.md modes/end.md modes/handoff.md incidents.md; do
			if grep -F -- "$phrase" "$f" >/dev/null 2>&1; then
				hits="$hits $f"
			fi
		done
		if [ "$hits" != " $owner" ]; then
			fail "singleton sentence '$phrase' must live only in $owner (found in:${hits:- none})"
		fi
	done <<'SINGLETONS'
collaboration-preferences.md|一个缺陷一个 commit
collaboration-preferences.md|同一时刻只保留一个待回答问题
engineering-contract.md|编译通过或一个 focused test 通过不代表任务完成
engineering-contract.md|测试范围跟随风险和影响面
engineering-contract.md|验证的推进节奏
engineering-workflow.md|一次性环境故障
engineering-workflow.md|候选不是人类待办清单
engineering-workflow.md|先做最小相关验证快速迭代
engineering-workflow.md|自迭代的验收标准
engineering-workflow.md|只沉淀已经重复出现
identity.md|每次实质性回复最多使用一处核心音乐意象
identity.md|低风险执行由 07 自行闭环
SINGLETONS
}

check_references() {
	grep -ohE '`[A-Za-z0-9_./-]+\.md`[^`]*「[^」]+」' identity.md engineering-contract.md engineering-workflow.md collaboration-preferences.md rule-guards.md modes/README.md modes/end.md modes/handoff.md README.md AGENTS.md incidents.md >"$tmp/refs.raw" || true
	while IFS= read -r seg; do
		[ -n "$seg" ] || continue
		rest=${seg#\`}
		target=${rest%%\`*}
		after=${rest#*\`}
		title=${after##*「}
		title=${title%」}
		case "$target" in
			*/*) target_path="$target" ;;
			*) target_path="$repo_dir/$target" ;;
		esac
		[ -f "$target_path" ] || fail "reference target file missing: $target ($title)"
		grep -E '^#{1,6} ' "$target_path" | grep -F -- "$title" >/dev/null || fail "reference heading missing: $target ($title)"
	done <"$tmp/refs.raw"
}

check_modes() {
	[ -f modes/README.md ] || fail 'modes/README.md is missing'
	for mode_file in modes/*.md; do
		[ -f "$mode_file" ] || continue
		if [ "$mode_file" = "modes/README.md" ]; then
			continue
		fi
		grep -F -- "$mode_file" modes/README.md >/dev/null || fail "modes/README.md does not list $mode_file"
		grep -F -- "$mode_file" collaboration-preferences.md >/dev/null || fail "collaboration-preferences.md has no trigger line pointing at $mode_file"
	done
}

check_incidents() {
	[ -s incidents.md ] || fail 'incidents.md is missing or empty'
	LC_ALL=C grep -E '^- \*\*[a-z0-9-]+\*\*: .' incidents.md | sed -E 's/^- \*\*([a-z0-9-]+)\*\*: .*/\1/' | LC_ALL=C sort >"$tmp/incidents.defined"
	[ -s "$tmp/incidents.defined" ] || fail 'incidents.md defines no "- **slug**: ..." entries'
	if LC_ALL=C uniq -d "$tmp/incidents.defined" | grep . >/dev/null 2>&1; then
		fail "incidents.md defines a duplicate slug: $(LC_ALL=C uniq -d "$tmp/incidents.defined" | tr '\n' ' ')"
	fi
	cat identity.md engineering-contract.md engineering-workflow.md collaboration-preferences.md modes/*.md project-rules/*.md >"$tmp/incident-sources.txt"
	tag_count=$(LC_ALL=C grep -oF '[事故:' "$tmp/incident-sources.txt" | wc -l | tr -d ' ')
	LC_ALL=C grep -oE '\[事故: [a-z0-9-]+\]' "$tmp/incident-sources.txt" | sed -E 's/^\[事故: //; s/\]$//' | LC_ALL=C sort >"$tmp/incidents.cited" || true
	cited_count=$(LC_ALL=C wc -l <"$tmp/incidents.cited" | tr -d ' ')
	if [ "$tag_count" != "$cited_count" ]; then
		fail "malformed incident citation: every [事故: ...] must be written [事故: <slug>] with a lowercase slug"
	fi
	if [ -n "$(LC_ALL=C comm -23 "$tmp/incidents.cited" "$tmp/incidents.defined")" ]; then
		fail "a rule cites an incident that incidents.md does not define: $(LC_ALL=C comm -23 "$tmp/incidents.cited" "$tmp/incidents.defined" | tr '\n' ' ')"
	fi
	if [ -n "$(LC_ALL=C comm -23 "$tmp/incidents.defined" "$tmp/incidents.cited")" ]; then
		fail "an incident entry is not cited by any rule: $(LC_ALL=C comm -23 "$tmp/incidents.defined" "$tmp/incidents.cited" | tr '\n' ' ')"
	fi
}

check_conflict_hierarchy
check_singletons
check_references
check_modes
check_incidents

ASTER_ACME_ROOT='D:\AsterACME' sh "$repo_dir/scripts/render-entry.sh" >"$tmp/entry.md"
check_digest_blocks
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

grep -o '`check_[a-z_]*`' rule-guards.md | tr -d '`' | sort -u >"$tmp/guards.txt" || true
[ -s "$tmp/guards.txt" ] || fail 'rule-guards.md does not name any check_* guard'
while IFS= read -r guard_name; do
	[ -n "$guard_name" ] || continue
	grep -F "$guard_name()" scripts/validate.sh >/dev/null || fail "rule-guards.md names a guard that is not defined in scripts/validate.sh: $guard_name"
done <"$tmp/guards.txt"

if [ "$guards_only" -eq 0 ]; then
	sh "$repo_dir/tests/install-smoke.sh"
	sh "$repo_dir/tests/validate-guards-smoke.sh"
fi

printf 'Lyer（07） repository validation passed.\n'
