import 'package:sqflite_sqlcipher/sqflite.dart';
import 'dart:convert';

import '../app_database.dart';
import '../models/household_entity.dart';
import '../../../domain/entities/household_member.dart';

class HouseholdDao {
  Future<void> insert(HouseholdEntity household) async {
    final db = await AppDatabase.instance.database;
    await db.insert('households', household.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<HouseholdEntity>> getAll() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('households', orderBy: 'name ASC');
    return rows.map(HouseholdEntity.fromMap).toList();
  }

  Future<void> insertMember(HouseholdMember member) async {
    final db = await AppDatabase.instance.database;
    await db.insert(
      'household_members',
      {
        'id': member.id,
        'householdId': member.householdId,
        'name': member.name,
        'age': member.age,
        'sex': member.sex,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<HouseholdMember>> getMembers(String householdId) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('household_members', where: 'householdId = ?', whereArgs: [householdId], orderBy: 'name ASC');
    final checkups = await db.query('checkups', orderBy: 'timestamp DESC');
    return rows.map((row) {
      final memberCheckup = checkups.cast<Map<String, dynamic>>().firstWhere(
            (item) => item['memberId'] == row['id'],
            orElse: () => const {},
          );
      return HouseholdMember(
        id: row['id'] as String,
        householdId: row['householdId'] as String,
        name: row['name'] as String,
        age: row['age'] as int?,
        sex: row['sex'] as String?,
        lastCheckupDate: memberCheckup.isNotEmpty && memberCheckup['timestamp'] != null
            ? DateTime.parse(memberCheckup['timestamp'] as String)
            : null,
        riskResults: memberCheckup.isNotEmpty
            ? (jsonDecode((memberCheckup['risk_results'] as String?) ?? '[]') as List<dynamic>)
                .map((item) => Map<String, dynamic>.from(item as Map))
                .toList()
            : const [],
      );
    }).toList();
  }
}
