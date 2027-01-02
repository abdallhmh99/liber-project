import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'panel.dart';

class RequestList extends StatelessWidget {
  const RequestList({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 480;
        return Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: line),
            borderRadius: BorderRadius.circular(10),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (!compact)
                const ColoredBox(
                  color: blush,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: DefaultTextStyle(
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: plum,
                      ),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Text('Request ID')),
                          Expanded(flex: 3, child: Text('Borrower')),
                          Expanded(flex: 3, child: Text('Date')),
                          Expanded(flex: 2, child: Text('Status')),
                        ],
                      ),
                    ),
                  ),
                ),
              const EmptyState(Icons.assignment_outlined, 'No requests yet'),
            ],
          ),
        );
      },
    );
  }
}
