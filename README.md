# 出差日历

一个面向日常差旅管理的 Flutter App：以日历为核心入口，管理出差日期、城市、项目、差补金额、加班状态和节假日避让，并提供统计、导入导出和备份恢复页面。

## 技术栈

- Flutter 3.x + Dart
- Riverpod 状态管理
- go_router 路由
- table_calendar 日历
- fl_chart 图表
- Drift + SQLite schema 预置
- CSV/JSON 导入导出服务，Excel/file_picker/share_plus 依赖已接入

## 运行

当前电脑已配置 Flutter SDK：

- Flutter: `C:\Users\hhui\development\flutter`
- Android SDK: `C:\Users\hhui\AppData\Local\Android\Sdk`
- JDK: `C:\Program Files\Android\Android Studio\jbr`

新开终端或重启 Android Studio 后，可直接执行：

```powershell
flutter pub get
flutter run
```

Windows 下项目路径含中文时，Flutter AOT release 构建可能读取乱码路径。已提供一键打包脚本，会复制到英文临时目录构建并把 APK 拷回 `dist`：

```powershell
.\tool\build_release.ps1
```

如需生成 Drift 类型安全数据库代码，可在补齐数据库 Dart 声明后执行：

```powershell
dart run build_runner build --delete-conflicting-outputs
```

Android Studio 打开本目录后，会识别 `pubspec.yaml` 和 `android/` 工程壳。若提示 Flutter SDK 未配置，请在 Android Studio 的 Flutter 设置里选择本机 Flutter SDK 路径。

## 已实现页面

- 启动/引导页
- 月视图/周视图出差日历
- 新增/编辑出差记录底部表单
- 日期详情页
- 统计总览、城市统计、项目统计、加班统计
- 项目管理与按项目批量生成
- 设置与个人中心
- 节假日设置
- 导入导出
- 备份与恢复
