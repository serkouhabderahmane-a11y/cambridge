class UserModel {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  bool? emailVerified;
  String? emailVerifiedAt;
  String? phoneNumber;
  bool? phoneNumberVerified;
  String? publicPhoneNumber;
  String? verificationPhase;
  bool? isVerifiedAsCustomer;
  bool? isVerifiedAsProvider;
  String? profilePicture;
  String? location;
  String? Latitude;
  String? lontitude;
  List<String>? languages;
  String? countryOfOrigin;
  Documents? documents;
  String? createdAt;

  UserModel(
      {this.id,
      this.firstName,
      this.lastName,
      this.Latitude,
      this.lontitude,
      this.email,
      this.emailVerified,
      this.emailVerifiedAt,
      this.phoneNumber,
      this.phoneNumberVerified,
      this.publicPhoneNumber,
      this.verificationPhase,
      this.isVerifiedAsCustomer,
      this.isVerifiedAsProvider,
      this.profilePicture,
      this.location,
      this.languages,
      this.countryOfOrigin,
      this.documents,
      this.createdAt});

  UserModel.fromJson(Map<String, dynamic> json) {
    Latitude = json['latitude'] ?? "";
    lontitude = json['longitude'] ?? "";
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    emailVerified = json['email_verified'];
    emailVerifiedAt = json['email_verified_at'];
    phoneNumber = json['phone_number'];
    phoneNumberVerified = json['phone_number_verified'];
    publicPhoneNumber = json['public_phone_number'];
    verificationPhase = json['verification_phase'];
    isVerifiedAsCustomer = json['is_verified_as_customer'];
    isVerifiedAsProvider = json['is_verified_as_provider'];
    profilePicture = json['profile_picture'];
    location = json['address'];
    languages = List<String>.from(json['languages'] ?? []);
    countryOfOrigin = json['country_of_origin'];
    documents = json['documents'] != null
        ? Documents.fromJson(json['documents'])
        : null;
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['email_verified'] = emailVerified;
    data['email_verified_at'] = emailVerifiedAt;
    data['phone_number'] = phoneNumber;
    data['phone_number_verified'] = phoneNumberVerified;
    data['public_phone_number'] = publicPhoneNumber;
    data['verification_phase'] = verificationPhase;
    data['is_verified_as_customer'] = isVerifiedAsCustomer;
    data['is_verified_as_provider'] = isVerifiedAsProvider;
    data['profile_picture'] = profilePicture;
    data['location'] = location;
    data['languages'] = languages;
    data['country_of_origin'] = countryOfOrigin;
    if (documents != null) {
      data['documents'] = documents!.toJson();
    }
    data['created_at'] = createdAt;
    return data;
  }
}

class Documents {
  Cv? cv;
  Cv? id;
  Cv? certificate;

  Documents({this.cv, this.id, this.certificate});

  Documents.fromJson(Map<String, dynamic> json) {
    cv = json['cv'] != null ? Cv.fromJson(json['cv']) : null;
    id = json['id'] != null ? Cv.fromJson(json['id']) : null;
    certificate =
        json['certificate'] != null ? Cv.fromJson(json['certificate']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (cv != null) {
      data['cv'] = cv!.toJson();
    }
    if (id != null) {
      data['id'] = id!.toJson();
    }
    if (certificate != null) {
      data['certificate'] = certificate!.toJson();
    }
    return data;
  }
}

class Cv {
  String? url;
  String? expDate;

  Cv({this.url, this.expDate});

  Cv.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    expDate = json['exp_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['exp_date'] = expDate;
    return data;
  }
}
