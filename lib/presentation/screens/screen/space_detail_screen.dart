import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/helper.dart';
import '../../../generated/app_localizations.dart';
import '../../providers/task_provider.dart';
import '../tab/calendar_tab.dart';
import '../tab/list_tab.dart';
import '../tab/summary_tab.dart';
import '../tab/board_tab.dart';

class SpaceDetailScreen extends StatefulWidget {
  final String spaceUuid;
  final String projectKey;
  final String projectTitle;

  const SpaceDetailScreen({
    super.key,
    required this.projectKey,
    required this.projectTitle,
    required this.spaceUuid,
  });

  @override
  State<SpaceDetailScreen> createState() => _SpaceDetailScreenState();
}

class _SpaceDetailScreenState extends State<SpaceDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {}); // rebuild AppBar actions
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // void _openProjectSelector(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true, // cho phép chạy full screen
  //     useSafeArea: false, // tắt safe area -> đè lên navigation
  //     backgroundColor: Colors.transparent,
  //     builder: (_) {
  //       return DraggableScrollableSheet(
  //         initialChildSize: 0.4,
  //         minChildSize: 0.2,
  //         maxChildSize: 0.9, // gần như full màn hình
  //         builder: (context, scrollController) {
  //           return Container(
  //             decoration: BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(20),
  //               ),
  //             ),
  //             child: Column(
  //               children: [
  //                 const SizedBox(height: 12),
  //                 Container(
  //                   width: 40,
  //                   height: 4,
  //                   decoration: BoxDecoration(
  //                     color: Colors.grey[400],
  //                     borderRadius: BorderRadius.circular(20),
  //                   ),
  //                 ),
  //                 const SizedBox(height: 12),
  //                 const Text(
  //                   "Chọn dự án",
  //                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //                 ),
  //                 const Divider(height: 1),

  //                 Expanded(
  //                   child: ListView(
  //                     controller: scrollController,
  //                     children: [
  //                       _projectItem("1", "Dự án A"),
  //                       _projectItem("2", "Dự án B"),
  //                       _projectItem("3", "Dự án C"),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  Widget _projectItem(String id, String title) {
    return ListTile(
      title: Text(title),
      onTap: () {
        Navigator.pop(context);

        // chuyển sang project khác
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(
        //     builder: (_) =>
        //         SpaceDetailScreen(projectKey: id, projectTitle: title, spaceUuid: '',),
        //   ),
        // );
      },
    );
  }

  List<Widget> _buildActions() {
    final index = _tabController.index;

    // Chỉ List (1) và Board (2)
    if (index == 1 || index == 2) {
      return [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () async {
            // TODO: handle add task
            try {
              await context.read<TaskProvider>().createTodoTask(
                widget.spaceUuid,
                null,
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.task_create_failed,
                  ),
                ),
              );
            }
          },
        ),
      ];
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    final projectKey = widget.projectKey;
    final projectUuid = widget.spaceUuid;
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: InkWell(
          // onTap: () => _openProjectSelector(context),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Text co giãn an toàn
              Flexible(
                child: Text(
                  widget.projectTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // const Icon(Icons.arrow_drop_down, size: 28),
            ],
          ),
        ),
        backgroundColor: AppColors.primaryGrey,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryBlue,
          labelColor: AppColors.primaryBlue,
          unselectedLabelColor: Colors.grey,
          tabs: [
            Tab(text: t.tab_summary),
            Tab(text: t.tab_list),
            Tab(text: t.tab_board),
            Tab(text: t.tab_calendar),
            // Tab(text: 'Timeline'),
          ],
        ),
        actions: _buildActions(),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(), // chặn vuốt ngang
        children: [
          SummaryTab(spaceKey: projectKey),
          ListTab(spaceKey: projectKey, spaceUuid: projectUuid),
          BoardTab(spaceKey: projectKey, spaceUuid: projectUuid),
          CalendarTab(spaceKey: projectKey, spaceUuid: projectUuid),
          // GanttChartPage(),
        ],
      ),
    );
  }
}
