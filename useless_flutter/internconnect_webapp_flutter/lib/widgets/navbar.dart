import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Navbar extends StatelessWidget implements PreferredSizeWidget {
  final String currentPage; // To highlight active page
  const Navbar({super.key, required this.currentPage});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primaryBlue,
      elevation: 3,
      title: const Text(
        'InternConnect',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: Colors.white,
        ),
      ),
      actions: [
        _navButton(context, 'Home', '/', currentPage),
        _navButton(context, 'About', '/about', currentPage),
        _navButton(context, 'Features', '/features', currentPage),
        _navButton(context, 'Contact', '/contact', currentPage),
        _navButton(context, 'Login', '/login', currentPage),
        _navButton(context, 'Register', '/register', currentPage),
        const SizedBox(width: 15),
      ],
    );
  }

  Widget _navButton(BuildContext context, String label, String route, String active) {
    final bool isActive = label == active;

    return TextButton(
      onPressed: () {
        // FIX: Use pushReplacementNamed to avoid stacking pages
        if (ModalRoute.of(context)?.settings.name != route) {
          Navigator.pushReplacementNamed(context, route);
        }
      },
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? AppColors.accentOrange : Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
