import 'package:flutter/material.dart';
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/services/book_service.dart';
import 'package:mobile/services/local_json.dart';
import 'package:mobile/services/order_service.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/widgets/my_requests_section.dart';
import 'package:mobile/widgets/vintage_search_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BookService bookService = BookService();
  final OrderService _orderService = OrderService();
  late Future<List<Book>> books;
  late Future<List<Book>> featuredBooks;
  @override
  void initState() {
    super.initState();
    featuredBooks = bookService.fetchFeaturedBooks();

    books = bookService.fetchBooks();
  }

  Future<List<BorrowOrder>> _loadMyRequests() async {
    // The local preview uses the fixture user until login is wired to HomePage.
    if (ApiConfig.isApiEnabled) {
      throw UnsupportedError('The requests API is not connected yet.');
    }
    final user = await LocalJson.readObject(ApiConfig.users);
    return _orderService.fetchMyOrders(user['id'] as int);
  }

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
              VintageSearchBar(
                hintText: 'search for a book or category',
                onChanged: (query) {
                  debugPrint(query);
                },
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset('lib/assets/images/window.png'),
                            Transform.translate(
                              offset: Offset(0, constraints.maxWidth * -0.045),
                              child: Image.asset(
                                'lib/assets/images/Adventure.png',
                                width: constraints.maxWidth * 0.625,
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: constraints.maxWidth * 0.12,
                              child: Text(
                                'Adventure',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontSize: constraints.maxWidth * 0.125,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset('lib/assets/images/window.png'),
                            Transform.translate(
                              offset: Offset(0, constraints.maxWidth * -0.045),
                              child: Image.asset(
                                'lib/assets/images/Fantasy.png',
                                width: constraints.maxWidth * 0.625,
                              ),
                            ),

                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: constraints.maxWidth * 0.12,
                              child: Text(
                                'Fantasy',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontSize: constraints.maxWidth * 0.125,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset('lib/assets/images/window.png'),
                            Transform.translate(
                              offset: Offset(0, constraints.maxWidth * -0.045),
                              child: Image.asset(
                                'lib/assets/images/Classic_Fiction.png',
                                width: constraints.maxWidth * 0.625,
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: constraints.maxWidth * 0.12,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Classic',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.gold,
                                    fontSize: constraints.maxWidth * 0.125,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset('lib/assets/images/window.png'),
                            Transform.translate(
                              offset: Offset(0, constraints.maxWidth * -0.045),
                              child: Image.asset(
                                'lib/assets/images/Drama_Family.png',
                                width: constraints.maxWidth * 0.625,
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: constraints.maxWidth * 0.12,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Drama',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.gold,
                                    fontSize: constraints.maxWidth * 0.125,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const OrnamentedTitle(title: 'Featured Books'),

              FutureBuilder<List<Book>>(
                future: featuredBooks,
                builder: (context, snapshot) {
                  return Row(
                    children: List.generate(4, (index) {
                      return Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                Image.asset(
                                  'lib/assets/images/window_book.png',
                                ),

                                if (snapshot.connectionState ==
                                    ConnectionState.waiting)
                                  Center(child: CircularProgressIndicator()),

                                if (snapshot.hasData &&
                                    snapshot.data!.isNotEmpty)
                                  Center(
                                    child: Transform.translate(
                                      offset: Offset(
                                        constraints.maxWidth * 0.015,
                                        constraints.maxWidth * -0.1,
                                      ),
                                      child: Image.asset(
                                        'lib/assets/catalog/${snapshot.data![index].coverUrl}',
                                        width: constraints.maxWidth * 0.9,
                                        height: constraints.maxWidth * 0.9,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      );
                    }),
                  );
                },
              ),

              const SizedBox(height: 16),
              MyRequestsSection(loadOrders: _loadMyRequests),
            ],
          ),
        ),
      ),
    );
  }
}
