import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/features/chat/data/models/all_rooms_response.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class RoomInfoSheet extends StatelessWidget {
  const RoomInfoSheet({super.key, required this.room});

  final Result? room;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              room!.roomName,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  if (room!.roomCreator != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.greyDark),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.star, size: 18),
                        ),
                        title: Row(
                          spacing: 4,
                          children: [
                            Text(
                              room!.roomCreator!.userName ??
                                  LocaleKeys.creator.tr(),
                            ),
                            Text(
                              "(${LocaleKeys.creator.tr()})",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          room!.roomCreator!.userOnlineStatus.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: room!.roomCreator!.userOnlineStatus.color,
                          ),
                        ),
                      ),
                    ),
                  ...room!.roomUsers.map(
                    (u) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.greyDark),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person, size: 18),
                        ),
                        title: Text(u.userName ?? LocaleKeys.unknown.tr()),
                        subtitle: Text(
                          u.userOnlineStatus.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: u.userOnlineStatus.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...room!.roomCustomers.map(
                    (c) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.greyDark),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline, size: 18),
                        ),
                        title: Text(c.customerName),
                        subtitle: Text(
                          c.customerOnlineStatus.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: c.customerOnlineStatus.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
