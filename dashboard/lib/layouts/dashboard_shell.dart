import 'package:flutter/material.dart';

import '../models/book.dart';
import '../screens/book_form.dart';
import '../screens/books_page.dart';
import '../screens/categories_page.dart';
import '../screens/login_page.dart';
import '../screens/overview_page.dart';
import '../screens/requests_page.dart';
import '../services/dashboard_api.dart';
import 'dashboard_header.dart';
import 'sidebar.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, this.api});

  final DashboardApi? api;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  Section current = Section.dashboard;
  bool showSidebar = true;
  bool showLogin = false;
  bool signingOut = false;
  late final api = widget.api ?? DashboardApi();
  String? ownerToken;
  Future<List<Book>>? catalog;

  void selectSection(Section section) {
    setState(() => current = section);
  }

  Future<void> openBookForm() async {
    final book = await showDialog<Book>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BookForm(
        api: api,
        ownerToken: ownerToken,
        catalog: ownerToken == null ? null : (catalog ??= api.fetchBooks()),
        onSignIn: () {
          Navigator.pop(dialogContext);
          openLogin();
        },
      ),
    );
    if (!mounted || book == null) return;

    setState(() {
      catalog = null;
      current = Section.books;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved: ${book.title}')));
  }

  void openLogin() {
    setState(() {
      ownerToken = null;
      catalog = null;
      current = Section.dashboard;
      showLogin = true;
    });
  }

  Future<void> signOut() async {
    if (signingOut) return;
    final token = ownerToken;
    if (token == null) {
      openLogin();
      return;
    }

    signingOut = true;
    try {
      await api.signOut(token);
      if (mounted) openLogin();
    } on DashboardApiError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      signingOut = false;
    }
  }

  Widget buildPage() {
    switch (current) {
      case Section.dashboard:
        return OverviewPage(
          onAddBook: openBookForm,
          onViewBooks: () => selectSection(Section.books),
          onViewRequests: () => selectSection(Section.requests),
        );
      case Section.books:
        return BooksPage(
          onAddBook: openBookForm,
          catalog: ownerToken == null ? null : (catalog ??= api.fetchBooks()),
          onRetry: () => setState(() => catalog = null),
        );
      case Section.categories:
        return const CategoriesPage();
      case Section.requests:
        return const RequestsPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (showLogin) {
      return LoginPage(
        api: api,
        onSignedIn: (token) => setState(() {
          ownerToken = token;
          showLogin = false;
        }),
        onPreview: () => setState(() => showLogin = false),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final small = width < 940;
    final sidebar = Sidebar(
      current: current,
      onSelect: (section) {
        if (small) Navigator.pop(context);
        selectSection(section);
      },
      onSignOut: () {
        if (small) Navigator.pop(context);
        signOut();
      },
    );

    return Scaffold(
      drawer: small ? Drawer(child: sidebar) : null,
      body: Row(
        children: [
          if (!small && showSidebar) SizedBox(width: 254, child: sidebar),
          Expanded(
            child: Column(
              children: [
                Builder(
                  builder: (context) => DashboardHeader(
                    onMenu: () {
                      if (small) {
                        Scaffold.of(context).openDrawer();
                      } else {
                        setState(() => showSidebar = !showSidebar);
                      }
                    },
                    onSignOut: signOut,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(current),
                    padding: EdgeInsets.all(width < 600 ? 14 : 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1400),
                        child: buildPage(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
