import 'dart:convert';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../data/database/dao/checkup_dao.dart';
import '../../../domain/entities/checkup.dart';
import '../../../domain/entities/risk_result.dart';

class CampaignScreen extends StatefulWidget {
  const CampaignScreen({super.key});

  @override
  State<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends State<CampaignScreen> {
  final _name = TextEditingController();
  final _village = TextEditingController();
  final _expected = TextEditingController(text: '25');
  bool _started = false;
  List<Checkup> _campaignCheckups = const [];

  @override
  void dispose() {
    _name.dispose();
    _village.dispose();
    _expected.dispose();
    super.dispose();
  }

  Future<void> _loadCampaignData() async {
    final all = await CheckupDao().getAll();
    setState(() => _campaignCheckups = all.where((item) => item.campaignId == _name.text.trim()).toList());
  }

  Future<void> _downloadCsv() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'campaign_summary.csv'));
    final lines = [
      'id,age,sex,diabetes_prob,htn_prob,anemia_prob',
      for (final item in _campaignCheckups)
        '${item.id},${item.age ?? ''},${item.sex ?? ''},${_prob(item, 'Diabetes')},${_prob(item, 'Hypertension')},${_prob(item, 'Anemia')}',
    ];
    await file.writeAsString(lines.join('\n'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved CSV: ${file.path}')));
  }

  double _prob(Checkup c, String disease) {
    final entry = c.riskResults.firstWhere((item) => item['disease'] == disease, orElse: () => const {});
    return (entry['probability'] as num?)?.toDouble() ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final highDia = _campaignCheckups.where((c) => _prob(c, 'Diabetes') >= 0.7).length;
    final highHtn = _campaignCheckups.where((c) => _prob(c, 'Hypertension') >= 0.7).length;
    final highAnemia = _campaignCheckups.where((c) => _prob(c, 'Anemia') >= 0.7).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Campaign mode')),
      body: _started
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _StatCard('Total screened', '${_campaignCheckups.length}'),
                    _StatCard('High risk diabetes', '$highDia'),
                    _StatCard('High risk HTN', '$highHtn'),
                    _StatCard('High risk Anemia', '$highAnemia'),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) => Text(['Dia', 'HTN', 'Anemia'][value.toInt()]),
                          ),
                        ),
                      ),
                      barGroups: [
                        BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: highDia.toDouble())]),
                        BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: highHtn.toDouble())]),
                        BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: highAnemia.toDouble())]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _downloadCsv,
                  child: const Text('Download CSV'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    final summary = 'Camp ${_name.text}: ${_campaignCheckups.length} screened, High risk Dia: $highDia, HTN: $highHtn, Anemia: $highAnemia';
                    showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Campaign summary'),
                        content: Text(summary),
                      ),
                    );
                  },
                  child: const Text('Share summary'),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  TextField(controller: _name, decoration: const InputDecoration(labelText: 'Camp name')),
                  const SizedBox(height: 12),
                  TextField(controller: _village, decoration: const InputDecoration(labelText: 'Village')),
                  const SizedBox(height: 12),
                  TextField(controller: _expected, decoration: const InputDecoration(labelText: 'Expected participants')),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () async {
                      setState(() => _started = true);
                      await _loadCampaignData();
                    },
                    child: const Text('Start campaign'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }
}
