import 'package:flutter/material.dart';
import 'package:todo/core/constants/helper.dart';

import '../../../generated/app_localizations.dart';

class FileBottomSheet extends StatelessWidget {
  const FileBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              t.addAttachment,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 20),

            // Chọn ảnh
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.pop(context, 'image'),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.image,
                          color: Colors.blue.shade600,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.chooseImage,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.selectImageFromGallery,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: Colors.grey.shade400),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Chọn file
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.pop(context, 'file'),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.insert_drive_file,
                          color: Colors.orange.shade600,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.chooseFile,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.supportedFileTypes,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: Colors.grey.shade400),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Cancel button
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  t.cancelAction,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class IssuePriorityBottomSheet extends StatefulWidget {
//   final String selectedPriority;
//   const IssuePriorityBottomSheet({super.key, required this.selectedPriority});

//   @override
//   State<IssuePriorityBottomSheet> createState() =>
//       _IssuePriorityBottomSheetState();
// }

// class _IssuePriorityBottomSheetState extends State<IssuePriorityBottomSheet> {
//   String? selectedPriority;

//   @override
//   void initState() {
//     super.initState();
//     selectedPriority = widget.selectedPriority;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return DraggableScrollableSheet(
//       initialChildSize: 0.5,
//       maxChildSize: 0.55,
//       minChildSize: 0.3,
//       builder: (context, scrollController) {
//         return Container(
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: ListView(
//             controller: scrollController,
//             padding: const EdgeInsets.all(16),
//             children: [
//               Center(
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   margin: const EdgeInsets.only(bottom: 16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[400],
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//               ),
//               const Text(
//                 'Priority',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//               ),
//               const SizedBox(height: 8),

//               ...IssueData.issuePriority.map((item) {
//                 bool isSelected = item['name'] == selectedPriority;
//                 return GestureDetector(
//                   onTap: () {
//                     setState(() => selectedPriority = item['name']);
//                     Navigator.pop(context, item['name']);
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.all(12),
//                     margin: const EdgeInsets.only(bottom: 8),
//                     decoration: BoxDecoration(
//                       color: isSelected
//                           ? Colors.blue.shade50
//                           : Colors.transparent,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(item['icon'], color: item['color'], size: 26),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 item['name'],
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 15,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         if (isSelected)
//                           const Icon(Icons.check, color: Colors.blue, size: 22),
//                       ],
//                     ),
//                   ),
//                 );
//               }),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// class IssueTypeBottomSheet extends StatefulWidget {
//   final String selectedType;
//   const IssueTypeBottomSheet({super.key, required this.selectedType});

//   @override
//   State<IssueTypeBottomSheet> createState() => _IssueTypeBottomSheetState();
// }

// class _IssueTypeBottomSheetState extends State<IssueTypeBottomSheet> {
//   String? selectedType;

//   final List<Map<String, dynamic>> issueTypes = [
//     {
//       'name': 'Epic',
//       'description':
//           'Epics track collections of related bugs, stories, and tasks.',
//       'icon': Icons.bolt,
//       'color': Colors.purple,
//     },
//     {
//       'name': 'Task',
//       'description': 'Tasks track small, distinct pieces of work.',
//       'icon': Icons.check_box_outlined,
//       'color': Colors.blue,
//     },
//     {
//       'name': 'Story',
//       'description':
//           'Stories track functionality or features expressed as user goals.',
//       'icon': Icons.bookmark_border,
//       'color': Colors.green,
//     },
//     {
//       'name': 'Feature',
//       'description': 'A broad piece of functionality.',
//       'icon': Icons.grid_view_rounded,
//       'color': Colors.green.shade700,
//     },
//     {
//       'name': 'Request',
//       'description': 'An ask for design assistance.',
//       'icon': Icons.add_box_outlined,
//       'color': Colors.green.shade700,
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     selectedType = widget.selectedType;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return DraggableScrollableSheet(
//       initialChildSize: 0.75,
//       maxChildSize: 0.8,
//       minChildSize: 0.3,
//       builder: (context, scrollController) {
//         return Container(
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: ListView(
//             controller: scrollController,
//             padding: const EdgeInsets.all(16),
//             children: [
//               Center(
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   margin: const EdgeInsets.only(bottom: 16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[400],
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//               ),
//               const Text(
//                 'Issue Type',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'These are the work types you can choose, based on the workflow of the current work type.',
//                 style: TextStyle(color: Colors.black54, fontSize: 14),
//               ),
//               const SizedBox(height: 16),

//               ...issueTypes.map((item) {
//                 bool isSelected = item['name'] == selectedType;
//                 return GestureDetector(
//                   onTap: () {
//                     setState(() => selectedType = item['name']);
//                     Navigator.pop(context, item['name']);
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.all(12),
//                     margin: const EdgeInsets.only(bottom: 8),
//                     decoration: BoxDecoration(
//                       color: isSelected
//                           ? Colors.blue.shade50
//                           : Colors.transparent,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(item['icon'], color: item['color'], size: 26),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 item['name'],
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 15,
//                                 ),
//                               ),
//                               const SizedBox(height: 2),
//                               Text(
//                                 item['description'],
//                                 style: const TextStyle(
//                                   color: Colors.black54,
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         if (isSelected)
//                           const Icon(Icons.check, color: Colors.blue, size: 22),
//                       ],
//                     ),
//                   ),
//                 );
//               }),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
