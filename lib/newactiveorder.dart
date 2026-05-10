import 'dart:convert';
import 'dart:io';
import 'package:adimeds_vendor_main/attachment%20listpage.dart';
import 'package:adimeds_vendor_main/invoicepage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class ActiveOrderListPage extends StatefulWidget {
  @override
  _ActiveOrderListPageState createState() => _ActiveOrderListPageState();
}

class _ActiveOrderListPageState extends State<ActiveOrderListPage> {
  List<Datum> orderList = [];
  bool isLoading = false;
  String errorMessage = '';

  String _sortOrder = "new";
  bool _isOptionsExpanded = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    fetchVendorOrderList();
  }

  Future<void> fetchVendorOrderList() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');

    if (userId == null) {
      setState(() {
        isLoading = false;
        errorMessage = 'Error: User not logged in. Unable to fetch orders.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final url = Uri.parse('https://adhimeds.in/api/v2/vendororderlist');
      var requestBody = {'vendorid': userId.toString()};
      final response = await http.post(url, body: requestBody);

      if (response.statusCode == 200) {
        final String responseString = response.body;
        final newActiveOrderList = newactiveorderlistFromJson(responseString);

        setState(() {
          orderList = newActiveOrderList.data;
        });
      } else {
        setState(() {
          errorMessage =
              'Request failed with status: ${response.statusCode}. Body: ${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'An error occurred during data processing: $e';
      });
      print('Error during API call or JSON parsing: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<Datum> _getFilteredAndSortedOrders() {
    List<Datum> filteredList = orderList.where((order) {
      final query = _searchQuery.toLowerCase();
      return order.code.toLowerCase().contains(query) ||
          order.id.toString().contains(query) ||
          order.shippingAddress.name.toLowerCase().contains(query);
    }).toList();

    filteredList.sort((a, b) {
      if (_sortOrder == 'old') {
        return a.createdAt.compareTo(b.createdAt);
      } else {
        return b.createdAt.compareTo(a.createdAt);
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
                label: Text('Latest'),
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
      return const Center(
        child: CircularProgressIndicator(color: Colors.green, strokeWidth: 2),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(errorMessage, textAlign: TextAlign.center),
        ),
      );
    }

    final displayedOrders = _getFilteredAndSortedOrders();

    if (orderList.isEmpty) {
      return const Center(child: Text('No active orders found.'));
    }

    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: RefreshIndicator(
        onRefresh: fetchVendorOrderList,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(width: 28),

                Text(
                  "Search options",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    _isOptionsExpanded ? Icons.close : Icons.filter_list,
                    color: Colors.grey,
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

            SizedBox(height: 10),

            Expanded(
              child: displayedOrders.isEmpty
                  ? Center(child: Text('No orders match your search criteria.'))
                  : SingleChildScrollView(
                      child: Column(
                        children: displayedOrders
                            .map(
                              (order) => ActiveOrderCard(
                                order: order,
                                onRefresh: fetchVendorOrderList,
                              ),
                            )
                            .toList(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class ActiveOrderCard extends StatelessWidget {
  final Datum order;
  final VoidCallback onRefresh;

  ActiveOrderCard({required this.order, required this.onRefresh});

  String _formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    String formattedDate = DateFormat('dd-MM-yyyy').format(dateTime);
    return formattedDate;
  }

  String _formattime(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    String formattedtime = DateFormat("hh:mm a").format(dateTime);
    return formattedtime;
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor = Colors.white;
    switch (order.deliveryStatus) {
      case DeliveryStatus.PENDING:
        statusColor = Colors.deepOrangeAccent.shade100;
        break;
      case DeliveryStatus.CONFIRMED:
        statusColor = Colors.blueAccent;
        break;
      case DeliveryStatus.PICKED_UP:
        statusColor = Colors.lightBlueAccent;
        break;
      case DeliveryStatus.OUT_FOR_DELIVERY:
        statusColor = Colors.yellow;
        break;
      case DeliveryStatus.DELIVERED:
        statusColor = Colors.green;
        break;
      case DeliveryStatus.CANCELLED:
        statusColor = Colors.red;
        break;
      case DeliveryStatus.RETURNED:
        statusColor = Colors.purpleAccent;
        break;
    }
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order Details',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  order.invoiceImage.isEmpty || order.invoiceImage == "[]"
                      ? TextButton.icon(
                          onPressed: () async {
                            Navigator.of(context).pop();

                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return InvoiceUploadWidget(
                                    code: order.code,
                                    orderId: order.id,
                                    total: order.grandTotal,
                                  );
                                },
                              ),
                            );

                            if (result == true) {
                              onRefresh();
                            }
                          },
                          icon: Icon(Icons.upload),
                          label: Text(
                            order.invoiceImage.isEmpty ||
                                    order.invoiceImage == "[]"
                                ? "Invoice"
                                : "View Invoice",
                          ),
                        )
                      : TextButton(
                          onPressed: () {
                            final List<String> extractedUrls =
                                parseUrlsFromJsonString(order.invoiceImage);

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AttachmentListPage(fileUrls: extractedUrls),
                              ),
                            );
                          },
                          child: Text("View Invoice"),
                        ),
                ],
              ),
              content: SingleChildScrollView(
                child: FittedBox(
                  fit: BoxFit.fitHeight,
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Table(
                          columnWidths: const {
                            0: FractionColumnWidth(0.45),
                            1: FractionColumnWidth(0.55),
                          },
                          children: [
                            TableRow(
                              children: [
                                const Text(
                                  'Order Code',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  order.code,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                            TableRow(
                              children: [
                                const Text(
                                  'Payment Status',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  paymentStatusValues.reverse[order
                                          .paymentStatus] ??
                                      'N/A',
                                  style: TextStyle(
                                    color:
                                        order.paymentStatus ==
                                            PaymentStatus.UNPAID
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            TableRow(
                              children: [
                                const Text(
                                  'Payment',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  paymentTypeValues.reverse[order
                                          .paymentType] ??
                                      'N/A',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Table(
                              columnWidths: {
                                0: FractionColumnWidth(0.45),
                                1: FractionColumnWidth(0.55),
                              },
                              children: [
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
                                      order.userId.toString(),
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
                                      order.shippingAddress.name,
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
                                      order.shippingAddress.email ?? 'N/A',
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
                                    Text(
                                      '${order.shippingAddress.address},\n${order.shippingAddress.citynew},\n${order.shippingAddress.state == "19" ? "kerala" : "null"},\n${order.shippingAddress.country == "101" ? "India" : "null"}',
                                      style: TextStyle(color: Colors.grey),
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
                                      order.shippingAddress.postalCode,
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
                                      order.shippingAddress.phone,
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Table(
                          border: TableBorder.all(color: Colors.grey, width: 1),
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
                                  textAlign: TextAlign.center,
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
                                  'Discount',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  'Discounted Price',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                            for (var product in order.orderDetails)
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
                                  Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Text(
                                      product.productName,
                                      style: TextStyle(
                                        height: 1.2,
                                        color: Colors.grey.shade700,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Text(
                                    '${product.quantity}',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 12,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    '₹${product.price.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 12,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    '₹${product.tax.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 12,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    '₹${(product.price).toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 12,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                          ],
                        ),
                        SizedBox(height: 10),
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
                                '${order.orderDetails.fold(0, (sum, item) => sum + item.quantity)}',
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 26,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        order.invoiceTotal.toStringAsFixed(2) == '0' ||
                                order.invoiceTotal == 0
                            ? SizedBox.shrink()
                            : Align(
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
                                      '₹${order.invoiceTotal.toStringAsFixed(2)}',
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
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                OrderDetailsPage(order: order),
                          ),
                        );
                      },
                      child: Text("Details"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Card(
          elevation: 2,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey, width: 0.2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: const BorderRadius.all(Radius.circular(6)),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          const Text(
                            'Order ID:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            order.id.toString(),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Order Code',
                                style: TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                          const SizedBox(width: 40),
                          Text(
                            order.code.toString(),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(width: 30),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Date',
                                style: TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                          const SizedBox(width: 40),
                          Text(
                            '${_formatDate(order.createdAt.toString())} ${_formattime(order.createdAt.toString())}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_pin_outlined,
                        color: Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Customer Name',
                        style: TextStyle(fontSize: 15),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        order.shippingAddress.name,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_android,
                        color: Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Contact number',
                        style: TextStyle(fontSize: 15),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        order.shippingAddress.phone,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.money_rounded,
                        color: Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Payment Status',
                        style: TextStyle(fontSize: 15),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        paymentStatusValues.reverse[order.paymentStatus] ??
                            'N/A',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        order.paymentStatus == PaymentStatus.UNPAID
                            ? Icons.not_interested_sharp
                            : Icons.check_circle_outline,
                        color: order.paymentStatus == PaymentStatus.UNPAID
                            ? Colors.red
                            : Colors.green,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Total Amount',
                        style: TextStyle(fontSize: 15),
                      ),
                      const SizedBox(width: 25),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.invoiceTotal == 0
                                  ? "Invoice not updated."
                                  : '₹ ${order.invoiceTotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: order.invoiceTotal == 0
                                    ? Colors.blue
                                    : Colors.green,
                              ),
                            ),
                            order.invoiceTotal == 0
                                ? Text(
                                    "(est ₹${order.grandTotal.toStringAsFixed(2)})",
                                    style: const TextStyle(color: Colors.grey),
                                  )
                                : SizedBox.shrink(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Delivery Status:',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          child: Container(
                            height: 43,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black26),
                              color: statusColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                deliveryStatusValues.reverse[order
                                        .deliveryStatus] ??
                                    'N/A',
                                style: TextStyle(
                                  color: order.status == "1"
                                      ? Colors.black
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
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

Newactiveorderlist newactiveorderlistFromJson(String str) =>
    Newactiveorderlist.fromJson(json.decode(str));

String newactiveorderlistToJson(Newactiveorderlist data) =>
    json.encode(data.toJson());

class Newactiveorderlist {
  int status;
  List<Datum> data;

  Newactiveorderlist({required this.status, required this.data});

  factory Newactiveorderlist.fromJson(Map<String, dynamic> json) =>
      Newactiveorderlist(
        status: json["status"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Datum {
  int id;
  int combinedOrderId;
  int userId;
  dynamic guestId;
  int sellerId;
  ShippingAddress shippingAddress;
  List<OrderDetail> orderDetails;
  dynamic additionalInfo;
  String shippingType;
  dynamic deliveryDate;
  int pickupPointId;
  dynamic carrierId;
  DeliveryStatus deliveryStatus;
  String status;
  PaymentType paymentType;
  PaymentStatus paymentStatus;
  dynamic paymentDetails;
  double grandTotal;
  double couponDiscount;
  String code;
  dynamic trackingCode;
  int date;
  int viewed;
  int deliveryViewed;
  int paymentStatusViewed;
  int commissionCalculated;
  DateTime createdAt;
  DateTime updatedAt;
  String invoiceImage;
  double invoiceTotal;

  Datum({
    required this.id,
    required this.combinedOrderId,
    required this.userId,
    required this.guestId,
    required this.sellerId,
    required this.shippingAddress,
    required this.orderDetails,
    required this.additionalInfo,
    required this.shippingType,
    required this.deliveryDate,
    required this.pickupPointId,
    required this.carrierId,
    required this.deliveryStatus,
    required this.status,
    required this.paymentType,
    required this.paymentStatus,
    required this.paymentDetails,
    required this.grandTotal,
    required this.couponDiscount,
    required this.code,
    required this.trackingCode,
    required this.date,
    required this.viewed,
    required this.deliveryViewed,
    required this.paymentStatusViewed,
    required this.commissionCalculated,
    required this.createdAt,
    required this.updatedAt,
    required this.invoiceImage,
    required this.invoiceTotal,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    ShippingAddress? parsedShippingAddress;
    final dynamic addressData = json["shipping_address"];

    Map<String, dynamic>? addressMap;

    if (addressData is String && addressData.isNotEmpty) {
      try {
        final decodedData = jsonDecode(addressData);
        if (decodedData is Map<String, dynamic>) {
          addressMap = decodedData;
        }
      } catch (e) {
        print("Could not decode shipping_address string: $e");
      }
    } else if (addressData is Map<String, dynamic>) {
      addressMap = addressData;
    }

    if (addressMap != null) {
      parsedShippingAddress = ShippingAddress.fromJson(addressMap);
    }

    return Datum(
      id: json["id"],
      combinedOrderId: json["combined_order_id"],
      userId: json["user_id"],
      guestId: json["guest_id"],
      sellerId: json["seller_id"],
      shippingAddress:
          parsedShippingAddress ??
          ShippingAddress(
            name: "N/A",
            email: null,
            address: "N/A",
            country: "N/A",
            state: "N/A",
            city: "N/A",
            citynew: "N/A",
            postalCode: "N/A",
            phone: "N/A",
            latitude: 0.0,
            longitude: 0.0,
          ),
      orderDetails: json["order_details"] != null
          ? List<OrderDetail>.from(
              json["order_details"].map((x) => OrderDetail.fromJson(x)),
            )
          : [],
      additionalInfo: json["additional_info"],
      shippingType: json["shipping_type"],
      deliveryDate: json["delivery_date"],
      pickupPointId: json["pickup_point_id"],
      carrierId: json["carrier_id"],
      deliveryStatus:
          deliveryStatusValues.map[json["delivery_status"]] ??
          DeliveryStatus.PENDING,
      status: json["status"],
      paymentType:
          paymentTypeValues.map[json["payment_type"]] ??
          PaymentType.CASH_ON_DELIVERY,
      paymentStatus:
          paymentStatusValues.map[json["payment_status"]] ??
          PaymentStatus.UNPAID,
      paymentDetails: json["payment_details"],
      grandTotal: safeParseDouble(json["grand_total"]),
      couponDiscount: safeParseDouble(json["coupon_discount"]),
      code: json["code"] ?? "",
      trackingCode: json["tracking_code"],
      date: json["date"],
      viewed: json["viewed"],
      deliveryViewed: json["delivery_viewed"],
      paymentStatusViewed: json["payment_status_viewed"],
      commissionCalculated: json["commission_calculated"],
      createdAt: DateTime.parse(json["created_at"]),
      updatedAt: DateTime.parse(json["updated_at"]),
      invoiceImage: json["invoice_image"] ?? "",
      invoiceTotal: safeParseDouble(json["invoice_total"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "combined_order_id": combinedOrderId,
    "user_id": userId,
    "guest_id": guestId,
    "seller_id": sellerId,
    "shipping_address": shippingAddress.toJson(),
    "order_details": List<dynamic>.from(orderDetails.map((x) => x.toJson())),
    "additional_info": additionalInfo,
    "shipping_type": shippingType,
    "delivery_date": deliveryDate,
    "pickup_point_id": pickupPointId,
    "carrier_id": carrierId,
    "delivery_status": deliveryStatusValues.reverse[deliveryStatus],
    "status": status,
    "payment_type": paymentTypeValues.reverse[paymentType],
    "payment_status": paymentStatusValues.reverse[paymentStatus],
    "payment_details": paymentDetails,
    "grand_total": grandTotal,
    "coupon_discount": couponDiscount,
    "code": code,
    "tracking_code": trackingCode,
    "date": date,
    "viewed": viewed,
    "delivery_viewed": deliveryViewed,
    "payment_status_viewed": paymentStatusViewed,
    "commission_calculated": commissionCalculated,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "invoice_image": invoiceImage,
    "invoice_total": invoiceTotal,
  };
}

class ShippingAddress {
  String name;
  String? email;
  String address;
  dynamic country;
  dynamic state;
  dynamic city;
  dynamic citynew;
  String postalCode;
  String phone;
  double latitude;
  double longitude;

  ShippingAddress({
    required this.name,
    required this.email,
    required this.address,
    required this.country,
    required this.state,
    required this.city,
    required this.citynew,
    required this.postalCode,
    required this.phone,
    required this.latitude,
    required this.longitude,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) =>
      ShippingAddress(
        name: json["name"] ?? "N/A",
        email: json["email"],
        address: json["address"] ?? "N/A",
        country: json["country"],
        state: json["state"],
        city: json["city"],
        citynew: json["city_new"],
        postalCode: json["postal_code"] ?? "N/A",
        phone: json["phone"] ?? "N/A",
        latitude: safeParseDouble(json["latitude"]),
        longitude: safeParseDouble(json["longitude"]),
      );

  Map<String, dynamic> toJson() => {
    "name": name,
    "email": email,
    "address": address,
    "country": country,
    "state": state,
    "city": city,
    "postal_code": postalCode,
    "phone": phone,
    "latitude": latitude,
    "longitude": longitude,
  };
}

double safeParseDouble(dynamic value) {
  if (value == null) {
    return 0.0;
  }
  if (value is double) {
    return value;
  }
  if (value is int) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

class OrderDetail {
  int id;
  int orderId;
  int sellerId;
  int productId;
  dynamic variation;
  double price;
  double tax;
  double shippingCost;
  int quantity;
  String paymentStatus;
  String deliveryStatus;
  String? shippingType;
  dynamic pickupPointId;
  dynamic productReferralCode;
  int earnPoint;
  DateTime createdAt;
  DateTime updatedAt;
  String productName;

  OrderDetail({
    required this.id,
    required this.orderId,
    required this.sellerId,
    required this.productId,
    required this.variation,
    required this.price,
    required this.tax,
    required this.shippingCost,
    required this.quantity,
    required this.paymentStatus,
    required this.deliveryStatus,
    this.shippingType,
    this.pickupPointId,
    this.productReferralCode,
    required this.earnPoint,
    required this.createdAt,
    required this.updatedAt,
    required this.productName,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) => OrderDetail(
    id: json["id"],
    orderId: json["order_id"],
    sellerId: json["seller_id"],
    productId: json["product_id"],
    variation: json["variation"],
    price: (json["price"] ?? 0.0).toDouble(),
    tax: (json["tax"] ?? 0.0).toDouble(),
    shippingCost: (json["shipping_cost"] ?? 0.0).toDouble(),
    quantity: json["quantity"],
    paymentStatus: json["payment_status"],
    deliveryStatus: json["delivery_status"],
    shippingType: json["shipping_type"],
    pickupPointId: json["pickup_point_id"],
    productReferralCode: json["product_referral_code"],
    earnPoint: json["earn_point"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    productName: json["product_name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "order_id": orderId,
    "seller_id": sellerId,
    "product_id": productId,
    "variation": variation,
    "price": price,
    "tax": tax,
    "shipping_cost": shippingCost,
    "quantity": quantity,
    "payment_status": paymentStatus,
    "delivery_status": deliveryStatus,
    "shipping_type": shippingType,
    "pickup_point_id": pickupPointId,
    "product_referral_code": productReferralCode,
    "earn_point": earnPoint,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "product_name": productName,
  };
}

enum DeliveryStatus {
  PICKED_UP,
  OUT_FOR_DELIVERY,
  CONFIRMED,
  PENDING,
  DELIVERED,
  CANCELLED,
  RETURNED,
}

final deliveryStatusValues = EnumValues({
  "confirmed": DeliveryStatus.CONFIRMED,
  "pending": DeliveryStatus.PENDING,
  "picked_up": DeliveryStatus.PICKED_UP,
  "delivered": DeliveryStatus.DELIVERED,
  "on_the_way": DeliveryStatus.OUT_FOR_DELIVERY,
  "cancelled": DeliveryStatus.CANCELLED,
  "returned": DeliveryStatus.RETURNED,
});

enum PaymentStatus { PAID, UNPAID }

final paymentStatusValues = EnumValues({
  "paid": PaymentStatus.PAID,
  "unpaid": PaymentStatus.UNPAID,
});

enum PaymentType { CASH_ON_DELIVERY, ONLINE_PAYMENT }

final paymentTypeValues = EnumValues({
  "cash_on_delivery": PaymentType.CASH_ON_DELIVERY,
  "online_payment": PaymentType.ONLINE_PAYMENT,
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

class OrderDetailsPage extends StatefulWidget {
  final Datum? order;

  OrderDetailsPage({this.order});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final ScreenshotController screenshotController = ScreenshotController();

  shareImage() async {
    final uint8List = await screenshotController.capture();
    String tempPath = (await getTemporaryDirectory()).path;
    String fileName = "myFile";

    File file = await File('$tempPath/$fileName.png').create();
    file.writeAsBytesSync(uint8List!);
    await Share.shareXFiles([XFile(file.path)]);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            '#${widget.order?.code ?? "N/A"}',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () async {
                try {
                  final image = await screenshotController.capture();

                  if (image != null) {
                    final directory = await getTemporaryDirectory();
                    final imagePath = '${directory.path}/order_details.png';
                    final file = File(imagePath);
                    await file.writeAsBytes(image);

                    await Share.shareXFiles([
                      XFile(file.path),
                    ], text: 'Order Details #${widget.order?.code ?? "N/A"}');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to capture screenshot.')),
                    );
                  }
                } catch (e, stackTrace) {
                  print("Error capturing or sharing screenshot: $e");
                  print("Stack trace: $stackTrace");
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              icon: Icon(Icons.share, color: Colors.grey[600]),
            ),
            SizedBox(width: 16),
          ],
        ),
        body: Screenshot(
          controller: screenshotController,
          child: Container(
            color: Colors.white,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 10.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16),
                    _buildDetailsSection('Order details', [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildDetailColumn(
                                  'Order Code',
                                  '${widget.order!.code.toString()}',
                                ),
                                _buildDetailColumn(
                                  'Order ID',
                                  '#${widget.order!.id.toString()}',
                                ),
                                _buildDetailColumn(
                                  'Created at',
                                  '${widget.order!.createdAt.day}-${widget.order!.createdAt.month}-${widget.order!.createdAt.year}  ${widget.order!.createdAt.hour}:${widget.order!.createdAt.minute} ${DateFormat('a').format(widget.order!.createdAt)}',
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildDetailColumn(
                                  'Total Amount',
                                  widget.order!.invoiceTotal == 0 ||
                                          widget.order!.invoiceTotal
                                                  .toStringAsFixed(2) ==
                                              '0'
                                      ? '\est ₹${widget.order!.grandTotal.toStringAsFixed(2)}'
                                      : "\₹${widget.order!.invoiceTotal.toStringAsFixed(2)}",
                                ),
                                _buildDetailColumn(
                                  'Payment',
                                  '${widget.order!.paymentStatus == PaymentStatus.PAID ? "Paid" : "Unpaid"}',
                                  color:
                                      widget.order!.paymentStatus ==
                                          PaymentStatus.PAID
                                      ? Colors.green
                                      : Colors.red,
                                ),
                                _buildDetailColumn(
                                  'Payment Method',
                                  '${widget.order!.paymentDetails}',
                                  color: Colors.blueGrey,
                                ),
                                _buildDetailColumn(
                                  'Status',
                                  '${widget.order!.deliveryStatus == DeliveryStatus.DELIVERED
                                      ? "Delivered"
                                      : widget.order!.deliveryStatus == DeliveryStatus.CANCELLED
                                      ? "Cancelled"
                                      : widget.order!.deliveryStatus == DeliveryStatus.RETURNED
                                      ? "Returned"
                                      : "Not Delivered"}',
                                  color:
                                      widget.order!.deliveryStatus ==
                                          DeliveryStatus.DELIVERED
                                      ? Colors.green
                                      : Colors.redAccent,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ]),

                    SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCustomerDetail(
                              'Name:',
                              '${widget.order!.shippingAddress.name}',
                            ),
                            _buildCustomerDetail(
                              'Email:',
                              '${widget.order!.shippingAddress.email ?? "N/A"}',
                            ),
                            _buildCustomerDetail(
                              'Phone:',
                              '${widget.order!.shippingAddress.phone}',
                            ),
                          ],
                        ),

                        SizedBox(width: 16),

                        Expanded(
                          child: _buildCustomerDetail(
                            'Address:',
                            '${widget.order!.shippingAddress.address}, ${widget.order!.shippingAddress.citynew}, ${widget.order!.shippingAddress.state == "19" ? "kerala" : "null"}, ${widget.order!.shippingAddress.country == "101" ? "india" : "null"} - ${widget.order!.shippingAddress.postalCode}',
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 24),
                    _buildDetailsSection('Timeline', [
                      _buildTimelineItem(
                        'Order Delivered',
                        widget.order!.deliveryStatus == DeliveryStatus.DELIVERED
                            ? Colors.green
                            : Colors.grey,
                        '',
                        true,
                      ),
                      _buildTimelineItem(
                        'Order shipped',
                        widget.order!.deliveryStatus ==
                                    DeliveryStatus.OUT_FOR_DELIVERY ||
                                widget.order!.deliveryStatus ==
                                    DeliveryStatus.DELIVERED
                            ? Colors.green
                            : Colors.grey,
                        '',
                        true,
                      ),
                      _buildTimelineItem(
                        'Order picked',
                        widget.order!.deliveryStatus ==
                                    DeliveryStatus.PICKED_UP ||
                                widget.order!.deliveryStatus ==
                                    DeliveryStatus.OUT_FOR_DELIVERY ||
                                widget.order!.deliveryStatus ==
                                    DeliveryStatus.DELIVERED
                            ? Colors.green
                            : Colors.grey,
                        '',
                        true,
                      ),
                      widget.order!.deliveryStatus == DeliveryStatus.RETURNED
                          ? _buildTimelineItem(
                              'Order Returned',
                              widget.order!.deliveryStatus ==
                                      DeliveryStatus.RETURNED
                                  ? Colors.red
                                  : Colors.grey,
                              "",
                              true,
                            )
                          : _buildTimelineItem(
                              'Order initiated',
                              widget.order!.deliveryStatus ==
                                          DeliveryStatus.CONFIRMED ||
                                      widget.order!.deliveryStatus ==
                                          DeliveryStatus.PICKED_UP ||
                                      widget.order!.deliveryStatus ==
                                          DeliveryStatus.OUT_FOR_DELIVERY ||
                                      widget.order!.deliveryStatus ==
                                          DeliveryStatus.DELIVERED
                                  ? Colors.green
                                  : Colors.grey,
                              "",
                              true,
                            ),
                      _buildTimelineItem(
                        'Order placed',
                        Colors.green,
                        '${widget.order?.createdAt.day}-${DateFormat('MMM').format(widget.order!.createdAt)}-${widget.order?.createdAt.year}',
                        false,
                      ),
                    ]),

                    SizedBox(height: 34),
                    _buildDetailsSection('Payment Details', [
                      _buildPaymentDetail(
                        'Subtotal:',
                        '\₹${widget.order!.grandTotal + widget.order!.couponDiscount}',
                      ),
                      _buildPaymentDetail(
                        'Discount:',
                        '\₹${widget.order!.couponDiscount.toDouble()}',
                      ),
                      _buildPaymentDetail('Shipping cost:', '\₹0.0'),
                      _buildPaymentDetail(
                        'Tax:',
                        '\₹${(widget.order!.grandTotal - (widget.order!.grandTotal - (18 / 100 * widget.order!.grandTotal))).toStringAsFixed(2)}',
                      ),
                      Divider(),
                      _buildPaymentDetail(
                        'Total:',
                        '\₹${widget.order!.grandTotal.toDouble()}',
                        isBold: true,
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        ...children,
      ],
    );
  }

  Widget _buildDetailColumn(String title, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        Text(
          value,
          style: TextStyle(color: color ?? Colors.black, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildCustomerDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(value, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    Color iconcolor,
    String date,
    bool trackbar,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle, color: iconcolor, size: 25),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(color: Colors.black, fontSize: 14),
                    ),
                    Text(
                      date,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          trackbar == true
              ? Container(
                  margin: const EdgeInsets.only(left: 10),
                  height: 30,
                  width: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(6),
                  ),
                )
              : Container(),
        ],
      ),
    );
  }

  Widget _buildPaymentDetail(
    String title,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
