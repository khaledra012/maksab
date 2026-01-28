import 'package:tadween/core/entities/pagination_params.dart';

class AllFolderParams extends PaginationParams {
  final int contractId;
  final String? name; //Need Only When You Need Reports Folder

  AllFolderParams({
    required this.contractId,
    this.name,
    required super.limit,
    required super.page,
  });

  @override
  Map<String, dynamic> toQuery() => {
    "ContractId": contractId,
    if (name != null) 'Name': name!,
    'Limit': limit,
    'Page': page,
  };
}
