# Project rule templates

这里保存需要注入全局入口的项目级规则模板。机器相关的根目录使用 `{{ASTER_ACME_ROOT}}` 占位符，由 `local.conf` 或环境变量在渲染时填入。

当前唯一占位符是 `ASTER_ACME_ROOT`。缺少值时 `scripts/render-entry.sh` 会失败，防止项目规则被静默省略。
