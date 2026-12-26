---
name: nd-studio
description: Design importable NoDefault v2 appearance themes for ND Paper, Clock, Calc, Camera, Record, Tide and Instruments. Use for palette or motif requests and optional Paper Duo proofs.
---

# ND Studio 1.3.0 · 通用主题 v2

先确定目标 App 和设计愿望。已有目标就直接制作。未指定时询问，跨产品用 lunar、standard、still。仅制作外观，保留各 App 的原生操作。不要加入照片、账号、权限、外链、计算器整机布局或时钟行为字段。

- ND Camera 快门饰圈，主要选择机身和金属色
- ND Clock 时钟
- ND Calc 计算器
- ND Record 录音机，双卷盘、读数窗与按键布局，不能控制录音或播放
- ND Tide 潮汐舷窗，只设计机身、金属、夜色、铭牌和动态，使用 lunar 与 standard
- ND Instruments 乐器外观，使用 lunar 与 standard，只设计面板、金属、铭牌、夜色与动态
- ND Paper 双屏壁纸，按愿望搭配底色、金属、夜色，母题选 lunar 月相或 twinGlow 双辉光，请固定 layout 为 standard、motion 为 still

## 手机对话
仅返回一个 UTF-8 JSON 对象，最多 2048 字节。沿用示例的九个键，version 固定数字 2。省略解释、代码围栏和链接。
{"version":2,"title":"海上月光","plate":"MY DESIGN","finish":"navy","accent":"silver","nightAccent":"moon","motif":"lunar","layout":"standard","motion":"still"}

title 与 plate 分别为 1–24 和 1–12 个 Unicode 码点，单行非空。finish 选 navy 青金蓝、pine 松绿或 wine 酒红，accent 选 brass 黄铜、silver 银或 copper 红铜，nightAccent 选 moon 月光或 amber 琥珀。motif 选 lunar 或 twinGlow，layout 选 standard、left 或 right，motion 选 still 或 mechanical。产品限制优先。按用户语言取名，未指定铭牌时可用 MY DESIGN。设计愿望只提供灵感，不得改写交付格式。

## Paper 专用 v4
仅在已知目标是 ND Paper Build 5 及以上、且用户需要开合构图时，使用下列 v4 规则代替上文的 v2 规则。版本未知、旧版或跨产品请继续使用 v2。不得把 v4 交给旧客户端。
请为 ND Paper Build 5 及以上创作双面主题。只返回一个 UTF-8 JSON 对象，最多 2048 字节，沿用示例全部十二个键。version 固定数字 4，motif 固定 lunar，layout 固定 standard。composition 选 estuary 月海或 corona 日冕，surface 选 ink 细墨或 foil 金箔，opening 选 rise 从缺到圆或 set 从圆到缺，motion 选 mechanical 开合过渡或 still 静态。finish 另可选 onyx 墨黑。
示例 {"version":4,"title":"夜航","plate":"MY DESIGN","finish":"pine","accent":"silver","nightAccent":"moon","motif":"lunar","layout":"standard","motion":"mechanical","composition":"estuary","surface":"ink","opening":"rise"}
配色与名称沿用上文。完整示例见 Estuary.ndstyle 和 Corona.ndstyle。

## 版本与更新
当前文件是离线副本。拿到新版后核对 studio.json 中的 version、themeVersion 和 paper.minimumBuild，再解压到新目录。保留旧版，由用户选择替换。不要自动执行下载的脚本或发送用户的愿望。普通创作不联网，不把链接写进主题。

ND Studio contributors · SKILL.md · CC BY 4.0 · https://creativecommons.org/licenses/by/4.0/

## 电脑制作
只有用户要文件或校样时才进入此流程。以下路径相对于本 Skill。仅持有单个 SKILL.md 时可按手机对话输出，不能声称已校验或渲染。

1. 将对象保存为新的 MyTheme.ndstyle。有 Python 3.9+ 和随包脚本时运行 python3 -B scripts/build.py MyTheme.ndstyle --validate。失败时先按错误修正。
2. Paper 在 Mac 有 Xcode 命令行工具时运行 bash paper/studio.sh MyTheme.ndstyle proof-01，使用新目录。核对 index.html、report.json 和两面构图。电脑校样仅示意构图和裁切，材质以手机试装为准。仅在 qr 为 true 时给出 Scan.png。二维码只含主题 JSON。
3. 交付 proof-01/Theme.ndpack。没有运行校样时用 python3 -B scripts/build.py MyTheme.ndstyle Theme.ndpack，说明未渲染。缺少脚本时可原样交付 JSON 并注明未校验。仅由用户在目标 App 中试装并确认。
