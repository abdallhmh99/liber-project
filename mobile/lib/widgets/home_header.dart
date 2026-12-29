import 'package:mobile/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:mobile/screens/borrow_cart_page.dart';
import 'package:mobile/screens/login_page.dart';
import 'package:mobile/theme/app_theme.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Image.asset('lib/assets/images/logo.png', width: 80),
                const SizedBox(width: 12),
                const Column(
                  children: [
                    Text(
                      'DAMASCUS\nUNIVERSITY',
                      style: TextStyle(color: AppColors.gold, fontSize: 22),
                    ),
                    Text(
                      '✦──✦ LIBRARY ✦──✦',
                      style: TextStyle(color: AppColors.gold, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Borrow Cart',
          icon: const Icon(
            Icons.shopping_bag_outlined,
            color: AppColors.goldLight,
            size: 28,
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BorrowCartPage()),
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'Account',
          position: PopupMenuPosition.under,
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.goldDark),
          ),
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: AppColors.goldLight),
                  SizedBox(width: 12),
                  Text('Logout', style: TextStyle(color: AppColors.lightText)),
                ],
              ),
            ),
          ],
          onSelected: (_) {
            AuthService.shared.logout();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (_) => false,
            );
          },
          child: Image.asset(
            'lib/assets/images/user.png',
            width: 54,
            height: 54,
          ),
        ),
      ],
    );
  }
}
