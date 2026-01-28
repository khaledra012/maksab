import 'package:flutter/material.dart';
import 'package:tadween/core/widgets/shimmer_box.dart';

class RoomItemSkeleton extends StatelessWidget {
  const RoomItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // We wrap with Shimmer.fromColors if ShimmerBox doesn't do it internally.
    // ShimmerBox provided by user just draws a Container.
    // So we need to wrap the whole list item or list with Shimmer.fromColors.
    // However, usually Shimmer widgets encapsulate the effect.
    // Let's check if ShimmerBox is just a box or has the effect.
    // The viewed file `shimmer_box.dart` is just a Container with color white.
    // It DOES NOT have the shimmer effect.
    // So I need to wrap the list in Shimmer.fromColors from `shimmer` package.
    // Assuming `shimmer` package is available (common in Flutter).
    // I will use `Shimmer.fromColors` in the parent or here.
    // Better here or in the ListSkeleton.

    // final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          ShimmerBox(height: 70, width: 65, borderRadius: 12),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title line
                Row(
                  children: [
                    Expanded(
                      child: ShimmerBox(
                        height: 16,
                        width: double.infinity,
                        borderRadius: 4,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ShimmerBox(height: 12, width: 40, borderRadius: 4), // Time
                  ],
                ),
                const SizedBox(height: 8),
                // Message line
                ShimmerBox(height: 14, width: 200, borderRadius: 4),
                const SizedBox(height: 8),
                // Footer line
                Row(
                  children: [
                    ShimmerBox(height: 12, width: 100, borderRadius: 4),
                    const Spacer(),
                    ShimmerBox(height: 14, width: 40, borderRadius: 4), // Tag
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
