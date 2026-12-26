# 一张照片做桌宠

[项目首页](../README.md) · [下载制作 Skill](https://github.com/appleboluo/PawPair/releases/download/skill-v1.1.0/pawpair-maker.zip) · [下载完整图解](https://github.com/appleboluo/PawPair/releases/download/skill-v1.1.0/pawpair-guide.zip) · [下载六格原图](https://github.com/appleboluo/PawPair/releases/download/skill-v1.1.0/border-collie.png)

这只边牧的照片来自 [Alvan Nee / Unsplash](https://unsplash.com/photos/a-happy-black-and-white-border-collie-dog-lying-outdoors-lZ9ujVfP3nw)。从照片生成六格动作图，再由本地脚本去掉绿底，分别得到坐姿、两种按键动作、按鼠标和两种跑姿。点图可放大。

| 实拍照片与卡通形象 | 键鼠互动和跑酷 |
| --- | --- |
| [![边牧实拍与生成的坐姿对比](media/guide/02.webp)](media/guide/02.webp) | [![敲键盘、按鼠标、空闲跑酷三个动作](media/guide/03.webp)](media/guide/03.webp) |

## 第一步 · 交给电脑上的 AI 助手

解压后保留整个 `pawpair-maker` 文件夹。只发 `SKILL.md` 会丢失提示词、模板和脚本。先试样例时不用准备照片，请助手「用自带的边牧六格图，只检查并展示六张透明预览」。已经有六格原图可以跳过生图。

| 下载与解压 | 选择照片与发送指令 |
| --- | --- |
| [![下载整个制作工具文件夹](media/guide/04.webp)](media/guide/04.webp) | [![选择一张能看清花纹的照片](media/guide/05.webp)](media/guide/05.webp) |

## 第二步 · 生成和检查动作

将自己的猫狗照片和下面的话一起发给有生图、本机文件和命令权限的助手。

> 请用 $pawpair-maker 把这张照片做成 3D 卡通桌宠。保留宠物的花色和耳形，先画六格图，检查爪子、耳尖和尾巴，再在本机封装。

也可以先把[六格提示词](../pawpair-maker/references/pet-prompt.txt)和宠物照片发给豆包等支持参考图的工具，保存完整原图。将它交给电脑上的助手，告诉它「用已有的六格图检查并封装，不要重新生图」。脚本默认只做检查，封装需加 `--pack`，详见[操作命令](../pawpair-maker/SKILL.md)。

| 六格原图的样子 | 输出文件与桌面示意 |
| --- | --- |
| [![保持三列两行，六个姿势不跨格](media/guide/06.webp)](media/guide/06.webp) | [![Mac 打开 MyPet.app，Windows 打开 MyPet.exe](media/guide/07.webp)](media/guide/07.webp) |

## 常见问题

| 遇到的情况 | 处理方法 |
| --- | --- |
| 只看到 1.png 到 6.png | 检查已完成。把同一张六格原图交给助手，要求在新目录执行封装。 |
| 提示输出目录已存在 | 给输出文件夹换个名字即可，保留旧文件。 |
| 图片被拒绝或带底色 | 用一张三列两行、宽高比 3∶2 的原图，建议 1536 × 1024。用纯亮绿色或真正的透明背景，别用教程截图。 |
| 动作里出现多余爪子、尾巴被切掉 | 让生图工具参考原照重新生成对应姿势。自动检查能发现空格和底色异常，不能判断四肢是否正确。 |
| 提示缺少编译工具 | Mac 需要 Xcode Command Line Tools 和 Swift。Windows 需要 .NET Framework 4.8、WPF 和 Windows PowerShell。 |
| 无法拖动或桌宠总是跑掉 | 在 Mac 顶栏爪印或 Windows 通知区菜单中关闭鼠标穿透或空闲跑酷。 |
