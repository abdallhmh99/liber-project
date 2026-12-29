import 'package:flutter/material.dart';

import '../widgets/panel.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelTitle('Categories'),
          SizedBox(height: 24),
          Wrap(
            spacing: 14,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 380,
                child: TextField(
                  decoration: InputDecoration(labelText: 'Category name'),
                ),
              ),
              FilledButton.icon(
                onPressed: null,
                icon: Icon(Icons.add),
                label: Text('Add category'),
              ),
            ],
          ),
          SizedBox(height: 24),
          EmptyState(Icons.grid_view_outlined, 'No categories yet'),
        ],
      ),
    );
  }
}
