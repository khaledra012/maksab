class ProfitAndLossResponse {
  ProfitAndLossResponse({
    required this.overview,
    required this.columns,
    required this.rows,
  });

  final Overview? overview;
  final List<Column> columns;
  final List<Row> rows;

  factory ProfitAndLossResponse.fromJson(Map<String, dynamic> json) {
    return ProfitAndLossResponse(
      overview:
          json["overview"] == null ? null : Overview.fromJson(json["overview"]),
      columns:
          json["columns"] == null
              ? []
              : List<Column>.from(
                json["columns"]!.map((x) => Column.fromJson(x)),
              ),
      rows:
          json["rows"] == null
              ? []
              : List<Row>.from(json["rows"]!.map((x) => Row.fromJson(x))),
    );
  }
}

class Column {
  Column({required this.metadata, required this.id, required this.label});

  final ColumnMetadata? metadata;
  final String? id;
  final String? label;

  factory Column.fromJson(Map<String, dynamic> json) {
    return Column(
      metadata:
          json["metadata"] == null
              ? null
              : ColumnMetadata.fromJson(json["metadata"]),
      id: json["id"],
      label: json["label"],
    );
  }
}

class ColumnMetadata {
  ColumnMetadata({required this.fromDate, required this.toDate});

  final DateTime? fromDate;
  final DateTime? toDate;

  factory ColumnMetadata.fromJson(Map<String, dynamic> json) {
    return ColumnMetadata(
      fromDate: DateTime.tryParse(json["from_date"] ?? ""),
      toDate: DateTime.tryParse(json["to_date"] ?? ""),
    );
  }
}

class Overview {
  Overview({
    required this.createdTs,
    required this.currency,
    required this.dateFrom,
    required this.dateTo,
    required this.filters,
    required this.groupBy,
    required this.id,
    required this.label,
  });

  final DateTime? createdTs;
  final String? currency;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final Filters? filters;
  final String? groupBy;
  final String? id;
  final String? label;

  factory Overview.fromJson(Map<String, dynamic> json) {
    return Overview(
      createdTs: DateTime.tryParse(json["created_ts"] ?? ""),
      currency: json["currency"],
      dateFrom: DateTime.tryParse(json["date_from"] ?? ""),
      dateTo: DateTime.tryParse(json["date_to"] ?? ""),
      filters:
          json["filters"] == null ? null : Filters.fromJson(json["filters"]),
      groupBy: json["group_by"],
      id: json["id"],
      label: json["label"],
    );
  }
}

class Filters {
  Filters({required this.json});
  final Map<String, dynamic> json;

  factory Filters.fromJson(Map<String, dynamic> json) {
    return Filters(json: json);
  }
}

class Row {
  Row({
    required this.children,
    required this.group,
    required this.metadata,
    required this.summary,
    required this.id,
    required this.label,
  });

  final List<Child> children;
  final String? group;
  final RowMetadata? metadata;
  final RowSummary? summary;
  final String? id;
  final String? label;

  factory Row.fromJson(Map<String, dynamic> json) {
    return Row(
      children:
          json["children"] == null
              ? []
              : List<Child>.from(
                json["children"]!.map((x) => Child.fromJson(x)),
              ),
      group: json["group"],
      metadata:
          json["metadata"] == null
              ? null
              : RowMetadata.fromJson(json["metadata"]),
      summary:
          json["summary"] == null ? null : RowSummary.fromJson(json["summary"]),
      id: json["id"],
      label: json["label"],
    );
  }
}

class Child {
  Child({
    required this.children,
    required this.metadata,
    required this.summary,
    required this.values,
    required this.id,
    required this.label,
  });

  final List<dynamic> children;
  final ChildMetadata? metadata;
  final ChildSummary? summary;
  final List<num> values;
  final String? id;
  final String? label;

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      children:
          json["children"] == null
              ? []
              : List<dynamic>.from(json["children"]!.map((x) => x)),
      metadata:
          json["metadata"] == null
              ? null
              : ChildMetadata.fromJson(json["metadata"]),
      summary:
          json["summary"] == null
              ? null
              : ChildSummary.fromJson(json["summary"]),
      values:
          json["values"] == null
              ? []
              : List<num>.from(json["values"]!.map((x) => x)),
      id: json["id"],
      label: json["label"],
    );
  }
}

class ChildMetadata {
  ChildMetadata({required this.accounts});

  final List<String> accounts;

  factory ChildMetadata.fromJson(Map<String, dynamic> json) {
    return ChildMetadata(
      accounts:
          json["accounts"] == null
              ? []
              : List<String>.from(json["accounts"]!.map((x) => x)),
    );
  }
}

class ChildSummary {
  ChildSummary({
    required this.metadata,
    required this.subTotals,
    required this.id,
    required this.label,
  });

  final ChildMetadata? metadata;
  final List<num> subTotals;
  final String? id;
  final String? label;

  factory ChildSummary.fromJson(Map<String, dynamic> json) {
    return ChildSummary(
      metadata:
          json["metadata"] == null
              ? null
              : ChildMetadata.fromJson(json["metadata"]),
      subTotals:
          json["sub_totals"] == null
              ? []
              : List<num>.from(json["sub_totals"]!.map((x) => x)),
      id: json["id"],
      label: json["label"],
    );
  }
}

class RowMetadata {
  RowMetadata({required this.subClassifications});

  final List<String> subClassifications;

  factory RowMetadata.fromJson(Map<String, dynamic> json) {
    return RowMetadata(
      subClassifications:
          json["sub_classifications"] == null
              ? []
              : List<String>.from(json["sub_classifications"]!.map((x) => x)),
    );
  }
}

class RowSummary {
  RowSummary({
    required this.metadata,
    required this.subTotals,
    required this.id,
    required this.label,
  });

  final Filters? metadata;
  final List<num> subTotals;
  final String? id;
  final String? label;

  factory RowSummary.fromJson(Map<String, dynamic> json) {
    return RowSummary(
      metadata:
          json["metadata"] == null ? null : Filters.fromJson(json["metadata"]),
      subTotals:
          json["sub_totals"] == null
              ? []
              : List<num>.from(json["sub_totals"]!.map((x) => x)),
      id: json["id"],
      label: json["label"],
    );
  }
}
