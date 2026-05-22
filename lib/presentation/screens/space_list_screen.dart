import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../generated/app_localizations.dart';
import '../providers/space_provider.dart';

// ============================================================================
// MODELS
// ===================================================

class Project {
  final String id;
  final String title;
  final String key;
  bool isStarred;

  Project({
    required this.id,
    required this.title,
    required this.key,
    this.isStarred = false,
  });
}

class RecentViewItem {
  final String projectId;
  final DateTime viewedAt;

  RecentViewItem({required this.projectId, required this.viewedAt});

  Map<String, dynamic> toJson() => {
    'projectId': projectId,
    'viewedAt': viewedAt.toIso8601String(),
  };

  factory RecentViewItem.fromJson(Map<String, dynamic> json) {
    return RecentViewItem(
      projectId: json['projectId'],
      viewedAt: DateTime.parse(json['viewedAt']),
    );
  }
}

// ============================================================================
// SCREEN
// ============================================================================

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  static const String _starredKey = 'starred_projects';
  static const String _recentKey = 'recent_viewed_projects';
  static const int _maxRecent = 5;

  // Controllers
  late final ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  // State
  bool _isSearching = false;
  final Map<String, bool> _starredMap = {}; // id -> isStarred
  final Map<String, Project> _projectsMap =
      {}; // id -> Project (để tránh duplicate)
  List<String> _recentIds = []; // Ordered list of recent project IDs

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);

    // Load dữ liệu local trước, sau đó fetch API
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadLocalData();

    if (mounted) {
      await context.read<SpaceProvider>().fetchSpaces();

      // Sau khi load trang 1, load thêm starred items nếu cần
      if (mounted) {
        await _ensureStarredProjectsLoaded();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  // ==========================================================================
  // LOCAL STORAGE
  // ==========================================================================

  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load starred
    final starredData = prefs.getString(_starredKey);
    if (starredData != null) {
      try {
        final List list = json.decode(starredData);
        for (final item in list) {
          _starredMap[item['id']] = item['isStarred'] ?? false;
        }
      } catch (e) {
        debugPrint('Error loading starred: $e');
      }
    }

    // Load recent IDs
    final recentData = prefs.getString(_recentKey);
    if (recentData != null) {
      try {
        final List<dynamic> jsonList = json.decode(recentData);
        final items =
            jsonList.map((json) => RecentViewItem.fromJson(json)).toList()
              ..sort((a, b) => b.viewedAt.compareTo(a.viewedAt));

        _recentIds = items
            .take(_maxRecent)
            .map((item) => item.projectId)
            .toList();
      } catch (e) {
        debugPrint('Error loading recent: $e');
      }
    }

    if (mounted) setState(() {});
  }

  Future<void> _saveStarred() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _starredMap.entries
        .map((e) => {'id': e.key, 'isStarred': e.value})
        .toList();
    await prefs.setString(_starredKey, json.encode(data));
  }

  Future<void> _saveRecentView(String projectId) async {
    final prefs = await SharedPreferences.getInstance();
    final recentData = prefs.getString(_recentKey);

    List<RecentViewItem> items = [];
    if (recentData != null) {
      try {
        final List<dynamic> jsonList = json.decode(recentData);
        items = jsonList.map((json) => RecentViewItem.fromJson(json)).toList();
      } catch (e) {
        debugPrint('Error parsing recent: $e');
      }
    }

    // Remove old, insert new at top
    items.removeWhere((item) => item.projectId == projectId);
    items.insert(
      0,
      RecentViewItem(projectId: projectId, viewedAt: DateTime.now()),
    );

    // Keep max
    if (items.length > _maxRecent) {
      items = items.take(_maxRecent).toList();
    }

    final jsonList = items.map((item) => item.toJson()).toList();
    await prefs.setString(_recentKey, json.encode(jsonList));

    // Update local state
    setState(() {
      _recentIds = items.map((item) => item.projectId).toList();
    });
  }

  /// Đảm bảo tất cả starred projects đã được load
  Future<void> _ensureStarredProjectsLoaded() async {
    final starredIds = _starredMap.entries
        .where((e) => e.value == true)
        .map((e) => e.key)
        .toSet();

    // Check xem có starred ID nào chưa có trong _projectsMap không
    final missingIds = starredIds
        .where((id) => !_projectsMap.containsKey(id))
        .toList();

    if (missingIds.isEmpty) return;

    // Load thêm pages cho đến khi có đủ starred projects hoặc hết data
    final provider = context.read<SpaceProvider>();

    while (missingIds.isNotEmpty && provider.hasMore && !provider.isLoading) {
      await provider.fetchSpaces(loadMore: true);

      // Sync lại projects
      _syncProjectsFromProvider(provider);

      // Remove IDs đã load được
      missingIds.removeWhere((id) => _projectsMap.containsKey(id));

      // Safety break nếu quá nhiều pages
      if (provider.spaces.length > 100) break;
    }

    if (mounted) setState(() {});
  }

  // ==========================================================================
  // MAPPING & FILTERING
  // ==========================================================================

  void _syncProjectsFromProvider(SpaceProvider provider) {
    for (final space in provider.spaces) {
      if (!_projectsMap.containsKey(space.uuid)) {
        _projectsMap[space.uuid] = Project(
          id: space.uuid,
          title: space.name,
          key: space.key,
          isStarred: _starredMap[space.uuid] ?? false,
        );
      }
    }
  }

  List<Project> _getFilteredProjects(List<Project> projects) {
    final keyword = _searchController.text.toLowerCase().trim();
    if (keyword.isEmpty) return projects;

    return projects.where((p) {
      return p.title.toLowerCase().contains(keyword) ||
          p.key.toLowerCase().contains(keyword);
    }).toList();
  }

  List<Project> get _starredProjects {
    final starred = _projectsMap.values.where((p) => p.isStarred).toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return _getFilteredProjects(starred);
  }

  List<Project> get _recentProjects {
    final recent = _recentIds
        .where((id) => _projectsMap.containsKey(id))
        .map((id) => _projectsMap[id]!)
        .toList();
    return _getFilteredProjects(recent);
  }

  List<Project> get _allProjects {
    final all = _projectsMap.values.toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return _getFilteredProjects(all);
  }

  // ==========================================================================
  // ACTIONS
  // ==========================================================================

  void _toggleStar(Project project) {
    setState(() {
      project.isStarred = !project.isStarred;
      _starredMap[project.id] = project.isStarred;
    });
    _saveStarred();
  }

  void _onProjectTap(Project project) {
    _saveRecentView(project.id);
    Navigator.of(context).pushNamed(
      'space/detail',
      arguments: {
        'spaceUuid': project.id,
        'key': project.key,
        'title': project.title,
      },
    );
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      context.read<SpaceProvider>().searchSpaces(value.trim());
    });
  }

  void _onScroll() {
    final provider = context.read<SpaceProvider>();
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        provider.hasMore &&
        !provider.isLoading) {
      provider.fetchSpaces(loadMore: true);
    }
  }

  Future<void> _onRefresh() async {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _projectsMap.clear();
    });
    await context.read<SpaceProvider>().refresh();

    // Load lại starred projects sau refresh
    if (mounted) {
      await _ensureStarredProjectsLoaded();
    }
  }

  // ==========================================================================
  // UI BUILDERS
  // ==========================================================================

  Widget _buildProjectTile(
    Project project, {
    bool showKey = true,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          leading: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF3399FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              project.title.trim().isNotEmpty
                  ? project.title.trim()[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: Color(0xFF3399FF),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            project.title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: showKey && project.key.isNotEmpty
              ? Text(project.key)
              : null,
          trailing: IconButton(
            icon: Icon(
              project.isStarred ? Icons.star : Icons.star_border,
              color: project.isStarred ? Colors.amber : Colors.grey.shade400,
            ),
            onPressed: () => _toggleStar(project),
          ),
          onTap: () => _onProjectTap(project),
        ),
        if (showDivider) const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required List<Project> projects,
    bool showKey = true,
  }) {
    if (projects.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Card(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: projects.length,
              itemBuilder: (_, index) {
                return _buildProjectTile(
                  projects[index],
                  showKey: showKey,
                  showDivider: index != projects.length - 1,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySearch(AppLocalizations t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              t.project_search_empty_title, // "Không tìm thấy kết quả"
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              t.project_search_empty_desc, // "Hãy thử từ khóa khác"
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return Consumer<SpaceProvider>(
      builder: (context, provider, _) {
        // Sync projects từ provider (không gọi setState ở đây)
        _syncProjectsFromProvider(provider);

        final starred = _starredProjects;
        final recent = _recentProjects;
        final all = _allProjects;
        final isSearchEmpty =
            _isSearching &&
            _searchController.text.trim().isNotEmpty &&
            starred.isEmpty &&
            recent.isEmpty &&
            all.isEmpty;

        final t = AppLocalizations.of(context)!;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            backgroundColor: Colors.grey[50],
            foregroundColor: Colors.black,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: _isSearching
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: t.project_search_hint,
                      border: InputBorder.none,
                    ),
                    onChanged: _onSearchChanged,
                  )
                : Text(
                    t.project_title_workspaces,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
            actions: [
              IconButton(
                icon: Icon(_isSearching ? Icons.close : Icons.search),
                onPressed: () {
                  setState(() {
                    if (_isSearching) {
                      _searchController.clear();
                      context.read<SpaceProvider>().searchSpaces('');
                    }
                    _isSearching = !_isSearching;
                  });
                },
              ),
              if (!_isSearching)
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushNamed('projects/create');
                  },
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _onRefresh,
            backgroundColor: Colors.white,
            color: Colors.black26,
            child: provider.isLoading && _projectsMap.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : isSearchEmpty
                ? _buildEmptySearch(t)
                : CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      // Starred section
                      SliverToBoxAdapter(
                        child: _buildSection(
                          title: t.project_section_starred,
                          projects: starred,
                          showKey: true,
                        ),
                      ),

                      // Recent section
                      SliverToBoxAdapter(
                        child: _buildSection(
                          title: t.project_section_recent,
                          projects: recent,
                          showKey: false,
                        ),
                      ),

                      // All projects section
                      SliverToBoxAdapter(
                        child: _buildSection(
                          title: t.project_section_all,
                          projects: all,
                          showKey: true,
                        ),
                      ),

                      // Loading footer
                      if (provider.hasMore && provider.isLoading)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        ),

                      // Error message
                      if (provider.errorMessage != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              provider.errorMessage!,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),

                      // Bottom spacing
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
