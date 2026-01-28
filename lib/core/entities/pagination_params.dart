abstract class PaginationParams {
  int page;
  int limit;

  PaginationParams({required this.page, required this.limit});

  Map<String, dynamic> toQuery() => {'Limit': limit, 'Page': page};
}
