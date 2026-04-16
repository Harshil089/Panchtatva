import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

final connectivityStatusProvider = StreamProvider<List<ConnectivityResult>>(
  (ref) => Connectivity().onConnectivityChanged,
);

class OfflineBadge extends ConsumerWidget {
  const OfflineBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityStatusProvider).valueOrNull ?? const [];
    final isOnline = connectivity.isNotEmpty && !connectivity.contains(ConnectivityResult.none);
    final background = isOnline ? AppColors.riskLowBg : AppColors.riskMediumBg;
    final foreground = isOnline ? AppColors.riskLow : AppColors.riskMedium;
    final icon = isOnline ? Icons.wifi_rounded : Icons.cloud_off_rounded;
    final label = isOnline ? AppStrings.online : AppStrings.offline;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.offlineHint)),
        );
      },
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: foreground, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
