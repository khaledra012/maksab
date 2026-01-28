class BalanceSheetResponse {
  BalanceSheetResponse({
    required this.columns,
    required this.overview,
    required this.rows,
  });

  final List<Column> columns;
  final Overview? overview;
  final List<Row> rows;

  factory BalanceSheetResponse.fromJson(Map<String, dynamic> json) {
    return BalanceSheetResponse(
      columns:
          json["columns"] == null
              ? []
              : List<Column>.from(
                json["columns"]!.map((x) => Column.fromJson(x)),
              ),
      overview:
          json["overview"] == null ? null : Overview.fromJson(json["overview"]),
      rows:
          json["rows"] == null
              ? []
              : List<Row>.from(json["rows"]!.map((x) => Row.fromJson(x))),
    );
  }
}

class Column {
  Column({required this.metadata, required this.id, required this.label});

  final ColumnMetadata metadata;
  final DateTime id;
  final String label;

  factory Column.fromJson(Map<String, dynamic> json) {
    return Column(
      metadata: ColumnMetadata.fromJson(json["metadata"]),
      id: DateTime.parse(json["id"]),
      label: json["label"],
    );
  }
}

class ColumnMetadata {
  ColumnMetadata({required this.date});

  final DateTime date;

  factory ColumnMetadata.fromJson(Map<String, dynamic> json) {
    return ColumnMetadata(date: DateTime.parse(json["date"]));
  }
}

class Overview {
  Overview({
    required this.createdTs,
    required this.currency,
    required this.date,
    required this.filters,
    required this.groupBy,
    required this.periodCount,
    required this.id,
    required this.label,
  });

  final DateTime createdTs;
  final String currency;
  final DateTime date;
  final Filters filters;
  final String groupBy;
  final num periodCount;
  final String id;
  final String label;

  factory Overview.fromJson(Map<String, dynamic> json) {
    return Overview(
      createdTs: DateTime.parse(json["created_ts"]),
      currency: json["currency"],
      date: DateTime.parse(json["date"]),
      filters: Filters.fromJson(json["filters"]),
      groupBy: json["group_by"],
      periodCount: json["period_count"],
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

  final List<RowChild> children;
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
              : List<RowChild>.from(
                json["children"]!.map((x) => RowChild.fromJson(x)),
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

class RowChild {
  RowChild({
    required this.children,
    required this.group,
    required this.metadata,
    required this.summary,
    required this.id,
    required this.label,
  });

  final List<ChildChild> children;
  final String group;
  final PurpleMetadata metadata;
  final RowSummary summary;
  final String id;
  final String label;

  factory RowChild.fromJson(Map<String, dynamic> json) {
    return RowChild(
      children:
          json["children"] == null
              ? []
              : List<ChildChild>.from(
                json["children"]!.map((x) => ChildChild.fromJson(x)),
              ),
      group: json["group"],
      metadata: PurpleMetadata.fromJson(json["metadata"]),
      summary: RowSummary.fromJson(json["summary"]),
      id: json["id"],
      label: json["label"],
    );
  }
}

class ChildChild {
  ChildChild({
    required this.children,
    required this.metadata,
    required this.summary,
    required this.values,
    required this.id,
    required this.label,
  });

  final List<ChildChild> children;
  final SummaryMetadata? metadata;
  final PurpleSummary? summary;
  final List<num> values;
  final String id;
  final String label;

  factory ChildChild.fromJson(Map<String, dynamic> json) {
    return ChildChild(
      children:
          json["children"] == null
              ? []
              : List<ChildChild>.from(
                json["children"]!.map((x) => ChildChild.fromJson(x)),
              ),
      metadata:
          json["metadata"] == null
              ? null
              : SummaryMetadata.fromJson(json["metadata"]),
      summary:
          json["summary"] == null
              ? null
              : PurpleSummary.fromJson(json["summary"]),
      values:
          json["values"] == null
              ? []
              : List<num>.from(json["values"]!.map((x) => x)),
      id: json["id"],
      label: json["label"],
    );
  }
}

class SummaryMetadata {
  SummaryMetadata({required this.accounts});

  final List<String> accounts;

  factory SummaryMetadata.fromJson(Map<String, dynamic> json) {
    return SummaryMetadata(
      accounts:
          json["accounts"] == null
              ? []
              : List<String>.from(json["accounts"]!.map((x) => x)),
    );
  }
}

class PurpleSummary {
  PurpleSummary({
    required this.metadata,
    required this.subTotals,
    required this.id,
    required this.label,
  });

  final SummaryMetadata? metadata;
  final List<num> subTotals;
  final String? id;
  final String? label;

  factory PurpleSummary.fromJson(Map<String, dynamic> json) {
    return PurpleSummary(
      metadata:
          json["metadata"] == null
              ? null
              : SummaryMetadata.fromJson(json["metadata"]),
      subTotals:
          json["sub_totals"] == null
              ? []
              : List<num>.from(json["sub_totals"]!.map((x) => x)),
      id: json["id"],
      label: json["label"],
    );
  }
}

class PurpleMetadata {
  PurpleMetadata({required this.subClassification});

  final List<String> subClassification;

  factory PurpleMetadata.fromJson(Map<String, dynamic> json) {
    return PurpleMetadata(
      subClassification:
          json["sub_classification"] == null
              ? []
              : List<String>.from(json["sub_classification"]!.map((x) => x)),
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
  final String id;
  final String label;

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

class RowMetadata {
  RowMetadata({required this.classification});

  final List<String> classification;

  factory RowMetadata.fromJson(Map<String, dynamic> json) {
    return RowMetadata(
      classification:
          json["classification"] == null
              ? []
              : List<String>.from(json["classification"]!.map((x) => x)),
    );
  }
}
