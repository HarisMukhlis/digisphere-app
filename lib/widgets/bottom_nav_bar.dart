import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // Untuk ikon FontAwesome

class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final int cartItemCount;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.cartItemCount,
  });

  @override
  Widget build(BuildContext context) {
    // Warna dari HTML: text-blue-500 (#0071e3), text-gray-500 (#6B7280)
    const Color activeColor = Color(0xFF0071E3);
    const Color inactiveColor = Color(0xFF6B7280);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 0.5)), // border-gray-200
        boxShadow: [
          BoxShadow( // Mirip shadow-top
            color: Color.fromRGBO(0, 0, 0, 0.05),
            offset: Offset(0, -4),
            blurRadius: 10,
            spreadRadius: -1,
          )
        ],
      ),
      child: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.house, size: 20), // fas fa-home
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.magnifyingGlass, size: 20), // fas fa-search
            label: 'Browse',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none, // Agar badge bisa keluar dari batas ikon
              children: <Widget>[
                const Icon(FontAwesomeIcons.cartShopping, size: 20), // fas fa-shopping-cart
                if (cartItemCount > 0)
                  Positioned(
                    right: -8,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$cartItemCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.user, size: 20), // fas fa-user
            label: 'Profile',
          ),
        ],
        currentIndex: selectedIndex,
        selectedItemColor: activeColor,
        unselectedItemColor: inactiveColor,
        onTap: onItemTapped,
        type: BottomNavigationBarType.fixed, // Agar semua label terlihat
        backgroundColor: Colors.transparent, // Warna background diatur oleh Container
        elevation: 0, // Elevation diatur oleh Container
        selectedFontSize: 10, // text-xs
        unselectedFontSize: 10, // text-xs
        showUnselectedLabels: true,
      ),
    );
  }
}
