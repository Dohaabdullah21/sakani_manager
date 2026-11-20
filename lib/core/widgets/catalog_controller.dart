import 'dart:async';
import 'package:get/get.dart';
import '../services/rental_catalog.dart';
import '../utils/billing.dart';
import 'feedback.dart';

class CatalogController extends GetxController {
  final RentalCatalog catalog;
  final String kind;
  CatalogController(this.catalog, {required this.kind});
  final data = <String, List<RecordData>>{}.obs;
  final loading = true.obs,
      error = ''.obs,
      search = ''.obs,
      status = 'all'.obs,
      furnishing = 'all'.obs,
      saving = false.obs;
  int revision = 0;
  Timer? timer;
  @override
  void onInit() {
    super.onInit();
    load();
    timer = Timer.periodic(const Duration(minutes: 1), (_) => load());
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }

  Future<void> load() async {
    final token = ++revision;
    try {
      final next = await catalog.load();
      if (isClosed || token != revision) return;
      data.value = next;
      error.value = '';
    } catch (e) {
      if (token == revision) error.value = errorKey(e);
    } finally {
      if (token == revision) loading.value = false;
    }
  }

  List<RecordData> get all => data[kind] ?? [];
  RecordData byId(String table, Object? id) =>
      (data[table] ?? []).firstWhere((r) => r['id'] == id, orElse: () => {});
  String leaseLabel(RecordData r) =>
      "${byId('properties', r['property_id'])['apartment_code']} · ${byId('tenants', r['tenant_id'])['full_name']}";
  String title(RecordData r) => switch (kind) {
    'properties' => r['apartment_code'].toString(),
    'tenants' => r['full_name'].toString(),
    'contracts' => leaseLabel(r),
    _ => leaseLabel(byId('contracts', r['contract_id'])),
  };
  List<RecordData> get visible => all
      .where(
        (r) =>
            ('${title(r)} ${r['phone'] ?? ''}'.toLowerCase().contains(
              search.value.toLowerCase(),
            )) &&
            (status.value == 'all' || r['status'] == status.value) &&
            (furnishing.value == 'all' ||
                r['furnishing_type'] == furnishing.value),
      )
      .toList();
  List<Bill> schedule(RecordData r) => billing(r, Bill.schedule).toList();
  Bill bill(RecordData r) => billing(r, Bill.calculate);
  T billing<T>(
    RecordData r,
    T Function(String, String, double, double, DateTime) calculate,
  ) {
    final received = (data['payments'] ?? [])
        .where(
          (p) => p['contract_id'] == r['id'] && p['payment_type'] == 'rent',
        )
        .fold<double>(0, (sum, p) => sum + (p['amount'] as num));
    final end = r['closed_on'] as String?;
    final planned = r['end_date'] as String;
    return calculate(
      r['start_date'] as String,
      end != null && end.compareTo(planned) < 0 ? end : planned,
      (r['rent_amount'] as num).toDouble(),
      received,
      DateTime.now(),
    );
  }

  Future<bool> commit(Future<void> Function() operation) async {
    if (saving.value) return false;
    saving.value = true;
    try {
      await operation();
      await load();
      return true;
    } catch (e) {
      message(errorKey(e), error: true);
      return false;
    } finally {
      saving.value = false;
    }
  }
}
