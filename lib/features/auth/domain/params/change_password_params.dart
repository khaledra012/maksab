class ChangePasswordParams {
  final String oldPassword;
  final String newPassword;
  const ChangePasswordParams({
    required this.oldPassword,
    required this.newPassword,
  });
  Map<String, dynamic> toJson() => {
    "OldPassword": oldPassword,
    "Password": newPassword,
  };
}
