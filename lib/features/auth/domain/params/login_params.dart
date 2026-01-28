class LoginParams {
  final String method;
  final String password;

  const LoginParams({required this.method, required this.password});

  Map<String, dynamic> toJson() => {"Method": method, "Password": password};
}
