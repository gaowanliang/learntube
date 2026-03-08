import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:learntube/core/s3/s3_api.dart'; // Import
import '../../../core/provider/dictation_settings_provider.dart';
import '../../../core/provider/theme_provider.dart';
import '../../theme/theme.dart';
import 'package:learntube/services/sync_service.dart';
import 'package:learntube/services/media_service.dart';
import 'package:learntube/main.dart'; // For RestartWidget
import 's3_settings_screen.dart';
import '../../../services/ai_service.dart';
import '../../../services/cache_service.dart';

class SettingScreen extends ConsumerStatefulWidget {
  const SettingScreen({super.key});

  @override
  ConsumerState<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends ConsumerState<SettingScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  final _secureStorage = const FlutterSecureStorage(); // Added
  bool _hideApiKey = true;
  String _currentModel = AIService.supportedModels.first;
  static final Uri _nvidiaApiKeyUri =
      Uri.parse('https://build.nvidia.com/settings/api-keys');
  static final Uri _qqGroupUri = Uri.parse('https://qm.qq.com/q/1px181F4kw');

  bool _enableThinking = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final key = await AIService().getApiKey();
    final model = await AIService().getModel();
    final thinking = await AIService().isThinkingEnabled();
    if (mounted) {
      setState(() {
        if (key != null) _apiKeyController.text = key;
        _currentModel = model;
        _enableThinking = thinking;
      });
    }
  }

  Future<void> _saveThinkingSetting(bool value) async {
    await AIService().setThinkingEnabled(value);
    setState(() {
      _enableThinking = value;
    });
  }

  Future<void> _saveApiKey() async {
    await AIService().setApiKey(_apiKeyController.text.trim());
    if (mounted) {
      EasyLoading.showSuccess(
        '已保存',
        duration: const Duration(milliseconds: 1000),
        maskType: EasyLoadingMaskType.none,
      );
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _openNvidiaApiKeyPage() async {
    if (!await launchUrl(_nvidiaApiKeyUri, mode: LaunchMode.externalApplication)) {
      EasyLoading.showError('无法打开 NVIDIA API Key 页面');
    }
  }

  Future<void> _openQQGroup() async {
    if (!await launchUrl(_qqGroupUri, mode: LaunchMode.externalApplication)) {
      EasyLoading.showError('无法打开 QQ 群链接');
    }
  }

  void _resetProgress() async {
    try {
      await CacheService.clearProgress();
      EasyLoading.showSuccess(
        '进度已重置',
        duration: const Duration(milliseconds: 1500),
        maskType: EasyLoadingMaskType.none,
      );
    } catch (e) {
      EasyLoading.showError(
        '重置失败: $e',
        duration: const Duration(milliseconds: 1500),
        maskType: EasyLoadingMaskType.none,
      );
    }
  }

  void _clearAllCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除所有缓存文件吗？这将清除已下载的视频和字幕文件，但保留数据库记录。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        EasyLoading.show(status: '正在清除缓存...');
        await CacheService.clearAllCache();
        EasyLoading.showSuccess(
          '缓存已清除',
          duration: const Duration(milliseconds: 1500),
          maskType: EasyLoadingMaskType.none,
        );
      } catch (e) {
        EasyLoading.showError(
          '清除失败: $e',
          duration: const Duration(milliseconds: 1500),
          maskType: EasyLoadingMaskType.none,
        );
      }
    }
  }

  void _resetDatabase() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认清除数据库'),
        content: const Text('确定要清空所有数据库记录吗？包括所有视频记录、学习进度和单词本。此操作不可恢复！'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定清空'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        EasyLoading.show(status: '正在清空数据库...');
        await MediaService().clearAllData();
        EasyLoading.showSuccess(
          '数据库已清空',
          duration: const Duration(milliseconds: 1500),
          maskType: EasyLoadingMaskType.none,
        );
        // Refresh page or state if needed
      } catch (e) {
        EasyLoading.showError(
          '清空失败: $e',
          duration: const Duration(milliseconds: 1500),
          maskType: EasyLoadingMaskType.none,
        );
      }
    }
  }

  Future<String?> _initS3() async {
    final prefs = await SharedPreferences.getInstance();
    final endpoint = prefs.getString('s3_endpoint');
    final region = prefs.getString('s3_region');
    final accessKey = prefs.getString('s3_access_key');
    final bucket = prefs.getString('s3_bucket');
    final secretKey = await _secureStorage.read(key: 's3_secret_key');

    if (endpoint == null ||
        accessKey == null ||
        secretKey == null ||
        bucket == null) {
      EasyLoading.showError('请先在设置中配置 S3 信息');
      return null;
    }

    S3Api.init(
      endpoint: endpoint,
      region: region ?? 'auto',
      accessKeyId: accessKey,
      secretAccessKey: secretKey,
    );
    return bucket;
  }

  Future<void> _handleQuickUpload() async {
    final bucket = await _initS3();
    if (bucket == null) return;

    try {
      EasyLoading.show(status: '正在上传备份...');
      await SyncService().uploadToS3(bucket);
      EasyLoading.showSuccess('上传成功');
    } catch (e) {
      EasyLoading.showError('上传失败: $e');
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> _handleQuickDownload() async {
    final bucket = await _initS3();
    if (bucket == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认覆盖?'),
        content: const Text('这将使用云端备份覆盖本地所有数据，操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确定覆盖'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      EasyLoading.show(status: '正在下载备份...');
      await SyncService().pullFromS3(bucket);
      await MediaService().reinitializeDatabase();
      EasyLoading.showSuccess('恢复成功');
      if (mounted) RestartWidget.restartApp(context);
    } catch (e) {
      EasyLoading.showError('恢复失败: $e');
    } finally {
      EasyLoading.dismiss();
    }
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }

  String _getModelDisplayName(String id) {
    try {
      final model = AIService.allModels.firstWhere((m) => m.id == id);
      return '${model.company} - ${model.name}';
    } catch (_) {
      return id;
    }
  }

  void _showModelSelectionSheet() {
    final grouped = <String, List<AIModel>>{};
    for (var model in AIService.allModels) {
      grouped.putIfAbsent(model.company, () => []).add(model);
    }

    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Text(
                  "选择 AI 模型",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                ...grouped.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 8,
                        ),
                        child: Text(
                          entry.key,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Card(
                        elevation: 0,
                        color:
                            Theme.of(context).colorScheme.surfaceContainerLow,
                        margin: const EdgeInsets.only(bottom: 16),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children:
                              entry.value.map((model) {
                                return RadioListTile<String>(
                                  value: model.id,
                                  groupValue: _currentModel,
                                  onChanged: (val) async {
                                    if (val != null) {
                                      Navigator.pop(context);
                                      await AIService().setModel(val);
                                      setState(() {
                                        _currentModel = val;
                                      });
                                    }
                                  },
                                  title: Row(
                                    children: [
                                      Flexible(child: Text(model.name)),
                                      if (model.thinkingCapability !=
                                          ThinkingCapability.none) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: model.thinkingCapability ==
                                                    ThinkingCapability.native
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .secondaryContainer
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .tertiaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            model.thinkingCapability ==
                                                    ThinkingCapability.native
                                                ? "Native Thinking"
                                                : "Support Thinking",
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: model.thinkingCapability ==
                                                      ThinkingCapability.native
                                                  ? Theme.of(context)
                                                      .colorScheme
                                                      .onSecondaryContainer
                                                  : Theme.of(context)
                                                      .colorScheme
                                                      .onTertiaryContainer,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }).toList(),
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 32),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          // Added scroll view
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: const Icon(Icons.group),
                    title: const Text('QQ 交流群'),
                    subtitle: const Text('点击加入交流群'),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: _openQQGroup,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // 外观设置卡片
                Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '外观设置',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('主题模式'),
                          subtitle: Text(
                            _getThemeModeLabel(themeState.themeMode),
                            style: TextStyle(color: colorScheme.secondary),
                          ),
                          trailing: DropdownButtonHideUnderline(
                            child: DropdownButton<ThemeMode>(
                              value: themeState.themeMode,
                              onChanged: (ThemeMode? newValue) {
                                if (newValue != null) {
                                  ref.read(themeProvider.notifier).setThemeMode(newValue);
                                }
                              },
                              items: const [
                                DropdownMenuItem(
                                  value: ThemeMode.system,
                                  child: Text('跟随系统'),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.light,
                                  child: Text('浅色模式'),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.dark,
                                  child: Text('深色模式'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('主题色'),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: ColorSeed.values.map((seed) {
                                final isSelected = themeState.colorSeed == seed;
                                return GestureDetector(
                                  onTap: () {
                                    ref.read(themeProvider.notifier).setColorSeed(seed);
                                  },
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: seed.color,
                                      shape: BoxShape.circle,
                                      border: isSelected
                                          ? Border.all(
                                              width: 3,
                                              color: colorScheme.onSurface,
                                            )
                                          : null,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: isSelected
                                        ? Icon(Icons.check,
                                            color: seed.color.computeLuminance() > 0.5
                                                ? Colors.black
                                                : Colors.white,
                                            size: 16)
                                        : null,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // 学习设置卡片
                Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '学习设置',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),

                        Consumer(
                          builder: (context, ref, child) {
                            final settings = ref.watch(dictationSettingsProvider);
                            return Column(
                              children: [
                                SwitchListTile(
                                  title: const Text('宽屏显示上下文'),
                                  subtitle: const Text('在视频下方显示上一句和下一句字幕（仅宽屏）'),
                                  value: settings.showSubtitleContext,
                                  secondary: const Icon(Icons.subtitles),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  onChanged: (value) {
                                    ref
                                        .read(dictationSettingsProvider.notifier)
                                        .toggleSubtitleContext(value);
                                  },
                                ),
                                const Divider(),
                                ListTile(
                                  leading: const Icon(Icons.timer),
                                  title: const Text('播放缓冲时间'),
                                  subtitle: Text(
                                    '前后延长: ${settings.subtitleTimingOffsetMs} 毫秒',
                                  ),
                                ),
                                Slider(
                                  value:
                                      settings.subtitleTimingOffsetMs.toDouble(),
                                  min: 0,
                                  max: 2000,
                                  divisions: 20,
                                  label: '${settings.subtitleTimingOffsetMs} ms',
                                  onChanged: (value) {
                                    ref
                                        .read(dictationSettingsProvider.notifier)
                                        .setSubtitleTimingOffset(value.toInt());
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 8),

                        ListTile(
                          leading: const Icon(Icons.refresh),
                          title: const Text('重置学习进度'),
                          subtitle: const Text('清除当前学习进度，从头开始'),
                          onTap: _resetProgress,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // AI 设置卡片
                Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI 设置',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('选择模型'),
                          subtitle: Text(
                            _getModelDisplayName(_currentModel),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: _showModelSelectionSheet,
                        ),
                        Builder(
                          builder: (context) {
                            final model = AIService.allModels.firstWhere(
                              (m) => m.id == _currentModel,
                              orElse: () => AIService.allModels.first,
                            );

                            if (model.thinkingCapability ==
                                ThinkingCapability.optional) {
                              return Column(
                                children: [
                                  const SizedBox(height: 16),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('不使用思考功能'),
                                    subtitle: const Text('开启后将关闭可选模型的思考能力'),
                                    value: !_enableThinking,
                                    onChanged: (val) => _saveThinkingSetting(!val),
                                  ),
                                  const Divider(),
                                ],
                              );
                            }
                            return const SizedBox(height: 16);
                          },
                        ),
                        Text(
                          'NVIDIA API Key',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _apiKeyController,
                                obscureText: _hideApiKey,
                                decoration: InputDecoration(
                                  hintText: '输入您的 API Key',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _hideApiKey
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _hideApiKey = !_hideApiKey;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: _saveApiKey,
                              style: FilledButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child: const Text('保存'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '用于 AI 辅助相关功能',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: _openNvidiaApiKeyPage,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                          ),
                          child: Text(
                            '注册或登录后可访问 build.nvidia.com/settings/api-keys 生成 API Key 并填入上方输入框',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: colorScheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 数据同步卡片
                Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 0,
                          ),
                          leading: const Icon(Icons.cloud_sync, size: 28),
                          title: const Text(
                            '多端同步 (S3)',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: const Text('配置云存储以备份和恢复数据'),
                          trailing: IconButton(
                            icon: const Icon(Icons.settings),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const S3SettingsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _handleQuickUpload,
                                icon: const Icon(Icons.cloud_upload),
                                label: const Text('上传备份'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _handleQuickDownload,
                                icon: const Icon(Icons.cloud_download),
                                label: const Text('下载恢复'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.secondaryContainer,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 调试设置卡片
                Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '调试功能',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),

                        ListTile(
                          leading: const Icon(
                            Icons.delete_forever,
                            color: Colors.red,
                          ),
                          title: const Text('清除所有缓存'),
                          subtitle: const Text('删除下载的视频和字幕文件'),
                          onTap: _clearAllCache,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        
                        ListTile(
                          leading: const Icon(
                            Icons.storage_rounded,
                            color: Colors.red,
                          ),
                          title: const Text('清空数据库'),
                          subtitle: const Text('删除所有记录（视频、单词、进度）'),
                          onTap: _resetDatabase,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(
                  height: 32,
                ), // Spacer inside ScrollView causes error
                // 版本信息
                Center(
                  child: Text(
                    '视频听写 v0.0.1',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
