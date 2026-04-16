import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/database/dao/checkup_dao.dart';
import '../../../data/database/dao/household_dao.dart';
import '../../../data/database/models/household_entity.dart';
import '../../../domain/entities/household_member.dart';
import '../../../l10n/app_localizations.dart';
import '../../providers/checkup_provider.dart';

class HouseholdScreen extends ConsumerStatefulWidget {
  const HouseholdScreen({super.key});

  @override
  ConsumerState<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends ConsumerState<HouseholdScreen> {
  final HouseholdDao _dao = HouseholdDao();
  final CheckupDao _checkupDao = CheckupDao();
  List<HouseholdEntity> _households = const [];
  final Map<String, List<HouseholdMember>> _members = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _startCheckup(HouseholdEntity household, HouseholdMember member) {
    ref.read(checkupProvider.notifier).setCheckup(
          ref.read(checkupProvider).checkupData.copyWith(
                householdId: household.id,
                memberId: member.id,
                memberName: member.name,
                age: member.age,
                sex: member.sex,
              ),
        );
    context.go('/checkup/intro');
  }

  Future<void> _load() async {
    final households = await _dao.getAll();
    final memberMap = <String, List<HouseholdMember>>{};
    for (final house in households) {
      final members = await _dao.getMembers(house.id);
      members.sort((a, b) {
        final ar = _highestRiskScore(a.riskResults);
        final br = _highestRiskScore(b.riskResults);
        return br.compareTo(ar);
      });
      memberMap[house.id] = members;
    }
    if (!mounted) return;
    setState(() {
      _households = households;
      _members
        ..clear()
        ..addAll(memberMap);
    });
  }

  double _highestRiskScore(List<Map<String, dynamic>> riskResults) {
    return riskResults.fold<double>(0, (max, item) {
      final value = (item['probability'] as num?)?.toDouble() ?? 0;
      return value > max ? value : max;
    });
  }

  Future<void> _addHousehold() async {
    final name = TextEditingController();
    final village = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add household'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Household name')),
            const SizedBox(height: 12),
            TextField(controller: village, decoration: const InputDecoration(labelText: 'Village')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              await _dao.insert(HouseholdEntity(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name.text.trim(),
                village: village.text.trim(),
              ));
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    await _load();
  }

  Future<void> _addMember(HouseholdEntity household) async {
    final name = TextEditingController();
    int age = 30;
    String sex = 'Female';
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('Add member to ${household.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Age'),
                  Expanded(
                    child: Slider(
                      min: 1,
                      max: 100,
                      value: age.toDouble(),
                      onChanged: (value) => setLocal(() => age = value.round()),
                    ),
                  ),
                  Text('$age'),
                ],
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Male', label: Text('Male')),
                  ButtonSegment(value: 'Female', label: Text('Female')),
                  ButtonSegment(value: 'Other', label: Text('Other')),
                ],
                selected: {sex},
                onSelectionChanged: (value) => setLocal(() => sex = value.first),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                await _dao.insertMember(HouseholdMember(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  householdId: household.id,
                  name: name.text.trim(),
                  age: age,
                  sex: sex,
                  village: household.village,
                ));
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.household),
        actions: [
          IconButton(onPressed: _addHousehold, icon: const Icon(Icons.add_home_outlined)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: _households.map((household) {
          final members = _members[household.id] ?? const [];
          final highAnemia = members.where((member) => member.riskResults.any((item) => item['disease'] == 'Anemia' && ((item['probability'] as num?)?.toDouble() ?? 0) >= 0.7)).length;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile(
              title: Text(household.name),
              subtitle: Text('${household.village} • ${members.length} members • $highAnemia high anemia'),
              trailing: IconButton(
                onPressed: () => _addMember(household),
                icon: const Icon(Icons.person_add_alt_1_rounded),
              ),
              children: [
                ...members.map(
                  (member) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _highestRiskScore(member.riskResults) >= 0.7 ? Colors.red.shade100 : Colors.grey.shade200,
                      child: Text(member.name.isEmpty ? '?' : member.name[0]),
                    ),
                    title: Text(member.name),
                    subtitle: Text('${member.age ?? '--'} • ${member.sex ?? '--'} • ${member.lastCheckupDate?.toLocal().toString().split(' ').first ?? 'No checkup'}'),
                    trailing: Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _RiskDot(label: 'D', score: _scoreFor(member.riskResults, 'Diabetes')),
                        _RiskDot(label: 'H', score: _scoreFor(member.riskResults, 'Hypertension')),
                        _RiskDot(label: 'A', score: _scoreFor(member.riskResults, 'Anemia')),
                        IconButton(
                          tooltip: 'New checkup',
                          onPressed: () => _startCheckup(household, member),
                          icon: const Icon(Icons.playlist_add_check_circle_outlined),
                        ),
                      ],
                    ),
                    onTap: () async {
                      final reports = await _checkupDao.getByMember(member.id);
                      if (!mounted || reports.isEmpty) {
                        return;
                      }
                      context.go('/report/${reports.first.id}');
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: FilledButton(
                    onPressed: members.isEmpty
                        ? null
                        : () => _startCheckup(household, members.first),
                    child: const Text('New checkup'),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  double _scoreFor(List<Map<String, dynamic>> items, String disease) {
    final entry = items.firstWhere((item) => item['disease'] == disease, orElse: () => const {});
    return (entry['probability'] as num?)?.toDouble() ?? 0;
  }
}

class _RiskDot extends StatelessWidget {
  const _RiskDot({
    required this.label,
    required this.score,
  });

  final String label;
  final double score;

  @override
  Widget build(BuildContext context) {
    final color = score >= 0.7
        ? Colors.red
        : score >= 0.4
            ? Colors.amber
            : Colors.green;
    return CircleAvatar(
      radius: 11,
      backgroundColor: color,
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
    );
  }
}
