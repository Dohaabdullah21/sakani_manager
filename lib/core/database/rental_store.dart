import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import '../errors/rule_error.dart';
import '../utils/billing.dart';

class RentalStore {
  final Database db;
  final DateTime Function() clock;
  RentalStore(this.db, {this.clock = DateTime.now});
  static Future<RentalStore> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final engine = factory ?? databaseFactory;
    final schema = await rootBundle.loadString('docs/schema.sql');
    final db = await engine.openDatabase(
      path ?? '${await engine.getDatabasesPath()}/sakani.db',
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (d) => d.execute('PRAGMA foreign_keys=ON'),
        onCreate: (d, _) async {
          for (final sql in schema.split('-- statement')) {
            await d.execute(sql.trim());
          }
        },
      ),
    );
    return RentalStore(db);
  }

  Future<void> _expire(DatabaseExecutor tx) async {
    final now = clock();
    await tx.rawUpdate(
      "UPDATE contracts SET status='completed',closed_on=end_date,updated_at=? WHERE status='active' AND end_date<?",
      [now.toIso8601String(), isoDay(now)],
    );
  }

  Future<List<Map<String, Object?>>> rows(String table) =>
      db.transaction((tx) async {
        await _expire(tx);
        return tx.query(table, orderBy: 'id DESC');
      });
  Future<Map<String, Object?>> statistics() => db.transaction((tx) async {
    await _expire(tx);
    return (await tx.rawQuery(
      """SELECT COUNT(*) AS properties, COUNT(CASE WHEN status='available' THEN 1 END) AS available,COUNT(CASE WHEN status='rented' THEN 1 END) AS rented,(SELECT COUNT(*) FROM contracts WHERE status='active') AS active,(SELECT COALESCE(SUM(amount),0) FROM payments WHERE payment_type='rent') AS revenue,(SELECT COUNT(*) FROM tenants) AS tenants FROM properties""",
    )).single;
  });
  Future<void> save(String table, Map<String, Object?> input, {int? id}) async {
    try {
      await db.transaction((tx) async {
        await _expire(tx);
        await _save(tx, table, input, id);
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError())
        throw RuleError(table == 'properties' ? 'duplicate' : 'unavailable');
      if (e.toString().contains('unavailable'))
        throw const RuleError('unavailable');
      if (e.toString().contains('occupied')) throw const RuleError('occupied');
      throw const RuleError('invalidRecord');
    }
  }

  Future<int> _save(
    DatabaseExecutor tx,
    String table,
    Map<String, Object?> input,
    int? id,
  ) async {
    final now = clock(), v = Map<String, Object?>.from(input);
    for (final key in ['rent_amount', 'deposit_amount', 'amount']) {
      if (!v.containsKey(key)) continue;
      final a = v[key];
      if (a is! num ||
          !a.isFinite ||
          a < 0 ||
          (key != 'deposit_amount' && a < 0.01) ||
          ((a * 100) - (a * 100).round()).abs() > 0.00001)
        throw const RuleError('invalidAmount');
    }
    if (table == 'properties')
      v['apartment_code'] = "${v['floor_number']}_${v['apartment_number']}";
    if (table == 'contracts') {
      final start = parseDay(v['start_date'] as String),
          end = parseDay(v['end_date'] as String);
      if (end.isBefore(start)) throw const RuleError('dateOrder');
      v['status'] = end.isBefore(day(now)) ? 'completed' : 'active';
    }
    if (table == 'payments') {
      final date = parseDay(v['payment_date'] as String);
      final lease = await tx.query(
        'contracts',
        where: 'id=?',
        whereArgs: [v['contract_id']],
      );
      if (lease.isEmpty) throw const RuleError('missingContract');
      if (date.isBefore(parseDay(lease.single['start_date'] as String)) ||
          date.isAfter(day(now)))
        throw const RuleError('paymentDateError');
      if (v['payment_method'] == 'cash') v['reference_number'] = null;
    }
    if (table != 'payments') v['updated_at'] = now.toIso8601String();
    if (id != null) {
      if (await tx.update(table, v, where: 'id=?', whereArgs: [id]) != 1)
        throw const RuleError('missing');
      return id;
    }
    v['created_at'] = now.toIso8601String();
    return tx.insert(table, v);
  }

  Future<void> remove(String table, int id) async {
    try {
      if (await db.delete(table, where: 'id=?', whereArgs: [id]) != 1)
        throw const RuleError('missing');
    } on DatabaseException {
      throw const RuleError('linked');
    }
  }

  Future<void> finish(int id, String status) => db.transaction((tx) async {
    await _expire(tx);
    if (await tx.update(
          'contracts',
          {
            'status': status,
            'closed_on': isoDay(clock()),
            'updated_at': clock().toIso8601String(),
          },
          where: "id=? AND status='active'",
          whereArgs: [id],
        ) !=
        1)
      throw const RuleError('missing');
  });
  Future<void> demo() => db.transaction((tx) async {
    final n = Sqflite.firstIntValue(
      await tx.rawQuery(
        'SELECT COALESCE(MAX(apartment_number),0)+1 FROM properties WHERE floor_number=1',
      ),
    );
    final p = await _save(tx, 'properties', {
      'floor_number': 1,
      'apartment_number': n,
      'status': 'available',
      'furnishing_type': 'furnished',
      'rent_amount': 80000,
      'area_name': 'صنعاء',
      'owner_name': 'سالم',
      'owner_phone': '770000001',
    }, null);
    final t = await _save(tx, 'tenants', {
      'full_name': 'علي أحمد',
      'phone': '770000002',
    }, null);
    final today = day(clock());
    final c = await _save(tx, 'contracts', {
      'property_id': p,
      'tenant_id': t,
      'rent_amount': 80000,
      'deposit_amount': 40000,
      'start_date': isoDay(today.subtract(const Duration(days: 36))),
      'end_date': isoDay(today.add(const Duration(days: 324))),
    }, null);
    await _save(tx, 'payments', {
      'contract_id': c,
      'payment_type': 'rent',
      'amount': 50000,
      'payment_method': 'cash',
      'payment_date': isoDay(today),
    }, null);
  });
}
