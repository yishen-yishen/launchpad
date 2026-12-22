# LaunchDock

[English](README.en.md) | 简体中文

**让常用应用，触手可及。**

LaunchDock 是一款原生 macOS 应用启动器。用熟悉的图标网格浏览应用，输入名称快速搜索，直接拖拽整理自己的常用工具。

[运行截图](#运行截图) · [介绍视频](#介绍视频) · [安装](#安装) · [开发与构建](#开发与构建)

## 主要功能

- **快速打开**：通过 Dock、菜单栏、快捷键或触发角唤起启动器。
- **即时搜索**：输入应用名称，快速找到并启动应用。
- **自由整理**：拖动图标调整顺序，叠放应用创建文件夹；打开文件夹后点击标题即可改名。
- **轻松移出文件夹**：拖到文件夹外停留约 300ms，自动回到主页面，继续拖动并选择放置位置。
- **整页翻页**：支持滚轮、触控板、空白区域横向拖动及底部分页圆点。
- **融入桌面**：自动读取系统壁纸并模糊；支持调整图标大小、隐藏 Dock 或菜单栏图标，以及登录时启动。
- **布局随你保存**：自动保存排列，支持布局导入、导出与撤销最近整理。

## 运行截图

**应用主页面**：常用应用集中展示，点击图标或名称即可启动。背景支持读取系统壁纸并模糊。

![LaunchDock 主页面，展示 Safari、App Store 等应用](media/screenshots/launcher.png)

| 按名称搜索 | 用文件夹归类 |
| --- | --- |
| ![输入 Safari 后筛选出 Safari 应用](media/screenshots/search.png) | ![打开日常工具文件夹，展示日历、备忘录与提醒事项](media/screenshots/folder.png) |
| 输入名称即可缩小范围，例如搜索 `Safari`。 | 将应用拖到一起创建文件夹；打开后点击顶部名称可改名，点击外部空白处关闭。 |

以上为当前原生界面的实际运行截图，使用独立演示排列和专用背景，不包含个人桌面或私人窗口。

## 介绍视频

点击封面打开此前制作的介绍视频，了解搜索、启动和拖拽整理：

[![观看 LaunchDock 介绍视频](media/screenshots/promo-preview.png)](media/LaunchDock-Promo-1080p.mp4)

[观看或下载视频（MP4，28 秒，1920×1080，中文字幕）](media/LaunchDock-Promo-1080p.mp4)。视频展示早期版本，当前交互细节以本页说明和运行截图为准。

## 安装

要求 **macOS 26.0 或更高版本**。通用安装包支持 Apple Silicon 和受该系统支持的 Intel Mac，无需安装 Xcode、Homebrew 或其他依赖。

1. 在 [Releases](https://github.com/yishen-yishen/launchpad/releases) 查看安装包，下载 `LaunchDock-0.0.1-beta-universal.dmg`。
2. 退出正在运行的旧版 LaunchDock，打开 DMG，将 **LaunchDock** 拖入 **Applications（应用程序）**。
3. 弹出磁盘镜像，从“应用程序”打开 LaunchDock。

当前版本为 **0.0.1-beta**，使用本地 ad-hoc 签名，尚未通过 Apple 公证。首次打开若被 macOS 阻止，请在确认下载来源可信后，按“系统设置 → 隐私与安全性”中的提示允许打开。不需要关闭系统安全保护。

## 开始使用

| 操作 | 使用方式 |
| --- | --- |
| 打开 / 关闭启动器 | 点击 Dock / 菜单栏图标，或使用自行设置的快捷键 |
| 设置触发角 | 在“设置 → 通用”选择一个角；移入角落即可切换显示 / 隐藏 |
| 启动应用 | 点击应用图标或名称；也可以先输入名称搜索 |
| 整理应用 | 直接拖动图标；拖到另一个应用上松手可创建文件夹 |
| 关闭文件夹 | 点击文件夹外的空白处，或按 `Esc` |
| 打开设置 | 点击搜索框右侧按钮，或在空白处右键选择“设置…” |
| 在访达中定位 | 右键点击应用，选择“在访达中显示” |

快捷键默认未设置，可在“设置 → 通用”录制组合键，也可点击“移除”取消注册。搜索时按 `Esc` 会先清空搜索。应用安装或卸载后，可在“设置 → 应用”中重新扫描。若同时隐藏 Dock 与菜单栏图标，请保留可用的快捷键或触发角入口。

## 隐私与数据

LaunchDock 无需账号，不包含联网服务或遥测。应用扫描、搜索、布局和图标缓存均在本机处理；读取壁纸不申请屏幕录制权限。

替换 `.app` 升级不会删除已有布局。卸载时退出 LaunchDock，再将应用移到废纸篓；个人布局仍保留在 `~/Library/Application Support/app.launchdock.LaunchDock/`。导出的布局可能包含本机应用信息，分享前请自行检查。

## 反馈与联系

遇到问题或有功能建议，欢迎在 [Issues](https://github.com/yishen-yishen/launchpad/issues) 中反馈，请附上 macOS 版本和复现步骤，避免上传个人布局、日志或包含隐私的截图。

作者：[yishen@mdashen.com](mailto:yishen@mdashen.com)

## 开发与构建

LaunchDock 使用 **Swift 6、SwiftUI 和 AppKit**，最低部署目标为 macOS 26.0，无外部包依赖。开发需要安装 Xcode 的 Mac，可直接打开 `LaunchDock.xcodeproj` 并选择共享的 `LaunchDock` scheme。

- `Sources/LaunchDockCore/`：布局引擎、应用扫描、搜索与版本化持久化。
- `Sources/LaunchDock/`：原生界面、系统集成和应用启动。
- `Tests/` 与 `NativeChecks/`：核心单元测试及原生交互检查。

```sh
# 构建并运行本地开发版
sh scripts/build-dev.sh
open build/Development/LaunchDock.app

# 运行核心测试
swift test
swift run CoreChecks

# 构建通用 App、DMG 和 ZIP
sh scripts/package-release.sh
```

安装产物输出到 `dist/`，不需要提交到源码仓库，可作为 GitHub Release 附件发布。完整原生回归命令、测试窗口说明及构建细节见 [Development](docs/Development.md)；公开源码前的历史检查见 [Publishing](docs/Publishing.md)。
