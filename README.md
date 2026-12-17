# TrendHub · 热点选题聚合台（Flutter 客户端）

把多个平台的热榜/资讯源汇到一屏，看到值得写的点一下「加入选题」，再在选题库里按 `待写 → 写作中 → 已发布` 推进。面向自媒体创作者、运营和每天追热点的普通人。

**这一版是原生客户端**：Windows、macOS、Android、iOS 共用一套 Flutter 代码，不再依赖浏览器和 Node 服务；打开就是应用窗口，抓取、解析、缓存、存储全部在客户端内完成。

- 零云端依赖：热榜抓取直连各平台公开接口，选题库与设置只存在本机
- 纯 Dart 抓取（`dart:io HttpClient`），无第三方网络库；依赖只有 `path_provider`、`url_launcher`
- 源码仓库：<https://github.com/dongweiq/trend-hub> ，Windows / Android 构建产物见 [Releases](https://github.com/dongweiq/trend-hub/releases/latest)

## 下载

到 [Releases](https://github.com/dongweiq/trend-hub/releases/latest) 下载对应平台的产物：

| 平台 | 文件 | 使用方式 |
| --- | --- | --- |
| Windows x64 | `trend-hub-windows-x64-v0.2.2.zip` | 解压到任意目录，双击 `trend_hub.exe`，免安装 |
| Android | `app-release.apk` | 传到手机安装（需允许安装未知来源应用） |
| macOS / iOS | 暂无预编译包 | 工程已就绪，按下方「构建」在 Mac 上用 Xcode 编译签名 |

## 界面预览

| 桌面宽屏 | 桌面宽屏 · 选题库 |
| --- | --- |
| ![桌面热榜](tool/preview/desktop_hot.png) | ![桌面选题库](tool/preview/desktop_topics.png) |

| 手机 · 热榜 | 手机 · 选题库 |
| --- | --- |
| ![手机热榜](tool/preview/mobile_hot.png) | ![手机选题库](tool/preview/mobile_topics.png) |

「关于作者」弹窗（桌面端 / 手机端）：

| 桌面端 | 手机端 |
| --- | --- |
| ![关于作者·桌面](tool/preview/desktop_author.png) | ![关于作者·手机](tool/preview/mobile_author.png) |

## v0.2.2 功能

### 热榜
- 7 个来源并行抓取（头条热榜、B站热门、掘金、V2EX、IT之家、少数派、Hacker News），内存缓存 10 分钟，右上角「刷新热榜」强制重抓；失败自动重试一次
- 来源筛选胶囊（带条数；抓取失败的来源标黄点并可悬停看原因，顶部有失败提示条，不影响其余来源）
- 实时搜索：标题 / 作者 / 摘要 / 节点 / 来源名
- 卡片：来源排名徽标（前 3 名高亮）、来源与节点标签、发布时间、作者、热度、两行摘要；悬停描边变主题色
- 「加入选题」入选题库（同链接去重）、复制标题、打开原文（调用系统默认浏览器）
- 首次加载显示骨架屏；空状态 / 全部失败有对应提示与重试按钮；手机端支持下拉刷新

### 选题库
- 状态流转（待写 / 写作中 / 已发布）、按状态筛选并计数
- 每条可写选题角度备注，失焦自动保存
- 单条复制标题、打开原文、删除（有确认弹窗）
- 「复制全部标题」按当前筛选批量复制为编号清单（自动带上备注）
- 手机端底部导航带选题数量角标

### 作者宣传（让别人认识你、联系你）
- 宣传信息集中配置在 `lib/core/author.dart`：昵称、一句话介绍、自我介绍、主推链接（大按钮）、其他作品/站点列表、联系方式（邮箱/微信等，可一键复制）、可选二维码图片；没配的区块自动隐藏
- 三个展示入口：
  - 桌面端侧边栏左下角的作者卡片（头像 + 昵称 + 简介）→ 点击打开「关于作者」弹窗
  - 「外观与数据」弹窗顶部的高亮作者宣传卡 → 点击进入「关于作者」
  - 手机端右上角「外观与关于」里同样有这张宣传卡
- 「关于作者」弹窗：渐变头像、昵称、简介、自我介绍、主推链接大按钮（点击用系统浏览器打开）、其他站点卡片、联系方式（可复制）、可选二维码；链接只接受 http/https
- 当前展示的信息（均在 `lib/core/author.dart`）：
  - 昵称：北漂小码哥 · 独立开发者 · AI 工具与效率软件
  - 主推链接：个人网站 https://honghe.cool
  - 其他站点：AI 订阅站 https://shop.honghe.cool 、GitHub github.com/dongweiq 、DocVault 项目
  - 联系方式（可一键复制）：个人微信 `dongweiqqq`、微信公众号「北漂小码哥」、视频号「小码哥北漂」

### 外观与数据
- 6 套主题色：靛蓝、青碧、紫藤、玫瑰、琥珀、石墨，桌面端在左下角点圆点即换，手机端在右上角「外观与关于」里换，选择会持久化
- 响应式布局：宽度 ≥ 920 用左侧边栏 + 卡片网格（1~3 列自适应），以下切换为顶部标题 + 底部导航 + 单列卡片
- 「外观与关于」弹窗可查看 / 复制数据目录、数据来源与版本
- 数据存放位置：
  - Windows：`%APPDATA%\com.trendhub\trend_hub\`（`topics.json`、`settings.json`）
  - Android / iOS：应用私有支持目录
  - macOS：`~/Library/Application Support/com.trendhub.trendHub/`（由 path_provider 决定）
- 自绘应用图标：Windows `app_icon.ico`、Android 各密度 `ic_launcher.png`、iOS / macOS `AppIcon`（由 `tool/make_icon.py` 统一生成）

## 开发与运行

环境：Flutter 3.24.5 / Dart 3.5.4（已验证）。

```bash
git clone https://github.com/dongweiq/trend-hub.git
cd trend-hub
flutter pub get
flutter run -d windows          # 桌面调试运行
flutter run -d <安卓设备ID>      # 安卓真机 / 模拟器
```

### 构建

```bash
# Windows（本机已构建验证）
flutter build windows --release
# 产物：build\windows\x64\runner\Release\trend_hub.exe（整个 Release 目录一起分发）

# Android（本机已构建验证）
flutter build apk --release
# 产物：build\app\outputs\flutter-apk\app-release.apk
```

iOS / macOS 工程目录已经生成（`ios/`、`macos/`），但需要在装有 Xcode 的 Mac 上构建：

```bash
# macOS
flutter build macos --release      # 产物在 build/macos/Build/Products/Release/TrendHub.app

# iOS（真机需在 Xcode 打开 ios/Runner.xcworkspace 配置签名 Team）
flutter build ipa --release        # 或 flutter build ios --release
```

Windows 上无法编译 iOS / macOS 产物，这两个平台的签名、上架也未在本机验证。

### 测试

```bash
flutter analyze                                   # 静态分析，应为 0 issue
flutter test                                      # 24 项：解析器、抓取缓存/重试、存储、状态、作者宣传、桌面与手机界面
dart run tool/check_sources.dart                  # 真实网络冒烟：打印 7 个来源的条数/错误
flutter test tool/visual_snapshot_test.dart --update-goldens   # 重新生成 tool/preview 下的界面快照
```

## 数据源状态（2026-12-18 实测，真实网络）

| 来源 | 方式 | 状态 | 备注 |
| --- | --- | --- | --- |
| 头条热榜 | JSON | 50 条 | 去掉链接里的跟踪参数 |
| B站热门 | JSON | 30 条 | **只带 UA**，带 Referer / Accept-Language 会触发风控 code -352 |
| 掘金 | JSON | 50 条 | 带阅读量 |
| V2EX | JSON | 10 条 | 带回复数、节点 |
| IT之家 | RSS | 60 条 | |
| 少数派 | RSS | 10 条 | |
| Hacker News | RSS（hnrss.org） | 20 条 | 偶发 TLS 断连，失败自动重试一次 |
| 微博热搜 / 知乎热榜 | JSON | 未接入 | 需要登录态（403 / 401），后续考虑 RSSHub 或手动 cookie |

新增来源：在 `lib/core/sources.dart` 的 `kSources` 里加一项 `SourceDef`，RSS 直接挂 `parseRss`；JSON 在 `lib/core/parsers.dart` 写解析函数并返回 `ParsedItem` 列表。

## 目录结构

```
trend-hub-flutter/
├─ lib/
│  ├─ main.dart                 # 入口：读取本机设置/选题，后台刷新热榜，注入主题
│  ├─ core/
│  │  ├─ author.dart            # ★ 作者宣传信息配置（改这里更新联系方式与网站）
│  │  ├─ models.dart            # FeedItem / SourceResult / HotSnapshot / Topic / AppSettings
│  │  ├─ parsers.dart           # 纯函数解析器：RSS、头条、B站、掘金、V2EX
│  │  ├─ sources.dart           # 7 个来源定义（URL、请求头、解析方式）
│  │  ├─ feed_service.dart      # 并行抓取、缓存、重试、错误保留旧数据
│  │  └─ storage.dart           # 本机 JSON 存储（原子写入）
│  ├─ state/app_state.dart      # 应用状态（ChangeNotifier）：热榜、选题、设置
│  └─ ui/
│     ├─ theme.dart             # 6 套主题色 + 全局 ThemeData
│     ├─ widgets.dart           # Logo、胶囊、卡片容器、悬停标题、骨架屏等
│     ├─ shell.dart             # 响应式外壳：侧边栏 / 手机底栏
│     ├─ hot_view.dart          # 热榜页
│     ├─ topics_view.dart       # 选题库页
│     ├─ author_dialog.dart     # 关于作者弹窗（宣传卡、链接、联系方式）
│     ├─ dialogs.dart           # 主题色 / 关于与数据弹窗（含作者宣传卡）
│     └─ ui_util.dart           # 相对时间、复制、打开外链、轻提示
├─ test/                        # 单元测试 + 两种尺寸的界面测试
├─ tool/
│  ├─ check_sources.dart        # 真实网络冒烟
│  ├─ make_icon.py              # 各平台图标生成（Pillow）
│  ├─ visual_snapshot_test.dart # 视觉快照测试
│  └─ preview/                  # 界面快照与图标预览
├─ android/ ios/ macos/ windows/  # 各平台工程
└─ pubspec.yaml
```

## 路线图

- **v0.3 选题更省力**：多源同题聚类（同一热点折叠为一条，显示各平台排名）；关键词订阅高亮 + 桌面/系统通知；AI 摘要与 3 个选题角度（用户自填 API key，存本机）
- **v0.3 顺带**：分享/导出卡片（带作者署名与主页链接），让内容自带传播
- **v0.4 写稿衔接**：导出 Markdown / CSV、一键复制「标题 + 摘要 + 链接 + 备注」、定时后台抓取
- **更远**：系统托盘常驻、Windows 安装包（MSIX / Inno Setup）、接入微博知乎（RSSHub）、Flutter 版与网页版共用数据格式

## 与网页版（Node 零依赖实现）的关系

- 网页版是 Node 零依赖 + 原生前端，适合留在电脑上当 Web 版或参考实现；启动仍会开浏览器
- Flutter 客户端是主推版本：不打开浏览器、有独立窗口与图标、可装到手机；抓取逻辑与数据源和网页版一一对应（同样处理了 B站风控头、10 分钟缓存、失败重试、同链接去重）
- 两边数据各自独立：网页版存在其项目目录的 `data/topics.json`，客户端存在上表的本机应用数据目录
