class PaginationMeta {
  PaginationMeta({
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

  final int page;
  final int limit;
  final int found;
  final int total;
  final int nextPage;
  final int prevPage;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool hasPagination;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      page:
          json["Page"] is String
              ? int.parse(json["Page"])
              : (json["Page"] ?? 1),
      limit:
          json["Limit"] is String
              ? int.parse(json["Limit"])
              : (json["Limit"] ?? 10),
      found: json["Found"] ?? 0,
      total: json["Total"] ?? 0,
      nextPage: json["NextPage"] ?? 0,
      prevPage: json["PrevPage"] ?? 0,
      hasNextPage: json["HasNextPage"] ?? false,
      hasPreviousPage: json["HasPreviousPage"] ?? false,
      hasPagination: json["HasPagination"] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    "Page": page,
    "Limit": limit,
    "Found": found,
    "Total": total,
    "NextPage": nextPage,
    "PrevPage": prevPage,
    "HasNextPage": hasNextPage,
    "HasPreviousPage": hasPreviousPage,
    "HasPagination": hasPagination,
  };
}
