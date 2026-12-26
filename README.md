# Lyer（07） Agent Configuration

这是 Lyer（07）跨工作区的身份与通用工作流事实源，也是 Codex 全局入口的可复现安装仓库。

Codex 实际读取的是 `~/.codex/AGENTS.md`；该文件由本仓库生成，不再手工维护长期尾部。仓库保存完整规则、生成器、安装器、校验器和恢复步骤。

## 生效方式

生成的全局入口包含：

- 内嵌的 `bootstrap.md` 与 `collaboration-preferences.md`；
- 当前机器配置后的 `project-rules/aster-acme.md`；
- 指向本仓库 `identity.md`、`engineering-contract.md`、`engineering-workflow.md` 的读取顺序。

开始实质工作前，仍按原顺序读取完整规则：

```text
identity.md -> engineering-contract.md -> engineering-workflow.md
```

`bootstrap.md` 继续承担会话开始即生效的精简人格摘要；`collaboration-preferences.md` 继续由全局入口自动加载；AsterACME 规则仍会写入全局入口，保持迁移前的生效范围。

## 文件职责

| 文件 | 职责 |
| --- | --- |
| `bootstrap.md` | 每次对话自动加载的简短身份与执行摘要 |
| `identity.md` | 完整身份、关系、交流风格与判断原则 |
| `collaboration-preferences.md` | 长期协作默认，包括问答、里程碑、缺陷审查、提交推送、`HANDOFF.md`、计划拟定与全局工作流维护 |
| `engineering-contract.md` | 跨语言、跨项目长期成立的工程不变量 |
| `engineering-workflow.md` | 从接收任务到交付和自迭代的默认流程 |
| `project-rules/aster-acme.md` | AsterACME 项目规则的模板；安装时填入本机项目根目录 |
| `scripts/render-entry.sh` | 从 canonical 文件生成完整全局入口 |
| `scripts/install.sh` | 备份旧文件并安装生成结果；首次安装需 `--approve`；`--replace` 替换旧入口；`--check` 检查是否漂移 |
| `scripts/validate.sh` | 仓库结构、规则完整性、安装行为与防漂移校验 |
| `scripts/sync.sh` | 检查或 fast-forward 同步当前机器配置 |
| `tests/install-smoke.sh` | 在临时 HOME 中测试首次安装授权、安装、备份、拒绝静默覆盖与漂移检测 |
| `experience/` | 跨项目经验候选与晋升规则 |
| `local.conf.example` | 本机项目根目录配置示例；复制为 `local.conf` 后使用 |

## 安装

```sh
git clone <repository-url> ~/.config/Lyer-agent-config
cd ~/.config/Lyer-agent-config
cp local.conf.example local.conf
# 编辑 local.conf，设置本机 ASTER_ACME_ROOT
# 仅在本机首次写入全局入口、且已取得 Master 明确授权后执行：
sh scripts/install.sh --approve
sh scripts/install.sh --check
```

因为仓库是公开的，新设备首次运行并写入 `~/.codex/AGENTS.md` 前必须取得 Master 的明确授权。目标入口不存在时，安装器会拒绝写入，必须显式使用 `--approve`；不要绕过这层保护。

`local.conf` 已被 Git 忽略，不会随公开仓库发布。也可以不创建 `local.conf`，改用环境变量：

```sh
ASTER_ACME_ROOT='C:\path\to\AsterACME' sh scripts/install.sh --approve
```

环境变量优先于 `local.conf`。缺少 `ASTER_ACME_ROOT` 时渲染会直接失败，不会静默丢掉项目规则。

如果目标位置已经有一份内容不同的 `~/.codex/AGENTS.md`，安装器会先拒绝覆盖。核对差异后执行：

```sh
sh scripts/install.sh --replace
```

旧文件会备份到 `.local-backups/<timestamp>/.codex/AGENTS.md`，然后才替换。

## 修改规则

1. 编辑仓库中的 canonical 文件，不直接修改 `~/.codex/AGENTS.md`。
2. 运行 `sh scripts/validate.sh` 和 `git diff --check`。
3. 按提交与推送规则 commit 并 push 到公开仓库。
4. 推送成功后，运行 `sh scripts/install.sh --replace` 写入本机全局入口。
5. 运行 `sh scripts/install.sh --check`。

顺序是先推送、再写入全局；在 push 成功前不得把未发布的改动写入 `~/.codex/AGENTS.md`。

如果只改了 `identity.md`、`engineering-contract.md` 或 `engineering-workflow.md`，全局入口中的路径不变；安装器仍会生成并校验入口内容。如果改了 `bootstrap.md`、`collaboration-preferences.md` 或项目规则模板，则必须重新安装，否则 `--check` 会失败。

## 恢复与回滚

- 最近一次安装前的全局入口在本仓库 `.local-backups/<timestamp>/.codex/AGENTS.md`。
- 手工恢复时将该备份复制回 `~/.codex/AGENTS.md` 即可。
- 新设备首次安装不能静默创建全局入口，必须先取得 Master 授权并使用 `--approve`。
- 迁移完成前，旧环境副本和其中的备份保持原样，作为回退来源。

## 校验

```sh
sh scripts/validate.sh
sh scripts/install.sh --check
git diff --check
```

`validate.sh` 会检查脚本语法、canonical 文件、经验模板、禁止项、渲染结果、占位符解析，以及临时 HOME 下的首次安装授权、`--approve`、备份/漂移检测。

## 仓库属性

本仓库是公开仓库。不要提交密钥、凭据、机器专属路径或私人配置；本机路径只放进被忽略的 `local.conf`。
