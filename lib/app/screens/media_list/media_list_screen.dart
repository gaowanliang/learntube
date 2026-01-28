import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:drift/drift.dart' as drift;
import 'package:cached_network_image/cached_network_image.dart'; // Import
import '../../../core/database/app_database.dart';
import '../../../services/media_service.dart';
import '../../../services/ai_service.dart';
import '../../../services/cache_service.dart';
import '../../../services/remote_media_service.dart';
import '../../../core/utils/responsive.dart';
import 'media_list_screen_dialog.dart';

class _AnalysisOptions {
  final bool updateTitle;
  final bool updateTags;
  final bool updateCefr;
  final bool updateScore;

  _AnalysisOptions(this.updateTitle, this.updateTags, this.updateCefr, this.updateScore);
}

class MediaListScreen extends StatefulWidget {
  const MediaListScreen({super.key});

  @override
  State<MediaListScreen> createState() => _MediaListScreenState();
}

class _MediaListScreenState extends State<MediaListScreen> {
  late Future<Map<String, List<RemoteVideo>>> _remoteVideosFuture;
  int _mobileTabIndex = 0; // 0: Library, 1: Explore
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    MediaService().ensureDefaultMedia();
    _remoteVideosFuture = RemoteMediaService().fetchVideos();
    _pageController = PageController(initialPage: _mobileTabIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _analyzeMedia(BuildContext context, Media media) async {
    try {
      // 1. Ask user what to analyze
      final options = await _showAnalysisOptionsDialog(context);
      if (options == null) return; // Cancelled

      EasyLoading.show(status: '正在获取字幕...');
      
      String? srtContent = await CacheService.getCachedSrtContent(media.subtitleUrl);
      if (srtContent == null) {
        EasyLoading.show(status: '下载字幕中...');
        srtContent = await CacheService.cacheSrt(media.subtitleUrl);
      }

      if (srtContent == null) {
        EasyLoading.showError('无法获取字幕内容');
        return;
      }

      EasyLoading.show(status: 'AI 正在分析...');
      final result = await AIService().analyzeContent(srtContent);
      
      // Filter result based on options
      final filteredData = Map<String, dynamic>.from(result['data']);
      if (!options.updateTitle) filteredData.remove('title');
      if (!options.updateTags) filteredData.remove('tags');
      if (!options.updateCefr) filteredData.remove('cefr');
      if (!options.updateScore) filteredData.remove('score');

      final filteredResult = {
        'data': filteredData,
        'raw': result['raw']
      };

      EasyLoading.dismiss();

      if (!mounted) return;
      _showEditDialog(context, media, result: filteredResult);

    } catch (e) {
      EasyLoading.showError('分析失败: $e');
    }
  }

  Future<_AnalysisOptions?> _showAnalysisOptionsDialog(BuildContext context) {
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

  void _showAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final videoUrlController = TextEditingController();
    final subtitleUrlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加视频'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: '标题 (可选)',
                  hintText: '留空可稍后由 AI 生成',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: videoUrlController,
                decoration: const InputDecoration(labelText: '视频链接 (URL)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subtitleUrlController,
                decoration: const InputDecoration(labelText: '字幕链接 (SRT/VTT URL)'),
              ),
              const SizedBox(height: 8),
              Text(
                '提示：支持直链或本地文件路径',
                style: Theme.of(context).textTheme.bodySmall,
              )
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              if (videoUrlController.text.isEmpty || subtitleUrlController.text.isEmpty) {
                EasyLoading.showError('请填写视频和字幕链接');
                return;
              }
              
              final title = titleController.text.isEmpty 
                  ? '未命名视频 (${DateTime.now().minute}:${DateTime.now().second})' 
                  : titleController.text;

              await MediaService().addMedia(
                title: title,
                videoUrl: videoUrlController.text,
                subtitleUrl: subtitleUrlController.text,
              );
              
              if(context.mounted) Navigator.pop(context);
              EasyLoading.showSuccess('添加成功');
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Media media, {Map<String, dynamic>? result}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditMediaDialog(media: media, initialResult: result),
    );
  }

  Future<void> _playRemoteVideo(RemoteVideo remoteVideo) async {
    final videoUrl = remoteVideo.videoUrl;
    final subtitleUrl = remoteVideo.subtitleUrl;

    if (videoUrl == null) {
      EasyLoading.showError('视频文件缺失');
      return;
    }

    try {
      EasyLoading.show(status: '准备播放...');
      
      // Attempt to cache subtitle first for dictation
      if (subtitleUrl != null) {
        String? srtContent = await CacheService.getCachedSrtContent(subtitleUrl);
        if (srtContent == null) {
           EasyLoading.show(status: '下载字幕中...');
           try {
             await CacheService.cacheSrt(subtitleUrl);
           } catch (e) {
             print('Subtitle download failed: $e');
           }
        }
      }

      // Check if already in DB
      Media? existing = await MediaService().getMediaByUrl(videoUrl);
      
      if (existing == null) {
        // Add to DB
        await MediaService().addMedia(
          title: remoteVideo.title,
          videoUrl: videoUrl,
          subtitleUrl: subtitleUrl ?? '',
          tags: remoteVideo.cefrLevel,
          cefrLevel: remoteVideo.cefrLevel,
          durationMs: remoteVideo.duration * 1000,
          isCategorized: true,
          score: 0,
        );
        // Fetch again to get the ID
        existing = await MediaService().getMediaByUrl(videoUrl);
      }
      
      EasyLoading.dismiss();
      if (existing != null) {
        MediaService().playMedia(existing);
      }
    } catch (e) {
      EasyLoading.dismiss();
      EasyLoading.showError('播放失败: $e');
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _remoteVideosFuture = RemoteMediaService().fetchVideos(forceRefresh: true);
    });
    await _remoteVideosFuture;
  }

  @override
  Widget build(BuildContext context) {
    bool isWide = !Responsive.isMobile(context);
    
    // Desktop / Tablet Layout (Side-by-Side Split)
    if (isWide) {
      return Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddDialog(context),
          child: const Icon(Icons.add),
        ),
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Local Library (Fixed Width or Flex)
              Expanded(
                flex: 4,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                         children: [
                           Text(
                             '我的媒体库', 
                             style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)
                           ),
                           const Spacer(),
                           IconButton(
                             onPressed: () => _refresh(),
                             icon: const Icon(Icons.refresh),
                             tooltip: '刷新',
                           ),
                         ]
                      ),
                    ),
                    Expanded(
                      child: StreamBuilder<List<Media>>(
                        stream: MediaService().watchAllMedias(),
                        builder: (context, snapshot) {
                          final medias = snapshot.data ?? [];
                          if (medias.isEmpty) {
                            return const Center(child: Text("暂无本地媒体"));
                          }
                          return GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 400,
                              mainAxisExtent: 220, // Taller for better desktop look
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: medias.length,
                            itemBuilder: (context, index) {
                              return _buildLocalMediaCard(context, medias[index], isGrid: true);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              const VerticalDivider(width: 1),
              
              // Right: Explore / Remote Library
              Expanded(
                flex: 3,
                child: Column(
                   children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                             '发现', 
                             style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)
                           ),
                        ),
                      ),
                      Expanded(
                        child: FutureBuilder<Map<String, List<RemoteVideo>>>(
                          future: _remoteVideosFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            if (snapshot.hasError) {
                              return Center(child: Text('加载失败: ${snapshot.error}'));
                            }
          
                            final categories = snapshot.data ?? {};
                            final sortedKeys = categories.keys.toList()..sort();
          
                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              itemCount: sortedKeys.length,
                              itemBuilder: (context, index) {
                                final key = sortedKeys[index];
                                final videos = categories[key]!;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                                      child: Text(
                                        key, 
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    ...videos.map((v) => _buildMobileRemoteVideoItem(context, v)),
                                    const SizedBox(height: 16),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ),
                   ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Mobile Layout (Tabbed with Top TabBar)
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('LearnTube', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
            IconButton(
              onPressed: () => _refresh(),
              icon: const Icon(Icons.refresh),
            ),
            IconButton(onPressed: () {}, icon: const Icon(Icons.settings)),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: '我的媒体库'),
              Tab(text: '发现'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddDialog(context),
          child: const Icon(Icons.add),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Local Library
            RefreshIndicator(
              onRefresh: () async { /* Local updates automatically via Stream */ },
              child: CustomScrollView(
                slivers: [
                   const SliverToBoxAdapter(child: SizedBox(height: 12)),
                   _buildLocalLibrarySliver(context, false),
                   const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                ],
              ),
            ),
            // Tab 2: Remote Library (Vertical List for Mobile)
            RefreshIndicator(
              onRefresh: _refresh,
              child: _buildMobileRemoteList(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileRemoteList(BuildContext context) {
    return FutureBuilder<Map<String, List<RemoteVideo>>>(
      future: _remoteVideosFuture,
      builder: (context, snapshot) {
         if (snapshot.connectionState == ConnectionState.waiting) {
           return const Center(child: CircularProgressIndicator());
         }
         if (snapshot.hasError) {
           return Center(child: Text('加载失败: ${snapshot.error}'));
         }
  
         final categories = snapshot.data ?? {};
         final sortedKeys = categories.keys.toList()..sort();
  
         return ListView.builder(
           padding: const EdgeInsets.only(bottom: 80, top: 12),
           itemCount: sortedKeys.length,
           itemBuilder: (context, index) {
             final key = sortedKeys[index];
             final videos = categories[key]!;
             
             return Theme(
               data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
               child: ExpansionTile(
                 title: Text(
                   key, 
                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                 ),
                 initiallyExpanded: true,
                 children: videos.map((video) {
                   // Convert RemoteVideo to temporary Media object for display if needed
                   // But easier to just build a specialized card similar to local one
                   return _buildMobileRemoteVideoItem(context, video);
                 }).toList(),
               ),
             );
           },
         );
      },
    );
  }

  Widget _buildMobileRemoteVideoItem(BuildContext context, RemoteVideo video) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasSubtitle = video.subtitleUrl != null;

    return Card(
      elevation: 0,
      color: hasSubtitle 
          ? colorScheme.surfaceContainerLow 
          : colorScheme.surfaceContainerHighest.withOpacity(0.3),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: hasSubtitle ? () => _playRemoteVideo(video) : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               // Thumbnail
               Container(
                 width: 80,
                 height: 45,
                 clipBehavior: Clip.antiAlias,
                 decoration: BoxDecoration(
                   color: Colors.black12,
                   borderRadius: BorderRadius.circular(8),
                 ),
                 child: video.thumbnailUrl != null
                     ? CachedNetworkImage(
                         imageUrl: video.thumbnailUrl!,
                         fit: BoxFit.cover,
                         placeholder: (context, url) => const Center(
                             child: SizedBox(
                                 width: 16,
                                 height: 16,
                                 child: CircularProgressIndicator(strokeWidth: 2))),
                         errorWidget: (context, url, error) =>
                             const Icon(Icons.broken_image, size: 16),
                       )
                     : const Center(child: Icon(Icons.play_circle_outline, size: 24)),
               ),
               const SizedBox(width: 12),
               
               // Info
               Expanded(
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(
                       video.title,
                       maxLines: 2,
                       overflow: TextOverflow.ellipsis,
                       style: TextStyle(
                         fontWeight: FontWeight.bold, 
                         fontSize: 14,
                         color: hasSubtitle ? null : colorScheme.onSurface.withOpacity(0.5)
                       ),
                     ),
                     const SizedBox(height: 4),
                     Row(
                       children: [
                         if (video.cefrLevel.isNotEmpty) ...[
                           Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                video.cefrLevel,
                                style: TextStyle(fontSize: 10, color: colorScheme.onPrimaryContainer),
                              ),
                           ),
                           const SizedBox(width: 6),
                         ],
                         Expanded(
                           child: Text(
                             video.uploader,
                             maxLines: 1,
                             overflow: TextOverflow.ellipsis,
                             style: TextStyle(fontSize: 11, color: colorScheme.outline),
                           ),
                         ),
                       ],
                     ),
                   ],
                 ),
               ),
               
               // Actions
               if (hasSubtitle)
                 IconButton(
                   icon: Icon(Icons.play_circle_fill, color: colorScheme.primary),
                   onPressed: () => _playRemoteVideo(video),
                 )
               else 
                 const Padding(
                   padding: EdgeInsets.all(8.0),
                   child: Icon(Icons.subtitles_off, size: 16, color: Colors.grey),
                 )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isWide) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Text(
              'LearnTube',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const Spacer(),
            IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
            IconButton(
                onPressed: () => _refresh(), icon: const Icon(Icons.refresh)),
            IconButton(onPressed: () {}, icon: const Icon(Icons.settings)),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalLibrarySliver(BuildContext context, bool isWide) {
    return StreamBuilder<List<Media>>(
      stream: MediaService().watchAllMedias(),
      builder: (context, snapshot) {
        final medias = snapshot.data ?? [];
        if (medias.isEmpty) {
          return const SliverToBoxAdapter(
             child: Padding(
               padding: EdgeInsets.all(32.0),
               child: Center(child: Text("暂无本地媒体，从'发现'页添加")),
             ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (isWide) // On mobile tabs, header is redundant or handled differently
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    '我的媒体库',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              isWide 
                  ? _buildGridDelegate(medias) 
                  : _buildListDelegate(medias),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRemoteLibrarySliver(BuildContext context) {
    return FutureBuilder<Map<String, List<RemoteVideo>>>(
      future: _remoteVideosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: Center(child: Text('加载失败: ${snapshot.error}')),
          );
        }

        final categories = snapshot.data ?? {};
        final sortedKeys = categories.keys.toList()..sort();

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final key = sortedKeys[index];
              final videos = categories[key]!;
              return _buildRemoteCategorySection(key, videos);
            },
            childCount: sortedKeys.length,
          ),
        );
      },
    );
  }

  Widget _buildListDelegate(List<Media> medias) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final media = medias[index];
          return _buildMobileLocalMediaCard(context, media);
        },
        childCount: medias.length,
      ),
    );
  }

  Widget _buildGridDelegate(List<Media> medias) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 400,
        mainAxisExtent: 180, // Increased height for grid card
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final media = medias[index];
          return _buildLocalMediaCard(context, media, isGrid: true);
        },
        childCount: medias.length,
      ),
    );
  }

  // --- New Mobile Design for Local Media ---
  Widget _buildMobileLocalMediaCard(BuildContext context, Media media) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCategorized = media.isCategorized;

    return Card(
      elevation: 0,
      color: isCategorized
          ? colorScheme.surfaceContainerHighest.withOpacity(0.3)
          : colorScheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => MediaService().playMedia(media),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Icon / Thumbnail (Left)
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.play_circle_outline_rounded,
                  color: colorScheme.onSecondaryContainer,
                  size: 32,
                ),
              ),
              const SizedBox(width: 12),
              
              // 2. Info (Center)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      media.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                       children: [
                         if (media.cefrLevel != null) ...[
                           Container(
                             padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                             decoration: BoxDecoration(
                               color: colorScheme.tertiaryContainer,
                               borderRadius: BorderRadius.circular(4),
                             ),
                             child: Text(
                               media.cefrLevel!,
                               style: TextStyle(
                                 fontSize: 10, 
                                 fontWeight: FontWeight.bold,
                                 color: colorScheme.onTertiaryContainer
                               ),
                             ),
                           ),
                           const SizedBox(width: 6),
                         ],
                         if (media.score != null) ...[
                            Icon(Icons.star_rounded, size: 12, color: Colors.amber[700]), 
                            Text(
                              ' ${media.score!.toStringAsFixed(1)}', 
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500
                              ),
                            ),
                            const SizedBox(width: 8),
                         ],
                         // Show tags if enough space, or maybe just count
                         if (media.tags != null && media.tags!.isNotEmpty)
                           Expanded(
                             child: Text(
                               media.tags!,
                               maxLines: 1,
                               overflow: TextOverflow.ellipsis,
                               style: TextStyle(fontSize: 10, color: colorScheme.outline),
                             ),
                           ),
                       ],
                    )
                  ],
                ),
              ),

              // 3. Action (Right)
              Column(
                children: [
                  if (!isCategorized)
                     SizedBox(
                       width: 32,
                       height: 32,
                       child: IconButton.filledTonal(
                         onPressed: () => _analyzeMedia(context, media),
                         icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                         padding: EdgeInsets.zero,
                         style: IconButton.styleFrom(
                           backgroundColor: colorScheme.tertiaryContainer,
                           foregroundColor: colorScheme.onTertiaryContainer
                         ),
                       ),
                     )
                   else
                     SizedBox(
                       width: 32,
                       height: 32,
                       child: IconButton(
                         onPressed: () => _showEditDialog(context, media),
                         icon: const Icon(Icons.more_horiz, size: 20),
                         padding: EdgeInsets.zero,
                       ),
                     ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocalMediaCard(BuildContext context, Media media, {bool isGrid = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCategorized = media.isCategorized;

    return Card(
      elevation: 0,
      color: isCategorized
          ? colorScheme.surfaceContainerHighest.withOpacity(0.5)
          : colorScheme.surfaceContainerLow,
      margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          MediaService().playMedia(media);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.play_arrow_rounded,
                          color: colorScheme.onPrimaryContainer, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            media.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (isCategorized) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _buildTag(
                                    context,
                                    media.cefrLevel ?? '?',
                                    colorScheme.tertiaryContainer,
                                    colorScheme.onTertiaryContainer),
                                const SizedBox(width: 8),
                                const Icon(Icons.star,
                                    size: 14, color: Colors.amber),
                                Text(
                                  ' ${media.score?.toStringAsFixed(1) ?? "N/A"}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Action Buttons Row (Vertical on list, maybe adjust)
                    Column(
                       mainAxisSize: MainAxisSize.min,
                       children: [
                          if (!isCategorized)
                            FilledButton.tonal(
                              onPressed: () => _analyzeMedia(context, media),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                minimumSize: const Size(60, 32),
                              ),
                              child: const Text('AI', style: TextStyle(fontSize: 12)),
                            )
                          else
                            IconButton.filledTonal(
                              onPressed: () => _showEditDialog(context, media),
                              icon: const Icon(Icons.edit_rounded, size: 16),
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                              style: IconButton.styleFrom(
                                backgroundColor: colorScheme.surfaceContainerHigh,
                              ),
                            ),
                       ],
                    )
                  ],
                ),
              ),
              if (isCategorized &&
                  media.tags != null &&
                  media.tags!.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 24,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: media.tags!.split(',').map((tag) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildTag(
                            context,
                            tag.trim(),
                            colorScheme.secondaryContainer,
                            colorScheme.onSecondaryContainer),
                      );
                    }).toList(),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRemoteCategorySection(String title, List<RemoteVideo> videos) {
    if (videos.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${videos.length} 视频',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: videos.length,
            separatorBuilder: (c, i) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _buildRemoteVideoCard(videos[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRemoteVideoCard(RemoteVideo video) {
    final hasSubtitle = video.subtitleUrl != null;

    return SizedBox(
      width: 240,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: hasSubtitle ? null : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        child: InkWell(
          onTap: hasSubtitle ? () => _playRemoteVideo(video) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (video.thumbnailUrl != null)
                      ColorFiltered(
                        colorFilter: hasSubtitle 
                            ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                            : const ColorFilter.matrix(<double>[
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0,      0,      0,      1, 0,
                              ]), // Grayscale
                        child: video.thumbnailUrl != null
                            ? CachedNetworkImage(
                                imageUrl: video.thumbnailUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(color: Colors.grey[300]),
                                errorWidget: (context, url, error) => Container(color: Colors.grey[300]),
                              )
                            : Container(color: Colors.grey[300]),
                      )
                  else
                    Container(color: Colors.grey[300]),
                    
                    if (!hasSubtitle)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('无字幕', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ),
                    
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _formatDuration(video.duration),
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: hasSubtitle ? null : Theme.of(context).disabledColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      video.uploader,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: hasSubtitle ? null : Theme.of(context).disabledColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  // Keeping _buildTag just in case needed by other internal dialogs or future features
  Widget _buildTag(BuildContext context, String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: fg, fontWeight: FontWeight.w500),
      ),
    );
  }
}
