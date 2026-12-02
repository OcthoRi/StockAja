class SessionStorage {
  String? _token;

  Future<String?> readToken() async => _token;

  Future<void> saveToken(String token) async {
    _token = token;
  }

  Future<void> clear() async {
    _token = null;
  }
}