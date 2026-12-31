# 事故脚注

已变成规则的事故，一条一行。只有换来一条在役规则的事故才进这里，一次性的环境故障不进；没有规则引用的条目删掉。

每条带一个关键词 slug：规则正文句尾的 `[事故: slug]` 指向 `incidents.md` 里的同名条目。`scripts/validate.sh` 的 `check_incidents` 守卫双向闭环：每个条目必须被至少一条规则引用，每个引用必须指向存在的条目，slug 不得重复。事故只写事实与后果，不写过程，不写成散文。

格式：`- **slug**: 一句话事实与后果。`；slug 只用小写字母、数字和连字符。冲突时按 `README.md`「冲突时听谁的」裁决。

- **plan-as-approval**: B′ 的自拟验证链里写了 commit/push，Master 只回「然后执行」，07 当场把 commit、push、install 全做了；根因是把自拟计划当成授权边界。
- **criterion-after-classification**: 讨论 B 方案时把 collaboration-preferences.md 第 0 节「问答与教学」误判为可搬；判据是分类之后才写的，没回扫表格，被追问时又用「后来我收紧了判据」的事后叙事抹平前后不一致。
- **private-rule-leak**: 个人的全局工作流维护规则被写进公开 canonical 文件的第 8 节，下游安装也会收到；现在只留在被 Git 忽略的 `local-rules.md` 附加层里，并有守卫禁止私有规则文本漏回公开文件。
