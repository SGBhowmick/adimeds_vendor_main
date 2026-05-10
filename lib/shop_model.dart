class ShopModel {
  final String? shopid;
  final String? name;
  final String? address1;
  final String? address2;
  final String? address3;
  final String? phone;
  final String? email;
  final String? pincode;
  final String? lastupdated;

  ShopModel({
    this.shopid,
    this.name,
    this.address1,
    this.address2,
    this.address3,
    this.phone,
    this.email,
    this.pincode,
    this.lastupdated,
  });

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      shopid: json['shopid'] as String?,
      name: json['name'] as String?,
      address1: json['address1'] as String?,
      address2: json['address2'] as String?,
      address3: json['address3'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      pincode: json['pincode'] as String?,
      lastupdated: json['lastupdated'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shopid': shopid,
      'name': name,
      'address1': address1,
      'address2': address2,
      'address3': address3,
      'phone': phone,
      'email': email,
      'pincode': pincode,
      'lastupdated': lastupdated,
    };
  }

  static List<ShopModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => ShopModel.fromJson(json)).toList();
  }
}
