import 'package:flutter/material.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/cart_item.dart';
import 'package:mobile/screens/cart_page.dart';
import 'package:mobile/screens/wallet_page.dart';
import 'package:mobile/services/order_service.dart';
import 'package:mobile/services/book_service.dart';
import 'package:mobile/theme/app_background.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/app_card.dart';
import 'package:mobile/widgets/primary_button.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Damascus University Library',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      builder: (context, child) => AppBackground(child: child!),
      home: const _CartPreview(),
    );
  }
}

class _CartPreview extends StatefulWidget {
  const _CartPreview();

  @override
  State<_CartPreview> createState() => _CartPreviewState();
}

class _CartPreviewState extends State<_CartPreview> {
  final _orderService = OrderService();

  Future<void> _openWallet() async {
    final userId = await _orderService.resolveUserId(null);
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => WalletPage(service: _orderService, userId: userId),
      ),
    );
  }

  late final Future<List<Book>> _books = BookService().fetchBooks();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Book>>(
      future: _books,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Text('${snapshot.error}')));
        }

        final books = snapshot.data;
        if (books == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final available = books.where((book) => book.quantity > 0);
        return CartPage(
          orderService: _orderService,
          onOpenWallet: _openWallet,
          items: [
            if (available.isNotEmpty)
              CartItem(book: available.first, quantity: 1),
          ],
        );
      },
    );
  }
}

class LibraryPreviewPage extends StatelessWidget {
  const LibraryPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AppCard(
              title: 'Damascus University Library',
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Welcome to the library',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'This is a preview of the shared card and button widgets.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.lightText),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Enter Library',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('PrimaryButton works!')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
