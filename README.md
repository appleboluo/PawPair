# PawPair · 猫狗同事

打字时，猫咪跟着敲键盘。动一下鼠标，边牧也来搭把爪。还可以用一张透明 PNG，把自家的毛孩子放到桌面上。

**[下载 Mac 版](https://github.com/appleboluo/PawPair/releases/latest/download/PawPair-macOS-arm64.zip)**　·　[全部版本](https://github.com/appleboluo/PawPair/releases)　·　[照片转卡通 Skill](animal-toon/SKILL.md)

## 21 秒看完桌宠能做什么

https://github.com/user-attachments/assets/b804d3ed-94e6-4481-a91c-6182219a1c39

[下载高清 MP4](https://github.com/appleboluo/PawPair/releases/download/v1.9.0/PawPair-demo.mp4)　·　00:00 键鼠联动　/　00:06 追逐与回位　/　00:12 上抛　/　00:16 自定义形象

*使用 Mac 版绘制代码和示例操作生成，背景仅供展示，省略了空闲等待。实际桌宠为透明浮窗。*

## 内置猫狗的一天

![敲键盘、推鼠标和一起工作的动态预览](docs/media/pair.gif)

| 猫咪敲键盘 | 边牧推鼠标 | 空闲追逐 |
| :---: | :---: | :---: |
| ![高地猫敲打键盘](docs/media/act-0.webp) | ![边牧用爪子推鼠标](docs/media/act-1.webp) | ![在屏幕上轮流领跑](docs/media/act-4.webp) |
| **被发现了** | **向上一甩** | **落地回弹** |
| ![突然停下来看你一眼](docs/media/act-5.webp) | ![猫狗被抛到半空](docs/media/act-2.webp) | ![猫狗趴在一起落地](docs/media/act-3.webp) |

空闲约 6 秒，两只会跑出去追逐。动一下鼠标，它们会停住看你一眼，再跑回原位。想安静一点，在爪印菜单取消勾选「空闲时跑酷」。

## 换成你家的毛孩子

| 立耳边牧 | 戴领带的金毛 | 抱着玩具的边牧 | 白毛小狗 |
| :---: | :---: | :---: | :---: |
| ![黑白边牧歪头](docs/media/dog-0.webp) | ![系黄领带的金毛](docs/media/dog-1.webp) | ![趴在玩具旁的边牧](docs/media/dog-2.webp) | ![微笑的白狗](docs/media/dog-3.webp) |

**自定义图片是静态形象**，支持拖动、缩放和上抛。上面的彩色背景是画廊排版，实际导入请使用透明 PNG。键鼠动作和双宠跑酷由内置猫狗演示。

## 把自己的狗放上桌面

1. 选一张光线好、脸和四肢清楚的照片，发给支持图片生成和透明背景的 AI。也可以用仓库里的可选 Codex 技能 [animal-toon](animal-toon)。这一步在桌宠应用之外完成。
2. 复制下面这段话，换成你家宠物的特点。下载生成的 PNG 原文件，截图会把背景一起截进去。
3. 用 Apple 芯片的 Mac（macOS 13 及以上）下载并解压 Mac 版，打开「猫狗同事」。启动后看屏幕顶部的爪印，Dock 中没有图标。下载版为本地签名，未经 Apple 公证，若系统拦截，可按下方说明从源码构建。
4. 点菜单栏爪印 → **导入宠物图片…** → 选 PNG → 导入。拖动摆放，指向宠物滚动或双指捏合缩放。快速向上甩再松开，它会落到屏幕底部。
5. 想换回互动版，点爪印 → **恢复内置猫狗**。这会移除应用保存的图片副本，保留原文件。

> 把照片里的狗画成迪士尼风格的 3D 动画电影角色。保留它的毛色、花纹、耳形、眼神和体型。脸颊和胸口的毛要蓬松分层，侧光照亮细毛。全身入画，耳尖、四爪和尾巴完整。只要狗，透明背景 PNG，不要地面、文字或棋盘格。

开启「鼠标穿透」后可以点到宠物背后的窗口。要拖动或缩放时，先在菜单栏取消勾选。找不到桌宠时可选「回到右下角」。

## 隐私和存储

桌宠本地运行。内置模式查询系统键鼠事件计数和指针位置，不读取具体键入内容。导入时将图片缩放到最长边不超过 1280 像素，副本保存在 `~/Library/Application Support/PawPair/custom.png`，下次导入会替换该副本。设置使用 macOS 偏好存储。应用不会将图片发给 AI。

## 从源码构建

在已安装 Xcode Command Line Tools 的 Apple 芯片 Mac 上，下载并解压源码，在项目根目录的终端中执行

```sh
./build.command
```

构建会编译并运行 `Checks/main.swift`，生成动作检查图，再打包本机签名的 `Build/猫狗同事.zip`。解压后打开应用即可。项目使用 Swift 和 AppKit，无第三方运行依赖。

## 许可

[MIT](LICENSE) · 项目内置猫狗插画由 AI 辅助生成。用户自行导入的照片不属于仓库内容。
