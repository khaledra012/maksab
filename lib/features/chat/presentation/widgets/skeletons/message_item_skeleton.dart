import 'dart:math';
import 'package:flutter/material.dart';
import 'package:maksab/core/widgets/shimmer_box.dart';

class MessageItemSkeleton extends StatelessWidget {
  final bool isMyMessage;

  const MessageItemSkeleton({super.key, required this.isMyMessage});

  @override
  Widget build(BuildContext context) {
    // Simulate bubble width variation
    final width = 100 + Random().nextInt(150).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: isMyMessage ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft:
                  isMyMessage
                      ? const Radius.circular(16)
                      : const Radius.circular(4),
              bottomRight:
                  isMyMessage
                      ? const Radius.circular(4)
                      : const Radius.circular(16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ShimmerBox(height: 14, width: width, borderRadius: 4),
              const SizedBox(height: 4),
              const ShimmerBox(height: 10, width: 40, borderRadius: 4),
            ],
          ),
        ),
      ),
    );
  }
}
