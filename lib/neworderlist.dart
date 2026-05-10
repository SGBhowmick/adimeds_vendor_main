import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// --- (Existing Model Classes and API Logic remain the same) ---

// Helper functions remain the same
OrderListApi orderListApiFromJson(String str) =>
    OrderListApi.fromJson(json.decode(str));

String orderListApiToJson(OrderListApi data) => json.encode(data.toJson());

bool _isMap(dynamic value) => value is Map<String, dynamic>;

class OrderListApi {
  String status;
  List<Datum> data;

  OrderListApi({required this.status, required this.data});

  factory OrderListApi.fromJson(Map<String, dynamic> json) => OrderListApi(
    status: json["status"] ?? '',
    data: json["data"] is List
        ? List<Datum>.from(
            json["data"].map((x) => Datum.fromJson(x as Map<String, dynamic>)),
          )
        : [],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Datum {
  int id;
  String customerId;
  CustomerAddress? customerAddress;
  String customerEmail;
  String customerName;
  DateTime? sentOrderDate;
  List<Product> products;

  Datum({
    required this.id,
    required this.customerId,
    this.customerAddress,
    required this.customerEmail,
    required this.customerName,
    this.sentOrderDate,
    required this.products,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    DateTime? safeParseDateTime(String? dateString) {
      if (dateString == null || dateString.isEmpty) return null;
      try {
        return DateTime.parse(dateString);
      } catch (e) {
        return null;
      }
    }

    final customerAddressJson = json["customer_address"];
    final CustomerAddress? parsedAddress = _isMap(customerAddressJson)
        ? CustomerAddress.fromJson(customerAddressJson)
        : null;

    return Datum(
      id: json["id"] is int
          ? json["id"]
          : int.tryParse(json["id"]?.toString() ?? '0') ?? 0,
      customerId: json["customer_id"]?.toString() ?? '',
      customerAddress: parsedAddress,
      customerEmail: json["customer_email"]?.toString() ?? '',
      customerName: json["customer_name"]?.toString() ?? '',
      sentOrderDate: safeParseDateTime(json["sent_order_date"]?.toString()),
      products: json["products"] is List
          ? List<Product>.from(
              json["products"].map(
                (x) => Product.fromJson(x as Map<String, dynamic>),
              ),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "customer_id": customerId,
    "customer_address": customerAddress?.toJson(),
    "customer_email": customerEmail,
    "customer_name": customerName,
    "sent_order_date": sentOrderDate?.toIso8601String(),
    "products": List<dynamic>.from(products.map((x) => x.toJson())),
  };
}

class CustomerAddress {
  int id;
  int userId;
  String? unitNumber;
  String? zone;
  String? landmark;
  String? bnumber;
  String? street;
  String? type;
  String address;
  int countryId;
  int stateId;
  int cityId;
  String? cityNew;
  double? longitude;
  double? latitude;
  String postalCode;
  String phone;
  String? whatsapp;
  int setDefault;
  DateTime? createdAt;
  DateTime? updatedAt;

  CustomerAddress({
    required this.id,
    required this.userId,
    this.unitNumber,
    this.zone,
    this.landmark,
    this.bnumber,
    this.street,
    this.type,
    required this.address,
    required this.countryId,
    required this.stateId,
    required this.cityId,
    this.cityNew,
    this.longitude,
    this.latitude,
    required this.postalCode,
    required this.phone,
    this.whatsapp,
    required this.setDefault,
    this.createdAt,
    this.updatedAt,
  });

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    String? safeString(dynamic value) =>
        value?.toString().isNotEmpty == true ? value.toString() : null;

    double? safeParseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    DateTime? safeParseDateTime(String? dateString) {
      if (dateString == null || dateString.isEmpty) return null;
      try {
        return DateTime.parse(dateString);
      } catch (e) {
        return null;
      }
    }

    return CustomerAddress(
      id: json["id"] is int
          ? json["id"]
          : int.tryParse(json["id"]?.toString() ?? '0') ?? 0,
      userId: json["user_id"] is int
          ? json["user_id"]
          : int.tryParse(json["user_id"]?.toString() ?? '0') ?? 0,
      unitNumber: safeString(json["unit_number"]),
      zone: safeString(json["zone"]),
      landmark: safeString(json["landmark"]),
      bnumber: safeString(json["bnumber"]),
      street: safeString(json["street"]),
      type: safeString(json["type"]),
      address: json["address"]?.toString() ?? '',
      countryId: json["country_id"] is int
          ? json["country_id"]
          : int.tryParse(json["country_id"]?.toString() ?? '0') ?? 0,
      stateId: json["state_id"] is int
          ? json["state_id"]
          : int.tryParse(json["state_id"]?.toString() ?? '0') ?? 0,
      cityId: json["city_id"] is int
          ? json["city_id"]
          : int.tryParse(json["city_id"]?.toString() ?? '0') ?? 0,
      cityNew: safeString(json["city_new"]),
      longitude: safeParseDouble(json["longitude"]),
      latitude: safeParseDouble(json["latitude"]),
      postalCode: json["postal_code"]?.toString() ?? '',
      phone: json["phone"]?.toString() ?? '',
      whatsapp: safeString(json["whatsapp"]),
      setDefault: json["set_default"] is int
          ? json["set_default"]
          : int.tryParse(json["set_default"]?.toString() ?? '0') ?? 0,
      createdAt: safeParseDateTime(json["created_at"]?.toString()),
      updatedAt: safeParseDateTime(json["updated_at"]?.toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "unit_number": unitNumber,
    "zone": zone,
    "landmark": landmark,
    "bnumber": bnumber,
    "street": street,
    "type": type,
    "address": address,
    "country_id": countryId,
    "state_id": stateId,
    "city_id": cityId,
    "city_new": cityNew,
    "longitude": longitude,
    "latitude": latitude,
    "postal_code": postalCode,
    "phone": phone,
    "whatsapp": whatsapp,
    "set_default": setDefault,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

class Product {
  int productId;
  String productName;
  double productPrice;
  num? productDiscount;
  int qty;

  Product({
    required this.productId,
    required this.productName,
    required this.productPrice,
    this.productDiscount,
    required this.qty,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    double safeParseDouble(dynamic value, [double defaultValue = 0.0]) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? defaultValue;
    }

    int safeParseInt(dynamic value, [int defaultValue = 0]) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? defaultValue;
    }

    return Product(
      productId: safeParseInt(json["product_id"]),
      productName: json["product_name"]?.toString().trim() ?? '',
      productPrice: safeParseDouble(json["product_price"]),
      productDiscount: json["product_discount"] is num
          ? json["product_discount"]
          : double.tryParse(json["product_discount"]?.toString() ?? ''),
      qty: safeParseInt(json["qty"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "product_id": productId,
    "product_name": productName,
    "product_price": productPrice,
    "product_discount": productDiscount,
    "qty": qty.toString(),
  };
}

// --- API Request Logic ---
Future<OrderListApi> fetchOrders() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final int? userId = prefs.getInt('userId');
  print("adfbjahg${userId}");
  final response = await http.post(
    Uri.parse('https://adhimeds.in/api/v2/order/orderlist'),
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'adhimeds_session=qhSK6uvUQayN5u/ZwrF7BmXyr0DiG0AxaKtWNHmy',
    },
    body: json.encode({"vendor_id": userId.toString()}),
  );

  if (response.statusCode == 200) {
    print(response.body);
    return orderListApiFromJson(response.body);
  } else {
    throw Exception('Failed to load ordersss');
  }
}

// --- Order List Page (WITH ICON-TRIGGERED EXPANDABLE FILTER) ---
class OrderListPage extends StatefulWidget {
  @override
  _OrderListPageState createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  bool isLoading = true;
  String errorMessage = '';
  List<Datum> orders = [];

  // State for filtering and sorting
  bool _isOptionsExpanded = false;
  String _searchQuery = '';
  String _sortOrder =
      'new'; // 'new' for newest first (default), 'old' for oldest first

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    if (orders.isEmpty) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      OrderListApi orderListApi = await fetchOrders();
      if (mounted) {
        setState(() {
          orders = orderListApi.data;
          errorMessage = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Failed to load orders';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _handleOrderProcessed(int orderId) {
    setState(() {
      orders.removeWhere((order) => order.id == orderId);
    });
  }

  List<Datum> _getFilteredAndSortedOrders() {
    // 1. Filtering based on search query
    List<Datum> filteredList = orders.where((order) {
      final query = _searchQuery.toLowerCase();
      // Search by customer name, order ID, or customer ID
      return order.customerName.toLowerCase().contains(query) ||
          order.id.toString().contains(query) ||
          order.customerId.contains(query);
    }).toList();

    // 2. Sorting
    filteredList.sort((a, b) {
      final dateA = a.sentOrderDate ?? DateTime(1970);
      final dateB = b.sentOrderDate ?? DateTime(1970);

      if (_sortOrder == 'old') {
        return dateA.compareTo(dateB); // Oldest first
      } else {
        return dateB.compareTo(dateA); // Newest first (default)
      }
    });

    return filteredList;
  }

  Widget _buildFilterCardContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: ValueKey('searchField$_isOptionsExpanded'),
            controller: TextEditingController(text: _searchQuery),
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              fillColor: Colors.white,
              filled: true,
              labelText: 'Search Order/Customer',
              labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 10,
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          SizedBox(height: 10),
          Text('Sort By Date:', style: TextStyle(fontWeight: FontWeight.bold)),

          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              ChoiceChip(
                color: WidgetStatePropertyAll(
                  const Color.fromARGB(255, 219, 234, 168),
                ),
                label: Text('Newest'),
                selected: _sortOrder == 'new',
                onSelected: (selected) {
                  if (selected) setState(() => _sortOrder = 'new');
                },
              ),
              SizedBox(width: 10),
              ChoiceChip(
                color: WidgetStatePropertyAll(
                  const Color.fromARGB(255, 219, 234, 168),
                ),

                label: Text('Oldest'),
                selected: _sortOrder == 'old',
                onSelected: (selected) {
                  if (selected) setState(() => _sortOrder = 'old');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(color: Colors.red, strokeWidth: 2),
      );
    }

    final displayedOrders = _getFilteredAndSortedOrders();

    if (errorMessage.isNotEmpty && orders.isEmpty) {
      return Center(child: Text(errorMessage));
    }

    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: RefreshIndicator(
        onRefresh: _fetchOrders,
        color: Colors.greenAccent,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment
                .stretch, // Ensure filter card takes full width
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(
                      _isOptionsExpanded ? Icons.close : Icons.filter_list,
                      color: Colors.black,
                      size: 28,
                    ),
                    onPressed: () {
                      setState(() {
                        _isOptionsExpanded = !_isOptionsExpanded;
                      });
                    },
                  ),
                ],
              ),

              AnimatedCrossFade(
                firstChild: Container(height: 0),
                secondChild: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  color: Colors.white,
                  elevation: 2,
                  child: Column(children: [_buildFilterCardContent()]),
                ),
                crossFadeState: _isOptionsExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: Duration(milliseconds: 300),
                alignment: Alignment.topCenter,
              ),

              displayedOrders.isEmpty
                  ? Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('images/no.png', height: 50),
                            Text(
                              "No matching orders found.",
                              style: TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: displayedOrders
                          .map(
                            (order) => OrderCard(
                              order: order,
                              onOrderProcessed: _handleOrderProcessed,
                            ),
                          )
                          .toList(),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Order Card Widget (No changes needed here) ---
class OrderCard extends StatefulWidget {
  final Datum order;
  final Function(int orderId) onOrderProcessed;

  OrderCard({required this.order, required this.onOrderProcessed});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _isLoading = false;

  Map<String, num> _calculateTotals() {
    int totalQty = 0;
    double totalPrice = 0.0;

    for (var product in widget.order.products) {
      int qty = product.qty;
      double price = product.productPrice;
      double discountRate = (product.productDiscount ?? 0).toDouble() / 100.0;

      double discountedPrice = price * (1.0 - discountRate);

      totalQty += qty;
      totalPrice += discountedPrice * qty;
    }
    return {'totalQty': totalQty, 'totalPrice': totalPrice};
  }

  Future<bool> createPOSOrder() async {
    if (widget.order.customerAddress == null) {
      print('Error: Customer address is missing for order ${widget.order.id}');
      return false;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    final String url = 'https://adhimeds.in/api/v2/pos_orders';

    final totals = _calculateTotals();
    double totalPrice = totals['totalPrice']!.toDouble();

    Map<String, String> headers = {
      'Cookie': 'adhimeds_session=QhdKOvcuH7ZOn8oLCVwq24nTO0uZNvEaKEkKW2w',
    };

    var request = http.MultipartRequest('POST', Uri.parse(url))
      ..headers.addAll(headers);

    request.fields['vendor_id'] = userId.toString();
    request.fields['customer_id'] = widget.order.customerId;
    request.fields['grand_total'] = totalPrice.toStringAsFixed(2);

    Map<String, dynamic> customerAddress = {
      "name": widget.order.customerName,
      "email": widget.order.customerEmail.toString(),
      "address": widget.order.customerAddress!.address,
      "country": widget.order.customerAddress!.countryId,
      "state": widget.order.customerAddress!.stateId,
      "city": widget.order.customerAddress!.cityNew,
      "postal_code": widget.order.customerAddress!.postalCode,
      "phone": widget.order.customerAddress!.phone,
      "latitude": widget.order.customerAddress!.latitude,
      "longitude": widget.order.customerAddress!.longitude,
    };

    request.fields['latitude'] = (widget.order.customerAddress!.latitude ?? 0.0)
        .toString();
    request.fields['longitude'] =
        (widget.order.customerAddress!.longitude ?? 0.0).toString();

    request.fields['customer_address'] = json.encode(customerAddress);

    String productIds = json.encode(
      widget.order.products.map((p) => p.productId).toList(),
    );
    String productPrices = json.encode(
      widget.order.products.map((p) => p.productPrice).toList(),
    );
    String productQty = json.encode(
      widget.order.products.map((p) => p.qty).toList(),
    );

    request.fields['product_id_1'] = productIds;
    request.fields['product_price_1'] = productPrices;
    request.fields['product_qty_1'] = productQty;

    try {
      final response = await request.send();
      if (response.statusCode == 201) {
        final responseData = await response.stream.bytesToString();
        print('Success: ${json.decode(responseData)['message']}');
        return true;
      } else {
        print('Failed with status code: ${response.statusCode}');
        print('Response body: ${await response.stream.bytesToString()}');
        return false;
      }
    } catch (error) {
      print('Error: $error');
      return false;
    }
  }

  Future<bool> deleteFromOrderList(int orderId) async {
    try {
      final response = await http.post(
        Uri.parse('https://adhimeds.in/api/v2/order/deletefromorderlist'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'order_id': orderId}),
      );
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        print('Response: ${responseBody['status']}');
        return responseBody['status'] == 'success';
      } else {
        print('Failed to load API: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error deleting order: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final totals = _calculateTotals();
    final int totalQty = totals['totalQty']!.toInt();
    final double totalPrice = totals['totalPrice']!.toDouble();

    final CustomerAddress? address = widget.order.customerAddress;

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Order Details',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: FittedBox(
                fit: BoxFit.fitHeight,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Customer Details Table ---
                      Table(
                        columnWidths: {
                          0: FractionColumnWidth(0.45),
                          1: FractionColumnWidth(0.55),
                        },
                        children: [
                          TableRow(
                            children: [
                              Text(
                                'Order Code',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                address?.id.toString() ?? 'N/A',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              Text(
                                'Customer ID',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                widget.order.customerId,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              Text(
                                'Customer Name',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                widget.order.customerName,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              Text(
                                'Customer Email',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                widget.order.customerEmail,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              Text(
                                'Address',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: Colors.grey,
                                    width: 0.2,
                                  ),
                                ),
                                margin: EdgeInsets.all(2),
                                padding: EdgeInsets.all(4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${address?.address ?? 'N/A'}, ${address?.cityNew ?? ''}",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              Text(
                                'Postal Code',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                address?.postalCode ?? 'N/A',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              Text(
                                'Phone',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                address?.phone ?? 'N/A',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      // --- Product Details Table ---
                      Table(
                        border: TableBorder.all(
                          color: Colors.grey,
                          width: 0.18,
                        ),
                        defaultVerticalAlignment:
                            TableCellVerticalAlignment.middle,
                        columnWidths: {
                          0: FractionColumnWidth(0.25),
                          1: FractionColumnWidth(0.1),
                          2: FractionColumnWidth(0.2),
                          3: FractionColumnWidth(0.2),
                          4: FractionColumnWidth(0.25),
                        },
                        children: [
                          TableRow(
                            children: [
                              Text(
                                'Product',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.start,
                              ),
                              Text(
                                'Qty',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                'Price',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                'Discount%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                'Subtotal',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                          // Product rows
                          for (var product in widget.order.products)
                            TableRow(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey,
                                    width: 0.2,
                                  ),
                                ),
                              ),
                              children: [
                                Text(
                                  product.productName,
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${product.qty}',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  '₹${product.productPrice.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  '${(product.productDiscount ?? 0).toString()}%',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  '₹${(product.productPrice * (1.0 - (product.productDiscount?.toDouble() ?? 0.0) / 100.0) * product.qty).toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                        ],
                      ),
                      SizedBox(height: 10),
                      // --- Total Quantity and Price ---
                      Align(
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Quantity',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '$totalQty',
                              style: TextStyle(
                                color: Colors.orange,
                                fontSize: 26,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Price',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '₹${totalPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Colors.orange,
                                fontSize: 26,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Card(
          elevation: 2,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey, width: 0.2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order ID',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 40),
                          Text(
                            widget.order.id.toString(),
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      SizedBox(width: 30),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Date', style: TextStyle(fontSize: 15)),
                          SizedBox(width: 40),
                          Text(
                            widget.order.sentOrderDate?.toString().split(
                                  ' ',
                                )[0] ??
                                'N/A',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.person, color: Colors.grey, size: 20),
                      SizedBox(width: 10),
                      Text('Customer Name', style: TextStyle(fontSize: 15)),
                      SizedBox(width: 25),
                      Text(
                        '${widget.order.customerName}',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.contact_phone_outlined,
                        color: Colors.grey,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text('Customer contact', style: TextStyle(fontSize: 15)),
                      SizedBox(width: 25),
                      Text(
                        '${address?.phone ?? 'N/A'}',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.calendar_month, color: Colors.grey, size: 20),
                      SizedBox(width: 10),
                      Text('Total Amount', style: TextStyle(fontSize: 15)),
                      SizedBox(width: 25),
                      Text(
                        'Total Price: ₹${totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            fixedSize: Size(double.infinity, 50),
                            backgroundColor: Colors.green,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 10,
                                  ),
                                  actions: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                      onPressed: _isLoading
                                          ? null
                                          : () async {
                                              setState(() => _isLoading = true);
                                              bool success =
                                                  await createPOSOrder();
                                              if (success) {
                                                await deleteFromOrderList(
                                                  widget.order.id,
                                                );
                                              }
                                              if (!mounted) return;
                                              setState(
                                                () => _isLoading = false,
                                              );
                                              Navigator.pop(context);
                                              if (success) {
                                                widget.onOrderProcessed(
                                                  widget.order.id,
                                                );
                                              } else {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Failed to accept order. POS creation failed.',
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                      child: _isLoading
                                          ? SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.0,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Text(
                                              "Accept",
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        backgroundColor: Colors.white,
                                      ),
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(
                                        "Close",
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                  ],
                                  content: Padding(
                                    padding: const EdgeInsets.all(18.0),
                                    child: Text(
                                      'Are you sure you want to accept this order?',
                                      style: TextStyle(fontSize: 15),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          child: Center(
                            child: Text(
                              'ACCEPT',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 30),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            fixedSize: Size(double.infinity, 50),
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 10,
                                  ),
                                  actions: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                      onPressed: () async {
                                        bool success =
                                            await deleteFromOrderList(
                                              widget.order.id,
                                            );
                                        if (!mounted) return;
                                        Navigator.pop(context);
                                        if (success) {
                                          widget.onOrderProcessed(
                                            widget.order.id,
                                          );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Failed to reject order from server.',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      child: Text(
                                        "Reject",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        backgroundColor: Colors.white,
                                      ),
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(
                                        "Close",
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                  ],
                                  content: Padding(
                                    padding: const EdgeInsets.all(18.0),
                                    child: Text(
                                      'Are you sure you want to reject this order?',
                                      style: TextStyle(fontSize: 15),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          child: Center(
                            child: Text(
                              'REJECT',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
