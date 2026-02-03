import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/core/enums/user_role.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/chat/data/models/all_rooms_response.dart';
import 'package:maksab/features/chat/data/models/customers_response.dart';
import 'package:maksab/features/chat/data/models/employees_response.dart';
import 'package:maksab/features/chat/data/params/customers_params.dart';
import 'package:maksab/features/chat/data/params/employees_params.dart';
import 'package:maksab/features/chat/domain/usecases/get_customers_usecase.dart';
import 'package:maksab/features/chat/domain/usecases/get_employees_usecase.dart';
import 'package:maksab/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:maksab/generated/lib/generated/LocaleKeys.g.dart';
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

    // Only filter locally first
    _filterEmployees(query);

    // Only load from API if query is not empty and we don't have filtered results
    _employeeSearchTimer = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        // Only load if filtered list is empty (meaning no local match)
        if (_filteredEmployees.isEmpty && !_isLoadingEmployees) {
          _loadEmployees(search: query);
        }
      } else {
        // Reload all when search is cleared
        _loadEmployees();
      }
    });
  }

  void _onCustomerSearchChanged() {
    _customerSearchTimer?.cancel();
    final query = _customerSearchController.text;

    // Only filter locally first
    _filterCustomers(query);

    // Only load from API if query is not empty and we don't have filtered results
    _customerSearchTimer = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        // Only load if filtered list is empty (meaning no local match)
        if (_filteredCustomers.isEmpty && !_isLoadingCustomers) {
          _loadCustomers(search: query);
        }
      } else {
        // Reload all when search is cleared
        _loadCustomers();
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
      search: search ?? _employeeSearchController.text,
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
      search: search ?? _customerSearchController.text,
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
    appNavigator.pop();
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

    return Scaffold(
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
              decoration: InputDecoration(
                hintText: LocaleKeys.enter_room_name.tr(),
                hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
                filled: true,
                fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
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
    return TextField(
      controller: controller,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
        prefixIcon: Icon(Icons.search, color: textColor.withValues(alpha: 0.5)),
        suffixIcon:
            controller.text.isNotEmpty
                ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: textColor.withValues(alpha: 0.5),
                  ),
                  onPressed: () {
                    controller.clear();
                    if (controller == _employeeSearchController) {
                      _filterEmployees('');
                    } else {
                      _filterCustomers('');
                    }
                  },
                )
                : null,
        filled: true,
        fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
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
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2C) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
        ),
      ),
      child:
          items.isEmpty && !isLoading
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'No $label found',
                    style: TextStyle(color: textColor.withValues(alpha: 0.5)),
                  ),
                ),
              )
              : ListView.builder(
                controller: scrollController,
                shrinkWrap: true,
                itemCount: items.length + (hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == items.length) {
                    // Show loading indicator at bottom when loading more
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child:
                            isLoading
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : const SizedBox.shrink(),
                      ),
                    );
                  }
                  final item = items[index];
                  final isSelected = selectedIds.contains(item['id']);
                  return CheckboxListTile(
                    title: Text(
                      item['name'],
                      style: TextStyle(color: textColor),
                    ),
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
    );
  }
}
