import 'package:flutter/material.dart';

import 'package:mobile/theme/app_theme.dart';

/// الزر الرئيسي (Enter Library / Request Borrow)
/// الألوان والخط كلهم من app_theme.dart، هون بس الشكل.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed; // null = معطّل
  final bool isLoading;
  final double height;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final innerRadius = BorderRadius.circular((height - 6) / 2);
    // الخط بيتبدل تلقائياً عربي/إنجليزي حسب الثيم
    final textStyle = Theme.of(context).textTheme.labelLarge;

    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.6),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.btnTop, AppColors.btnBottom],
              ),
              borderRadius: innerRadius,
              border: Border.all(color: AppColors.goldLight, width: 1.6),
            ),
            child: InkWell(
              borderRadius: innerRadius,
              onTap: _enabled ? onPressed : null,
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.goldGlow,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _Star(),
                          const SizedBox(width: 12),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(label, style: textStyle),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const _Star(),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star();

  @override
  Widget build(BuildContext context) {
    return const Text(
      '✦',
      style: TextStyle(fontSize: 16, color: AppColors.goldGlow),
    );
  }
}
