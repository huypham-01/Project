import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:todo/core/constants/helper.dart';
import 'package:todo/presentation/screens/tab/bottom_sheet.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/entities/history_entity.dart';
import '../../domain/entities/subtask_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../generated/app_localizations.dart';
import '../providers/task_detail_provider.dart';
import '../widgets/subtask_skeleton.dart';

class TaskDetailView extends StatefulWidget {
  final String taskKey;
  final String spaceUuid;
  final bool isParent;

  const TaskDetailView({
    super.key,
    required this.taskKey,
    required this.spaceUuid,
    required this.isParent,
  });

  @override
  State<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends State<TaskDetailView> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _commentController;
  late TextEditingController _replyController;
  late FocusNode _titleFocus;
  late FocusNode _descriptionFocus;
  late FocusNode _commentFocus;
  late FocusNode _replyFocus;
  bool isEditingTitle = false;
  bool isEditingDescription = false;
  bool isChildTasksExpanded = true;
  String? replyingToCommentId;
  final ImagePicker _imagePicker = ImagePicker();
  int _selectedActivityTab = 0;

  String? _replyParentId;
  List<UserEntity> selectedUsers = [];

  // --- Constants for Simplification ---
  static const double kRadius = 8.0;
  static final kCardBorderRadius = BorderRadius.circular(kRadius);

  // Reusable card decoration
  late final kCardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: kCardBorderRadius,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.04),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _commentController = TextEditingController();
    _replyController = TextEditingController();
    _titleFocus = FocusNode();
    _descriptionFocus = FocusNode();
    _commentFocus = FocusNode();
    _replyFocus = FocusNode();
    _titleFocus.addListener(_handleTitleFocusChange);
    _descriptionFocus.addListener(_handleDescriptionFocusChange);

    // Load data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskDetailProvider>().load(widget.taskKey);
    });
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _descriptionFocus.dispose();
    _commentFocus.dispose();
    _replyFocus.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _commentController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  void _handleTitleFocusChange() {
    if (!_titleFocus.hasFocus && isEditingTitle) {
      setState(() {
        isEditingTitle = false;
      });
      _saveTitle(_titleController.text.trim());
    }
  }

  void _handleDescriptionFocusChange() {
    if (!_descriptionFocus.hasFocus && isEditingDescription) {
      setState(() {
        isEditingDescription = false;
      });
      _saveDescription(_descriptionController.text.trim());
    }
  }

  void _saveTitle(String newTitle) async {
    final provider = context.read<TaskDetailProvider>();
    await provider.updateTitle(newTitle);
    if (provider.error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  void _saveDescription(String newDescription) async {
    final provider = context.read<TaskDetailProvider>();
    await provider.updateDescription(newDescription);

    if (provider.error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  // Chọn ảnh từ thư viện
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        await context.read<TaskDetailProvider>().uploadAttachment(image.path);
        debugPrint('Selected image: ${image.path}');
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      _showErrorSnackbar(AppLocalizations.of(context)!.errorPickingImage);
    }
  }

  // Chọn file
  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xlsx', 'xls'],
      );

      if (result == null) return;

      final filePath = result.files.single.path;
      if (filePath == null) return;

      await context.read<TaskDetailProvider>().uploadAttachment(filePath);
    } catch (e) {
      debugPrint('Error picking file: $e');
      _showErrorSnackbar(AppLocalizations.of(context)!.cannotSelectFile);
    }
  }

  void _addComment() {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    context.read<TaskDetailProvider>().addComment(content: content);

    _commentController.clear();
    _commentFocus.unfocus();
    setState(() => _replyParentId = null);
  }

  void _addReply(String commentId) {
    final content = _replyController.text.trim();
    if (content.isEmpty) return;

    context.read<TaskDetailProvider>().addComment(
      parentId: commentId,
      content: content,
    );

    setState(() {
      _replyController.clear();
      replyingToCommentId = null;
    });
    _replyFocus.unfocus();
  }

  void _navigateToChildTask(SubTaskEntity task) async {
    // final result = await Navigator.of(context, rootNavigator: true).pushNamed(
    //   '/issues/detail',
    //   arguments: {
    //     'taskKey': task.key,
    //     'taskUuid': widget.spaceUuid,
    //     'isParent': false,
    //   },
    // );

    // if (result == true) {
    //   context.read<TaskProvider>().load(widget.spaceUuid);
    // }
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) =>
    //         TaskDetailView(taskKey: task.key, spaceUuid: widget.spaceUuid),
    //   ),
    // );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  IconData _getFileIcon(String mimeType) {
    if (mimeType.contains('pdf')) return Icons.picture_as_pdf;
    if (mimeType.contains('doc')) return Icons.description;
    if (mimeType.contains('sheet') || mimeType.contains('excel')) {
      return Icons.table_chart;
    }
    if (mimeType.contains('text')) return Icons.text_snippet;
    return Icons.insert_drive_file;
  }

  String _formatTimeAgo(String dateStr) {
    try {
      final dateTime = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays > 365) {
        return DateFormat('MMM d, yyyy').format(dateTime);
      } else if (difference.inDays > 30) {
        final months = (difference.inDays / 30).floor();
        return '$months month${months > 1 ? 's' : ''} ago';
      } else if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return dateStr;
    }
  }

  Future<void> _showStatusPicker(
    BuildContext context,
    TaskStatus currentStatus,
    Function(TaskStatus) onSelected,
  ) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ===== Drag handle =====
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),

              // ===== Status list =====
              ListView(
                shrinkWrap: true,
                children: TaskStatus.values.map((status) {
                  final isSelected = status == currentStatus;

                  return ListTile(
                    leading: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: getStatusColor(status),
                    ),
                    title: Text(
                      getStatusLabel(status, context),
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onSelected(status);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFileBottomSheet(BuildContext context) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FileBottomSheet(),
    );

    if (result != null) {
      if (result == 'image') {
        await _pickImage();
      } else if (result == 'file') {
        await _pickFile();
      }
    }
  }

  Future<void> _showMultiUserPicker(BuildContext context) async {
    final provider = context.read<TaskDetailProvider>();

    if (provider.spaceUsers.isEmpty) {
      await provider.loadSpaceUsers(widget.spaceUuid);
    }
    // ignore: use_build_context_synchronously
    final l10n = AppLocalizations.of(context)!;

    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey.shade100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final selectedIds = <String>{
          ...?provider.task?.assignees.map((e) => e.uuid),
        };

        return StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                children: [
                  /// ===== DRAG INDICATOR =====
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),

                  /// ===== HEADER =====
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "${l10n.selectAssignees} (${selectedIds.length})",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: TextButton(
                            onPressed: () =>
                                Navigator.pop(context, selectedIds.toList()),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white, // màu chữ
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              l10n.completed_tasks,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(height: 1, color: Colors.grey.shade300),

                  /// ===== LIST USERS =====
                  Expanded(
                    child: ListView.builder(
                      itemCount: provider.spaceUsers.length,
                      itemBuilder: (_, index) {
                        final user = provider.spaceUsers[index];
                        final checked = selectedIds.contains(user.uuid);

                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: CheckboxListTile(
                            value: checked,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: Colors.blue.shade700,
                            title: Text(
                              user.username,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            onChanged: (val) {
                              setState(() {
                                val == true
                                    ? selectedIds.add(user.uuid)
                                    : selectedIds.remove(user.uuid);
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      // await provider.updateAssigneesBulk(result);
      try {
        await provider.updateAssigneesBulk(result);
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.updateFailed)),
        );
      }
    }
  }
  ///////

  Future<void> _showReporterPicker(BuildContext context) async {
    final provider = context.read<TaskDetailProvider>();

    // Load users nếu chưa có
    if (provider.spaceUsers.isEmpty) {
      await provider.loadSpaceUsers(widget.spaceUuid);
    }
    final l10n = AppLocalizations.of(context)!;

    final selected = await showModalBottomSheet<UserEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey.shade100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        UserEntity? selectedUser;

        if (provider.task?.reporterName != null) {
          try {
            selectedUser = provider.spaceUsers.firstWhere(
              (u) => u.username == provider.task!.reporterName,
            );
          } catch (_) {
            selectedUser = null;
          }
        }

        return StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),

                  /// HEADER
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.selectReporter,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: TextButton(
                            onPressed: () =>
                                Navigator.pop(context, selectedUser),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              l10n.completed_tasks,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(height: 1, color: Colors.grey.shade300),

                  /// USER LIST
                  Expanded(
                    child: ListView.builder(
                      itemCount: provider.spaceUsers.length,
                      itemBuilder: (_, index) {
                        final user = provider.spaceUsers[index];
                        final checked = selectedUser?.uuid == user.uuid;

                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: checked
                                ? Colors.grey.shade400
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey.shade300,
                              child: Text(
                                user.username[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            title: Text(
                              user.username,
                              style: TextStyle(
                                fontWeight: checked
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            trailing: checked
                                ? Icon(Icons.check, color: Colors.grey.shade700)
                                : null,
                            onTap: () {
                              setState(() {
                                selectedUser = user;
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    /// UPDATE PROVIDER + BACKEND
    if (selected != null) {
      await provider.updateReporter(
        reporterUuid: selected.uuid,
        reporterName: selected.username,
      );
    }
  }

  void _openImagePreview(String imageUrl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (_) {
        return SafeArea(
          child: Stack(
            children: [
              // Image viewer
              SizedBox(
                width: double.infinity,
                height: MediaQuery.of(context).size.height,
                child: InteractiveViewer(
                  child: Center(
                    child: Image.network(imageUrl, fit: BoxFit.contain),
                  ),
                ),
              ),

              // Close button
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteTask(String key) async {
    final t = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deleteTask),
        content: Text(t.confirmDeleteTask(key)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancelAction, style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(t.deleteAction),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _deleteTask();
    }
  }

  Future<void> _deleteTask() async {
    try {
      await context.read<TaskDetailProvider>().deleteTask();

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.deleteTaskFailed)),
      );
    }
  }

  Future<void> _downloadAttachment(AttachmentEntity attachment) async {
    final t = AppLocalizations.of(context)!;
    try {
      final dio = Dio();

      // Lấy thư mục Download
      final dir = await getExternalStorageDirectory();
      if (dir == null) throw Exception(t.storageNotAvailable);

      final downloadPath =
          '${dir.path.split('Android')[0]}Download/${attachment.filename}';

      await dio.download(
        attachment.url,
        downloadPath,
        options: Options(responseType: ResponseType.bytes),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.downloadedFile(attachment.filename))),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.downloadFailed)));
    }
  }

  void _confirmDelete(AttachmentEntity attachment) {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deleteAttachmentTitle),
        content: Text(
          // 'Are you sure you want to delete "${attachment.filename}"?',
          t.confirmDeleteAttachment(attachment.filename),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancelAction),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // close dialog
              // Navigator.pop(context); // close preview

              await context.read<TaskDetailProvider>().deleteAttachment(
                attachment.uuid,
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(t.deleteAction),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteComment(String uuid) {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.deleteCommentTitle),
        content: Text(t.confirmDeleteComment),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancelAction),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // close dialog
              // Navigator.pop(context); // close preview

              await context.read<TaskDetailProvider>().deleteComment(uuid);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(t.deleteAction),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(bool isStart, String? currentDate) async {
    final now = DateTime.now();
    DateTime initialDate = now;

    if (currentDate != null && currentDate.isNotEmpty) {
      try {
        initialDate = DateTime.parse(currentDate);
      } catch (_) {}
    }

    final provider = context.read<TaskDetailProvider>();
    final startDate = provider.task?.startDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: isStart
          ? DateTime(2020)
          : (startDate != null ? DateTime.parse(startDate) : DateTime(2020)),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blueAccent, // màu header + nút OK
              onPrimary: Colors.white, // chữ trên header
              onSurface: Colors.black, // chữ ngày/tháng
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: Colors.white,
            ), // nền trắng
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    final formatted =
        "${picked.year.toString().padLeft(4, '0')}-"
        "${picked.month.toString().padLeft(2, '0')}-"
        "${picked.day.toString().padLeft(2, '0')}";

    if (isStart) {
      await provider.updateStartDate(formatted);
    } else {
      await provider.updateDueDate(formatted);
    }
  }

  Widget _buildAppBarIcon(
    IconData icon, {
    double size = 20,
    bool isdelete = false,
  }) {
    return Icon(icon, size: size, color: isdelete ? Colors.red : Colors.black);
  }

  Widget _buildSectionHeader(IconData icon, String title, {Widget? trailing}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
        if (trailing != null) ...[const Spacer(), trailing],
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required String? date,
    required IconData dateIcon,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    final dateFormat = DateFormat('yyy/MM/dd');
    DateTime? parsedDate;
    final t = AppLocalizations.of(context)!;

    if (date != null && date.isNotEmpty) {
      try {
        parsedDate = DateTime.parse(date);
      } catch (e) {
        parsedDate = null;
      }
    }

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(kRadius),
              border: Border.all(color: Colors.black12),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(kRadius),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 12,
                  top: 10,
                  bottom: 10,
                  right: 8,
                ),
                child: Row(
                  children: [
                    Icon(dateIcon, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      parsedDate != null
                          ? dateFormat.format(parsedDate)
                          : t.setDate,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: parsedDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              color: Colors.grey.shade700,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              alignment: Alignment.center,
                              onPressed: onClear,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentItem(AttachmentEntity attachment) {
    final isImage = attachment.mimeType.startsWith('image/');
    final t = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          /// Thumbnail
          GestureDetector(
            onTap: isImage ? () => _openImagePreview(attachment.url) : null,
            child: Container(
              width: 60,
              height: 60,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: isImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        attachment.url,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.broken_image,
                          color: Colors.red.shade300,
                        ),
                      ),
                    )
                  : Icon(
                      _getFileIcon(attachment.mimeType),
                      color: Colors.blue.shade600,
                      size: 32,
                    ),
            ),
          ),

          /// Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attachment.filename,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatFileSize(attachment.size),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),

          /// Actions
          PopupMenuButton<_AttachmentAction>(
            color: Colors.white,
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: (action) {
              switch (action) {
                case _AttachmentAction.download:
                  _downloadAttachment(attachment);
                  break;
                case _AttachmentAction.delete:
                  _confirmDelete(attachment);
                  break;
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _AttachmentAction.download,
                child: ListTile(
                  leading: const Icon(Icons.download),
                  title: Text(t.downloadAction),
                ),
              ),
              PopupMenuItem(
                value: _AttachmentAction.delete,
                child: ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: Text(t.deleteAction),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChildTaskItem(SubTaskEntity task) {
    if (task.isTem) {
      return const SubtaskSkeleton();
    }
    final statusColor = task.status == 'DONE' ? Colors.green : Colors.blue;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigateToChildTask(task),
        borderRadius: BorderRadius.circular(kRadius),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            task.key,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            task.status,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (task.assigneeUsername != null)
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade400, Colors.green.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      task.assigneeUsername![0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 20, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentTree(CommentEntity comment, {int level = 0}) {
    final bool isReply = level > 0;
    final t = AppLocalizations.of(context)!;

    return Container(
      margin: EdgeInsets.only(left: isReply ? 16 : 0, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== COMMENT ITEM =====
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isReply
                        ? [Colors.green.shade400, Colors.green.shade600]
                        : [Colors.blue.shade400, Colors.blue.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    (comment.username ?? '?')[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              comment.username ?? 'Unknown',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatTimeAgo(comment.createdDate),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),

                        /// MORE
                        if (!isReply)
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_horiz, size: 18),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onSelected: (value) {
                              // handle
                              switch (value) {
                                case 'delete':
                                  _confirmDeleteComment(comment.uuid);
                                  break;
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(t.deleteAction),
                              ),
                            ],
                          ),
                      ],
                    ),

                    // Comment box
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Text(
                        comment.content,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ===== REPLY ACTION (ONLY PARENT) =====
                    if (!isReply)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            replyingToCommentId =
                                replyingToCommentId == comment.uuid
                                ? null
                                : comment.uuid;
                          });

                          if (replyingToCommentId == comment.uuid) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _replyFocus.requestFocus();
                            });
                          }
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.reply,
                              size: 16,
                              color: Colors.blue.shade600,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              t.replyAction,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          // ===== REPLY INPUT (ONLY PARENT) =====
          if (!isReply && replyingToCommentId == comment.uuid) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 48),
                Expanded(
                  child: Column(
                    children: [
                      TextField(
                        controller: _replyController,
                        focusNode: _replyFocus,
                        maxLines: 1,
                        decoration: InputDecoration(
                          hintText: t.writeReplyHint,
                          hintStyle: TextStyle(color: Colors.grey.shade400),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(kRadius),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(kRadius),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(kRadius),
                            borderSide: BorderSide(
                              color: Colors.blue.shade300,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _replyController.clear();
                                replyingToCommentId = null;
                              });
                              _replyFocus.unfocus();
                            },
                            child: Text(
                              t.cancelAction,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _addReply(comment.uuid),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(kRadius),
                              ),
                            ),
                            child: Text(
                              t.replyAction,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],

          // ===== CHILD COMMENTS (ONLY 1 LEVEL) =====
          if (!isReply && comment.children.isNotEmpty)
            ...comment.children.map(
              (child) => _buildCommentTree(child, level: 1),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(HistoryEntity history) {
    final oldMap = history.diff.oldValues;
    final newMap = history.diff.newValues;

    /// union keys giữa old + new
    final fields = {...oldMap.keys, ...newMap.keys};

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Text(
            history.content,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),

          Row(
            children: [
              Text(
                history.createdByUsername ?? 'System',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _formatTimeAgo(history.createdDate),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),

          /// DIFF
          if (fields.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...fields.map((field) {
              final oldValue = oldMap[field];
              final newValue = newMap[field];

              /// nếu không đổi → bỏ
              if (oldValue == newValue) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// FIELD NAME
                    Text(
                      field.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),

                    /// OLD → NEW
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _formatValue(oldValue),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _formatValue(newValue),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  String _formatValue(dynamic v) {
    if (v == null || v.toString().isEmpty) return '—';
    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskDetailProvider>(
      builder: (_, provider, __) {
        // Update controllers when data changes
        if (provider.task != null &&
            _titleController.text != provider.task!.title) {
          _titleController.text = provider.task!.title;
          _descriptionController.text = provider.task!.description ?? '';
        }

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SafeArea(
            top: false,
            bottom: true,
            child: Scaffold(
              backgroundColor: Colors.grey[50],
              body: provider.loading
                  ? buildTaskDetailSkeleton()
                  : provider.task == null
                  ? Center(
                      child: Text(AppLocalizations.of(context)!.taskNotFound),
                    )
                  : _buildTaskDetail(provider),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTaskDetail(TaskDetailProvider provider) {
    final task = provider.task!;
    // final selectedType = IssueData.getType(task.type?.name ?? 'Task');
    // final selectedPriority = IssueData.getPriority(task.priority?.name ?? 'Medium');
    final t = AppLocalizations.of(context)!;
    final isSavingTitle = provider.updatingTitle;
    final isSavingDescription = provider.updatingDescription;

    return CustomScrollView(
      slivers: [
        // Modern App Bar
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.white,
          leading: IconButton(
            icon: _buildAppBarIcon(
              Icons.arrow_back_ios_new,
              size: 18,
              isdelete: false,
            ),
            onPressed: () => Navigator.pop(context, true),
          ),
          title: Text(widget.taskKey),
          actions: [
            IconButton(
              icon: _buildAppBarIcon(Icons.delete_outline, isdelete: true),
              onPressed: () {
                _confirmDeleteTask(widget.taskKey);
              },
            ),
            const SizedBox(width: 8),
          ],
        ),

        SliverPadding(
          padding: const EdgeInsets.all(8.0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Header Card with Issue Key and Avatar
              Container(
                padding: const EdgeInsets.all(12),
                decoration: kCardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Task Title
                    if (!isEditingTitle)
                      GestureDetector(
                        onTap: () {
                          setState(() => isEditingTitle = true);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _titleFocus.requestFocus();
                          });
                        },
                        child: Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                            height: 1.3,
                            letterSpacing: -0.5,
                          ),
                        ),
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _titleController,
                              focusNode: _titleFocus,
                              autofocus: true,
                              enabled: !isSavingTitle,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                                height: 1.3,
                                letterSpacing: -0.5,
                              ),
                              textInputAction: TextInputAction.done,
                              onSubmitted: (value) async {
                                final title = value.trim();
                                if (title.isEmpty || title == task.title) {
                                  setState(() => isEditingTitle = false);
                                  return;
                                }
                                _saveTitle(title);
                                if (mounted && provider.error == null) {
                                  setState(() => isEditingTitle = false);
                                }
                              },
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                            ),
                          ),

                          if (isSavingTitle) ...[
                            const SizedBox(width: 8),
                            const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ],
                        ],
                      ),
                    const SizedBox(height: 12),

                    // Status Chip
                    GestureDetector(
                      onTap: () {
                        _showStatusPicker(context, task.status, (
                          newStatus,
                        ) async {
                          try {
                            await provider.updateStatus(newStatus);
                          } catch (_) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(t.updateFailureStatus)),
                            );
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: task.status.bgColor,
                          borderRadius: BorderRadius.circular(kRadius),
                          border: Border.all(color: task.status.borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              getStatusLabel(task.status, context),
                              style: TextStyle(
                                color: task.status.textColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: task.status.textColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Description Section
              Container(
                padding: const EdgeInsets.all(10),
                decoration: kCardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                      Icons.description_outlined,
                      t.descriptionSection,
                    ),
                    const SizedBox(height: 12),

                    // ===== View mode =====
                    if (!isEditingDescription)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() => isEditingDescription = true);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _descriptionFocus.requestFocus();
                          });
                        },
                        child: task.description?.isNotEmpty == true
                            ? Html(
                                data: task.description!,
                                style: {
                                  "body": Style(
                                    margin: Margins.zero,
                                    padding: HtmlPaddings.zero,
                                    fontSize: FontSize(14),
                                    lineHeight: const LineHeight(1.4),
                                    color: Colors.black87,
                                  ),
                                },
                              )
                            : Text(
                                t.addDescriptionHint,
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 14,
                                ),
                              ),
                      )
                    // ===== Edit mode =====
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Focus(
                            onFocusChange: (hasFocus) async {
                              if (!hasFocus && !isSavingDescription) {
                                final text = _descriptionController.text.trim();
                                if (text == task.description) {
                                  setState(() => isEditingDescription = false);
                                  return;
                                }

                                _saveDescription(text);

                                if (mounted && provider.error == null) {
                                  setState(() => isEditingDescription = false);
                                }
                              }
                            },
                            child: TextField(
                              controller: _descriptionController,
                              focusNode: _descriptionFocus,
                              autofocus: true,
                              enabled: !isSavingDescription,
                              maxLines: null,
                              style: const TextStyle(fontSize: 14, height: 1.4),
                              decoration: InputDecoration(
                                hintText: t.addDescriptionHint,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(kRadius),
                                ),
                                contentPadding: const EdgeInsets.all(12),
                              ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          if (isSavingDescription)
                            const SizedBox(
                              height: 14,
                              width: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Assignee
              Container(
                padding: const EdgeInsets.all(10),
                decoration: kCardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                      Icons.person_outline,
                      t.assigneeSection,
                    ),
                    const SizedBox(height: 8),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 0,
                        children: [
                          ...task.assignees.map(
                            (u) => Chip(
                              backgroundColor: Colors.white,
                              label: Text(u.username),
                              // onDeleted: () {
                              //   final ids = task.assignees
                              //       .where((e) => e.uuid != u.uuid)
                              //       .map((e) => e.uuid)
                              //       .toList();

                              //   context.read<TaskDetailProvider>().updateAssigneesBulk(ids);
                              // },
                            ),
                          ),
                          ActionChip(
                            backgroundColor: Colors.grey.shade300,
                            avatar: const Icon(
                              Icons.add,
                              size: 18,
                              color: Colors.black,
                            ),
                            label: Text(t.addAction),
                            onPressed: () => _showMultiUserPicker(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Reporter
              Container(
                padding: const EdgeInsets.all(10),
                decoration: kCardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                      Icons.person_pin_rounded,
                      t.reporterSection,
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _showReporterPicker(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: Colors.blue.shade300,
                              child: Text(
                                task.reporterName?.isNotEmpty == true
                                    ? task.reporterName![0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                task.reporterName ?? t.task_unassigned,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: task.reporterName != null
                                      ? Colors.black87
                                      : Colors.grey.shade500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down,
                              color: Colors.grey.shade600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Dates Section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: kCardDecoration,
                child: Row(
                  children: [
                    _buildDateField(
                      label: t.startDateLabel,
                      date: task.startDate,
                      dateIcon: Icons.edit_calendar_outlined,
                      onTap: () => _selectDate(true, task.startDate),
                      onClear: () async {
                        await context
                            .read<TaskDetailProvider>()
                            .clearStartDate();
                      },
                    ),

                    const SizedBox(width: 12),

                    _buildDateField(
                      label: t.dueDateLabel,
                      date: task.dueDate,
                      dateIcon: Icons.calendar_month_outlined,
                      onTap: () => _selectDate(false, task.dueDate),
                      onClear: () async {
                        await context.read<TaskDetailProvider>().clearDueDate();
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Attachments Section
              if (widget.isParent) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: kCardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildSectionHeader(
                            Icons.attach_file,
                            t.attachmentsSection,
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => _showFileBottomSheet(context),
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(t.addAction),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.blue.shade600,
                              textStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      if (provider.attachments.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 48,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  t.noAttachmentsYet,
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...provider.attachments.map(
                          (attachment) => _buildAttachmentItem(attachment),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Child Work Items
              if (widget.isParent) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: kCardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            isChildTasksExpanded = !isChildTasksExpanded;
                          });
                        },
                        borderRadius: BorderRadius.circular(kRadius),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                isChildTasksExpanded
                                    ? Icons.keyboard_arrow_down
                                    : Icons.keyboard_arrow_right,
                                size: 24,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.account_tree_outlined,
                                size: 20,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                t.childWorkItems,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${provider.subtasks.length}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: Icon(
                                  Icons.add,
                                  size: 20,
                                  color: Colors.blue.shade600,
                                ),
                                onPressed: () async {
                                  try {
                                    await context
                                        .read<TaskDetailProvider>()
                                        .createSubtask(
                                          widget.spaceUuid,
                                          task.uuid,
                                        );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(t.task_create_failed),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (isChildTasksExpanded) ...[
                        const SizedBox(height: 3),
                        if (provider.subtasks.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.account_tree_outlined,
                                    size: 48,
                                    color: Colors.grey.shade300,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    t.noChildTasksYet,
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...provider.subtasks.map(
                            (task) => _buildChildTaskItem(task),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Activity Section (Comments + History)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: kCardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tab Navigation
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedActivityTab = 0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: _selectedActivityTab == 0
                                      ? Border(
                                          bottom: BorderSide(
                                            color: Colors.blue.shade600,
                                            width: 3,
                                          ),
                                        )
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline,
                                      size: 18,
                                      color: _selectedActivityTab == 0
                                          ? Colors.blue.shade600
                                          : Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      t.commentsTab,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: _selectedActivityTab == 0
                                            ? Colors.blue.shade600
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _selectedActivityTab == 0
                                            ? Colors.blue.shade50
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${provider.comment.length}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _selectedActivityTab == 0
                                              ? Colors.blue.shade700
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedActivityTab = 1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: _selectedActivityTab == 1
                                      ? Border(
                                          bottom: BorderSide(
                                            color: Colors.blue.shade600,
                                            width: 3,
                                          ),
                                        )
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.history_outlined,
                                      size: 18,
                                      color: _selectedActivityTab == 1
                                          ? Colors.blue.shade600
                                          : Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      t.historyTab,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: _selectedActivityTab == 1
                                            ? Colors.blue.shade600
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _selectedActivityTab == 1
                                            ? Colors.blue.shade50
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${provider.histories.length}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _selectedActivityTab == 1
                                              ? Colors.blue.shade700
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Tab Content
                    if (_selectedActivityTab == 0) ...[
                      // Comments Tab
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.purple.shade400,
                                  Colors.purple.shade600,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                'Y',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              children: [
                                TextField(
                                  controller: _commentController,
                                  focusNode: _commentFocus,
                                  maxLines: 1,
                                  decoration: InputDecoration(
                                    hintText: t.addCommentHint,
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 14,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        kRadius,
                                      ),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade200,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        kRadius,
                                      ),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade200,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        kRadius,
                                      ),
                                      borderSide: BorderSide(
                                        color: Colors.blue.shade300,
                                        width: 2,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    contentPadding: const EdgeInsets.all(12),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        _commentController.clear();
                                        _commentFocus.unfocus();
                                      },
                                      child: Text(
                                        t.cancelAction,
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: _addComment,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue.shade600,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 10,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            kRadius,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        t.commentButton,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (provider.comment.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline,
                                  size: 48,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  t.noCommentsYet,
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  t.beFirstToComment,
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...provider.comment.map((c) => _buildCommentTree(c)),
                    ] else ...[
                      // History Tab
                      const SizedBox(height: 8),
                      if (provider.histories.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.history_outlined,
                                  size: 48,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  t.noHistory,
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...provider.histories.map(
                          (history) => _buildHistoryItem(history),
                        ),
                    ],
                  ],
                ),
              ),

              // Thêm khoảng trống ở cuối để cuộn
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ],
    );
  }

  Widget buildTaskDetailSkeleton() {
    return CustomScrollView(
      slivers: [
        // AppBar skeleton
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.white,
          elevation: 0,
          leading: Container(
            margin: const EdgeInsets.all(8),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
          ),
          title: Container(width: 120, height: 20, color: Colors.grey.shade300),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),

        SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverList(
            delegate: SliverChildListDelegate.fixed([
              // Title + Status card
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 280,
                        height: 28,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 140,
                        height: 32,
                        color: Colors.grey.shade300,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Description
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 140,
                      height: 18,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(
                      4,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          height: 14,
                          color: Colors.grey.shade300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Assignees
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 100,
                      height: 18,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(
                        4,
                        (_) => Container(
                          width: 90,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Reporter
              Container(
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(height: 20, color: Colors.grey.shade300),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Dates (2 cards)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 110,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 80,
                            height: 16,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 120,
                            height: 20,
                            color: Colors.grey.shade300,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 110,
                      margin: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 80,
                            height: 16,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 120,
                            height: 20,
                            color: Colors.grey.shade300,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Attachments
              Container(
                height: 240,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 140,
                      height: 20,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(
                      3,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 180,
                                    height: 16,
                                    color: Colors.grey.shade300,
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 80,
                                    height: 14,
                                    color: Colors.grey.shade300,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Subtasks
              Container(
                height: 280,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 160,
                      height: 20,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(
                      4,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Comments / History tab area
              Container(
                height: 420,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tabs fake
                    Row(
                      children: [
                        Container(
                          width: 100,
                          height: 36,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(width: 16),
                        Container(
                          width: 100,
                          height: 36,
                          color: Colors.grey.shade300,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Comment input
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Fake comments
                    ...List.generate(
                      3,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 140,
                                    height: 16,
                                    color: Colors.grey.shade300,
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 60,
                                    color: Colors.grey.shade300,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 60),
            ]),
          ),
        ),
      ],
    );
  }
}

class _UserPickerSheet extends StatefulWidget {
  final String title;
  final String spaceUuid;
  final void Function(UserEntity user) onSelected;

  const _UserPickerSheet({
    required this.title,
    required this.spaceUuid,
    required this.onSelected,
  });

  @override
  State<_UserPickerSheet> createState() => _UserPickerSheetState();
}

class _UserPickerSheetState extends State<_UserPickerSheet> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<TaskDetailProvider>().loadSpaceUsers(widget.spaceUuid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskDetailProvider>(
      builder: (_, p, __) {
        if (p.loadingUsers) {
          return const SizedBox(
            height: 250,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (p.spaceUsers.isEmpty) {
          return SizedBox(
            height: 250,
            child: Center(child: Text(AppLocalizations.of(context)!.noUsers)),
          );
        }

        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: ListView.separated(
                    itemCount: p.spaceUsers.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: Colors.grey.shade200),
                    itemBuilder: (_, i) {
                      final user = p.spaceUsers[i];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            user.username.isNotEmpty
                                ? user.username[0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(user.username),
                        subtitle: user.email != null ? Text(user.email!) : null,
                        onTap: () {
                          Navigator.pop(context);
                          widget.onSelected(user);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _AttachmentAction { download, delete }
