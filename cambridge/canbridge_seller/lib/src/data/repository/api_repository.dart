abstract class ApiRepository {
  Future<Map<String, dynamic>?> get(
      {required String url, required bool haveToken});

  Future<Map<String, dynamic>?> post(
      {required String url, required dynamic body, required bool haveToken});
  Future<Map<String, dynamic>?> update({
    required String url,
    required dynamic body,
    required String id,
    required bool haveToken,
    String method = "PUT",
  });

  Future<Map<String, dynamic>?> saveProfileImage({required String fileName});

  Future registerUser({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phoneNumber,
    required String cvFilePath,
    required String cvFileExpiryDate,
    required String certificateFilePath,
    required String certificateFileExpiryDate,
    required String idFilePath,
    required String idFileExpiryDate,
    required String latitude,
    required String longitude,
    required String address,
    required List<String> languages,
  });
}
