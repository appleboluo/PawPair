# PawPair · 用你家猫狗的照片做桌宠

把照片发给能生图的 AI，让你家的猫狗陪你打字、按鼠标、满屏跑。**PawPair Maker** 是一个跨平台 Skill。它会根据电脑系统选择 Mac 或 Windows 模板，在本机封装你的宠物。

**[下载 PawPair Maker Skill](https://github.com/appleboluo/PawPair/releases/download/skill-v1.0.0/pawpair-maker.zip)**　·　[查看 Skill](pawpair-maker/SKILL.md)　·　[复制生图提示词](pawpair-maker/references/pet-prompt.txt)　·　[只做卡通肖像](animal-toon/SKILL.md)

![同一只边牧的六格动作图和去底后的动作预览](docs/media/personal.gif)

## 用自己的照片制作

1. 下载并解压 Skill，把整个 `pawpair-maker` 文件夹交给支持本地文件和终端的 Agent。支持安装 Skill 的工具也可以直接安装这个目录。
2. 发送一张脸、花色和四肢清楚的宠物照片，告诉它下面这句话。
3. Agent 用当前可用的生图工具生成一张六格动作图，检查去底后的每个动作，再按当前系统封装。完成后打开输出目录中的 `MyPet.app` 或 `MyPet.exe`。

> 请用 $pawpair-maker 把这张照片里的宠物做成毛茸茸的 3D 卡通桌宠。保留它的花色和耳朵，用你自己的生图工具生成六格图，检查动作，再在我这台电脑上封装。

**用豆包等工具也可以。** 把照片和[这段提示词](pawpair-maker/references/pet-prompt.txt)一起发过去，下载生成的完整原图。把原图交给电脑上的 Agent，告诉它「已有六格图，请用 pawpair-maker 检查并在本机封装」。只有生图功能的聊天工具可以完成第一步，封装需要能在本机运行命令的环境。

| 系统 | 本机需要 | 如何控制 |
| --- | --- | --- |
| macOS 13+ | Xcode Command Line Tools 和 Swift | 顶栏爪印菜单，滚轮或双指捏合缩放 |
| Windows 10 / 11 | .NET Framework 4.8、WPF 和 Windows PowerShell | 通知区菜单，滚轮缩放 |

每份桌宠包含一只宠物。空闲约 6 秒会跑动，动一下鼠标就会停下再跑回去。可关闭跑酷、拖动、上抛和开启鼠标穿透。六格图提供两帧跑姿，实际效果取决于生图质量。示例动图只展示动作切换。

- [本地命令和检查步骤](pawpair-maker/SKILL.md)支持只输出六张透明预览。只有加上 `--pack` 才会生成个人桌宠。Mac 产物为本机签名，Windows 产物未签名。
- Skill 压缩包只含说明、提示词、源码模板和脚本。生图时由你选择的工具处理照片，可能产生费用。本地封装和桌宠运行都不需要 AI 密钥，运行时不记录按键内容。
- 只需要一张静态卡通肖像时，使用独立的 [animal-toon](animal-toon/SKILL.md)。

---

## 原版 Mac 双宠演示

[下载旧版 Mac 1.9](https://github.com/appleboluo/PawPair/releases/download/v1.9.0/PawPair-macOS-arm64.zip)　·　[历史版本](https://github.com/appleboluo/PawPair/releases)

下面的 21 秒演示和操作说明来自原版 Mac 应用。原版双宠使用内置素材，单图导入是静态的。想让自家猫狗响应键鼠，请用上面的 Skill。

https://github.com/user-attachments/assets/b804d3ed-94e6-4481-a91c-6182219a1c39

[下载高清 MP4](https://github.com/appleboluo/PawPair/releases/download/v1.9.0/PawPair-demo.mp4)　·　00:00 键鼠联动　/　00:06 追逐与回位　/　00:12 上抛　/　00:16 自定义形象

*使用 Mac 版绘制代码和示例操作生成，背景仅供展示，省略了空闲等待。实际桌宠为透明浮窗。*

### 内置猫狗的一天

![敲键盘、推鼠标和一起工作的动态预览](docs/media/pair.gif)

| 猫咪敲键盘 | 边牧推鼠标 | 空闲追逐 |
| :---: | :---: | :---: |
| ![高地猫敲打键盘](docs/media/act-0.webp) | ![边牧用爪子推鼠标](docs/media/act-1.webp) | ![在屏幕上轮流领跑](docs/media/act-4.webp) |
| **被发现了** | **向上一甩** | **落地回弹** |
| ![突然停下来看你一眼](docs/media/act-5.webp) | ![猫狗被抛到半空](docs/media/act-2.webp) | ![猫狗趴在一起落地](docs/media/act-3.webp) |

空闲约 6 秒，两只会跑出去追逐。动一下鼠标，它们会停住看你一眼，再跑回原位。想安静一点，在爪印菜单取消勾选「空闲时跑酷」。

### 旧版单图画廊

| 立耳边牧 | 戴领带的金毛 | 抱着玩具的边牧 | 白毛小狗 |
| :---: | :---: | :---: | :---: |
| ![黑白边牧歪头](docs/media/dog-0.webp) | ![系黄领带的金毛](docs/media/dog-1.webp) | ![趴在玩具旁的边牧](docs/media/dog-2.webp) | ![微笑的白狗](docs/media/dog-3.webp) |

**自定义图片是静态形象**，支持拖动、缩放和上抛。上面的彩色背景是画廊排版，实际导入请使用透明 PNG。键鼠动作和双宠跑酷由内置猫狗演示。

### 旧版单图导入方法

1. 选一张光线好、脸和四肢清楚的照片，发给支持图片生成和透明背景的 AI。也可以用仓库里的可选 Codex 技能 [animal-toon](animal-toon)。这一步在桌宠应用之外完成。
2. 复制下面这段话，换成你家宠物的特点。下载生成的 PNG 原文件，截图会把背景一起截进去。
3. 用 Apple 芯片的 Mac（macOS 13 及以上）下载并解压 Mac 版，打开「猫狗同事」。启动后看屏幕顶部的爪印，Dock 中没有图标。下载版为本地签名，未经 Apple 公证，若系统拦截，可按下方说明从源码构建。
4. 点菜单栏爪印 → **导入宠物图片…** → 选 PNG → 导入。拖动摆放，指向宠物滚动或双指捏合缩放。快速向上甩再松开，它会落到屏幕底部。
5. 想换回互动版，点爪印 → **恢复内置猫狗**。这会移除应用保存的图片副本，保留原文件。

> 把照片里的狗画成迪士尼风格的 3D 动画电影角色。保留它的毛色、花纹、耳形、眼神和体型。脸颊和胸口的毛要蓬松分层，侧光照亮细毛。全身入画，耳尖、四爪和尾巴完整。只要狗，透明背景 PNG，不要地面、文字或棋盘格。

开启「鼠标穿透」后可以点到宠物背后的窗口。要拖动或缩放时，先在菜单栏取消勾选。找不到桌宠时可选「回到右下角」。

### 旧版 Mac 应用的隐私和存储

桌宠本地运行。内置模式查询系统键鼠事件计数和指针位置，不读取具体键入内容。导入时将图片缩放到最长边不超过 1280 像素，副本保存在 `~/Library/Application Support/PawPair/custom.png`，下次导入会替换该副本。设置使用 macOS 偏好存储。应用不会将图片发给 AI。

### 构建旧版 Mac 应用

在已安装 Xcode Command Line Tools 的 Apple 芯片 Mac 上，下载并解压源码，在项目根目录的终端中执行

```sh
./build.command
```

构建会编译并运行 `Checks/main.swift`，生成动作检查图，再打包本机签名的 `Build/猫狗同事.zip`。解压后打开应用即可。项目使用 Swift 和 AppKit，无第三方运行依赖。

## 许可

[MIT](LICENSE) · 项目内置猫狗插画由 AI 辅助生成。用户自行导入的照片不属于仓库内容。
