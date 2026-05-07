// ignore_for_file: use_build_context_synchronously

import 'package:easy_localization/easy_localization.dart';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/features/chat/data/models/all_rooms_response.dart';
import 'package:maksab/features/chat/data/models/employees_response.dart';
import 'package:maksab/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:maksab/features/chat/presentation/pages/converstaion_screen.dart';
import 'package:maksab/features/chat/presentation/widgets/room_cart_item.dart';
import 'package:maksab/features/chat/presentation/widgets/skeletons/room_list_skeleton.dart';
import 'package:maksab/features/home/presentation/cubit/bottom_nav_cubit.dart';
import 'package:maksab/features/home/presentation/widgets/app_drawer.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';
import 'package:maksab/features/chat/presentation/pages/create_edit_room_screen.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/core/enums/user_role.dart';
import 'package:maksab/features/chat/presentation/widgets/employee_selection_sheet.dart';

class AllRoomsScreen extends StatefulWidget {
  const AllRoomsScreen({super.key});

  @override
  State<AllRoomsScreen> createState() => _AllRoomsScreenState();
}

class _AllRoomsScreenState extends State<AllRoomsScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _sortAscending = false;
  RoomFilter _selectedFilter = RoomFilter.all;
  Employee? _pendingSelectedEmployee;

  List<Result> _getFilteredAndSortedRooms(List<Result> rooms) {
    var filtered = rooms;

    // Apply tab filter
    switch (_selectedFilter) {
      case RoomFilter.favorites:
        filtered =
            filtered.where((room) => room.roomIsFavorite == true).toList();
        break;
      case RoomFilter.private:
        filtered =
            filtered.where((room) => room.roomType == 'Private').toList();
        break;
      case RoomFilter.groups:
        filtered = filtered.where((room) => room.roomType == 'Group').toList();
        break;
      case RoomFilter.all:
        // No additional filtering
        break;
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered =
          filtered
              .where(
                (room) => room.roomName.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
              )
              .toList();
    }

    final now = DateTime.now();
    // Apply sorting with unread priority
    filtered.sort((a, b) {
      // Priority 1: Unread Status (Unread rooms come first)
      final aHasUnread = (a.unreadCount ?? 0) > 0;
      final bHasUnread = (b.unreadCount ?? 0) > 0;

      if (aHasUnread != bHasUnread) {
        // If a has unread, it comes first (return -1)
        // If b has unread, it comes first (return 1)
        return aHasUnread ? -1 : 1;
      }

      // Priority 2: Time-based sorting
      final aMsgTime = a.lastMessage?.messageCreatedAt;
      final aRoomTime = a.roomCreatedAt;
      final bMsgTime = b.lastMessage?.messageCreatedAt;
      final bRoomTime = b.roomCreatedAt;

      // Interaction time: Message time if exists, otherwise room creation time + 2 days boost
      // We boost by 2 days because the backend sends dates from 2 days ago for new rooms.
      // We cap it at 'now' so it doesn't stay in the future and block new messages.
      final aRawTime =
          aMsgTime ?? (aRoomTime?.add(const Duration(days: 2)) ?? now);
      final bRawTime =
          bMsgTime ?? (bRoomTime?.add(const Duration(days: 2)) ?? now);

      final DateTime aEffective = aRawTime.isAfter(now) ? now : aRawTime;
      final DateTime bEffective = bRawTime.isAfter(now) ? now : bRawTime;

      if (aEffective != bEffective) {
        return _sortAscending
            ? aEffective.compareTo(bEffective)
            : bEffective.compareTo(aEffective);
      }

      // Tie-breaker 1: REAL messages win over boosted empty rooms if times are equal (capped to now)
      final aHasMsg = aMsgTime != null;
      final bHasMsg = bMsgTime != null;
      if (aHasMsg != bHasMsg) {
        return _sortAscending ? (aHasMsg ? 1 : -1) : (aHasMsg ? -1 : 1);
      }

      // Final Tie-breaker: RoomId (Newer rooms have higher IDs)
      final aId = a.roomId.toInt();
      final bId = b.roomId.toInt();
      return _sortAscending ? aId.compareTo(bId) : bId.compareTo(aId);
    });

    log('--- Final Sorted Room Order ---');
    for (var i = 0; i < filtered.length; i++) {
      final r = filtered[i];
      final displayTime = r.lastMessage?.messageCreatedAt ?? r.roomCreatedAt;
      log(
        '#$i: ${r.roomName} (ID: ${r.roomId}, Unread: ${r.unreadCount}, RawTime: $displayTime, HasMsg: ${r.lastMessage != null})',
      );
    }
    log('-------------------------------');

    return filtered;
  }

  int? _lastNavigatedRoomId;
  DateTime? _lastNavigationTime;

  @override
  void initState() {
    super.initState();
    // Don't force refresh to preserve cached room data (including favorite status)
    // The cubit will load rooms if needed, and the user can pull-to-refresh if they want fresh data
    final cubit = context.read<ChatCubit>();
    final currentState = cubit.state;

    // Only refresh if we don't have rooms loaded yet
    if (currentState is! ChatRoomsLoaded &&
        currentState is! ChatMessagesLoaded) {
      cubit.loadAllRooms(refresh: true);
    }

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      context.read<ChatCubit>().loadMoreRooms();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showRoomActionDialog(BuildContext context, {Result? room}) {
    appNavigator.push(screen: CreateEditRoomScreen(room: room));
  }

  void deleteRoom(int roomId) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(LocaleKeys.delete.tr()),
            content: Text(LocaleKeys.are_you_sure_you_want_to_delete.tr()),
            actions: [
              TextButton(
                onPressed: () => appNavigator.pop(),
                child: Text(LocaleKeys.cancel.tr()),
              ),
              TextButton(
                onPressed: () {
                  context.read<ChatCubit>().deleteRoom(roomId);
                  appNavigator.pop();
                },
                child: Text(
                  LocaleKeys.delete.tr(),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEmployee = context.read<LoginInfoCubit>().isEmployee;
    return Builder(
      builder: (context) {
        return BlocListener<ChatCubit, ChatState>(
          listener: (context, state) {
            if (state is ChatAuthenticationError) {
              sl<BottomNavCubit>().changeIndex(0);
            }
            // Handle navigation after GetOrCreate room
            if (state is ChatRoomGetOrCreateSuccess) {
              // Protection against duplicate pushes
              final now = DateTime.now();
              if (_lastNavigatedRoomId == state.roomId &&
                  _lastNavigationTime != null &&
                  now.difference(_lastNavigationTime!) <
                      const Duration(seconds: 2)) {
                log(
                  '🛡️ Duplicate navigation prevented for roomId: ${state.roomId}',
                );
                return;
              }

              _lastNavigatedRoomId = state.roomId;
              _lastNavigationTime = now;

              // Navigate to conversation screen
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  final currentUser = context.read<LoginInfoCubit>().user;
                  String displayName = state.room.roomName;

                  // Logic to get the other user's name if it's a private chat
                  if (_pendingSelectedEmployee != null) {
                    displayName = _pendingSelectedEmployee!.userName;
                    _pendingSelectedEmployee = null; // Reset after usage
                  } else if (state.room.roomType == 'Private' &&
                      currentUser != null) {
                    try {
                      // Try to find other Employee
                      final otherUser = state.room.roomUsers.firstWhere(
                        (u) => u.userId != currentUser.id,
                      );
                      if (otherUser.userName != null &&
                          otherUser.userName!.isNotEmpty) {
                        displayName = otherUser.userName!;
                      }
                    } catch (e) {
                      // If not found in users, check customers
                      if (state.room.roomCustomers.isNotEmpty) {
                        displayName =
                            state.room.roomCustomers.first.customerName;
                      }
                    }
                  }

                  appNavigator.push(
                    screen: ConversationScreen(
                      roomName: displayName,
                      roomId: state.roomId,
                    ),
                  );
                }
              });
            }
          },
          child: Scaffold(
            drawer: isEmployee ? const AppDrawer() : null,
            appBar: AppBar(
              title: Text(LocaleKeys.chats.tr()),
              centerTitle: true,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _sortAscending = !_sortAscending;
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color:
                            Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.outline.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _sortAscending
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            size: 16,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _sortAscending
                                ? LocaleKeys.oldest.tr()
                                : LocaleKeys.newest.tr(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color:
                                  Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                if (isEmployee) _buildEmployeeControls(context),
                _buildFilterTabs(),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    onTapOutside: (event) => FocusScope.of(context).unfocus(),
                    decoration: InputDecoration(
                      hintText: LocaleKeys.search_chats.tr(),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon:
                          _searchQuery.isNotEmpty
                              ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                              : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                // Rooms list
                Expanded(
                  child: BlocBuilder<ChatCubit, ChatState>(
                    builder: (context, state) {
                      List<Result>? rooms;
                      bool hasMore = false;
                      if (state is ChatInitial || state is ChatRoomsLoading) {
                        return const RoomListSkeleton();
                      }
                      if (state is ChatError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                state.message,
                                style: const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  context.read<ChatCubit>().loadAllRooms(
                                    refresh: true,
                                  );
                                },
                                child: Text(LocaleKeys.retry.tr()),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state is ChatRoomsLoaded) {
                        rooms = state.rooms;
                        hasMore = state.hasMore;
                      } else if (state is ChatMessagesLoaded) {
                        rooms = state.rooms;
                        hasMore = state.hasMoreRooms;
                      }

                      if (rooms == null || rooms.isEmpty) {
                        return Center(
                          child: Text(
                            LocaleKeys.no_chats_available.tr(),
                            style: const TextStyle(fontSize: 16),
                          ),
                        );
                      }

                      final filteredRooms = _getFilteredAndSortedRooms(rooms);

                      if (filteredRooms.isEmpty) {
                        return const Center(
                          child: Text(
                            'No rooms found',
                            style: TextStyle(fontSize: 16),
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          context.read<ChatCubit>().loadAllRooms(refresh: true);
                        },
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(8),
                          itemCount: filteredRooms.length + (hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= filteredRooms.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final room = filteredRooms[index];
                            final user = context.read<LoginInfoCubit>().user;
                            final isAdministrator =
                                user?.employeeUser?.userRole?.roleKey ==
                                UserRoleEnum.administrator;
                            final isCreator =
                                room.roomCreator?.userId == user?.id;
                            final isEmployee = user?.isEmployee ?? false;
                            final canEditDelete =
                                isEmployee && (isAdministrator || isCreator);

                            final displayName = _getRoomDisplayName(
                              room,
                              user?.id,
                            );
                            final lastInteractionTime =
                                room.lastMessage?.messageCreatedAt ??
                                room.roomCreatedAt;
                            return RoomItemCard(
                              key: ValueKey(
                                'room_${room.roomId}_${room.roomIsFavorite}_$lastInteractionTime',
                              ),
                              room: room,
                              currentUserId: user?.id,
                              onTap: () {
                                appNavigator.push(
                                  screen: ConversationScreen(
                                    roomName: displayName,
                                    roomId: room.roomId.toInt(),
                                  ),
                                );
                              },
                              onPinToggle: () {
                                context
                                    .read<ChatCubit>()
                                    .socketService
                                    .roomFavorite(room.roomId.toInt());
                              },
                              onEdit:
                                  canEditDelete
                                      ? () => _showRoomActionDialog(
                                        context,
                                        room: room,
                                      )
                                      : null,
                              onDelete:
                                  canEditDelete
                                      ? () => deleteRoom(room.roomId.toInt())
                                      : null,
                            );
                          },
                        ),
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

  String _getRoomDisplayName(Result room, num? currentUserId) {
    if (room.roomType == 'Private' && currentUserId != null) {
      try {
        // Try to find other Employee
        final otherUser = room.roomUsers.firstWhere(
          (u) => u.userId != currentUserId,
        );
        if (otherUser.userName != null && otherUser.userName!.isNotEmpty) {
          return otherUser.userName!;
        }
      } catch (_) {
        // If not found in users, check customers
        if (room.roomCustomers.isNotEmpty) {
          return room.roomCustomers.first.customerName;
        }

        // Fallback for missing other user (likely Admin)
        return 'Administrator';
      }
    }
    return room.roomName;
  }

  Widget _buildFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          _buildTabItem(
            label: LocaleKeys.all_rooms.tr(),
            filter: RoomFilter.all,
          ),
          const SizedBox(width: 8),
          _buildTabItem(
            label: LocaleKeys.private_rooms.tr(),
            filter: RoomFilter.private,
          ),
          const SizedBox(width: 8),
          _buildTabItem(
            label: LocaleKeys.group_rooms.tr(),
            filter: RoomFilter.groups,
          ),
          const SizedBox(width: 8),
          _buildTabItem(
            label: LocaleKeys.favorite_rooms.tr(),
            filter: RoomFilter.favorites,
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeControls(BuildContext context) {
    final user = context.read<LoginInfoCubit>().user;
    final role = user?.employeeUser?.userRole?.roleKey;
    final section = user?.employeeUser?.userSection?.sectionKey;
    final subSection = user?.employeeUser?.userSubSection?.subSectionKey;

    final canCreateRoom =
        role == UserRoleEnum.administrator ||
        role == UserRoleEnum.head ||
        section == UserSectionEnum.accountManager ||
        subSection == UserSubSectionEnum.accountManager;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _showEmployeeSearchDialog(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: Theme.of(context).hintColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        LocaleKeys.select_employee_for_dm.tr(),
                        style: TextStyle(
                          color: Theme.of(context).hintColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (canCreateRoom) ...[
            const SizedBox(width: 12),
            InkWell(
              onTap: () => _showRoomActionDialog(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.3),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showEmployeeSearchDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => EmployeeSelectionSheet(
            onSelect: (employee) {
              Navigator.pop(context);
              _selectEmployee(employee);
            },
          ),
    );
  }

  void _selectEmployee(Employee employee) {
    setState(() {
      _pendingSelectedEmployee = employee;
    });
    final loginInfo = context.read<LoginInfoCubit>().user!;
    final cubit = context.read<ChatCubit>();

    // Call getOrCreateRoom
    cubit.getOrCreateRoom(
      otherName: employee.userName,
      otherId: employee.userId,
      currentUserId: loginInfo.id.toInt(),
      currentUserName: loginInfo.name,
    );
  }

  Widget _buildTabItem({required String label, required RoomFilter filter}) {
    final isSelected = _selectedFilter == filter;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isSelected
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Theme.of(context).primaryColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

enum RoomFilter { all, private, groups, favorites }
