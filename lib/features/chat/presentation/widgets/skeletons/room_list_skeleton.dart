import 'package:flutter/material.dart';
import 'package:tadween/features/chat/presentation/widgets/skeletons/room_item_skeleton.dart';

class RoomListSkeleton extends StatelessWidget {
  const RoomListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: 10,
      itemBuilder: (context, index) => const RoomItemSkeleton(),
    );
  }
}
