import 'dart:convert';

import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../database/app_database.dart';
import '../../database/models/checkup_entity.dart';
import '../../../domain/entities/checkup.dart';

class CheckupDao {
  Future<void> insert(Checkup checkup) async {
    final db = await AppDatabase.instance.database;
    final payload = Map<String, dynamic>.from(CheckupEntity(checkup).toMap())
      ..['simulation_plan'] = checkup.simulationPlan
      ..['inferred_fields'] = jsonEncode(checkup.inferredFields)
      ..['risk_results'] = jsonEncode(checkup.riskResults)
      ..remove('simulationPlan')
      ..remove('inferredFields')
      ..remove('riskResults')
      ..updateAll((_, value) => value is bool ? (value ? 1 : 0) : value);
    await db.insert('checkups', payload, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Checkup>> getAll() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('checkups', orderBy: 'timestamp DESC');
    return rows.map(_mapToCheckup).toList();
  }

  Future<List<Checkup>> getByMember(String memberId) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('checkups', where: 'memberId = ?', whereArgs: [memberId], orderBy: 'timestamp DESC');
    return rows.map(_mapToCheckup).toList();
  }

  Checkup _mapToCheckup(Map<String, dynamic> row) {
    final normalized = Map<String, dynamic>.from(row)
      ..['timestamp'] = row['timestamp']
      ..['inferredFields'] = jsonDecode((row['inferred_fields'] as String?) ?? '{}')
      ..['riskResults'] = jsonDecode((row['risk_results'] as String?) ?? '[]')
      ..['fatigue'] = row['fatigue'] == 1
      ..['dizziness'] = row['dizziness'] == 1
      ..['frequentUrination'] = row['frequentUrination'] == 1
      ..['blurredVision'] = row['blurredVision'] == 1
      ..['headaches'] = row['headaches'] == 1
      ..['shortnessOfBreath'] = row['shortnessOfBreath'] == 1
      ..['paleSkin'] = row['paleSkin'] == 1
      ..['swollenFeet'] = row['swollenFeet'] == 1
      ..['isPregnant'] = row['isPregnant'] == 1;
    normalized['simulationPlan'] = row['simulation_plan'];
    normalized['memberId'] = row['memberId'];
    normalized['memberName'] = row['memberName'];
    normalized['campaignId'] = row['campaignId'];
    normalized.remove('risk_results');
    normalized.remove('inferred_fields');
    return Checkup.fromJson(normalized);
  }
}
