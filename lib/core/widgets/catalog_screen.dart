// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/rental_catalog.dart';
import '../utils/billing.dart';
import '../utils/display.dart';
import '../../routes/app_routes.dart';
import 'navigation.dart';
import 'record_form.dart';
import 'catalog_controller.dart';
import 'feedback.dart';

class CatalogScreen<T extends CatalogController> extends StatefulWidget {
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen<T>> createState() => _CatalogScreenState<T>();
}

class _CatalogScreenState<T extends CatalogController>
    extends State<CatalogScreen<T>> {
  late final c = Get.find<T>();
  @override
  void initState() {
    super.initState();
    if (Get.arguments == 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await c.load();
        if (mounted && c.error.value.isEmpty) await openForm(c);
      });
    }
  }

  String summary(RecordData r) => switch (c.kind) {
    'properties' =>
      "${'floor_number'.tr} ${r['floor_number']} · ${r['furnishing_type'].toString().tr} · ${r['status'].toString().tr}\n${money(r['rent_amount'])}",
    'tenants' => r['phone'].toString(),
    'contracts' =>
      "${r['status'].toString().tr} · ${'nextDue'.tr} ${c.bill(r).due == null ? 'settled'.tr : isoDay(c.bill(r).due!)}",
    _ =>
      "${money(r['amount'])} · ${r['payment_type'].toString().tr} · ${r['payment_date']}",
  };
  void details(RecordData r) {
    final kind = c.kind, id = r['id'] as int;
    final b = kind == 'contracts' ? c.bill(r) : null;
    Get.bottomSheet(
      Material(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c.title(r),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'close'.tr,
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              for (final e in r.entries.where(
                (e) =>
                    e.value != null &&
                    ![
                      'updated_at',
                      'created_at',
                      'tenant_id',
                      'property_id',
                      'closed_on',
                    ].contains(e.key),
              ))
                ListTile(
                  dense: true,
                  title: Text(e.key.tr),
                  subtitle: Text(
                    [
                          'rent_amount',
                          'deposit_amount',
                          'deposit_paid',
                          'amount',
                        ].contains(e.key)
                        ? money(e.value)
                        : [
                            'payment_type',
                            'status',
                            'payment_method',
                            'furnishing_type',
                          ].contains(e.key)
                        ? e.value.toString().tr
                        : e.value.toString(),
                  ),
                ),
              if (b != null) ...[
                ExpansionTile(
                  title: Text('installments'.tr),
                  children: [
                    for (final item in c.schedule(r))
                      ListTile(
                        title: Text(isoDay(item.due!)),
                        subtitle: Text(item.status.tr),
                        trailing: Text(money(item.balance)),
                      ),
                  ],
                ),
                ListTile(
                  title: Text('nextDue'.tr),
                  subtitle: Text(b.due == null ? 'settled'.tr : isoDay(b.due!)),
                ),
                if (b.days != null)
                  ListTile(
                    title: Text('daysLeft'.tr),
                    subtitle: Text('${b.days}'),
                  ),
                ListTile(
                  title: Text(b.status.tr),
                  subtitle: Text(money(b.balance)),
                ),
              ],
              if (kind == 'tenants') ...[
                Text(
                  'contracts'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (!c.data['contracts']!.any((x) => x['tenant_id'] == id))
                  Text('noRecords'.tr),
                for (final contract in c.data['contracts']!.where(
                  (x) => x['tenant_id'] == id,
                ))
                  ListTile(
                    title: Text(c.leaseLabel(contract)),
                    subtitle: Text(
                      "${contract['start_date']} — ${contract['end_date']} · ${contract['status'].toString().tr}",
                    ),
                  ),
              ],
              if (kind == 'properties' || kind == 'tenants') ...[
                FilledButton(
                  onPressed: () async {
                    Get.back();
                    await openForm(c, row: r);
                  },
                  child: Text('edit'.tr),
                ),
                TextButton(
                  onPressed: () async {
                    if (await confirm('deleteConfirm') &&
                        await c.commit(() => c.catalog.remove(kind, id))) {
                      Get.back();
                      message('deleted');
                    }
                  },
                  child: Text('delete'.tr),
                ),
              ],
              if (kind == 'contracts' && r['status'] == 'active')
                for (final status in ['completed', 'cancelled'])
                  OutlinedButton(
                    onPressed: () async {
                      if (await confirm('endConfirm') &&
                          await c.commit(
                            () => c.catalog.contracts.finish(id, status),
                          )) {
                        Get.back();
                        message('saved');
                      }
                    },
                    child: Text(
                      (status == 'completed' ? 'finish' : 'cancelLease').tr,
                    ),
                  ),
            ],
          ),
        ),
      ),
      isScrollControlled: false,
    );
  }

  Widget filter(String label, List<String> keys, RxString target) =>
      DropdownButton<String>(
        value: target.value,
        items: [
          for (final k in ['all', ...keys])
            DropdownMenuItem(
              value: k,
              child: Text((k == 'all' ? label : k).tr),
            ),
        ],
        onChanged: (v) => target.value = v!,
      );
  @override
  Widget build(BuildContext context) {
    final idx = AppRoutes.tabs.indexOf('/${c.kind}');
    return Scaffold(
      appBar: AppBar(title: Text(c.kind.tr)),
      bottomNavigationBar: MainNav(idx),
      floatingActionButton: Obx(
        () => c.all.isEmpty
            ? const SizedBox.shrink()
            : FloatingActionButton(
                tooltip: addKeys[c.kind]!.tr,
                onPressed: () => openForm(c),
                child: const Icon(Icons.add),
              ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (c.loading.value)
            return const Center(child: CircularProgressIndicator());
          if (c.error.value.isNotEmpty)
            return Center(
              child: TextButton(onPressed: c.load, child: Text('retry'.tr)),
            );
          if (c.all.isEmpty)
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(tabIcons[idx], size: 50),
                  const SizedBox(height: 12),
                  Text('noRecords'.tr),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    icon: const Icon(Icons.add),
                    onPressed: () => openForm(c),
                    label: Text(addKeys[c.kind]!.tr),
                  ),
                ],
              ),
            );
          final visible = c.visible;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
            children: [
              if (c.kind == 'payments')
                ListTile(
                  title: Text('collected'.tr),
                  subtitle: Text(
                    money(
                      c.all.fold<num>(
                        0,
                        (sum, r) => sum + (r['amount'] as num),
                      ),
                    ),
                  ),
                ),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'search'.tr,
                ),
                onChanged: (v) => c.search.value = v,
              ),
              if (c.kind == 'properties')
                Wrap(
                  spacing: 16,
                  children: [
                    filter('allStatus', [
                      'available',
                      'rented',
                      'maintenance',
                    ], c.status),
                    filter('allTypes', [
                      'furnished',
                      'unfurnished',
                    ], c.furnishing),
                  ],
                ),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('noMatches'.tr),
                ),
              for (final r in visible)
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Icon(tabIcons[idx]),
                    title: Text(c.title(r)),
                    subtitle: Text(summary(r)),
                    onTap: () => details(r),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
