class CustomersResponse {
  CustomersResponse({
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
  final CustomersData data;

  factory CustomersResponse.fromJson(Map<String, dynamic> json) {
    return CustomersResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: CustomersData.fromJson(json["data"]),
    );
  }
}

class CustomersData {
  CustomersData({required this.meta, required this.results});

  final CustomersMeta meta;
  final List<Customer> results;

  factory CustomersData.fromJson(Map<String, dynamic> json) {
    return CustomersData(
      meta: CustomersMeta.fromJson(json["meta"] ?? {}),
      results:
          json["results"] == null
              ? []
              : List<Customer>.from(
                json["results"]!.map((x) => Customer.fromJson(x)),
              ),
    );
  }
}

class CustomersMeta {
  CustomersMeta({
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

  factory CustomersMeta.fromJson(Map<String, dynamic> json) {
    return CustomersMeta(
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

class Customer {
  Customer({required this.customerId, required this.customerName});

  final int customerId;
  final String customerName;

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      customerId: json["CustomerId"] ?? 0,
      customerName: json["CustomerName"] ?? '',
    );
  }
}
