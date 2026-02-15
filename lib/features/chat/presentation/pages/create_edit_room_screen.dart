import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/core/enums/user_role.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/chat/data/models/all_rooms_response.dart';
import 'package:maksab/features/chat/data/models/employees_response.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/chat/data/models/customers_response.dart';
import 'package:maksab/features/chat/data/params/employees_params.dart';
import 'package:maksab/features/chat/data/params/customers_params.dart';
import 'package:maksab/features/chat/domain/usecases/get_employees_usecase.dart';
import 'package:maksab/features/chat/domain/usecases/get_customers_usecase.dart';
import 'package:maksab/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:maksab/injection_container.dart';

class CreateEditRoomScreen extends StatefulWidget {
  final Result? room; // If null, it's create mode

  const CreateEditRoomScreen({super.key, this.room});

  @override
  State<CreateEditRoomScreen> createState() => _CreateEditRoomScreenState();
}

class _CreateEditRoomScreenState extends State<CreateEditRoomScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _employeeSearchController =
      TextEditingController();
  final TextEditingController _customerSearchController =
      TextEditingController();
  final List<int> _selectedUserIds = [];
  final List<int> _selectedCustomerIds = [];

  List<Employee> _employees = [];
  List<Employee> _filteredEmployees = [];
  List<Customer> _customers = [];
  List<Customer> _filteredCustomers = [];

  bool _isLoadingEmployees = false;
  bool _isLoadingCustomers = false;
  int _employeesPage = 1;
  int _customersPage = 1;
  bool _hasMoreEmployees = true;
  bool _hasMoreCustomers = true;

  Timer? _employeeSearchTimer;
  Timer? _customerSearchTimer;

  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();

    if (widget.room != null) {
      _nameController.text = widget.room!.roomName;
      // Pre-fill selected IDs from room data
      _selectedUserIds.addAll(
        widget.room!.roomUsers
            .where((u) => u.userId != null)
            .map((u) => u.userId!.toInt()),
      );
      _selectedCustomerIds.addAll(
        widget.room!.roomCustomers.map((c) => c.customerId.toInt()),
      );
    }

    // Setup search listeners
    _employeeSearchController.addListener(_onEmployeeSearchChanged);
    _customerSearchController.addListener(_onCustomerSearchChanged);

    // Load initial data
    _loadEmployees();
    _loadCustomers();
  }

  void _onEmployeeSearchChanged() {
    _employeeSearchTimer?.cancel();
    final query = _employeeSearchController.text;

    // Immediately filter locally
    _filterEmployees(query);

    // Debounced API call
    _employeeSearchTimer = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        // Only load if filtered list is empty (meaning no local match)
        if (_filteredEmployees.isEmpty && !_isLoadingEmployees) {
          _loadEmployees(search: query);
        }
      } else {
        // When search is cleared, always reload with empty search to get all data
        if (!_isLoadingEmployees) {
          _loadEmployees(search: '');
        }
      }
    });
  }

  void _onCustomerSearchChanged() {
    _customerSearchTimer?.cancel();
    final query = _customerSearchController.text;

    // Immediately filter locally
    _filterCustomers(query);

    // Debounced API call
    _customerSearchTimer = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        // Only load if filtered list is empty (meaning no local match)
        if (_filteredCustomers.isEmpty && !_isLoadingCustomers) {
          _loadCustomers(search: query);
        }
      } else {
        // When search is cleared, always reload with empty search to get all data
        if (!_isLoadingCustomers) {
          _loadCustomers(search: '');
        }
      }
    });
  }

  void _filterEmployees(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredEmployees = _employees;
      } else {
        _filteredEmployees =
            _employees
                .where(
                  (emp) =>
                      emp.userName.toLowerCase().contains(query.toLowerCase()),
                )
                .toList();
      }
    });
  }

  void _filterCustomers(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCustomers = _customers;
      } else {
        _filteredCustomers =
            _customers
                .where(
                  (cust) => cust.customerName.toLowerCase().contains(
                    query.toLowerCase(),
                  ),
                )
                .toList();
      }
    });
  }

  Future<void> _loadEmployees({bool loadMore = false, String? search}) async {
    if (_isLoadingEmployees ||
        (!loadMore && !_hasMoreEmployees && search == null)) {
      return;
    }

    setState(() {
      _isLoadingEmployees = true;
      if (!loadMore) _employeesPage = 1;
    });

    final params = EmployeesParams(
      page: _employeesPage,
      limit: 25,
      search: search ?? '',
    );

    final result = await sl<GetEmployeesUseCase>()(params);
    result.fold(
      (failure) {
        setState(() {
          _isLoadingEmployees = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                LocaleKeys.errorsMessage_failed_to_load_employees.tr(
                  args: [failure.message],
                ),
              ),
            ),
          );
        }
      },
      (response) {
        setState(() {
          if (loadMore) {
            _employees.addAll(response.data.results);
            // Re-filter after adding new items
            _filterEmployees(_employeeSearchController.text);
          } else {
            _employees = response.data.results;
            _filteredEmployees = response.data.results;
          }
          _hasMoreEmployees = response.data.meta.hasNextPage;
          _employeesPage = response.data.meta.nextPage;
          _isLoadingEmployees = false;
        });
      },
    );
  }

  Future<void> _loadCustomers({bool loadMore = false, String? search}) async {
    if (_isLoadingCustomers ||
        (!loadMore && !_hasMoreCustomers && search == null)) {
      return;
    }

    setState(() {
      _isLoadingCustomers = true;
      if (!loadMore) _customersPage = 1;
    });

    final params = CustomersParams(
      page: _customersPage,
      limit: 25,
      search: search ?? '',
    );

    final result = await sl<GetCustomersUseCase>()(params);
    result.fold(
      (failure) {
        setState(() {
          _isLoadingCustomers = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                LocaleKeys.errorsMessage_failed_to_load_customers.tr(
                  args: [failure.message],
                ),
              ),
            ),
          );
        }
      },
      (response) {
        setState(() {
          if (loadMore) {
            _customers.addAll(response.data.results);
            // Re-filter after adding new items
            _filterCustomers(_customerSearchController.text);
          } else {
            _customers = response.data.results;
            _filteredCustomers = response.data.results;
          }
          _hasMoreCustomers = response.data.meta.hasNextPage;
          _customersPage = response.data.meta.nextPage;
          _isLoadingCustomers = false;
        });
      },
    );
  }

  void _saveRoom() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(LocaleKeys.please_enter_room_name.tr())),
      );
      return;
    }

    final cubit = context.read<ChatCubit>();
    if (widget.room == null) {
      cubit.createRoom(
        name: _nameController.text.trim(),
        users: _selectedUserIds,
        customers: _selectedCustomerIds,
      );
    } else {
      cubit.updateRoom(
        roomId: widget.room!.roomId.toInt(),
        name: _nameController.text.trim(),
        users: _selectedUserIds,
        customers: _selectedCustomerIds,
      );
    }
    // Don't pop here - BlocListener will handle navigation after success
  }

  @override
  void dispose() {
    _nameController.dispose();
    _employeeSearchController.dispose();
    _customerSearchController.dispose();
    _employeeSearchTimer?.cancel();
    _customerSearchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    final user = context.read<LoginInfoCubit>().user;
    bool showCustomers = true;
    if (user != null && user.isEmployee) {
      final role = user.employeeUser?.userRole?.roleKey;
      final section = user.employeeUser?.userSection?.sectionKey;
      final subSection = user.employeeUser?.userSubSection?.subSectionKey;
      if (role == UserRoleEnum.head &&
          subSection != UserSubSectionEnum.technical &&
          subSection != UserSubSectionEnum.accountManager &&
          section != UserSectionEnum.accountManager) {
        showCustomers = false;
      }
    }

    return BlocListener<ChatCubit, ChatState>(
      listener: (context, state) {
        if (state is ChatRoomGetOrCreateSuccess) {
          if (_isNavigating) return;
          _isNavigating = true;

          // Room created/updated successfully
          appNavigator.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.room == null
                    ? 'Room created successfully!'
                    : 'Room updated successfully!',
              ),
            ),
          );
        } else if (state is ChatError) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.room == null ? 'Create Room' : 'Edit Room'),
          actions: [
            TextButton(
              onPressed: _saveRoom,
              child: Text(
                widget.room == null ? 'Create' : 'Save',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Room Name Section
              Text(
                'Room Name',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                style: TextStyle(color: textColor),
                onTapOutside: (event) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: LocaleKeys.enter_room_name.tr(),
                  hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Employees Section
              _buildSectionHeader(
                'Users (Employees)',
                '${_selectedUserIds.length} selected',
                textColor,
              ),
              const SizedBox(height: 12),
              _buildSearchField(
                controller: _employeeSearchController,
                hintText: LocaleKeys.search_users.tr(),
                isDark: isDark,
                textColor: textColor,
              ),
              const SizedBox(height: 12),
              _buildMembersList(
                label: LocaleKeys.employees.tr(),
                items:
                    _filteredEmployees
                        .map((e) => {'id': e.userId, 'name': e.userName})
                        .toList(),
                selectedIds: _selectedUserIds,
                isLoading: _isLoadingEmployees,
                hasMore: _hasMoreEmployees,
                onLoadMore: () => _loadEmployees(loadMore: true),
                textColor: textColor,
                isDark: isDark,
              ),
              const SizedBox(height: 24),

              if (showCustomers) ...[
                // Customers Section
                _buildSectionHeader(
                  'Clients (Customers)',
                  '${_selectedCustomerIds.length} selected',
                  textColor,
                ),
                const SizedBox(height: 12),
                _buildSearchField(
                  controller: _customerSearchController,
                  hintText: LocaleKeys.search_clients.tr(),
                  isDark: isDark,
                  textColor: textColor,
                ),
                const SizedBox(height: 12),
                _buildMembersList(
                  label: LocaleKeys.customers.tr(),
                  items:
                      _filteredCustomers
                          .map(
                            (c) => {'id': c.customerId, 'name': c.customerName},
                          )
                          .toList(),
                  selectedIds: _selectedCustomerIds,
                  isLoading: _isLoadingCustomers,
                  hasMore: _hasMoreCustomers,
                  onLoadMore: () => _loadCustomers(loadMore: true),
                  textColor: textColor,
                  isDark: isDark,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: textColor.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField({
    required TextEditingController controller,
    required String hintText,
    required bool isDark,
    required Color textColor,
  }) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        return TextField(
          controller: controller,
          onTapOutside: (event) => FocusScope.of(context).unfocus(),
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
            prefixIcon: Icon(
              Icons.search,
              color: textColor.withValues(alpha: 0.5),
            ),
            suffixIcon:
                value.text.isNotEmpty
                    ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: textColor.withValues(alpha: 0.5),
                      ),
                      onPressed: () {
                        controller.clear();
                        // The listener will handle filtering
                      },
                    )
                    : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMembersList({
    required String label,
    required List<Map<String, dynamic>> items,
    required List<int> selectedIds,
    required bool isLoading,
    required bool hasMore,
    required VoidCallback? onLoadMore,
    required Color textColor,
    required bool isDark,
  }) {
    final scrollController = ScrollController();

    // Setup scroll listener for pagination
    scrollController.addListener(() {
      if (scrollController.hasClients &&
          scrollController.position.pixels >=
              scrollController.position.maxScrollExtent * 0.8) {
        if (!isLoading && hasMore && onLoadMore != null) {
          onLoadMore();
        }
      }
    });

    return Container(
      height: 300, // Fixed height to prevent layout shifts
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).primaryColor),
      ),
      child: Stack(
        children: [
          // Main content
          if (items.isEmpty && !isLoading)
            Center(
              child: Text(
                'No $label found',
                style: TextStyle(color: textColor.withValues(alpha: 0.5)),
              ),
            )
          else
            ListView.builder(
              controller: scrollController,
              itemCount: items.length + (hasMore && !isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == items.length) {
                  // Show loading indicator at bottom when loading more
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final item = items[index];
                final isSelected = selectedIds.contains(item['id']);
                return CheckboxListTile(
                  title: Text(item['name'], style: TextStyle(color: textColor)),
                  value: isSelected,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        selectedIds.add(item['id']);
                      } else {
                        selectedIds.remove(item['id']);
                      }
                    });
                  },
                  activeColor: const Color(0xFF80D8FF),
                  checkColor: Colors.black,
                  dense: true,
                );
              },
            ),

          // Loading overlay - only show when loading initial search results
          if (isLoading && items.isEmpty)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
    );
  }
}
