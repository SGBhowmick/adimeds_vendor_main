class ShopItemModel {
  final String? productname;
  final String? manufacturer;
  final String? batch;
  final String? expiry;
  final String? pack;
  final String? stock;
  final String? mrp;
  final String? gst;
  final String? shopid;
  final String? lastupdated;

  ShopItemModel({
    this.productname,
    this.manufacturer,
    this.batch,
    this.expiry,
    this.pack,
    this.stock,
    this.mrp,
    this.gst,
    this.shopid,
    this.lastupdated,
  });

  factory ShopItemModel.fromJson(Map<String, dynamic> json) {
    return ShopItemModel(
      productname: json['productname'] as String?,
      manufacturer: json['manufacturer'] as String?,
      batch: json['batch'] as String?,
      expiry: json['expiry'] as String?,
      pack: json['pack'] as String?,
      stock: json['stock'] as String?,
      mrp: json['mrp'] as String?,
      gst: json['gst'] as String?,
      shopid: json['shopid'] as String?,
      lastupdated: json['lastupdated'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productname': productname,
      'manufacturer': manufacturer,
      'batch': batch,
      'expiry': expiry,
      'pack': pack,
      'stock': stock,
      'mrp': mrp,
      'gst': gst,
      'shopid': shopid,
      'lastupdated': lastupdated,
    };
  }

  static List<ShopItemModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => ShopItemModel.fromJson(json)).toList();
  }

  double get mrpAsDouble => double.tryParse(mrp ?? '') ?? 0.0;

  int get stockAsInt => int.tryParse(stock ?? '') ?? 0;
}
