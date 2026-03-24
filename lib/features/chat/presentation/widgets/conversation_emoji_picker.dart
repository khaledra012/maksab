import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:easy_localization/easy_localization.dart';

class ConversationEmojiPicker extends StatelessWidget {
  final TextEditingController controller;
  const ConversationEmojiPicker({super.key, required this.controller});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      height: 250,
      child: EmojiPicker(
        textEditingController: controller,
        config: Config(
          height: 256,
          checkPlatformCompatibility: true,
          // Background
          emojiViewConfig: EmojiViewConfig(
            backgroundColor: colorScheme.surface,
            emojiSizeMax: 28,
            noRecents: Text(LocaleKeys.no_messages.tr()),
          ),
          categoryViewConfig: CategoryViewConfig(
            backgroundColor: colorScheme.surface,
            iconColor: colorScheme.onSurfaceVariant,
            iconColorSelected: colorScheme.primary,
            indicatorColor: colorScheme.primary,
          ),
          bottomActionBarConfig: BottomActionBarConfig(
            backgroundColor: colorScheme.surface,
            buttonColor: colorScheme.primary,
            buttonIconColor: colorScheme.onPrimary,
          ),
          searchViewConfig: SearchViewConfig(
            backgroundColor: colorScheme.surface,
            hintText: LocaleKeys.search_chats.tr().split(' ').first,
            hintTextStyle: TextStyle(color: colorScheme.onSurfaceVariant),
            inputTextStyle: TextStyle(color: colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}
