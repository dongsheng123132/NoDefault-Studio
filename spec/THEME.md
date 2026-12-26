# ND Theme · 可移植主题

保存一个 UTF-8 JSON 对象，最多 2048 **字节**，包括空白和换行。键名区分大小写，不可重复或添加字段。源文件用 .ndstyle，交付用 .ndpack。这里的 .ndpack 是原样 JSON。计算器整机、乐器游戏等二进制或专用作品有其他读取入口。二维码只放相同的 JSON 文本。

| 版本 | 必填字段 | 适用范围 |
|---|---|---|
| v1 | version、title、plate、finish、accent、nightAccent | 旧版外观可读 |
| v2 | v1 六键与 motif、layout、motion | 七款产品，建议跨端选 lunar、standard、still |
| v3 | v2 九键与 clockTap、minuteGlow | motif 固定 twinGlow，时钟动作只有支持的宿主执行 |
| v4 | v2 九键与 composition、surface、opening | 仅 Paper Build 5 起，motif 固定 lunar、layout 固定 standard |

version 使用十进制整数 1 至 4。title 为 1 至 24 个 Unicode 码点，plate 为 1 至 12 个。文字禁止纯空白、控制符、格式字符、代理码点、行与段分隔符。枚举见 [JSON Schema](theme.schema.json)。Schema 供编辑器补全，不能检查重复键、整数原始拼写和字节数等输入约束。须用 scripts/build.py 复核原始文件，导入端再次校验。

v4 在 v2 基础上增加月海或日冕、细墨或金箔、由缺至圆或由圆至缺。v3 与 v4 另支持 onyx。旧端无法表示 v4 的三个构图字段和部分颜色，拒绝无提示降级。需要兼容时单独创作 v2，保留原作。

主题仅表达意图。各端按布局能力、减少动态效果和低电量策略呈现，保留原始文件。禁止脚本、网络取件、授权、购买与自动执行。先预览后确认。普通 JSON 校验、制作和校样均可离线运行。
