import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/app_card.dart';

class BorrowCartCard extends StatelessWidget {
  const BorrowCartCard({
    super.key,
    required this.number,
    required this.returnDate,
    required this.onDateSelected,
  });

  final int number;
  final DateTime? returnDate;
  final ValueChanged<DateTime> onDateSelected;

  Future<void> pickDate(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      helpText: 'Return date for book $number',
      initialDate: returnDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 10, 12, 31),
    );
    if (date != null && context.mounted) {
      onDateSelected(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dateLabel = returnDate == null
        ? 'Select date'
        : MaterialLocalizations.of(context).formatMediumDate(returnDate!);

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 78,
            height: 116,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              border: Border.all(color: AppColors.goldDark),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Image.asset('lib/assets/images/logo.png'),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Book $number', style: text.labelLarge),
                    ),
                    const Icon(Icons.delete_outline, color: AppColors.goldDark),
                  ],
                ),
                Text('Author', style: text.bodySmall),
                const SizedBox(height: 12),
                Text('Return date', style: text.titleSmall),
                const SizedBox(height: 5),
                Material(
                  color: AppColors.parchmentLight,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => pickDate(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: AppColors.ink,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(dateLabel, style: text.bodyLarge),
                          ),
                          const Icon(
                            Icons.expand_more,
                            size: 18,
                            color: AppColors.ink,
                          ),
                        ],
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
