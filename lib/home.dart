import 'package:adimeds_vendor_main/bar.dart';
import 'package:adimeds_vendor_main/dashboarddata.dart';
import 'package:adimeds_vendor_main/login.dart';
import 'package:adimeds_vendor_main/mydelivery2.dart';
import 'package:adimeds_vendor_main/neworderlist.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late SharedPreferences _prefs;
  String _userName = 'Guest';
  int _userId = 0;
  String _userEmail = '';
  String avatarprofileimage = '';
  List<dynamic> orders = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchOrders();
  }

  Future<void> _loadUserData() async {
    _prefs = await SharedPreferences.getInstance();

    // Check FCM Token
    try {
      String? fcmtoken = await FirebaseMessaging.instance.getToken();
      debugPrint('FCM Token: $fcmtoken');
    } catch (e) {
      debugPrint("FCM Error: $e");
    }

    if (mounted) {
      setState(() {
        _userId = _prefs.getInt('userId') ?? 0;
        _userName = _prefs.getString('userName') ?? 'Vendor';
        _userEmail = _prefs.getString('userEmail') ?? '';
        avatarprofileimage = _prefs.getString('avatarImage') ?? '';
      });
    }
  }

  Future<void> _fetchOrders() async {
    try {
      OrderListApi orderListApi = await fetchOrders();
      if (mounted) {
        setState(() {
          orders = orderListApi.data.reversed.toList();
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Failed to load orders';
          isLoading = false;
        });
      }
    }
  }

  void _logOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text("Logout"),
          content: const Text("Are you sure you want to log out?"),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                "CANCEL",
                style: TextStyle(color: Colors.black),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _performLogout(context);
              },
              child: const Text("LOGOUT", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performLogout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop:
          false, // Set to false to handle back press manually if needed, or true to allow
      onPopInvoked: (didPop) async {
        if (didPop) return;
        // Optional: Show exit dialog or minimize app logic here
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          surfaceTintColor: Colors.white,
          title: const Text('Dashboard', style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        drawer: _buildDrawer(context),
        body: Column(
          children: [
            // 1. Dashboard Grid Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              width: double.infinity,
              child: DashboardDataProvider(
                builder: (context, isLoading, errorMessage, data) {
                  if (isLoading) {
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (errorMessage.isNotEmpty) {
                    return SizedBox(
                      height: 100,
                      child: Center(child: Text(errorMessage)),
                    );
                  }
                  return _buildDashboardGrid(context, data);
                },
              ),
            ),

            // 2. New Orders Header
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                children: [
                  Text(
                    "New Orders",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // 3. Orders List
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : orders.isEmpty
                  ? const Center(child: Text("No new orders"))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return OrderCard(
                          onOrderProcessed: (orderId) => _fetchOrders(),
                          order: order,
                        );
                      },
                    ),
            ),
          ],
        ),
        bottomNavigationBar: CustomBottomNavigationBar(
          currentIndex: 0,
          onTap: (int index) {
            if (index == 1) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const MyDelivery2()),
              );
            }
          },
        ),
      ),
    );
  }

  // --- Fixed Drawer Logic ---

  Widget _buildDrawer(BuildContext context) {
    final bool isAdmin = _userId == 99;

    return NavigationDrawer(
      selectedIndex: 0,
      backgroundColor: Colors.white,
      onDestinationSelected: (index) {
        // Logic to close drawer first usually provides better UX
        Navigator.pop(context);

        // Map indices to actions based on visibility
        // Visual Order:
        // 0: Dashboard
        // 1: Orders
        // 2: Stock (ONLY IF ADMIN) OR Settings (IF NOT ADMIN)
        // 3: Settings (IF ADMIN) OR Logout (IF NOT ADMIN)
        // 4: Logout (IF ADMIN)

        if (index == 0) {
          // Already on Dashboard, do nothing
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MyDelivery2()),
          );
        } else if (isAdmin) {
          // ADMIN LOGIC
          if (index == 2) {
            Navigator.pushNamed(context, '/shopmanagement');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/settings');
          } else if (index == 4) {
            _logOut(context);
          }
        } else {
          // NORMAL USER LOGIC (Indices shifted up because Stock is missing)
          if (index == 2) {
            Navigator.pushNamed(context, '/settings');
          } else if (index == 3) {
            _logOut(context);
          }
        }
      },
      children: [
        // Drawer Header
        Container(
          height: 180,
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.green.shade800, width: 2),
                ),
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.grey[200],
                  // FIXED: Stable image loading with error handling
                  backgroundImage:
                      (avatarprofileimage.isNotEmpty &&
                          avatarprofileimage.startsWith('http'))
                      ? NetworkImage(avatarprofileimage)
                      : const AssetImage('images/dashboard.png')
                            as ImageProvider,
                  onBackgroundImageError: (_, __) {
                    // Fails silently to placeholder if network fails
                  },
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _userName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                _userEmail,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black.withOpacity(0.7),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        // DESTINATIONS
        // Index 0
        const NavigationDrawerDestination(
          icon: ImageIcon(
            AssetImage('images/dashboard.png'),
            color: Colors.grey,
          ),
          selectedIcon: ImageIcon(
            AssetImage('images/dashboard.png'),
            color: Colors.green,
          ),
          label: Text('Dashboard'),
        ),

        // Index 1
        const NavigationDrawerDestination(
          icon: ImageIcon(
            AssetImage('images/completed.webp'),
            color: Colors.grey,
          ),
          selectedIcon: ImageIcon(
            AssetImage('images/completed.webp'),
            color: Colors.green,
          ),
          label: Text('Orders'),
        ),

        // Index 2 (Conditional)
        if (isAdmin)
          const NavigationDrawerDestination(
            icon: ImageIcon(AssetImage('images/stock.png'), color: Colors.grey),
            selectedIcon: ImageIcon(
              AssetImage('images/stock.png'),
              color: Colors.green,
            ),
            label: Text('Stock Management'),
          ),

        // Index 3 (or 2)
        const NavigationDrawerDestination(
          icon: ImageIcon(
            AssetImage('images/settings.png'),
            color: Colors.grey,
          ),
          selectedIcon: ImageIcon(
            AssetImage('images/settings.png'),
            color: Colors.green,
          ),
          label: Text('Settings'),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Divider(),
        ),

        // Index 4 (or 3)
        const NavigationDrawerDestination(
          icon: ImageIcon(AssetImage('images/logout.webp'), color: Colors.red),
          label: Text('Log Out', style: TextStyle(color: Colors.red)),
          selectedIcon: ImageIcon(
            AssetImage('images/logout.webp'),
            color: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardGrid(BuildContext context, DashboardData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 21.0),
      child: Column(
        children: [
          Row(
            children: [
              _buildStatCard(
                context: context,
                color: Colors.green,
                iconPath: 'images/truck.webp',
                title: 'Completed',
                value: '${data.deliveredCount}',
              ),
              const SizedBox(width: 15),
              _buildStatCard(
                context: context,
                color: Colors.pink,
                iconPath: 'images/time.webp',
                title: 'Pending',
                value: '${data.pendingCount}',
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _buildStatCard(
                context: context,
                color: Colors.orange,
                iconPath: 'images/truck.webp',
                title: 'Total Orders',
                value: '${data.totalOrdersCount}',
              ),
              const SizedBox(width: 15),
              _buildStatCard(
                context: context,
                color: Colors.blue,
                iconPath: 'images/ro.webp',
                title: 'Earnings',
                value: '₹${data.totalCollectedEarnings.toStringAsFixed(2)}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required Color color,
    required String iconPath,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 40,
              width: 40,
              child: Image.asset(iconPath, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(color: Colors.black, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
