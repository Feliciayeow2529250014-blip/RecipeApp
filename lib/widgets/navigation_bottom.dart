import 'package:flutter/material.dart';

class NavigationBottom extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const NavigationBottom({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE5E6E1), width: 1),
        ),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2F523B),
              );
            }
            return TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF757774),
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onTap,
          backgroundColor: Color(0xFFF9F9F6),
          indicatorColor: Color(0xFFE2ECE4),
          surfaceTintColor: Colors.transparent,
          height: 75,
          destinations: [
            // Menu: Pantry
            NavigationDestination(
              icon: Icon(
                Icons.inventory_2_outlined, 
                color: Color(0xFF757774)
              ),
              selectedIcon: Icon(
                Icons.inventory_2, 
                color: Color(0xFF2F523B)
              ),
              label: 'Pantry',
            ),

            // Menu: Home
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined, 
                color: Color(0xFF757774)
              ),
              selectedIcon: Icon(
                Icons.home, color: 
                Color(0xFF2F523B)
              ),
              label: 'Home',
            ),

            // Menu: Create Recipes
            NavigationDestination(
              icon: Icon(
                Icons.edit_outlined, 
                color: Color(0xFF757774)
              ),
              selectedIcon: Icon(
                Icons.edit, color: 
                Color(0xFF2F523B)
              ),
              label: 'Create Recipes',
            ),

            // Menu: Profile
            NavigationDestination(
              icon: Icon(
                Icons.account_circle_outlined, 
                color: Color(0xFF757774)
              ),
              selectedIcon: Icon(
                Icons.account_circle, 
                color: Color(0xFF2F523B)
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}