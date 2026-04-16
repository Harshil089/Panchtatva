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
    required this.onSelectionChanged,
    this.value,
    this.values,
    this.multiSelect = false,
    super.key,
  });

  final T? value;
  final Set<T>? values;
  final List<PictogramOption<T>> items;
  final ValueChanged<T> onSelectionChanged;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = multiSelect ? (values?.contains(item.value) ?? false) : item.value == value;
        return InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => onSelectionChanged(item.value),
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
                Icon(item.icon, size: 30, color: AppColors.neutral900),
                const SizedBox(height: 8),
                Text(item.label, textAlign: TextAlign.center),
              ],
            ),
          ),
        );
      },
    );
  }
}
