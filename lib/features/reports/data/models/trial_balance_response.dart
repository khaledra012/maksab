class TrialBalanceResponse {
  TrialBalanceResponse({
    required this.overview,
    required this.rows,
    required this.summary,
  });

  final Overview? overview;
  final List<Row> rows;
  final Summary? summary;

  factory TrialBalanceResponse.fromJson(Map<String, dynamic> json) {
    return TrialBalanceResponse(
      overview:
          json["overview"] == null ? null : Overview.fromJson(json["overview"]),
      rows:
          json["rows"] == null
              ? []
              : List<Row>.from(json["rows"]!.map((x) => Row.fromJson(x))),
      summary:
          json["summary"] == null ? null : Summary.fromJson(json["summary"]),
    );
  }
}

class Overview {
  Overview({
    required this.id,
    required this.label,
    required this.createdTs,
    required this.count,
    required this.fromDate,
    required this.toDate,
    required this.includeZeroBalances,
    required this.withPnlOpenings,
    required this.filters,
  });

  final String? id;
  final String? label;
  final DateTime? createdTs;
  final num? count;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool? includeZeroBalances;
  final bool? withPnlOpenings;
  final Filters? filters;

  factory Overview.fromJson(Map<String, dynamic> json) {
    return Overview(
      id: json["id"],
      label: json["label"],
      createdTs: DateTime.tryParse(json["created_ts"] ?? ""),
      count: json["count"],
      fromDate: DateTime.tryParse(json["from_date"] ?? ""),
      toDate: DateTime.tryParse(json["to_date"] ?? ""),
      includeZeroBalances: json["include_zero_balances"],
      withPnlOpenings: json["with_pnl_openings"],
      filters:
          json["filters"] == null ? null : Filters.fromJson(json["filters"]),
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
    required this.id,
    required this.label,
    required this.group,
    required this.metadata,
    required this.summary,
    required this.children,
  });

  final String? id;
  final String? label;
  final String? group;
  final RowMetadata? metadata;
  final Summary? summary;
  final List<RowChild> children;

  factory Row.fromJson(Map<String, dynamic> json) {
    return Row(
      id: json["id"],
      label: json["label"],
      group: json["group"],
      metadata:
          json["metadata"] == null
              ? null
              : RowMetadata.fromJson(json["metadata"]),
      summary:
          json["summary"] == null ? null : Summary.fromJson(json["summary"]),
      children:
          json["children"] == null
              ? []
              : List<RowChild>.from(
                json["children"]!.map((x) => RowChild.fromJson(x)),
              ),
    );
  }
}

class RowChild {
  RowChild({
    required this.id,
    required this.label,
    required this.group,
    required this.metadata,
    required this.summary,
    required this.children,
  });

  final String? id;
  final String? label;
  final String? group;
  final FluffyMetadata? metadata;
  final Summary? summary;
  final List<ChildChild> children;

  factory RowChild.fromJson(Map<String, dynamic> json) {
    return RowChild(
      id: json["id"],
      label: json["label"],
      group: json["group"],
      metadata:
          json["metadata"] == null
              ? null
              : FluffyMetadata.fromJson(json["metadata"]),
      summary:
          json["summary"] == null ? null : Summary.fromJson(json["summary"]),
      children:
          json["children"] == null
              ? []
              : List<ChildChild>.from(
                json["children"]!.map((x) => ChildChild.fromJson(x)),
              ),
    );
  }
}

class ChildChild {
  ChildChild({
    required this.id,
    required this.code,
    required this.name,
    required this.label,
    required this.metadata,
    required this.debitToBcy,
    required this.creditToBcy,
    required this.openingBalanceToBcy,
    required this.runningBalanceToBcy,
  });

  final String? id;
  final String? code;
  final String? name;
  final String? label;
  final PurpleMetadata? metadata;
  final num? debitToBcy;
  final num? creditToBcy;
  final num? openingBalanceToBcy;
  final num? runningBalanceToBcy;

  factory ChildChild.fromJson(Map<String, dynamic> json) {
    return ChildChild(
      id: json["id"],
      code: json["code"],
      name: json["name"],
      label: json["label"],
      metadata:
          json["metadata"] == null
              ? null
              : PurpleMetadata.fromJson(json["metadata"]),
      debitToBcy: json["debit_to_bcy"],
      creditToBcy: json["credit_to_bcy"],
      openingBalanceToBcy: json["opening_balance_to_bcy"],
      runningBalanceToBcy: json["running_balance_to_bcy"],
    );
  }
}

class PurpleMetadata {
  PurpleMetadata({required this.accounts});

  final List<String> accounts;

  factory PurpleMetadata.fromJson(Map<String, dynamic> json) {
    return PurpleMetadata(
      accounts:
          json["accounts"] == null
              ? []
              : List<String>.from(json["accounts"]!.map((x) => x)),
    );
  }
}

class FluffyMetadata {
  FluffyMetadata({required this.subClassification});

  final List<String> subClassification;

  factory FluffyMetadata.fromJson(Map<String, dynamic> json) {
    return FluffyMetadata(
      subClassification:
          json["sub_classification"] == null
              ? []
              : List<String>.from(json["sub_classification"]!.map((x) => x)),
    );
  }
}

class Summary {
  Summary({
    required this.id,
    required this.label,
    required this.metadata,
    required this.subTotals,
    required this.totals,
  });

  final String? id;
  final String? label;
  final Filters? metadata;
  final Totals? subTotals;
  final Totals? totals;

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      id: json["id"],
      label: json["label"],
      metadata:
          json["metadata"] == null ? null : Filters.fromJson(json["metadata"]),
      subTotals:
          json["sub_totals"] == null
              ? null
              : Totals.fromJson(json["sub_totals"]),
      totals: json["totals"] == null ? null : Totals.fromJson(json["totals"]),
    );
  }
}

class Totals {
  Totals({
    required this.debitToBcy,
    required this.creditToBcy,
    required this.openingBalanceToBcy,
    required this.runningBalanceToBcy,
  });

  final num? debitToBcy;
  final num? creditToBcy;
  final num? openingBalanceToBcy;
  final num? runningBalanceToBcy;

  factory Totals.fromJson(Map<String, dynamic> json) {
    return Totals(
      debitToBcy: json["debit_to_bcy"],
      creditToBcy: json["credit_to_bcy"],
      openingBalanceToBcy: json["opening_balance_to_bcy"],
      runningBalanceToBcy: json["running_balance_to_bcy"],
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
