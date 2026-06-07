# 出差日历

出差日历是一款离线优先的个人差旅记录 App。它以日历为核心入口，帮助用户记录出差日期、城市、项目、差补金额和节假日避让规则，并通过年度统计、导入导出和本地备份能力辅助报销核对与差旅复盘。

## 功能特性

- 月视图日历：按日期查看出差记录，只展示当前月份。
- 单日记录：选择日期查看记录，长按日期快速编辑。
- 项目管理：配置项目城市、差补标准、项目周期，并按日期范围自动生成出差记录。
- 节假日避让：内置常见法定节假日，也支持自定义节假日范围。
- 年度统计：汇总出差天数、差补金额、参与项目、覆盖城市，以及城市和项目明细。
- 设置中心：支持默认差补、导入导出、本地备份与恢复。
- 本地优先：数据默认保存在本地，不依赖后端服务。

## 技术栈

- Flutter 3.x
- Dart
- Riverpod
- go_router
- table_calendar
- fl_chart
- Drift / SQLite schema
- csv、excel、file_picker、share_plus

## 快速开始

请先安装 Flutter SDK，并确保本机已配置 Android 开发环境。

```bash
flutter pub get
flutter run
```

如果需要构建 Android release APK：

```bash
flutter build apk --release
```

本仓库也提供了一个 Windows 辅助构建脚本，用于在项目路径包含非 ASCII 字符时将工程复制到临时英文路径后再构建：

```powershell
.\tool\build_release.ps1
```

构建产物会输出到 `dist/` 目录。

## 项目结构

```text
lib/
  app/              路由与应用入口配置
  data/             本地数据库 schema
  features/         日历、统计、项目、设置等页面
  models/           业务模型
  services/         导入导出服务
  state/            Riverpod 状态控制
  theme/            主题配置
  widgets/          通用组件
```

## 数据与隐私

应用采用本地优先设计，出差记录、项目配置、节假日规则和设置项默认保存在设备本地。导入导出、备份与恢复由用户手动触发。

请不要将本机生成的签名文件、密钥、`local.properties`、构建产物或个人备份文件提交到公开仓库。

## 开发说明

如需生成 Drift 相关代码，可在补齐数据库 Dart 声明后执行：

```bash
dart run build_runner build --delete-conflicting-outputs
```

常用检查命令：

```bash
dart format lib
flutter analyze
```

## 许可证

本项目当前未指定开源许可证。使用、分发或二次开发前，请先确认仓库所有者的授权方式。
