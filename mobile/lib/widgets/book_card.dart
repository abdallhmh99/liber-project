import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';

class BookCard extends StatelessWidget {
  final String title;
  final String author;
  final String? thumbnailUrl;
  final VoidCallback onViewDetails;
  final String detailsButtonText;

  const BookCard({
    super.key,
    required this.title,
    required this.author,
    this.thumbnailUrl,
    required this.onViewDetails,
    this.detailsButtonText = 'View Details',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Book Frame and Cover
        Flexible(
          fit: FlexFit.loose,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'lib/assets/images/window_book.png',
                fit: BoxFit.contain,
              ),

              if (thumbnailUrl != null)
                Align(
                  alignment: const Alignment(0, 0),
                  child: FractionallySizedBox(
                    widthFactor: 0.72,
                    heightFactor: 0.68,
                    child: Image.asset(
                      thumbnailUrl!,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // View Details Button - Outside the Frame
        Transform.translate(
          offset: const Offset(0, -6),
          child: ElevatedButton(
            onPressed: onViewDetails,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.card,
              foregroundColor: AppColors.goldLight,
              side: const BorderSide(
                color: AppColors.goldLight,
                width: 1,
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              detailsButtonText,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}