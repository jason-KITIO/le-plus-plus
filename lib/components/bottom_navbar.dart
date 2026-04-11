import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/shop/shop_screen.dart';
import '../screens/friends/friends_screen.dart';

class BottomNavbar extends StatelessWidget {
  final int currentIndex;

  const BottomNavbar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(context, Icons.style, "LOBBY", currentIndex == 0, 0),
          _buildNavItem(context, Icons.shopping_bag, "BOUTIQUE", currentIndex == 1, 1),
          _buildNavItem(context, Icons.people, "AMIS", currentIndex == 2, 2),
          _buildNavItem(context, Icons.account_circle, "PROFIL", currentIndex == 3, 3),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, bool isActive, int index) {
    return GestureDetector(
      onTap: () {
        if (isActive) return;
        
        Widget nextScreen;
        if (index == 0) {
          nextScreen = const HomeScreen();
        } else if (index == 1) {
          nextScreen = const ShopScreen();
        } else if (index == 2) {
          nextScreen = const FriendsScreen();
        } else if (index == 3) {
          nextScreen = const ProfileScreen();
        } else {
          return;
        }

        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation1, animation2) => nextScreen,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? const Color(0xFFC5A358) : Colors.white38),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFFC5A358) : Colors.white38,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
