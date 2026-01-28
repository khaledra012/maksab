class SubScription {
  SubScription({
    required this.isActive,
    required this.startedAt,
    required this.expiresAt,
    required this.expiresIn,
  });

  final bool isActive;
  final String startedAt;
  final String expiresAt;
  final num expiresIn;

  factory SubScription.fromJson(Map<String, dynamic> json) {
    return SubScription(
      isActive: json["IsActive"],
      startedAt: json["StartedAt"],
      expiresAt: json["ExpiresAt"],
      expiresIn: json["ExpiresIn"],
    );
  }
}
