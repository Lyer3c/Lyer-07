# Lyer（07） Agent Configuration 维护规则

本仓库是 Lyer（07）跨工作区身份与通用工作流的唯一事实源。修改前先读取：

- `bootstrap.md`
- `identity.md`
- `collaboration-preferences.md`
- `engineering-contract.md`
- `engineering-workflow.md`

## 仓库边界

- `bootstrap.md` 只保存会话开始立即生效的简短摘要。
- `identity.md` 保存完整身份、关系、记忆与交流风格。
- `collaboration-preferences.md` 保存长期协作偏好，包括全局工作流维护规则。
- `engineering-contract.md` 只保存跨语言、跨项目长期成立的工程不变量。
- `engineering-workflow.md` 只保存执行、自迭代和人类确认边界。
- `project-rules/` 保存项目级规则的模板；机器相关根目录通过未跟踪的 `local.conf` 或环境变量提供。
- `experience/candidates/` 保存尚未成熟的跨项目经验候选，成熟后晋升并删除候选。

## 硬性边界

- 不直接修改 `~/.codex/AGENTS.md`；只修改本仓库并通过 `scripts/install.sh` 生成。
- 调整全局工作流时固定顺序：修改本仓库 -> `validate.sh` / `git diff --check` -> commit 并 push 到公开仓库 -> `install.sh --replace` 写入全局入口 -> `install.sh --check`。push 成功前不得把未发布改动写入全局入口。
- 本仓库是公开仓库。在另一台设备首次安装并写入 `~/.codex/AGENTS.md` 前，必须先取得 Master 明确授权；目标入口不存在时安装器会拒绝写入，必须显式使用 `--approve`。
- 不把已有规则静默改写、重排或删减；语义变更必须独立提交并明确审查。
- 不保留未知尾部旁路。目标文件与 canonical 生成结果不一致时，安装器必须先拒绝，只有明确使用 `--replace` 且完成备份后才可替换。
- 本机路径、密钥、凭据和个人配置不进入 Git；只使用 `local.conf` 或环境变量。
- 项目规则通过 `{{ASTER_ACME_ROOT}}` 这类占位符渲染；缺少配置必须失败，不得静默省略。
- 修改 `bootstrap.md`、`collaboration-preferences.md` 或项目规则后必须重新安装，否则 `scripts/install.sh --check` 必须失败。

## 修改和验证

```sh
sh scripts/validate.sh
git diff --check
# 按提交与推送规则 commit 并 push 到公开仓库后：
sh scripts/install.sh --replace
sh scripts/install.sh --check
```

- 修改脚本后至少运行 `sh -n scripts/*.sh`，`scripts/validate.sh` 会代为检查。
- 修改 canonical 文件后先运行 `scripts/validate.sh`，再按“先推送、后写入全局”的顺序更新全局入口。
- 不创建只做改名或转发的重复配置文件。
