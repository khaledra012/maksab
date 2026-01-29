import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/features/chat/data/models/all_rooms_response.dart';
import 'package:tadween/features/chat/data/models/employees_response.dart';
import 'package:tadween/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tadween/features/chat/presentation/pages/converstaion_screen.dart';
import 'package:tadween/features/chat/presentation/widgets/modern_room_item_card.dart';
import 'package:tadween/features/chat/presentation/widgets/skeletons/room_list_skeleton.dart';
import 'package:tadween/features/home/presentation/cubit/bottom_nav_cubit.dart';
import 'package:tadween/features/home/presentation/widgets/app_drawer.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';
import 'package:tadween/features/chat/presentation/pages/create_edit_room_screen.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/core/enums/user_role.dart';
import 'package:tadween/features/chat/presentation/widgets/employee_selection_sheet.dart';

class AllRoomsScreen extends StatefulWidget {
  const AllRoomsScreen({super.key});

  @override
  State<AllRoomsScreen> createState() => _AllRoomsScreenState();
}

class _AllRoomsScreenState extends State<AllRoomsScreen> {
  final _scrollController = ScrollController();
  String _searchQuery = '';
  bool _sortAscending = false;
  RoomFilter _selectedFilter = RoomFilter.all;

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

    // Apply sorting by last message time
    filtered.sort((a, b) {
      final aTime = a.lastMessage?.messageCreatedAt ?? DateTime(1970);
      final bTime = b.lastMessage?.messageCreatedAt ?? DateTime(1970);
      return _sortAscending ? aTime.compareTo(bTime) : bTime.compareTo(aTime);
    });

    return filtered;
  }

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ChatCubit>();
    final currentState = cubit.state;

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
    final colorScheme = Theme.of(context).colorScheme;

    return Builder(
      builder: (context) {
        return BlocListener<ChatCubit, ChatState>(
          listener: (context, state) {
            if (state is ChatAuthenticationError) {
              sl<BottomNavCubit>().changeIndex(0);
            }

            if (state is ChatRoomGetOrCreateSuccess) {
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  appNavigator.push(
                    screen: ConversationScreen(
                      roomName: state.room.roomName,
                      roomId: state.roomId,
                    ),
                  );
                }
              });
            }
          },
          child: Scaffold(
            backgroundColor: colorScheme.surfaceContainerLowest,
            drawer: isEmployee ? const AppDrawer() : null,
            appBar: AppBar(
              backgroundColor: colorScheme.surface,
              elevation: 0,
              title: Text(
                LocaleKeys.chats.tr(),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.sp),
              ),
              centerTitle: true,
              actions: [_buildSortButton(), SizedBox(width: 8)],
            ),
            body: Column(
              children: [
                if (isEmployee) _buildEmployeeControls(context),
                _buildFilterTabs(),
                SizedBox(height: 8),
                _buildSearchBar(),
                Expanded(
                  child: BlocBuilder<ChatCubit, ChatState>(
                    builder: (context, state) {
                      List<Result>? rooms;
                      bool hasMore = false;
                      if (state is ChatInitial || state is ChatRoomsLoading) {
                        return const RoomListSkeleton();
                      }
                      if (state is ChatError) {
                        return _buildErrorView(state.message);
                      }

                      if (state is ChatRoomsLoaded) {
                        rooms = state.rooms;
                        hasMore = state.hasMore;
                      } else if (state is ChatMessagesLoaded) {
                        rooms = state.rooms;
                        hasMore = state.hasMoreRooms;
                      }

                      if (rooms == null || rooms.isEmpty) {
                        return _buildEmptyView(
                          LocaleKeys.no_chats_available.tr(),
                        );
                      }

                      final filteredRooms = _getFilteredAndSortedRooms(rooms);

                      if (filteredRooms.isEmpty) {
                        return _buildEmptyView('No rooms found');
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          context.read<ChatCubit>().loadAllRooms(refresh: true);
                        },
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          itemCount: filteredRooms.length + (hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= filteredRooms.length) {
                              return _buildLoadingIndicator();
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

                            return ModernRoomItemCard(
                              key: ValueKey(
                                'room_${room.roomId}_${room.roomIsFavorite}',
                              ),
                              room: room,
                              onTap: () {
                                appNavigator.push(
                                  screen: ConversationScreen(
                                    roomName: room.roomName,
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

  Widget _buildSortButton() {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(right: 16.w),
      child: InkWell(
        onTap: () {
          setState(() {
            _sortAscending = !_sortAscending;
          });
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _sortAscending ? Icons.sort_rounded : Icons.sort_rounded,
                size: 18.sp,
                color: colorScheme.primary,
              ),
              SizedBox(width: 4.w),
              Text(
                _sortAscending ? 'Oldest' : 'Newest',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
      child: TextField(
        onTapOutside: (event) => FocusScope.of(context).unfocus(),
        decoration: InputDecoration(
          hintText: LocaleKeys.search_chats.tr(),
          hintStyle: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.4),
            fontSize: 14.sp,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.primary,
            size: 22.sp,
          ),
          filled: true,
          fillColor: colorScheme.surface,
          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide(
              color: colorScheme.onSurface.withValues(alpha: 0.05),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide(
              color: colorScheme.primary.withValues(alpha: 0.2),
            ),
          ),
          suffixIcon:
              _searchQuery.isNotEmpty
                  ? IconButton(
                    icon: Icon(Icons.close_rounded, size: 20.sp),
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  )
                  : null,
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      height: 48.h,
      margin: EdgeInsets.only(top: 8.h),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        children: [
          _buildTabItem(
            label: LocaleKeys.all_rooms.tr(),
            filter: RoomFilter.all,
          ),
          SizedBox(width: 8.w),
          _buildTabItem(
            label: LocaleKeys.private_rooms.tr(),
            filter: RoomFilter.private,
          ),
          SizedBox(width: 8.w),
          _buildTabItem(
            label: LocaleKeys.group_rooms.tr(),
            filter: RoomFilter.groups,
          ),
          SizedBox(width: 8.w),
          _buildTabItem(
            label: LocaleKeys.favorite_rooms.tr(),
            filter: RoomFilter.favorites,
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({required String label, required RoomFilter filter}) {
    final isSelected = _selectedFilter == filter;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(25.r),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                  : [],
          border: Border.all(
            color:
                isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurface.withValues(alpha: 0.1),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color:
                  isSelected
                      ? Colors.white
                      : colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 13.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeeControls(BuildContext context) {
    final user = context.read<LoginInfoCubit>().user;
    final role = user?.employeeUser?.userRole?.roleKey;
    final section = user?.employeeUser?.userSection?.sectionKey;
    final colorScheme = Theme.of(context).colorScheme;

    final canCreateRoom =
        role == UserRoleEnum.administrator ||
        role == UserRoleEnum.head ||
        section == UserSectionEnum.accountManager;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24.r),
          bottomRight: Radius.circular(24.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _showEmployeeSearchDialog(context),
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: colorScheme.onSurface.withValues(alpha: 0.05),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_search_rounded,
                      color: colorScheme.primary,
                      size: 22.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'Direct Message',
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (canCreateRoom) ...[
            SizedBox(width: 12.w),
            InkWell(
              onTap: () => _showRoomActionDialog(context),
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 64.sp,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.1),
          ),
          SizedBox(height: 16.h),
          Text(
            message,
            style: TextStyle(
              fontSize: 16.sp,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.4),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red, size: 48.sp),
            SizedBox(height: 16.h),
            Text(
              message,
              style: TextStyle(color: Colors.red, fontSize: 14.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () {
                context.read<ChatCubit>().loadAllRooms(refresh: true);
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(LocaleKeys.retry.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: CircularProgressIndicator.adaptive(),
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
    final loginInfo = context.read<LoginInfoCubit>().user!;
    final cubit = context.read<ChatCubit>();

    cubit.getOrCreateRoom(
      otherName: employee.userName,
      otherId: employee.userId,
      currentUserId: loginInfo.id.toInt(),
      currentUserName: loginInfo.name,
    );
  }
}

enum RoomFilter { all, private, groups, favorites }
