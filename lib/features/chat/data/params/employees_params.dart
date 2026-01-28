class EmployeesParams {
  final int limit;
  final int page;
  final String sort;
  final String orderBy;
  final String searchBy;
  final String search;
  final String to;

  const EmployeesParams({
    this.limit = 25,
    this.page = 1,
    this.sort = 'ASC',
    this.orderBy = 'UserId',
    this.searchBy = 'UserName',
    this.search = '',
    this.to = '',
  });

  Map<String, dynamic> toQuery() {
    return {
      'Limit': limit,
      'Page': page,
      'Sort': sort,
      'OrderBy': orderBy,
      'SearchBy': searchBy,
      'Search': search,
      // 'To': to,
    };
  }
}
