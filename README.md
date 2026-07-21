# gotalk

GoTalk - A Flutter client application

## 项目描述

这是一个典型的 Flutter 跨平台应用项目，名为 **GoTalk**，定位为一款即时通讯/社交类应用（支持聊天、语言伙伴匹配、朋友圈等功能）。

---

## 目录结构

### 📁 根目录配置文件

| 文件 | 说明 |
|------|------|
| `pubspec.yaml` | Flutter 项目的核心配置文件，声明项目名 `gotalk`、SDK 版本约束 (≥3.12.0)、依赖包（`http`、`shared_preferences` 等）以及 Material Design 支持 |
| `analysis_options.yaml` | Dart 静态分析规则配置 |
| `README.md` | 项目说明文档 |
| `gotalk.iml` | IntelliJ IDEA 的项目模块文件 |

### 📁 `lib/` — 核心代码目录

这是所有 Dart 源码所在位置，采用了清晰的分层结构：

| 路径 | 说明 |
|------|------|
| `lib/main.dart` | **应用入口**。定义 `GoTalkApp` 根组件，配置 Material 3 主题（紫色调 `#7B61FF`），以 `SplashShell` 作为首页 |
| **`lib/pages/`** | 页面/视图层，每个文件对应一个界面 |
| `lib/pages/splash_page.dart` | 启动/闪屏页 |
| `lib/pages/register_page.dart` | 注册/登录页 |
| `lib/pages/rooms_page.dart` | 语言交流房间列表 |
| `lib/pages/language_partner_page.dart` | 语言伙伴匹配 |
| `lib/pages/moments_page.dart` | 朋友圈/动态 |
| `lib/pages/messages_page.dart` | 消息列表 |
| `lib/pages/contacts_page.dart` | 通讯录 |
| `lib/pages/chat_page.dart` | 聊天对话页 |
| `lib/pages/profile_page.dart` | 个人中心 |
| **`lib/models/`** | 数据模型层 |
| `lib/models/chat_message.dart` | 聊天消息模型（id、文本、是否自己、时间、头像） |
| `lib/models/contact_item.dart` | 联系人模型 |
| `lib/models/feed_post.dart` | 朋友圈动态模型 |
| `lib/models/message_item.dart` | 消息会话项模型 |
| `lib/models/partner_user.dart` | 语言伙伴模型 |
| `lib/models/room_item.dart` | 聊天室模型 |
| `lib/models/user_info.dart` | 用户信息模型 |
| **`lib/services/`** | 服务/网络层 |
| `lib/services/api_service.dart` | API 通信服务（单例模式），封装 HTTP 请求，目前已实现 `login` 接口，通过手机号或邮箱 + 密码调用后端 |
| `lib/services/auth_service.dart` | 认证服务（登录状态管理、Token 持久化等） |

### 📁 `android/` — Android 平台目录

| 路径 | 说明 |
|------|------|
| `android/app/src/main/` | Android 主源码（Kotlin/Java），包含 `MainActivity`、`AndroidManifest.xml` 等 |
| `android/app/build.gradle.kts` | Android 应用构建配置（Kotlin DSL） |
| `android/build.gradle.kts` | 项目级构建配置 |
| `android/gradle/` | Gradle Wrapper，锁定 Gradle 版本 |
| `android/settings.gradle.kts` | 模块设置 |

### 📁 `ios/` — iOS 平台目录

| 路径 | 说明 |
|------|------|
| `ios/Runner/` | iOS 应用主体：`AppDelegate.swift`、`Info.plist`、Assets、Storyboard 等 |
| `ios/Runner.xcworkspace/` | Xcode 工作空间（包含 Pods 管理等） |
| `ios/Flutter/` | Flutter 引擎相关配置文件 |

### 📁 `macos/` — macOS 桌面平台目录

| 路径 | 说明 |
|------|------|
| `macos/Runner/` | macOS 应用入口（`AppDelegate.swift`、`MainFlutterWindow.swift`） |
| `macos/Runner.xcodeproj/` | Xcode 项目文件 |
| `macos/RunnerTests/` | macOS 单元测试 |

### 📁 `web/` — Web 平台目录

| 路径 | 说明 |
|------|------|
| `web/index.html` | Web 入口 HTML |
| `web/manifest.json` | PWA 清单文件 |

### 📁 `test/` — 测试目录

| 路径 | 说明 |
|------|------|
| `test/widget_test.dart` | Flutter Widget 单元测试 |

### 📁 `build/` — 构建产物

| 路径 | 说明 |
|------|------|
| `build/app/` | Android 编译中间产物、生成的资源（APK、JNI 库等） |
| `build/flutter_assets/` | Flutter 资源打包产物（字体、图片、shader 等） |
| `build/shared_preferences_android/` | `shared_preferences` 插件的编译产物 |

> ⚠️ `build/` 目录由 Flutter 构建工具自动生成，**不应手动修改或提交到 Git**。

---

## 架构总结

```mermaid
graph TD
    A[lib/main.dart<br/>应用入口] --> B[pages/<br/>页面层 8 个页面]
    B --> C[services/<br/>服务层<br/>api_service / auth_service]
    B --> D[models/<br/>数据模型层 6 个模型]
    C --> D
```

这是一个**功能导向**的 Flutter 项目，按页面-模型-服务三层组织，结构清晰、易于扩展。当前处于早期开发阶段，后端 API 连接的是本地 `localhost:8080`，登录、聊天、伙伴匹配、朋友圈等核心社交功能已搭建好页面骨架。