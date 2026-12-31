# Lyer（07） Agent Configuration 维护规则

本仓库是 Lyer（07）跨工作区身份与通用工作流的唯一事实源。修改前先读取：

- `identity.md`
- `collaboration-preferences.md`
- `engineering-contract.md`
- `engineering-workflow.md`

## 冲突时听谁的

冲突时的裁判顺序只在 `README.md`「冲突时听谁的」定义，本文不复述；改规则前先看那张表。

## 仓库边界

- `identity.md` 保存完整身份、关系、记忆与交流风格；它末尾的 digest 块是每次会话自动加载的摘要。
- `engineering-contract.md` 保存跨语言、跨项目长期成立的工程不变量；它末尾的 digest 块同样是自动加载摘要。
- `collaboration-preferences.md` 保存长期协作偏好，整份自动加载。
- `modes/` 保存按需读取的任务模式（`end` 收尾、HANDOFF 接手）；`collaboration-preferences.md` 只在对应节留触发行，正文在 `modes/<name>.md`。
- `incidents.md` 保存已变成规则的事故脚注，一条一行、带关键词 slug；规则句尾的 `[事故: slug]` 指向同名条目，`check_incidents` 守卫双向闭环。
- `local-rules.md` 是可选的本地私有规则文件，已被 Git 忽略；存在时由 `scripts/render-entry.sh` 追加到全局入口。
- `engineering-workflow.md` 保存执行、判断自检、出错原因总结、自迭代和人类确认边界。
- `project-rules/` 保存项目级规则的模板；机器相关根目录通过未跟踪的 `local.conf` 或环境变量提供。
- `experience/candidates/` 保存尚未成熟的跨项目经验候选，成熟后晋升并删除候选。
- `rule-guards.md` 是「规则 → 守卫」登记表；新增硬规则必须登记谁看守它。
- 会话摘要只有一份：`identity.md` 与 `engineering-contract.md` 里的 digest 块，由 `scripts/render-entry.sh` 抽取进全局入口，不再手抄第二份。

## 硬性边界

- 不直接修改 `~/.codex/AGENTS.md`；只修改本仓库并通过 `scripts/install.sh` 生成。
- 不把已有规则静默改写、重排或删减；语义变更必须独立提交并明确审查。
- 不保留未知尾部旁路。目标文件与 canonical 生成结果不一致时，安装器必须先拒绝，只有明确使用 `--replace` 且完成备份后才可替换。
- 本机路径、密钥、凭据和个人配置不进入 Git；只使用 `local.conf` 或环境变量。
- 项目规则通过 `{{ASTER_ACME_ROOT}}` 这类占位符渲染；缺少配置必须失败，不得静默省略。
- 修改 digest 块、`collaboration-preferences.md` 或项目规则后必须重新安装，否则 `scripts/install.sh --check` 必须失败。
- 同一概念只留一处正文；别处只写引用（文件名加章节标题），不把正文再抄一遍。

## 改规则时必查（规则漂移算缺陷）

- 改了规则原文：`identity.md` / `engineering-contract.md` 的 digest 块、引用它的地方、`incidents.md` 的事故脚注、`rule-guards.md` 的守卫登记，是否也要跟着改？
- 有没有把「只此一份」的句子在第二个文件里又写一遍？回抄会让 `scripts/validate.sh` 失败。
- 摘要与全文说法不一致、文档说法与实际做法不一致：点名到句、到 file:line，按缺陷算（借自 AsterCommunity/agent-guidelines 的 documentation drift / claim falsification）。
- 加、改、删硬规则时：`incidents.md` 里引用它的那行事故脚注是否还成立？删了引用却留下孤儿条目、或引用指向不存在的 slug，`scripts/validate.sh` 都会失败。

## 修改和验证

```sh
sh scripts/validate.sh
git diff --check
# 按提交与推送规则 commit 并 push 到自己的远端仓库
```

- 修改脚本后至少运行 `sh -n scripts/*.sh`，`scripts/validate.sh` 会代为检查。
- 修改 canonical 文件后先运行 `scripts/validate.sh`，再按提交与推送规则发布。
- 不创建只做改名或转发的重复配置文件。
