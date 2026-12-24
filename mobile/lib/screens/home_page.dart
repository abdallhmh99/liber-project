import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/app_card.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/widgets/vintage_search_bar.dart';

import 'package:mobile/models/book.dart';
import 'package:mobile/services/book_service.dart';

import 'dart:convert';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BookService bookService = BookService();
  late Future<List<Book>> books;
  @override
  void initState() {
    super.initState();

    books = bookService.fetchBooks();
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
                              offset: Offset(
                                0,
                                constraints.maxWidth * -0.045,
                              ),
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
                              offset: Offset(
                                0,
                                constraints.maxWidth * -0.045,
                              ),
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
                              offset: Offset(
                                0,
                                constraints.maxWidth * -0.045,
                              ),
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
                future: books,
                builder: (context, snapshot) {
                  return Row(
                    children: List.generate(4, (index) {
                      return Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset('lib/assets/images/window_book.png'),
                            if (snapshot.connectionState ==
                                ConnectionState.waiting)
                              Center(child: CircularProgressIndicator()),

                            if (snapshot.hasData && snapshot.data!.isNotEmpty)
                              Center(
                                child: Image.asset(
                                  snapshot.data![index].coverUrl,
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                  );
                },
              ),

              const OrnamentedTitle(title: 'My Requests'),
            ],
          ),
        ),
      ),
    );
  }
}
