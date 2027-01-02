import 'package:flutter/material.dart';

import '../screens/book_form.dart';
import '../screens/books_page.dart';
import '../screens/categories_page.dart';
import '../screens/login_page.dart';
import '../screens/overview_page.dart';
import '../screens/requests_page.dart';
import 'dashboard_header.dart';
import 'sidebar.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  Section current = Section.dashboard;
  bool showSidebar = true;
  bool showLogin = false;

  void selectSection(Section section) {
    setState(() => current = section);
  }

  void openBookForm() {
    showDialog<void>(context: context, builder: (_) => const BookForm());
  }

  void signOut() {
    setState(() {
      current = Section.dashboard;
      showLogin = true;
    });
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
        return BooksPage(onAddBook: openBookForm);
      case Section.categories:
        return const CategoriesPage();
      case Section.requests:
        return const RequestsPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (showLogin) {
      return LoginPage(onPreview: () => setState(() => showLogin = false));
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
