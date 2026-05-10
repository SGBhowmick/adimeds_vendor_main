import 'dart:convert';
import 'package:adimeds_vendor_main/productsopmodel.dart';
import 'package:adimeds_vendor_main/shopproductdetail.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductListingPage extends StatefulWidget {
  final String shopId;
  final String shopName;

  const ProductListingPage({
    super.key,
    required this.shopId,
    required this.shopName,
  });

  @override
  State<ProductListingPage> createState() => _ProductListingPageState();
}

enum SortType { name, priceHigh, priceLow, stockLow }

class _ProductListingPageState extends State<ProductListingPage> {
  List<ShopItemModel> _allItems = [];
  List<ShopItemModel> _filteredItems = [];
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  bool _isFilterExpanded = false;
  SortType _currentSort = SortType.name;
  bool _showOnlyLowStock = false;

  @override
  void initState() {
    super.initState();
    _fetchStock();
  }

  Future<void> _fetchStock() async {
    try {
      final url = Uri.parse(
        'https://api.medisoft.in/adhapi/stock/getstockdetails',
      );
      final request = http.Request('GET', url);
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        "username": "medisoftapiuser",
        "password": "xUs8\$p-#!N",
        "id": widget.shopId,
      });

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final items = ShopItemModel.fromJsonList(data);
        if (mounted) {
          setState(() {
            _allItems = items;
            _isLoading = false;
          });
          _applyFilters();
        }
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      if (mounted)
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
    }
  }

  void _applyFilters() {
    setState(() {
      final query = _searchController.text.toLowerCase();
      var temp = _allItems.where((item) {
        final matchesSearch =
            (item.productname ?? '').toLowerCase().contains(query) ||
            (item.manufacturer ?? '').toLowerCase().contains(query);
        final matchesStock = !_showOnlyLowStock || (item.stockAsInt < 5);
        return matchesSearch && matchesStock;
      }).toList();

      temp.sort((a, b) {
        switch (_currentSort) {
          case SortType.name:
            return (a.productname ?? '').compareTo(b.productname ?? '');
          case SortType.priceHigh:
            return b.mrpAsDouble.compareTo(a.mrpAsDouble);
          case SortType.priceLow:
            return a.mrpAsDouble.compareTo(b.mrpAsDouble);
          case SortType.stockLow:
            return a.stockAsInt.compareTo(b.stockAsInt);
        }
      });
      _filteredItems = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Light Grey Background for contrast
    const bgColor = Color(0xFFECEFF1);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.shopName,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              "Inventory List",
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: Icon(
              _isFilterExpanded ? Icons.filter_list_off : Icons.filter_list,
            ),
            onPressed: () =>
                setState(() => _isFilterExpanded = !_isFilterExpanded),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- HEADER & SEARCH ---
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => _applyFilters(),
                  decoration: InputDecoration(
                    hintText: 'Search Batch, Name, Brand...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),

                // --- COLLAPSIBLE FILTERS ---
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: _isFilterExpanded ? 60 : 0,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        _buildFilterChip("Stock Warning", SortType.stockLow),
                        const SizedBox(width: 8),
                        _buildFilterChip("Price High", SortType.priceHigh),
                        const SizedBox(width: 8),
                        _buildFilterChip("Price Low", SortType.priceLow),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text("Critical Only"),
                          selected: _showOnlyLowStock,
                          onSelected: (val) {
                            setState(() => _showOnlyLowStock = val);
                            _applyFilters();
                          },
                          checkmarkColor: Colors.white,
                          selectedColor: Colors.red[400],
                          labelStyle: TextStyle(
                            color: _showOnlyLowStock
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- PRODUCT LIST ---
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      return _InventoryCard(item: _filteredItems[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, SortType type) {
    final isSelected = _currentSort == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _currentSort = type;
          _applyFilters();
        });
      },
      selectedColor: Colors.blue[100],
      labelStyle: TextStyle(
        color: isSelected ? Colors.blue[900] : Colors.black87,
      ),
    );
  }
}

// --- THE NEW CARD DESIGN ---
class _InventoryCard extends StatelessWidget {
  final ShopItemModel item;
  const _InventoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final stock = item.stockAsInt;
    final isLow = stock < 5;
    final isEmpty = stock == 0;

    // Status Colors
    Color statusColor = const Color(0xFF43A047); // Green
    if (isEmpty)
      statusColor = const Color(0xFFD32F2F); // Red
    else if (isLow)
      statusColor = const Color(0xFFF57C00); // Orange

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias, // Ensures the strip stays within bounds
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProductDetailPage(item: item)),
          );
        },
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. LEFT STATUS STRIP
              Container(width: 6, color: statusColor),

              // 2. MAIN CONTENT AREA
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Name & Price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productname ?? "Unknown",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF263238),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.manufacturer?.toUpperCase() ?? "",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF78909C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "₹${item.mrp}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Color(0xFF37474F),
                                ),
                              ),
                              Text(
                                "MRP",
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Middle: Stock Info
                      Row(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 16,
                            color: statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isEmpty ? "Out of Stock" : "$stock in stock",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Footer: Technical Data Box
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5), // Light Grey Box
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildTechData("Batch", item.batch ?? "-"),
                            Container(
                              width: 1,
                              height: 20,
                              color: Colors.grey[300],
                            ), // Vertical Divider
                            _buildTechData("Pack", item.pack ?? "1"),
                            Container(
                              width: 1,
                              height: 20,
                              color: Colors.grey[300],
                            ), // Vertical Divider
                            _buildTechData(
                              "Exp",
                              item.expiry?.split(' ').first ?? "-",
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTechData(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 9,
            color: Colors.grey[500],
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
