class LoginModel {
  bool? status;
  bool? privilage;
  Token? token;
  String? phone;

  LoginModel({this.status, this.privilage, this.token, this.phone});

  LoginModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    privilage = json['privilage'];
    token = json['token'] != null ? Token.fromJson(json['token']) : null;
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['status'] = status;
    data['privilage'] = privilage;
    if (token != null) {
      data['token'] = token!.toJson();
    }
    data['phone'] = phone;
    return data;
  }
}

class Token {
  String? refresh;
  String? access;

  Token({this.refresh, this.access});

  Token.fromJson(Map<String, dynamic> json) {
    refresh = json['refresh'];
    access = json['access'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['refresh'] = refresh;
    data['access'] = access;
    return data;
  }
}
