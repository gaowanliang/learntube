# learntube

基于 Flutter 的听写学习项目。

## 本地配置

本项目使用本地配置文件保存私有服务器地址，并通过 .gitignore 忽略该文件。

1. 新建本地配置文件：
   - 文件路径：`lib/app_config.local.dart`
2. 将你的私有地址填入其中（该文件不会被提交）。

示例内容：

```dart
class AppConfig {
	static const String baseMediaUrl = 'https://your-domain.example/d/vd/';
	static const String remoteDataUrl = 'https://your-domain.example/d/vd/all_videos.json';
	static const String defaultVideoUrl = 'https://your-domain.example/d/vd/test/test.mp4';
	static const String defaultSubtitleUrl = 'https://your-domain.example/d/vd/test/test.srt';
}
```

> 注意：`lib/app_config.local.dart` 已加入 .gitignore，开源时不会上传。

## 运行

```bash
flutter pub get
flutter run
```

## 目录结构（简要）

- `lib/app/screens/` UI 页面
- `lib/services/` 业务服务
- `lib/app_config.local.dart` 本地私有配置

## 常见问题

- 如果提示找不到 `app_config.local.dart`，请按上文创建该文件。
