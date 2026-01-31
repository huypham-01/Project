import 'package:flutter/material.dart';

class SubtaskSkeleton extends StatelessWidget {
  const SubtaskSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          /// LEFT CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _skeletonBox(width: 42, height: 16),
                    const SizedBox(width: 8),
                    _skeletonBox(width: 48, height: 14),
                  ],
                ),
                const SizedBox(height: 8),
                _skeletonBox(width: double.infinity, height: 14),
              ],
            ),
          ),

          const SizedBox(width: 12),

          /// AVATAR
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 8),

          Icon(Icons.chevron_right, size: 20, color: Colors.grey.shade300),
        ],
      ),
    );
  }

  Widget _skeletonBox({double? width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
