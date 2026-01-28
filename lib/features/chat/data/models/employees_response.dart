class EmployeesResponse {
  EmployeesResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.command,
    required this.code,
    required this.data,
  });

  final String message;
  final bool error;
  final String status;
  final String command;
  final num code;
  final EmployeesData data;

  factory EmployeesResponse.fromJson(Map<String, dynamic> json) {
    return EmployeesResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: EmployeesData.fromJson(json["data"]),
    );
  }
}

class EmployeesData {
  EmployeesData({required this.meta, required this.results});

  final EmployeesMeta meta;
  final List<Employee> results;

  factory EmployeesData.fromJson(Map<String, dynamic> json) {
    return EmployeesData(
      meta: EmployeesMeta.fromJson(json["meta"] ?? {}),
      results:
          json["results"] == null
              ? []
              : List<Employee>.from(
                json["results"]!.map((x) => Employee.fromJson(x)),
              ),
    );
  }
}

class EmployeesMeta {
  EmployeesMeta({
    required this.brought,
    required this.page,
    required this.limit,
    required this.found,
    required this.total,
    required this.nextPage,
    required this.prevPage,
    required this.hasNextPage,
    required this.hasPreviousPage,
    required this.hasPagination,
  });

  final int brought;
  final int page;
  final int limit;
  final int found;
  final int total;
  final int nextPage;
  final int prevPage;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool hasPagination;

  factory EmployeesMeta.fromJson(Map<String, dynamic> json) {
    return EmployeesMeta(
      brought: json["Brought"] ?? 0,
      page: json["Page"] ?? 1,
      limit: json["Limit"] ?? 25,
      found: json["Found"] ?? 0,
      total: json["Total"] ?? 0,
      nextPage: json["NextPage"] ?? 1,
      prevPage: json["PrevPage"] ?? 1,
      hasNextPage: json["HasNextPage"] ?? false,
      hasPreviousPage: json["HasPreviousPage"] ?? false,
      hasPagination: json["HasPagination"] ?? false,
    );
  }
}

class Employee {
  Employee({required this.userId, required this.userName});

  final int userId;
  final String userName;

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      userId: json["UserId"] ?? 0,
      userName: json["UserName"] ?? '',
    );
  }
}
