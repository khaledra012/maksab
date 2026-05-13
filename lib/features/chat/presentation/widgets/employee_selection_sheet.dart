import 'package:flutter/material.dart';
import 'dart:async';
import 'package:maksab/features/chat/data/models/employees_response.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/chat/data/params/employees_params.dart';
import 'package:maksab/features/chat/domain/usecases/get_employees_usecase.dart';
import 'package:maksab/injection_container.dart';

class EmployeeSelectionSheet extends StatefulWidget {
  final Function(Employee) onSelect;

  const EmployeeSelectionSheet({super.key, required this.onSelect});

  @override
  State<EmployeeSelectionSheet> createState() => _EmployeeSelectionSheetState();
}

class _EmployeeSelectionSheetState extends State<EmployeeSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<Employee> _employees = [];
  bool _isLoading = false;
  String _currentSearch = '';
  int _currentPage = 1;
  bool _hasMore = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadEmployees({bool loadMore = false}) async {
    if (_isLoading) return;
    if (loadMore && !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    final params = EmployeesParams(
      page: loadMore ? _currentPage : 1,
      limit: 20,
      search: _currentSearch,
    );

    final result = await sl<GetEmployeesUseCase>()(params);

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
        });
      },
      (response) {
        setState(() {
          if (loadMore) {
            _employees.addAll(response.data.results);
          } else {
            _employees = response.data.results;
          }
          _hasMore = response.data.meta.hasNextPage;
          if (_hasMore) {
            _currentPage = response.data.meta.nextPage;
          }
          _isLoading = false;
        });
      },
    );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_currentSearch != query) {
        setState(() {
          _currentSearch = query;
          _currentPage = 1;
          _hasMore = true;
          _employees.clear(); // Clear to show we are searching
        });
        _loadEmployees();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header Row
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        LocaleKeys.select_employee.tr(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      color: textColor,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Search Field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: LocaleKeys.search_employees.tr(),
                    hintStyle: TextStyle(
                      color: textColor.withValues(alpha: 0.5),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: textColor.withValues(alpha: 0.5),
                    ),
                    suffixIcon:
                        _searchController.text.isNotEmpty
                            ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: textColor.withValues(alpha: 0.5),
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                            : null,
                    filled: true,
                    fillColor:
                        isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {}); // verify X icon visibility
                    _onSearchChanged(value);
                  },
                ),
              ),
              const SizedBox(height: 16),
              // List
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    // Use ScrollUpdateNotification for smoother check
                    if (notification is ScrollUpdateNotification) {
                      if (scrollController.position.pixels >=
                          scrollController.position.maxScrollExtent * 0.8) {
                        _loadEmployees(loadMore: true);
                      }
                    }
                    return false;
                  },
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: _employees.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _employees.length) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child:
                                _isLoading
                                    ? const CircularProgressIndicator()
                                    : const SizedBox.shrink(),
                          ),
                        );
                      }
                      final employee = _employees[index];
                      return Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: CircleAvatar(
                              backgroundColor:
                                  Theme.of(context).primaryColor.withValues(
                                    alpha: 0.1,
                                  ),
                              child: Text(
                                employee.userName.isNotEmpty
                                    ? employee.userName[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              employee.userName,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 14,
                              color: textColor.withValues(alpha: 0.3),
                            ),
                            onTap: () {
                              widget.onSelect(employee);
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              height: 1,
                              color: textColor.withValues(alpha: 0.05),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
