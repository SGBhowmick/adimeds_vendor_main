import 'package:adimeds_vendor_main/newactiveorder.dart';
import 'package:adimeds_vendor_main/bar.dart';
import 'package:adimeds_vendor_main/home.dart';
import 'package:adimeds_vendor_main/neworderlist.dart';
import 'package:flutter/material.dart';

class MyDelivery2 extends StatefulWidget {
  const MyDelivery2({Key? key}) : super(key: key);

  @override
  State<MyDelivery2> createState() => _MyDelivery2State();
}

class _MyDelivery2State extends State<MyDelivery2> {
  int selectedIndex = 0;

  void selectIndex(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  Widget getBody() {
    switch (selectedIndex) {
      case 0:
        return OrderListPage();
      case 1:
        return ActiveOrderListPage();

      default:
        return OrderListPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        title: Text('Orders'),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildTab(0, 'New Order'),
                SizedBox(width: 15),
                buildTab(1, 'Active'),
              ],
            ),
          ),
          Expanded(child: getBody()),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: 1,
        onTap: (int index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
          }
        },
      ),
    );
  }

  Widget buildTab(int index, String title) {
    return GestureDetector(
      onTap: () {
        selectIndex(index);
      },
      child: Container(
        height: 50,
        width: 155,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: selectedIndex == index ? Colors.orange : Colors.white,
          border: selectedIndex != index
              ? Border.all(color: Colors.grey)
              : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selectedIndex == index ? Colors.white : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
