import 'package:adimeds_vendor_main/newactiveorder.dart'; // Make sure this path is correct
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// (Paste the DashboardData class from above here if you want it in the same file)
class DashboardData {
  final int pendingCount;
  final int deliveredCount;
  final double totalCollectedEarnings;
  final int totalOrdersCount;

  DashboardData({
    this.pendingCount = 0,
    this.deliveredCount = 0,
    this.totalCollectedEarnings = 0.0,
    this.totalOrdersCount = 0,
  });
}

class DashboardDataProvider extends StatefulWidget {
  final Widget Function(
    BuildContext context,
    bool isLoading,
    String errorMessage,
    DashboardData data,
  )
  builder;

  const DashboardDataProvider({Key? key, required this.builder})
    : super(key: key);

  @override
  _DashboardDataProviderState createState() => _DashboardDataProviderState();
}

class _DashboardDataProviderState extends State<DashboardDataProvider> {
  bool _isLoading = true;
  String _errorMessage = '';
  DashboardData _data = DashboardData();

  @override
  void initState() {
    super.initState();
    _fetchDashboardCounts();
  }

  Future<void> _fetchDashboardCounts() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');

    if (userId == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error: User is not logged in.';
      });
      return; // Stop execution
    }

    try {
      final url = Uri.parse('https://adhimeds.in/api/v2/vendororderlist');
      final requestBody = {'vendorid': userId.toString()};

      final response = await http.post(url, body: requestBody);

      if (response.statusCode == 200) {
        final newActiveOrderList = newactiveorderlistFromJson(response.body);

        // Calculate all values locally
        final int pendingDeliveryCount = newActiveOrderList.data
            .where((order) => order.deliveryStatus == DeliveryStatus.PENDING)
            .length;

        final int deliveredCount = newActiveOrderList.data
            .where((order) => order.deliveryStatus == DeliveryStatus.DELIVERED)
            .length;

        final double totalCollectedEarnings = newActiveOrderList.data
            .where((order) => order.deliveryStatus == DeliveryStatus.DELIVERED)
            .map((order) => order.invoiceTotal)
            .fold(0.0, (sum, amount) => sum + amount);

        final int totalOrdersCount = newActiveOrderList.data.length;

        // FIX: Update state ONCE with the new data object
        setState(() {
          _data = DashboardData(
            pendingCount: pendingDeliveryCount,
            deliveredCount: deliveredCount,
            totalCollectedEarnings: totalCollectedEarnings,
            totalOrdersCount: totalOrdersCount,
          );
          _isLoading = false;
          _errorMessage = '';
        });
      } else {
        setState(() {
          _errorMessage = 'Request failed with status: ${response.statusCode}.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred during data processing: $e';
        print("error: $e");
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Call the builder function and pass the current state to it.
    // The parent widget will now decide what UI to show.
    return widget.builder(context, _isLoading, _errorMessage, _data);
  }
}
