import 'dart:convert';
import 'package:adimeds_vendor_main/productlistshoppage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'shop_model.dart';

// NOTE: Add 'url_launcher: ^6.3.0' to your pubspec.yaml for call/email actions to work

class ShopListingPage extends StatefulWidget {
  const ShopListingPage({super.key});

  @override
  State<ShopListingPage> createState() => _ShopListingPageState();
}

class _ShopListingPageState extends State<ShopListingPage> {
  final TextEditingController _searchController = TextEditingController();
  List<ShopModel> _allShops = [];
  List<ShopModel> _filteredShops = [];

  bool _isLoading = true;
  String? _errorMessage;

  bool _isFilterExpanded = false;
  final Set<String> _selectedPincodes = {};
  List<String> _availablePincodes = [];

  @override
  void initState() {
    super.initState();
    _fetchShops();
  }

  Future<void> _fetchShops() async {
    try {
      final url = Uri.parse(
        'https://api.medisoft.in/adhapi/shops/getshopslist',
      );

      final request = http.Request('GET', url);
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        "username": "medisoftapiuser",
        "password": "xUs8\$p-#!N",
      });

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final shops = ShopModel.fromJsonList(data);

        setState(() {
          _allShops = shops;
          _filteredShops = shops;
          _availablePincodes =
              shops
                  .map((e) => e.pincode ?? '')
                  .where((s) => s.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort();
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load shops: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _runFilter() {
    setState(() {
      final query = _searchController.text.toLowerCase();

      _filteredShops = _allShops.where((shop) {
        final searchableText = [
          shop.name,
          shop.address1,
          shop.address2,
          shop.address3,
          shop.pincode,
        ].where((s) => s != null).join(" ").toLowerCase();

        final matchesSearch = searchableText.contains(query);

        final matchesFilter =
            _selectedPincodes.isEmpty ||
            _selectedPincodes.contains(shop.pincode);

        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  void _togglePincode(String pincode) {
    setState(() {
      if (_selectedPincodes.contains(pincode)) {
        _selectedPincodes.remove(pincode);
      } else {
        _selectedPincodes.add(pincode);
      }
      _runFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          "Stock Management",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.withOpacity(0.1), height: 1),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => _runFilter(),
                    decoration: InputDecoration(
                      hintText: 'Search Name, Address, City...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),

                InkWell(
                  onTap: () {
                    setState(() {
                      _isFilterExpanded = !_isFilterExpanded;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 20,
                          color: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Filter by Area Pincode",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        if (_selectedPincodes.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${_selectedPincodes.length}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        const Spacer(),
                        AnimatedRotation(
                          turns: _isFilterExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                AnimatedCrossFade(
                  firstChild: Container(height: 0),
                  secondChild: Container(
                    width: double.infinity,
                    color: const Color(0xFFFAFAFA),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _availablePincodes.map((pin) {
                            final isSelected = _selectedPincodes.contains(pin);
                            return FilterChip(
                              label: Text(pin),
                              selected: isSelected,
                              onSelected: (_) => _togglePincode(pin),
                              backgroundColor: Colors.white,
                              selectedColor: theme.colorScheme.primaryContainer,
                              checkmarkColor: theme.colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: isSelected
                                      ? Colors.transparent
                                      : Colors.grey.shade300,
                                ),
                              ),
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : Colors.black87,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            );
                          }).toList(),
                        ),
                        if (_selectedPincodes.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedPincodes.clear();
                                    _runFilter();
                                  });
                                },
                                child: const Text("Clear All"),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  crossFadeState: _isFilterExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                  sizeCurve: Curves.easeInOut,
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : _filteredShops.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredShops.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductListingPage(
                                shopId: _filteredShops[index].shopid ?? "",
                                shopName: _filteredShops[index].name ?? "",
                              ),
                            ),
                          );
                        },
                        child: _ColorfulShopCard(
                          shop: _filteredShops[index],
                          index: index,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.store_mall_directory_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            "No shops found",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _ColorfulShopCard extends StatelessWidget {
  final ShopModel shop;
  final int index;
  const _ColorfulShopCard({required this.shop, required this.index});

  Color _getPastelColor(int index) {
    final colors = [
      const Color(0xFFE3F2FD),
      const Color(0xFFF3E5F5),
      const Color(0xFFE8F5E9),
      const Color(0xFFFFF3E0),
      const Color(0xFFFCE4EC),
    ];
    return colors[index % colors.length];
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri launchUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = _getPastelColor(index);
    final darkerColor = HSLColor.fromColor(
      cardColor,
    ).withLightness(0.4).toColor();

    final fullAddress = [
      shop.address1,
      shop.address2,
      shop.address3,
    ].where((s) => s != null && s.isNotEmpty).join(", ");

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.6),
                  child: Text(
                    (shop.name ?? "S")[0].toUpperCase(),
                    style: TextStyle(
                      color: darkerColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.name ?? "Unnamed Shop",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: darkerColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Shop ID: ${shop.shopid}",
                        style: TextStyle(
                          fontSize: 12,
                          color: darkerColor.withOpacity(0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (fullAddress.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: darkerColor.withOpacity(0.6),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "$fullAddress${shop.pincode != null ? " - ${shop.pincode}" : ""}",
                        style: TextStyle(
                          fontSize: 13,
                          color: darkerColor.withOpacity(0.8),
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            if (shop.phone != null || shop.email != null) ...[
              Divider(color: darkerColor.withOpacity(0.1)),
              const SizedBox(height: 8),

              if (shop.phone != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.phone,
                        size: 16,
                        color: darkerColor.withOpacity(0.7),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        shop.phone!,
                        style: TextStyle(
                          color: darkerColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          onPressed: () => _makePhoneCall(shop.phone!),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: darkerColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text("Call"),
                        ),
                      ),
                    ],
                  ),
                ),

              if (shop.email != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.email,
                        size: 16,
                        color: darkerColor.withOpacity(0.7),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          shop.email!,
                          style: TextStyle(
                            color: darkerColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          onPressed: () => _sendEmail(shop.email!),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: darkerColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text("Email"),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
