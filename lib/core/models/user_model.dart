class UserModel {
  String uId;
  String userName;

  UserModel({required this.uId, required this.userName});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final String? uId = json['uId'];
    final String? userName = json['userName'];

    if (uId == null || userName == null) {
      throw FormatException('Invalid UserModel JSON: $json');
    }

    return UserModel(uId: uId, userName: userName);
  }

  Map<String, String> toJson() {
    return {'uId': uId, 'userName': userName};
  }
}
