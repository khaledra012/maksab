import 'package:flutter/material.dart';
import 'package:tadween/features/chat/data/models/all_rooms_response.dart';
import 'package:tadween/features/chat/data/models/employees_response.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/features/chat/data/models/customers_response.dart';
import 'package:tadween/features/chat/data/params/employees_params.dart';
import 'package:tadween/features/chat/data/params/customers_params.dart';
import 'package:tadween/features/chat/domain/usecases/get_employees_usecase.dart';
import 'package:tadween/features/chat/domain/usecases/get_customers_usecase.dart';
import 'package:tadween/injection_container.dart';

class RoomActionDialog extends StatefulWidget {
  final Result? room; // If null, it's create mode
  final Function(String name, List<int> users, List<int> customers) onSave;

  const RoomActionDialog({super.key, this.room, required this.onSave});

  @override
  State<RoomActionDialog> createState() => _RoomActionDialogState();
}

class _RoomActionDialogState extends State<RoomActionDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  final List<int> _selectedUserIds = [];
  final List<int> _selectedCustomerIds = [];

  List<Employee> _employees = [];
  List<Customer> _customers = [];
  bool _isLoadingEmployees = false;
  bool _isLoadingCustomers = false;
  int _employeesPage = 1;
  int _customersPage = 1;
  bool _hasMoreEmployees = true;
  bool _hasMoreCustomers = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        // Load data when switching tabs if not already loaded
        if (_tabController.index == 0 && _employees.isEmpty) {
          _loadEmployees();
        } else if (_tabController.index == 1 && _customers.isEmpty) {
          _loadCustomers();
        }
      }
    });

    if (widget.room != null) {
      _nameController.text = widget.room!.roomName;
      // Pre-fill if we had real data mapping, for now just empty or mock logic
      // widget.room!.roomUsers.forEach((u) => _selectedUserIds.add(u.id));
    }
    // Load employees by default
    _loadEmployees();
  }

  Future<void> _loadEmployees({bool loadMore = false}) async {
    if (_isLoadingEmployees || (!loadMore && !_hasMoreEmployees)) return;

    setState(() {
      _isLoadingEmployees = true;
      if (!loadMore) _employeesPage = 1;
    });

    final params = EmployeesParams(page: _employeesPage, limit: 25);

    final result = await sl<GetEmployeesUseCase>()(params);
    result.fold(
      (failure) {
        setState(() {
          _isLoadingEmployees = false;
        });
      },
      (response) {
        setState(() {
          if (loadMore) {
            _employees.addAll(response.data.results);
          } else {
            _employees = response.data.results;
          }
          _hasMoreEmployees = response.data.meta.hasNextPage;
          _employeesPage = response.data.meta.nextPage;
          _isLoadingEmployees = false;
        });
      },
    );
  }

  Future<void> _loadCustomers({bool loadMore = false}) async {
    if (_isLoadingCustomers || (!loadMore && !_hasMoreCustomers)) return;

    setState(() {
      _isLoadingCustomers = true;
      if (!loadMore) _customersPage = 1;
    });

    final params = CustomersParams(page: _customersPage, limit: 25);

    final result = await sl<GetCustomersUseCase>()(params);
    result.fold(
      (failure) {
        setState(() {
          _isLoadingCustomers = false;
        });
      },
      (response) {
        setState(() {
          if (loadMore) {
            _customers.addAll(response.data.results);
          } else {
            _customers = response.data.results;
          }
          _hasMoreCustomers = response.data.meta.hasNextPage;
          _customersPage = response.data.meta.nextPage;
          _isLoadingCustomers = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.room == null ? 'Create Room' : 'Edit Room',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Name',
              style: TextStyle(color: textColor.withValues(alpha: 0.7)),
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
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Members',
              style: TextStyle(color: textColor.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 8),
            // Tab Bar for switching between Employees and Customers
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: const Color(0xFF80D8FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                labelColor: Colors.black,
                unselectedLabelColor: textColor.withValues(alpha: 0.6),
                dividerColor: Colors.transparent,
                tabs: const [Tab(text: 'Employees'), Tab(text: 'Customers')],
              ),
            ),
            const SizedBox(height: 16),
            // Tab View Content
            SizedBox(
              height: 200,
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Employees Tab
                  _buildMultiSelect(
                    label: LocaleKeys.select_employees.tr(),
                    items:
                        _employees
                            .map((e) => {'id': e.userId, 'name': e.userName})
                            .toList(),
                    selectedIds: _selectedUserIds,
                    textColor: textColor,
                    isDark: isDark,
                    isLoading: _isLoadingEmployees,
                    hasMore: _hasMoreEmployees,
                    onLoadMore: () => _loadEmployees(loadMore: true),
                    isInTab: true,
                  ),
                  // Customers Tab
                  _buildMultiSelect(
                    label: LocaleKeys.select_customers.tr(),
                    items:
                        _customers
                            .map(
                              (c) => {
                                'id': c.customerId,
                                'name': c.customerName,
                              },
                            )
                            .toList(),
                    selectedIds: _selectedCustomerIds,
                    textColor: textColor,
                    isDark: isDark,
                    isLoading: _isLoadingCustomers,
                    hasMore: _hasMoreCustomers,
                    onLoadMore: () => _loadCustomers(loadMore: true),
                    isInTab: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8A80),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (_nameController.text.trim().isEmpty) return;
                      widget.onSave(
                        _nameController.text.trim(),
                        _selectedUserIds,
                        _selectedCustomerIds,
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF80D8FF),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      widget.room == null ? 'Create' : 'Save Changes',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMultiSelect({
    required String label,
    required List<Map<String, dynamic>> items,
    required List<int> selectedIds,
    required Color textColor,
    required bool isDark,
    bool isLoading = false,
    bool hasMore = false,
    VoidCallback? onLoadMore,
    bool isInTab = false,
  }) {
    if (isInTab) {
      // Display list directly in tab view
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              '${selectedIds.length} Selected',
              style: TextStyle(
                color: textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child:
                items.isEmpty && !isLoading
                    ? Center(
                      child: Text(
                        'No items available',
                        style: TextStyle(
                          color: textColor.withValues(alpha: 0.5),
                        ),
                      ),
                    )
                    : ListView.builder(
                      itemCount: items.length + (hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == items.length) {
                          // Load more item
                          if (isLoading) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          return ListTile(
                            title: Text(
                              'Load More',
                              style: TextStyle(color: textColor),
                            ),
                            trailing: const Icon(Icons.refresh),
                            onTap: onLoadMore,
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
                        );
                      },
                    ),
          ),
        ],
      );
    }

    // Original dropdown style
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: textColor.withValues(alpha: 0.7))),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            _showMultiSelectSheet(
              label: label,
              items: items,
              selectedIds: selectedIds,
              isDark: isDark,
              textColor: textColor,
              isLoading: isLoading,
              hasMore: hasMore,
              onLoadMore: onLoadMore,
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedIds.isEmpty
                        ? 'Select $label'
                        : '${selectedIds.length} Selected',
                    style: TextStyle(
                      color:
                          selectedIds.isEmpty
                              ? textColor.withValues(alpha: 0.5)
                              : textColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: textColor.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showMultiSelectSheet({
    required String label,
    required List<Map<String, dynamic>> items,
    required List<int> selectedIds,
    required bool isDark,
    required Color textColor,
    bool isLoading = false,
    bool hasMore = false,
    VoidCallback? onLoadMore,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.5,
              child: Column(
                children: [
                  Text(
                    'Select $label',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child:
                        items.isEmpty && !isLoading
                            ? Center(
                              child: Text(
                                'No items available',
                                style: TextStyle(
                                  color: textColor.withValues(alpha: 0.5),
                                ),
                              ),
                            )
                            : ListView.builder(
                              itemCount: items.length + (hasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == items.length) {
                                  // Load more item
                                  if (isLoading) {
                                    return const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(16.0),
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }
                                  return ListTile(
                                    title: Text(
                                      'Load More',
                                      style: TextStyle(color: textColor),
                                    ),
                                    trailing: const Icon(Icons.refresh),
                                    onTap: onLoadMore,
                                  );
                                }
                                final item = items[index];
                                final isSelected = selectedIds.contains(
                                  item['id'],
                                );
                                return CheckboxListTile(
                                  title: Text(
                                    item['name'],
                                    style: TextStyle(color: textColor),
                                  ),
                                  value: isSelected,
                                  onChanged: (val) {
                                    setSheetState(() {
                                      setState(() {
                                        if (val == true) {
                                          selectedIds.add(item['id']);
                                        } else {
                                          selectedIds.remove(item['id']);
                                        }
                                      });
                                    });
                                  },
                                  activeColor: const Color(0xFF80D8FF),
                                  checkColor: Colors.black,
                                );
                              },
                            ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
