import 'package:sqflite_sqlcipher/sqflite.dart';

import '../app_database.dart';
import '../models/household_entity.dart';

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
}
