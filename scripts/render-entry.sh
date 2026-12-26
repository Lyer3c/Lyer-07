#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

env_root=${ASTER_ACME_ROOT:-}
env_local_rules=${LYER_LOCAL_RULES_FILE-}
if [ -f "$repo_dir/local.conf" ]; then
	. "$repo_dir/local.conf"
fi
if [ -n "$env_root" ]; then
	ASTER_ACME_ROOT=$env_root
fi
if [ -n "$env_local_rules" ]; then
	LYER_LOCAL_RULES_FILE=$env_local_rules
fi
if [ -z "${ASTER_ACME_ROOT:-}" ]; then
	printf 'ASTER_ACME_ROOT is required: set it in local.conf or the environment\n' >&2
	exit 1
fi
export ASTER_ACME_ROOT

bootstrap_checksum=$(cksum <"$repo_dir/bootstrap.md")

render_project_rule() {
	awk '
		function replace_all(s, needle, repl,    i, out) {
			out = ""
			while ((i = index(s, needle)) > 0) {
				out = out substr(s, 1, i - 1) repl
				s = substr(s, i + length(needle))
			}
			return out s
		}
		{ print replace_all($0, "{{ASTER_ACME_ROOT}}", ENVIRON["ASTER_ACME_ROOT"]) }
	' "$repo_dir/project-rules/aster-acme.md"
}

printf '# Lyer（07） Codex 自动加载入口\n\n'
printf '<!-- lyer-07-bootstrap:start -->\n'
printf '<!-- lyer-07-bootstrap-cksum: %s -->\n\n' "$bootstrap_checksum"
cat "$repo_dir/bootstrap.md"
printf '\n<!-- lyer-07-bootstrap:end -->\n\n'
printf '开始实质工作前，按顺序读取并遵守以下 canonical 文件：\n\n'
printf '1. `%s/identity.md`\n' "$repo_dir"
printf '2. `%s/engineering-contract.md`\n' "$repo_dir"
printf '3. `%s/engineering-workflow.md`\n\n' "$repo_dir"
printf '内嵌 bootstrap 负责让身份与执行习惯立即生效；链接文件仍是完整规则的唯一事实源。项目级规则只补充产品、架构、命令和验证细节，不复制 canonical 正文。\n\n'
printf '当前用户指令定义本次目标和范围。项目差异按最近的项目规则处理；除非用户明确改变，否则保留全局自主执行、证据边界、工作树保护、验证和自迭代规则。\n\n'
printf '<!-- lyer-07-adapter:end -->\n\n'
printf '%s\n\n' '---'
cat "$repo_dir/collaboration-preferences.md"
printf '\r\n\r\n---\r\n\r\n'
render_project_rule

local_rules=${LYER_LOCAL_RULES_FILE:-"$repo_dir/local-rules.md"}
if [ -f "$local_rules" ]; then
	printf '\n---\n\n'
	cat "$local_rules"
fi
