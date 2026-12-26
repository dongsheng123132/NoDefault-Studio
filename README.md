# ND Studio

用自己的 AI 为 NoDefault 做一份可以带走的主题。版本和支持范围见 [studio.json](studio.json)。

![汐见及暮金的合上与展开校样](duo.jpg)

**Paper 双面构图**　从左至右依次为[汐见](skills/nd-studio/Estuary.ndstyle)和[暮金](skills/nd-studio/Corona.ndstyle)的合上、展开画面。两套使用 Paper 专用 v4，需要 ND Paper 0.1 Build 5 或更高版本。将 opening 从 rise 改成 set 即可反转月相。composition 决定月海或日冕，surface 决定细墨或金箔。系统壁纸导出为静态图。

**在手机上**　打开 ND Paper，轻点作品 → 定制 → 写下愿望 → 复制给 AI。把文字贴到对话里，复制回答，回到 Paper 点「粘贴」。确认收藏前可以取消。

已装新版 Paper 时，选择「双面构图」可以定制开合。给旧客户端或其他产品制作时选择「系列通用」并使用 [v2 示例](skills/nd-studio/example.ndstyle)。

**在电脑上**　给能读文件的助手打开 [SKILL.md](skills/nd-studio/SKILL.md)。支持安装 Skill 的助手可以使用完整的 skills/nd-studio 目录。只有一份说明文件时仍可生成主题文字。

> 为 ND Paper 设计一款雨后松林的双屏壁纸，银色月牙，安静一点。请给我可导入的主题和 Duo 校样。

通用主题可以为 Paper、Clock、Calc、Camera、Record、Tide、Instruments 搭配外观。各 App 负责绘制和确认。此包不含原作图片、互动整机或乐器游戏。六画幅校样目前仅支持 Paper，仅示意配色、开合与裁切。材质和光影以手机试装为准。

进入 skills/nd-studio 后，可以离线验证示例。Python 3.9+ 可校验和制作文件。

    python3 -B scripts/build.py example.ndstyle --validate
    python3 -B scripts/build.py example.ndstyle Theme.ndpack

在有 Xcode 命令行工具的 Mac 上可另做 Paper 校样，每次用新目录。

    bash paper/studio.sh Estuary.ndstyle proof-01

打开 proof-01/index.html 查看构图与主题码。二维码仅含主题数据，不能用计算器整机取件码代替。

## 规范与验证

[主题协议](spec/THEME.md) · [编辑器 Schema](spec/theme.schema.json) · [许可和创作者权利](RIGHTS.md)

在解压目录运行以下命令。第一条只需 Python，第二条在 Mac 上另外对照 Swift 解析器。已安装 jsonschema 时也会验证编辑器规则。

    python3 -B tests/verify.py
    python3 -B tests/verify.py --swift

本包离线运行，无需账号。拿到新包时核对版本清单、目标 App 和格式版本，在新目录验证，保留旧副本。手机分享的 Skill 是独立快照。请勿向公开仓库提交个人愿望、照片或账户资料。

## 许可

代码、清单、Schema 与示例主题采用 [Apache-2.0](LICENSE)。文档、Skill 和校样图由 ND Studio contributors 按 [CC BY 4.0](LICENSES/CC-BY-4.0.txt) 提供。可以创作和销售自己有权使用的主题。商标和未随包提供的官方原作另行保留。
