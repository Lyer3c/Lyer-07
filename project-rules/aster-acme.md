# 本地项目规则：AsterACME

- 当工作目录位于 `{{ASTER_ACME_ROOT}}` 时，开始实质工作前读取 `{{ASTER_ACME_ROOT}}\.local\issue-workflow.md`。
- 该文件只在本机存在，`.local/` 已由 `.git/info/exclude` 排除；不进入 AsterACME Git 历史，不参与 PR。
- 若文件缺失，按 AsterACME `AGENTS.md`、`developer-docs/` 和 canonical 工程规则执行。
