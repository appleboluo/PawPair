# PawPair Maker · 一张照片做桌宠

把你家猫狗的照片交给 AI，做一只会跟着你敲键盘、按鼠标的桌宠。停手约 6 秒，它就开始满屏跑。你一动鼠标，它会停下来看你，再跑回原位。

**[下载 PawPair Maker Skill](https://github.com/appleboluo/PawPair/releases/download/skill-v1.1.0/pawpair-maker.zip)**　·　[图文教程](docs/guide.md)　·　[六格提示词](pawpair-maker/references/pet-prompt.txt)　·　[版本说明](https://github.com/appleboluo/PawPair/releases/tag/skill-v1.1.0)

<p align="center">
  <a href="docs/guide.md"><img width="29%" src="docs/media/guide/01.webp" alt="实拍边牧与它的桌宠形象对照"></a>
  <a href="https://github.com/appleboluo/PawPair/releases/download/skill-v1.1.0/pawpair-demo.mp4"><img width="69%" src="docs/media/personal.gif" alt="同一只边牧轮流伸爪敲键盘、按鼠标、跑动和返回原位"></a>
</p>

[下载 12 秒演示视频](https://github.com/appleboluo/PawPair/releases/download/skill-v1.1.0/pawpair-demo.mp4) · 用 Mac 模板和模拟输入生成，桌面为示意背景，已缩短空闲等待。照片来自 [Alvan Nee / Unsplash](https://unsplash.com/photos/a-happy-black-and-white-border-collie-dog-lying-outdoors-lZ9ujVfP3nw)。

## 先用样例试一下

解压 `pawpair-maker.zip`，把整个 `pawpair-maker` 文件夹交给能在本机读写文件、运行命令的 AI 助手。支持安装 Skill 的工具也可以直接安装这个文件夹。

> 请用 $pawpair-maker 自带的边牧样例做离线检查，展示拆出的六张透明图。只预览，不封装。

这一步不用上传照片，也不用配置生图服务。下载包里有 [边牧六格原图](pawpair-maker/assets/example/border-collie.png)、提示词、脚本和两套源码模板，不含预编译程序。想自己操作可直接看 [Mac 与 Windows 命令](pawpair-maker/SKILL.md)。

## 换成自家的猫狗

选一张能看清脸、花纹和耳朵的照片。每次制作一只，尽量让四肢和尾巴也入镜。

**AI 助手能参考照片生图**　发送照片，再把下面这段话发给它。

> 请用 $pawpair-maker 把这张照片里的宠物做成毛茸茸的 3D 卡通桌宠。保留它的花色和耳形。用你的生图工具画六格动作图，检查每一格，再在我这台电脑上封装。

**想用豆包或其他生图工具**　把照片和[六格提示词](pawpair-maker/references/pet-prompt.txt)一起发送，下载完整原图，保留绿底。把图交给电脑上的 AI 助手并告诉它「已有六格图，请用 pawpair-maker 检查并在本机封装」。只支持聊天和生图的工具能完成绘图，封装需要电脑上的编译工具。

| 系统 | 本机需要 | 完成后打开 | 设置入口 |
| --- | --- | --- | --- |
| macOS 13 及以上 | Xcode Command Line Tools、Swift | `MyPet.app` | 顶栏爪印 |
| Windows 10 / 11 | .NET Framework 4.8、WPF、Windows PowerShell | `MyPet.exe` | 通知区图标 |

拖动换位置，滚轮缩放，快速向上甩再松手会落下。Mac 也支持触控板捏合。菜单里可以关闭跑酷、开启鼠标穿透或退出。开启穿透后，先从菜单关闭它才能再拖动。

**本地与隐私**　生成图片时，照片由你选的生图服务处理，服务可能收费。检查、封装和运行都在本机完成，无需生图密钥。桌宠根据键鼠活动切换动作，不保存输入内容。Mac 产物为本机签名，Windows 产物未签名。

[常见问题与图文步骤](docs/guide.md)　·　[只做一张卡通肖像](animal-toon/SKILL.md)　·　[旧版 Mac 双宠说明](docs/mac-1.9.md)

---

## 旧版 Mac 双宠视频

以下是 Mac 1.9 内置猫狗的追逐、上抛和回位演示。自定义单宠使用上方的六格动作，只有两帧跑姿，效果与这段双宠视频不同。

https://github.com/user-attachments/assets/b804d3ed-94e6-4481-a91c-6182219a1c39

[下载旧版视频](https://github.com/appleboluo/PawPair/releases/download/v1.9.0/PawPair-demo.mp4)　·　[旧版 Mac 下载与构建说明](docs/mac-1.9.md)

## 许可

项目代码采用 [MIT](LICENSE) 许可。演示中的边牧照片遵循 [Unsplash 许可](https://unsplash.com/license)。桌宠动作由 AI 辅助生成。使用自己的照片制作和分享时，请确认有权使用相关素材。
