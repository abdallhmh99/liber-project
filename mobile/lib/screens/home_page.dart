import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/app_card.dart';
import 'package:mobile/theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'lib/assets/images/logo.png',
                    width: 80,
                    height: 80,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'DAMASCUS\nUNIVERSITY',
                        style: TextStyle(color: AppColors.gold, fontSize: 22),
                      ),
                      const Text(
                        '✦──✦ LIBRARY ✦──✦',
                        style: TextStyle(color: AppColors.gold, fontSize: 12),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Image.asset(
                    'lib/assets/images/user.png',
                    width: 60,
                    height: 60,
                  ),
                ],
              ),
              const SizedBox(height: 90),
              TextField(
                decoration: InputDecoration(
                  hintText: 'search for a book or category',
                  hintStyle: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 20,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.ink,
                    size: 35,
                  ),
                  filled: true,
                  fillColor: AppColors.parchment,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(
                      color: AppColors.gold,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.gold, width: 2.5),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(child: Image.asset('lib/assets/images/window.png')),
                  Expanded(child: Image.asset('lib/assets/images/window.png')),
                  Expanded(child: Image.asset('lib/assets/images/window.png')),
                  Expanded(child: Image.asset('lib/assets/images/window.png')),
                ],
              ),
              const SizedBox(height: 30),
              Container(
                alignment: Alignment.center,
                width: 200,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.parchment,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Featured Books',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Image.asset('lib/assets/images/window_book.png'),
                  ),
                  Expanded(
                    child: Image.asset('lib/assets/images/window_book.png'),
                  ),
                  Expanded(
                    child: Image.asset('lib/assets/images/window_book.png'),
                  ),
                  Expanded(
                    child: Image.asset('lib/assets/images/window_book.png'),
                  ),
                ],
              ),
              Container(
                alignment: Alignment.center,
                width: 200,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.parchment,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'My Requests',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
