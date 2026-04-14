import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class PictogramOption<T> {
  const PictogramOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

class PictogramSelector<T> extends StatelessWidget {
  const PictogramSelector({
    required this.items,
    required this.onChanged,
    this.value,
    super.key,
  });

  final T? value;
  final List<PictogramOption<T>> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.88,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = item.value == value;
        return InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => onChanged(item.value),
          child: Ink(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.riskLowBg : AppColors.neutral0,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppColors.brandPrimary : AppColors.neutral100,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, size: 36, color: AppColors.neutral900),
                const SizedBox(height: 12),
                Text(item.label),
              ],
            ),
          ),
        );
      },
    );
  }
}
