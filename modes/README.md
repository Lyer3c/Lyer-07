# 任务模式

只在触发条件出现时读取的流程文件。模式只写流程；标准与 canonical 规则不在这里重复。

| 模式 | 何时用 | 文件 |
| --- | --- | --- |
| 结束指令 `end` | Master 单独输入 `end`（不区分大小写） | `modes/end.md` |
| 接手指令 HANDOFF | Master 在新会话发送 HANDOFF 接手句 | `modes/handoff.md` |

触发行在 `collaboration-preferences.md` 第 5、6 节：触发时先读对应文件再动作，回复第一行写 `已读 modes/<name>.md`。

冲突时按 `README.md`「冲突时听谁的」裁决。
