# 规则 → 守卫表

借 AsterCommunity/agent-guidelines 的做法：新增一条硬规则时，尽量给它配机械守卫；配不上守卫的，写明 review 时查什么。没有守卫的规则不算防线。

| 规则 | 出处 | 守卫 |
| --- | --- | --- |
| 每次会话加载的摘要来自 canonical 的 digest 块，不手抄第二份 | `identity.md`、`engineering-contract.md` | `check_digest_blocks` |
| 引用要指向真实存在的章节标题 | 全部规则文件 | `check_references` |
| 登记为「只此一份」的句子不得出现在第二个文件 | `identity.md`、`engineering-contract.md`、`engineering-workflow.md`、`collaboration-preferences.md` | `check_singletons` |
| 四个 canonical 文件都指向冲突裁判表 | `README.md`「冲突时听谁的」 | `check_conflict_hierarchy` |
| 本机全局入口与渲染结果逐字节一致 | `~/.codex/AGENTS.md` | `install.sh --check`（只在本机，CI 看不到） |
| 判断先摆判据并回扫自己的结论；被追问先回原文复核；前后不一致直接承认 | `engineering-workflow.md`「判断自检」 | review：写推荐或分类时先列判据并逐条对照；被追问时先回原文 |
| 任务模式文件存在、被 `modes/README.md` 收录并被 `collaboration-preferences.md` 触发行指到 | `modes/README.md`、`collaboration-preferences.md` | `check_modes` |
| 事故脚注与规则引用双向闭环：每个条目被规则引用，每个引用指向存在条目，slug 不重复 | `incidents.md` | `check_incidents` |
| 出错原因总结按「最根本的原因 → 次要的原因 → 经验与做法」顺序，根因唯一，做法由根因推出 | `engineering-workflow.md`「出错原因总结」 | review：被要求总结原因时按该顺序写并落成做法 |
| 授权只认 Master 原话，计划/方案/上一轮授权不算；越界不自行补救 | `collaboration-preferences.md`「授权边界」 | review：commit/push 前引用原话授权词，答不出就停 |
| 规则意思是否仍然一致（摘要与全文） | 全部 canonical 文件 | review：改规则时对照 digest 块与全文；漂移点名到句、文件:行号 |

表里 `check_*` 的名字必须在 `scripts/validate.sh` 里真实存在；`validate.sh` 会验。
