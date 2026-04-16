import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/dao/checkup_dao.dart';
import '../../../domain/entities/checkup.dart';
import '../../../l10n/app_localizations.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({
    required this.checkupId,
    super.key,
  });

  final String checkupId;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  Future<Checkup?> _loadReport() async {
    final reports = await CheckupDao().getAll();
    if (widget.checkupId == 'latest' && reports.isNotEmpty) {
      return reports.first;
    }
    for (final report in reports) {
      if (report.id == widget.checkupId) {
        return report;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.report)),
      body: FutureBuilder<Checkup?>(
        future: _loadReport(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: Text(l10n.loadingReport));
          }
          if (!snapshot.hasData) {
            return Center(child: Text(l10n.reportUnavailable));
          }
          final report = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(report.timestamp.toIso8601String(), style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              Text('${l10n.age}: ${report.age ?? '--'}'),
              Text('${l10n.sex}: ${report.sex ?? '--'}'),
              Text('${l10n.height}: ${report.height?.toStringAsFixed(0) ?? '--'} cm'),
              Text('${l10n.weight}: ${report.weight?.toStringAsFixed(0) ?? '--'} kg'),
              const SizedBox(height: 16),
              ...report.riskResults.map((item) => ListTile(
                    title: Text(l10n.diseaseLabel(item['disease']?.toString() ?? '')),
                    subtitle: Text(
                      '${l10n.probability}: ${(((item['probability'] as num?) ?? 0) * 100).toStringAsFixed(1)}%',
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }
}
