import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:vendor_store/views/screens/nav_screens/earning_screen.dart';
import 'package:vendor_store/views/screens/nav_screens/edit_screen.dart';
import 'package:vendor_store/views/screens/nav_screens/order_screen.dart';
import 'package:vendor_store/views/screens/nav_screens/upload_screen.dart';
import 'package:vendor_store/views/screens/nav_screens/vendor_profile_screen.dart';

class MainVendorScreen extends StatefulWidget {
  const MainVendorScreen({super.key});

  @override
  State<MainVendorScreen> createState() => _MainVendorScreenState();
}

class _MainVendorScreenState extends State<MainVendorScreen> {
  int _indexPage = 0;

  List<Widget> _pages = [
    EarningScreen(),
    UploadScreen(),
    EditScreen(),
    OrderScreen(),
    VendorProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _indexPage,
        onTap: (value) {
          setState(() {
            _indexPage = value;
          });
        },
        unselectedItemColor: Colors.grey,
        selectedItemColor: Colors.purple,
        items: [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.money_dollar),
            label: "Earnings",
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.upload_circle),
            label: "Upload",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.edit), label: "Edit"),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.shopping_cart),
            label: "Orders",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: "Logout"),
        ],
      ),

      body: _pages[_indexPage],
    );
  }
}
