import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../../core/database/app_database.dart';
import '../../../services/ai_service.dart';
import '../../../services/cache_service.dart';
import '../../../services/media_service.dart';

class _AnalysisOptions {
  final bool updateTitle;
  final bool updateTags;
  final bool updateCefr;
  final bool updateScore;

  _AnalysisOptions(this.updateTitle, this.updateTags, this.updateCefr, this.updateScore);
}

class EditMediaDialog extends StatefulWidget {
  final Media media;
  final Map<String, dynamic>? initialResult;

  const EditMediaDialog({super.key, required this.media, this.initialResult});

  @override
  State<EditMediaDialog> createState() => _EditMediaDialogState();
}

class _EditMediaDialogState extends State<EditMediaDialog> {
  late TextEditingController titleController;
  late TextEditingController tagsController;
  late TextEditingController cefrController;
  late TextEditingController scoreController;

  Map<String, dynamic>? currentResult;
  bool _isAnalyzing = false;
  String _rawContent = '';

  @override
  void initState() {
    super.initState();
    currentResult = widget.initialResult;
    _initializeControllers();
  }

  void _initializeControllers() {
    final data = currentResult != null
        ? currentResult!['data'] as Map<String, dynamic>
        : <String, dynamic>{};
    _rawContent = currentResult != null ? currentResult!['raw'] as String : '';
    final isNewAnalysis = currentResult != null;

    titleController = TextEditingController(
      text: isNewAnalysis
          ? (data['title'] as String? ?? widget.media.title)
          : widget.media.title,
    );
    // ... rest unchanged but ensuring context for replace ...
    String initialTags = '';
    if (isNewAnalysis) {
      initialTags = (data['tags'] as List).join(', ');
    } else {
      initialTags = widget.media.tags ?? '';
    }
    tagsController = TextEditingController(text: initialTags);

    cefrController = TextEditingController(
      text: isNewAnalysis ? data['cefr'] : (widget.media.cefrLevel ?? ''),
    );
    scoreController = TextEditingController(
      text: isNewAnalysis
          ? data['score'].toString()
          : (widget.media.score?.toStringAsFixed(1) ?? ''),
    );
  }

  Future<_AnalysisOptions?> _showAnalysisOptionsDialog() {
    return showDialog<_AnalysisOptions>(
      context: context,
      builder: (context) {
        bool updateTitle = true;
        bool updateTags = true;
        bool updateCefr = true;
        bool updateScore = true;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('AI 分析选项'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   const Text('请选择让 AI 生成并覆盖的项目：'),
                   const SizedBox(height: 12),
                   CheckboxListTile(
                     title: const Text('标题 (Title)'),
                     value: updateTitle,
                     onChanged: (v) => setState(() => updateTitle = v!),
                   ),
                   CheckboxListTile(
                     title: const Text('标签 (Tags)'),
                     value: updateTags,
                     onChanged: (v) => setState(() => updateTags = v!),
                   ),
                   CheckboxListTile(
                     title: const Text('分级 (CEFR Level)'),
                     value: updateCefr,
                     onChanged: (v) => setState(() => updateCefr = v!),
                   ),
                   CheckboxListTile(
                     title: const Text('评分 (Difficulty)'),
                     value: updateScore,
                     onChanged: (v) => setState(() => updateScore = v!),
                   ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(
                    context, 
                    _AnalysisOptions(updateTitle, updateTags, updateCefr, updateScore)
                  ),
                  child: const Text('开始分析'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _performAnalysis() async {
    final options = await _showAnalysisOptionsDialog();
    if (options == null) return;

    setState(() => _isAnalyzing = true);

    try {
      String? srtContent = await CacheService.getCachedSrtContent(
        widget.media.subtitleUrl,
      );
      srtContent ??= await CacheService.cacheSrt(widget.media.subtitleUrl);

      if (srtContent == null) {
        if (mounted) EasyLoading.showError('无法获取字幕内容');
        return;
      }

      final result = await AIService().analyzeContent(srtContent);
      
      final filteredData = Map<String, dynamic>.from(result['data']);
      if (!options.updateTitle) filteredData.remove('title');
      if (!options.updateTags) filteredData.remove('tags');
      if (!options.updateCefr) filteredData.remove('cefr');
      if (!options.updateScore) filteredData.remove('score');

      final filteredResult = {
        'data': filteredData,
        'raw': result['raw']
      };

      if (mounted) {
        setState(() {
          currentResult = filteredResult;
          _updateControllersFromAnalysis(filteredResult);
        });
      }
    } catch (e) {
      if (mounted) EasyLoading.showError('分析失败: $e');
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  void _updateControllersFromAnalysis(Map<String, dynamic> result) {
    if (result['data'] == null) return;
    final data = result['data'] as Map<String, dynamic>;
    if (result.containsKey('raw')) {
        _rawContent = result['raw'].toString();
    }

    if (data.containsKey('title')) {
        titleController.text = data['title']?.toString() ?? titleController.text;
    }
    
    if (data.containsKey('tags')) {
        // Handle tags properly whether it's List or String
        if (data['tags'] is List) {
            tagsController.text = (data['tags'] as List).join(', ');
        } else if (data['tags'] is String) {
            tagsController.text = data['tags'];
        }
    }

    if (data.containsKey('cefr')) {
        cefrController.text = data['cefr']?.toString() ?? '';
    }
    
    if (data.containsKey('score')) {
        cefrController.text = data['cefr']?.toString() ?? '';
        scoreController.text = data['score']?.toString() ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(currentResult != null ? 'AI 分析结果确认' : '编辑视频信息')),
          if (_isAnalyzing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: '标题',
                suffixIcon: Icon(Icons.auto_awesome, size: 16),
              ),
              enabled: !_isAnalyzing,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tagsController,
              decoration: const InputDecoration(labelText: '标签 (逗号分隔)'),
              enabled: !_isAnalyzing,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cefrController,
              decoration: const InputDecoration(labelText: 'CEFR 难度 (A1-C2)'),
              enabled: !_isAnalyzing,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: scoreController,
              decoration: const InputDecoration(labelText: '难度评分 (0-10)'),
              keyboardType: TextInputType.number,
              enabled: !_isAnalyzing,
            ),
            const SizedBox(height: 16),

            if (_rawContent.isNotEmpty)
              ExpansionTile(
                title: const Text('查看 AI 原始输出', style: TextStyle(fontSize: 14)),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      _rawContent,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
                    ),
                  ),
                ],
              ),

            if (!_isAnalyzing)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: TextButton.icon(
                  onPressed: _performAnalysis,
                  icon: const Icon(Icons.refresh),
                  label: Text(currentResult != null ? '重新 AI 分析' : 'AI 分析'),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isAnalyzing ? null : () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _isAnalyzing
              ? null
              : () {
                  final newTitle = titleController.text;
                  final newTags = tagsController.text;
                  final newCefr = cefrController.text;
                  final newScore = double.tryParse(scoreController.text);

                  MediaService().updateMedia(
                    widget.media.copyWith(
                      title: newTitle,
                      tags: drift.Value(newTags),
                      cefrLevel: drift.Value(newCefr),
                      score: drift.Value(newScore),
                      isCategorized: true,
                    ),
                  );

                  Navigator.pop(context);
                  EasyLoading.showSuccess('已保存');
                },
          child: const Text('保存'),
        ),
      ],
    );
  }
}
