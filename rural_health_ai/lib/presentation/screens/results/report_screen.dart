import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/database/dao/checkup_dao.dart';
import '../../../domain/entities/checkup.dart';
import '../../../domain/entities/risk_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ml/recommendation_engine.dart';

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
  final GlobalKey _boundaryKey = GlobalKey();

  Future<(Checkup?, Checkup?)> _loadReport() async {
    final reports = await CheckupDao().getAll();
    Checkup? current;
    if (widget.checkupId == 'latest' && reports.isNotEmpty) {
      current = reports.first;
    } else {
      current = reports.where((report) => report.id == widget.checkupId).cast<Checkup?>().firstOrNull;
    }
    Checkup? previous;
    if (current?.memberId != null) {
      final history = await CheckupDao().getByMember(current!.memberId!);
      if (history.length > 1) {
        previous = history[1];
      }
    }
    return (current, previous);
  }

  Future<void> _shareAsImage() async {
    final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return;
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'health_report.png'));
    await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'Health report');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.report),
        actions: [
          IconButton(onPressed: _shareAsImage, icon: const Icon(Icons.ios_share_rounded)),
        ],
      ),
      body: FutureBuilder<(Checkup?, Checkup?)>(
        future: _loadReport(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: Text(l10n.loadingReport));
          }
          final report = snapshot.data?.$1;
          final previous = snapshot.data?.$2;
          if (report == null) {
            return Center(child: Text(l10n.reportUnavailable));
          }
          final recommendations = const RecommendationEngine().generate(
            report.riskResults.map((item) => RiskResult.fromJson(item)).toList(),
            report,
          );
          return RepaintBoundary(
            key: _boundaryKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(report.timestamp.toLocal().toString().split('.').first, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                Text('${report.memberName ?? 'Patient'} • ${report.age ?? '--'} • ${report.sex ?? '--'}'),
                Text('${l10n.bmi}: ${report.bmi?.toStringAsFixed(1) ?? '--'}'),
                const SizedBox(height: 20),
                ...report.riskResults.map((item) {
                  final disease = item['disease']?.toString() ?? '';
                  final top = (item['topFactors'] as List<dynamic>? ?? const []).take(2).join(', ');
                  final recs = recommendations[disease]?.take(2).map((it) => it.title).join(' • ') ?? '';
                  final old = previous?.riskResults.firstWhere((r) => r['disease'] == disease, orElse: () => const {});
                  final currentProb = (item['probability'] as num?)?.toDouble() ?? 0;
                  final oldProb = (old?['probability'] as num?)?.toDouble();
                  final deltaText = oldProb == null
                      ? null
                      : 'Improved from ${(oldProb * 100).toStringAsFixed(0)}% to ${(currentProb * 100).toStringAsFixed(0)}%';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(disease, style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text('Risk: ${(((item['probability'] as num?) ?? 0) * 100).toStringAsFixed(1)}%'),
                          Text('Top factors: $top'),
                          Text('Recommendations: $recs'),
                          if (deltaText != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.trending_down_rounded, color: Colors.green),
                                const SizedBox(width: 8),
                                Expanded(child: Text(deltaText)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
                if ((report.simulationPlan ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Saved plan', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(report.simulationPlan!),
                ],
                const SizedBox(height: 20),
                const Text('Next checkup reminder'),
                const SizedBox(height: 8),
                const Text('Come back in 3 months to track progress'),
              ],
            ),
          );
        },
      ),
    );
  }
}

extension on Iterable<Checkup> {
  Checkup? get firstOrNull => isEmpty ? null : first;
}
