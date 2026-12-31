# Lyer（07）规则仓库

这是 Lyer（07）跨工作区的身份与通用工作流事实源，也是 Codex 全局入口的可复现安装仓库。

Codex 实际读取的是 `~/.codex/AGENTS.md`；该文件由本仓库生成，不再手工维护长期尾部。仓库保存完整规则、生成器、安装器、校验器和恢复步骤。

## 冲突时听谁的

同一话题出现两种说法时，按下表裁决（借自 AsterCommunity/agent-guidelines 的做法：冲突时只认一个文件）：

| 话题 | 谁说了算 | 别处只能 |
| --- | --- | --- |
| 身份、关系、交流风格 | `identity.md` | 引用或摘录；摘要块与正文冲突时以正文为准 |
| 工程底线 | `engineering-contract.md` | 加严，不能放宽 |
| 协作流程偏好（问答、缺陷审查、提交推送、`HANDOFF.md`、计划） | `collaboration-preferences.md` | 引用 |
| 任务模式（`end` 收尾、HANDOFF 接手） | `modes/README.md`（索引）和 `modes/<name>.md` | 引用 |
| 执行步骤 | `engineering-workflow.md` | 引用 |
| 单个项目 | `project-rules/<project>.md` | 只补，不覆盖全局规则 |
| 每次会话自动加载的摘要 | `identity.md`、`engineering-contract.md` 的 digest 块（生成源） | 不算裁决；与全文冲突时以全文为准 |

全局入口里 `lyer-07-bootstrap` 两个标记之间的会话摘要是 `scripts/render-entry.sh` 从 digest 块抽出来的生成物，不要手改。

## 生效方式

生成的全局入口包含：

- 内嵌的会话摘要（`identity.md` 与 `engineering-contract.md` 的 digest 块）与 `collaboration-preferences.md`；
- 当前机器配置后的 `project-rules/aster-acme.md`；
- 指向本仓库 `identity.md`、`engineering-contract.md`、`engineering-workflow.md` 的读取顺序。
- 如果本机存在被 Git 忽略的 `local-rules.md`，其内容会追加到全局入口末尾。

开始实质工作前，仍按原顺序读取完整规则：

```text
identity.md -> engineering-contract.md -> engineering-workflow.md
```

`identity.md` 与 `engineering-contract.md` 末尾各有 `<!-- digest:start -->` / `<!-- digest:end -->` 块，两块拼成会话开始即生效的摘要；`collaboration-preferences.md` 继续由全局入口自动加载；AsterACME 规则仍会写入全局入口，保持迁移前的生效范围。

`collaboration-preferences.md` 的 `end` 与 HANDOFF 两节只留触发行，正文按需读取 `modes/end.md`、`modes/handoff.md`，索引见 `modes/README.md`。

## 文件职责

| 文件 | 职责 | 谁读、何时读 |
| --- | --- | --- |
| `identity.md` | 完整身份、关系、交流风格与判断原则；末尾 digest 块是自动加载摘要 | 所有会话；实质工作前按读取顺序读全文，digest 块随入口自动加载 |
| `collaboration-preferences.md` | 长期协作默认，包括问答、里程碑、缺陷审查、提交推送、`HANDOFF.md` 与计划拟定 | 所有会话；随全局入口整份自动加载 |
| `engineering-contract.md` | 跨语言、跨项目长期成立的工程不变量；末尾 digest 块是自动加载摘要 | 所有会话；实质工作前按读取顺序读全文，digest 块随入口自动加载 |
| `engineering-workflow.md` | 从接收任务到交付、判断自检和自迭代的默认流程 | 所有会话；实质工作前按读取顺序读全文 |
| `modes/` | 按需读取的任务模式：`end` 收尾、HANDOFF 接手；`modes/README.md` 是索引，正文在 `modes/end.md`、`modes/handoff.md` | 按需：Master 单独发 `end` 或 HANDOFF 接手句时，经触发行去读对应文件 |
| `incidents.md` | 已变成规则的事故脚注：一条一行、带关键词 slug，由规则句尾的 `[事故: slug]` 引用 | 改规则、删规则或对某条规则有疑问时，按 slug 查 |
| `rule-guards.md` | 规则 → 守卫表：新增硬规则必须登记谁看守它 | 改规则、加守卫时 |
| `project-rules/aster-acme.md` | AsterACME 项目规则的模板；安装时填入本机项目根目录 | 安装时渲染；在 AsterACME 工作区时生效 |
| `scripts/render-entry.sh` | 从 canonical 文件与 digest 块生成完整全局入口 | 安装、校验时由机器执行 |
| `scripts/install.sh` | 备份旧文件并安装生成结果；`--replace` 替换旧入口；`--check` 检查是否漂移 | 安装、改完规则后 |
| `scripts/validate.sh` | 仓库结构、规则完整性、安装行为与防漂移校验 | 改规则或提交前 |
| `scripts/sync.sh` | 检查或快进（fast-forward）同步当前机器配置 | 换机器、同步时 |
| `tests/install-smoke.sh` | 在临时 HOME 中测试安装、备份、拒绝静默覆盖与漂移检测 | validate 运行时 |
| `tests/validate-guards-smoke.sh` | 在临时副本里制造漂移，证明守卫真的会失败 | validate 运行时 |
| `experience/` | 跨项目经验候选与晋升规则 | 自迭代沉淀经验时 |
| `local.conf.example` | 本机项目根目录配置示例；复制为 `local.conf` 后使用 | 首次安装前 |
| `local-rules.md` | 可选的本机私有规则文件；被 Git 忽略，存在时追加到全局入口 | 本机安装、渲染时 |

## 安装

```sh
git clone <repository-url> ~/.config/Lyer-agent-config
cd ~/.config/Lyer-agent-config
cp local.conf.example local.conf
# 编辑 local.conf，设置本机 ASTER_ACME_ROOT
sh scripts/install.sh
sh scripts/install.sh --check
```

`local.conf` 已被 Git 忽略，不会随公开仓库发布。也可以不创建 `local.conf`，改用环境变量：

```sh
ASTER_ACME_ROOT='C:\path\to\AsterACME' sh scripts/install.sh
```

环境变量优先于 `local.conf`。缺少 `ASTER_ACME_ROOT` 时渲染会直接失败，不会静默丢掉项目规则。

如果目标位置已经有一份内容不同的 `~/.codex/AGENTS.md`，安装器会先拒绝覆盖。核对差异后执行：

```sh
sh scripts/install.sh --replace
```

旧文件会备份到 `.local-backups/<timestamp>/.codex/AGENTS.md`，然后才替换。

## 修改规则

1. 编辑仓库中的 canonical 文件，不直接修改 `~/.codex/AGENTS.md`。
2. 改规则时按 `AGENTS.md`「改规则时必查」对照：digest 块、引用它的地方、`incidents.md` 的事故脚注、`rule-guards.md` 是否跟着改。
3. 运行 `sh scripts/validate.sh` 和 `git diff --check`。
4. 按自己的仓库与提交规则 commit 并 push。

## 恢复与回滚

- 最近一次安装前的全局入口在本仓库 `.local-backups/<timestamp>/.codex/AGENTS.md`。
- 手工恢复时将该备份复制回 `~/.codex/AGENTS.md` 即可。
- 迁移完成前，旧环境副本和其中的备份保持原样，作为回退来源。

## 校验

```sh
sh scripts/validate.sh
sh scripts/install.sh --check
git diff --check
```

`validate.sh` 会检查脚本语法、canonical 文件、经验模板、禁止项、渲染结果、占位符解析；规则守卫会检查 digest 块、「§标题」引用、只此一份的句子、冲突裁判指向、模式文件索引（`check_modes`）、事故脚注与规则引用的双向闭环（`check_incidents`）和规则 → 守卫表；最后在临时 HOME 下跑安装、备份与漂移检测，并跑 `tests/validate-guards-smoke.sh` 的负向测试。

## 仓库属性

本仓库是公开仓库。不要提交密钥、凭据、机器专属路径或私人配置；本机路径或私有规则只放进被忽略的 `local.conf` 与 `local-rules.md`。
