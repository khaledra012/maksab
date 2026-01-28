import 'package:flutter/material.dart';
import 'package:tadween/features/chat/presentation/widgets/skeletons/message_item_skeleton.dart';

class ConversationListSkeleton extends StatelessWidget {
  const ConversationListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: 15,
      itemBuilder: (context, index) {
        // Alternate messages for realistic feel
        final isMyMessage = index % 2 == 0;
        return MessageItemSkeleton(isMyMessage: isMyMessage);
      },
    );
  }
}
