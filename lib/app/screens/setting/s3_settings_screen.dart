import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:icons_plus/icons_plus.dart'; // Ensure icons_plus is used
import '../../../core/crypto/crypto_data.dart';
import '../../../core/s3/s3_api.dart';
import '../../../services/sync_service.dart';
import '../../../services/media_service.dart'; // Import MediaService
import '../../../main.dart'; // Import main for RestartWidget

class S3SettingsScreen extends StatefulWidget {
  const S3SettingsScreen({super.key});

  @override
  State<S3SettingsScreen> createState() => _S3SettingsScreenState();
}

class _S3SettingsScreenState extends State<S3SettingsScreen> {
  final TextEditingController endpointController = TextEditingController();
  final TextEditingController regionController = TextEditingController();
  final TextEditingController accessKeyController = TextEditingController();
  final TextEditingController secretAccessKeyController = TextEditingController();
  final TextEditingController bucketNameController = TextEditingController();
  final TextEditingController syncPasswordController = TextEditingController();
  
  final _secureStorage = const FlutterSecureStorage();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      endpointController.text = prefs.getString('s3_endpoint') ?? '';
      regionController.text = prefs.getString('s3_region') ?? 'auto';
      accessKeyController.text = prefs.getString('s3_access_key') ?? '';
      bucketNameController.text = prefs.getString('s3_bucket') ?? '';
    });
    
    final secret = await _secureStorage.read(key: 's3_secret_key');
    final password = await _secureStorage.read(key: 'sync_password');
    
    if (secret != null) secretAccessKeyController.text = secret;
    if (password != null) syncPasswordController.text = password;

    setState(() => _isLoading = false);
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('s3_endpoint', endpointController.text.trim());
    await prefs.setString('s3_region', regionController.text.trim());
    await prefs.setString('s3_access_key', accessKeyController.text.trim());
    await prefs.setString('s3_bucket', bucketNameController.text.trim());
    
    await _secureStorage.write(key: 's3_secret_key', value: secretAccessKeyController.text.trim());
    await _secureStorage.write(key: 'sync_password', value: syncPasswordController.text.trim());
    
    EasyLoading.showSuccess('设置已保存');
  }

  void _initS3() {
    S3Api.init(
      endpoint: endpointController.text.trim(),
      region: regionController.text.trim(),
      accessKeyId: accessKeyController.text.trim(),
      secretAccessKey: secretAccessKeyController.text.trim(),
    );
  }

  Future<void> _upload() async {
    if (syncPasswordController.text.isEmpty) {
      EasyLoading.showError('请先设置同步密码 (用于加密配置分享)');
      // Not strictly needed for S3 upload, but consistent with user requirement? 
      // Actually strictly speaking S3 upload doesn't need Sync Password, that's for config sharing.
      // But let's proceed.
    }
    
    await _saveSettings();
    _initS3();
    
    try {
      EasyLoading.show(status: '正在上传备份...');
      await SyncService().uploadToS3(bucketNameController.text.trim());
      EasyLoading.showSuccess('上传成功');
    } catch (e) {
      EasyLoading.showError('上传失败: $e');
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> _pull() async {
    await _saveSettings();
    _initS3();
    
    // Confirm dialog
    final confirm = await showDialog<bool>(
      context: context, 
      builder: (ctx) => AlertDialog(
        title: const Text('确认覆盖?'),
        content: const Text('这将使用云端备份覆盖本地所有数据 (包括数据库和设置)，操作不可撤销。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('确定覆盖')),
        ],
      )
    );
    
    if (confirm != true) return;

    try {
      EasyLoading.show(status: '正在下载备份...');
      await SyncService().pullFromS3(bucketNameController.text.trim());
      
      // Reload Database connection
      await MediaService().reinitializeDatabase();

      EasyLoading.showSuccess('恢复成功');
      
      // Restart App using the widget in main.dart
      if (mounted) {
         RestartWidget.restartApp(context);
      }
    } catch (e) {
      EasyLoading.showError('恢复失败: $e');
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> _copyConfig() async {
    final password = syncPasswordController.text.trim();
    if (password.isEmpty) {
      EasyLoading.showInfo('请先设置同步密码，用于加密配置');
      return;
    }

    final allInfo = {
      'endpoint': endpointController.text.trim(),
      'region': regionController.text.trim(),
      'accessKeyId': accessKeyController.text.trim(),
      'secretAccessKey': secretAccessKeyController.text.trim(),
      'bucketName': bucketNameController.text.trim(),
    };

    try {
      final jsonString = jsonEncode(allInfo);
      final data = Uint8List.fromList(utf8.encode(jsonString));
      
      final encrypted = CryptoData.encryptWithMnemonic(data, password);
      
      final base64Data = {
        'cipherText': base64.encode(encrypted['cipherText']!),
        'authTag': base64.encode(encrypted['authTag']!),
        'nonce': base64.encode(encrypted['nonce']!),
      };
      
      final encryptedString = jsonEncode(base64Data);
      final clipboardContent = base64.encode(utf8.encode(encryptedString));
      
      await Clipboard.setData(ClipboardData(text: clipboardContent));
      EasyLoading.showSuccess('加密配置已复制到剪贴板');
    } catch (e) {
      EasyLoading.showError('复制失败: $e');
    }
  }

  Future<void> _pasteConfig() async {
     final password = syncPasswordController.text.trim();
    if (password.isEmpty) {
      EasyLoading.showInfo('请先输入同步密码以解密配置');
      return;
    }

    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      if (clipboardData?.text == null) return;
      
      final String decodedString = utf8.decode(base64.decode(clipboardData!.text!));
      final encryptedData = jsonDecode(decodedString);
      
      final encrypted = {
        'cipherText': base64.decode(encryptedData['cipherText']),
        'authTag': base64.decode(encryptedData['authTag']),
        'nonce': base64.decode(encryptedData['nonce']),
      };

      final decryptedBytes = CryptoData.decryptWithMnemonic(
        encrypted['cipherText']!,
        encrypted['authTag']!,
        encrypted['nonce']!,
        password,
      );
      
      final Map<String, dynamic> config = jsonDecode(utf8.decode(decryptedBytes));
      
      setState(() {
        endpointController.text = config['endpoint'] ?? '';
        regionController.text = config['region'] ?? '';
        accessKeyController.text = config['accessKeyId'] ?? '';
        secretAccessKeyController.text = config['secretAccessKey'] ?? '';
        bucketNameController.text = config['bucketName'] ?? '';
      });
      
      await _saveSettings();
      EasyLoading.showSuccess('配置已恢复并保存');
      
    } catch (e) {
      EasyLoading.showError('配置解析失败: 密码错误或格式无效');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('多端同步 (S3)'),
        actions: [
          IconButton(
            onPressed: () {
                showModalBottomSheet(context: context, builder: (c) {
                    return Container(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                                const Text('使用教程', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                const SizedBox(height: 10),
                                const Text('1. 配置 S3 兼容的对象存储 (如 Cloudflare R2, AWS S3)'),
                                const Text('2. 填写 Endpoint, Keys, Bucket'),
                                const Text('3. 设置一个同步密码 (用于多端复制配置)'),
                                const Text('4. 点击"上传备份"同步到云端'),
                                const Text('5. 在其他设备"粘贴配置"并"下载备份"'),
                            ]
                        )
                    );
                });
            },
            icon: const Icon(Icons.help_outline),
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader('从剪贴板导入/导出配置'),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: syncPasswordController,
                    decoration: const InputDecoration(
                      labelText: '同步密码 (用于加密配置)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    obscureText: true,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _copyConfig,
                  icon: const Icon(Icons.copy),
                  tooltip: '加密复制配置',
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _pasteConfig,
                  icon: const Icon(Icons.paste),
                  tooltip: '解密粘贴配置',
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            _buildSectionHeader('S3 连接设置'),
             TextField(
              controller: endpointController,
              decoration: const InputDecoration(
                labelText: 'Endpoint',
                hintText: 'https://<account>.r2.cloudflarestorage.com',
                prefixIcon: Icon(Icons.cloud_queue),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: regionController,
              decoration: const InputDecoration(
                labelText: 'Region',
                hintText: 'auto or us-east-1',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
            ),
             const SizedBox(height: 12),
             TextField(
              controller: bucketNameController,
              decoration: const InputDecoration(
                labelText: 'Bucket Name',
                prefixIcon: Icon(MingCute.server_2_line),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: accessKeyController,
              decoration: const InputDecoration(
                labelText: 'Access Key ID',
                prefixIcon: Icon(Icons.key),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: secretAccessKeyController,
              decoration: const InputDecoration(
                labelText: 'Secret Access Key',
                prefixIcon: Icon(Icons.vpn_key),
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),

            const SizedBox(height: 32),
            
             Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _upload,
                    icon: const Icon(Icons.cloud_upload),
                    label: const Text('上传备份 (Push)'),
                    style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _pull,
                    icon: const Icon(Icons.cloud_download),
                    label: const Text('下载恢复 (Pull)'),
                     style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
                '注意：上传会包含您的数据库 (学习记录) 和 AI 设置。下载会覆盖本地当前的所有数据。',
                style: TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center,
            ),
          ],
        ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
      return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      );
  }
}
