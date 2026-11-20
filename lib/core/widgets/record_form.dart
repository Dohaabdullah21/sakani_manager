// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/rental_catalog.dart';
import '../utils/billing.dart';
import 'catalog_controller.dart';
import 'feedback.dart';

const addKeys = {
  'properties': 'addProperty',
  'tenants': 'addTenant',
  'contracts': 'addContract',
  'payments': 'addPayment',
};
Future<void> openForm(CatalogController c, {RecordData? row}) async {
  if (c.kind == 'contracts' &&
      (!(c.data['properties'] ?? []).any((r) => r['status'] == 'available') ||
          (c.data['tenants'] ?? []).isEmpty)) {
    message('leaseNeeds', error: true);
    return;
  }
  if (c.kind == 'payments' && (c.data['contracts'] ?? []).isEmpty) {
    message('needsContract', error: true);
    return;
  }
  await Get.bottomSheet<void>(
    RecordForm(c, row),
    isScrollControlled: true,
    ignoreSafeArea: false,
  );
}

class RecordForm extends StatefulWidget {
  final CatalogController c;
  final RecordData? row;
  const RecordForm(this.c, this.row, {super.key});
  @override
  State<RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<RecordForm> {
  final form = GlobalKey<FormState>();
  final fields = <String, TextEditingController>{};
  late final RecordData v;
  CatalogController get c => widget.c;
  @override
  void initState() {
    super.initState();
    v = {...?(widget.row)};
    final now = DateTime.now();
    switch (c.kind) {
      case 'properties':
        v.putIfAbsent('furnishing_type', () => 'unfurnished');
        v.putIfAbsent('status', () => 'available');
      case 'contracts':
        v.addAll({
          'start_date': isoDay(now),
          'end_date': isoDay(day(now).add(const Duration(days: 360))),
          'deposit_amount': 0,
        });
      case 'payments':
        v.addAll({
          'payment_date': isoDay(now),
          'payment_method': 'cash',
          'payment_type': 'rent',
        });
    }
  }

  @override
  void dispose() {
    for (final f in fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  TextEditingController input(String k) => fields.putIfAbsent(
    k,
    () => TextEditingController(text: v[k]?.toString() ?? ''),
  );
  Widget field(
    String k, {
    bool optional = false,
    bool integer = false,
    bool amount = false,
    bool phone = false,
  }) {
    return TextFormField(
      controller: input(k),
      keyboardType: integer
          ? TextInputType.number
          : amount
          ? const TextInputType.numberWithOptions(decimal: true)
          : phone
          ? TextInputType.phone
          : TextInputType.text,
      decoration: InputDecoration(labelText: k.tr),
      onChanged: integer ? (_) => setState(() {}) : null,
      validator: (raw) {
        final s = raw?.trim() ?? '';
        if (s.isEmpty) return optional ? null : 'required'.tr;
        if (integer &&
            (int.tryParse(s) == null ||
                int.parse(s) < (k == 'floor_number' ? 0 : 1)))
          return 'invalidRecord'.tr;
        if (amount &&
            (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(s) ||
                double.tryParse(s) == null ||
                double.parse(s) < (k == 'deposit_amount' ? 0 : 0.01)))
          return 'invalidAmount'.tr;
        return null;
      },
      onSaved: (raw) {
        final s = raw!.trim();
        v[k] = s.isEmpty
            ? null
            : integer
            ? int.parse(s)
            : amount
            ? double.parse(s)
            : s;
      },
    );
  }

  Widget choice(String k, Map<Object, String> options) {
    return DropdownButtonFormField<Object>(
      initialValue: v[k],
      isExpanded: true,
      decoration: InputDecoration(labelText: k.tr),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      validator: (n) => n == null ? 'required'.tr : null,
      onChanged: (n) => setState(() {
        v[k] = n;
        if (k == 'property_id')
          input('rent_amount').text = c
              .byId('properties', n)['rent_amount']
              .toString();
      }),
    );
  }

  Widget options(String k, List<String> keys) =>
      choice(k, {for (final x in keys) x: x.tr});
  Widget date(String k) => OutlinedButton.icon(
    icon: const Icon(Icons.event),
    label: Text("${k.tr}  ${v[k]}"),
    onPressed: () async {
      final d = await showDatePicker(
        context: context,
        initialDate: DateTime.parse(v[k] as String),
        firstDate: DateTime(1900),
        lastDate: DateTime(2200),
      );
      if (d != null && mounted) setState(() => v[k] = isoDay(d));
    },
  );
  List<Widget> get contents => switch (c.kind) {
    'properties' => [
      field('floor_number', integer: true),
      field('apartment_number', integer: true),
      Text(
        "${'apartment_code'.tr}   ${input('floor_number').text}_${input('apartment_number').text}",
      ),
      options('furnishing_type', ['unfurnished', 'furnished']),
      options('status', ['available', 'rented', 'maintenance']),
      field('rent_amount', amount: true),
      field('area_name'),
      field('owner_name'),
      field('owner_phone', phone: true),
      field('description', optional: true),
    ],
    'tenants' => [
      field('full_name'),
      field('phone', phone: true),
      field('identity_number', optional: true),
      field('address', optional: true),
      field('notes', optional: true),
    ],
    'contracts' => [
      choice('property_id', {
        for (final r in c.data['properties']!.where(
          (r) => r['status'] == 'available',
        ))
          r['id']!: r['apartment_code'].toString(),
      }),
      choice('tenant_id', {
        for (final r in c.data['tenants']!) r['id']!: r['full_name'].toString(),
      }),
      date('start_date'),
      date('end_date'),
      Text('cycle'.tr),
      field('rent_amount', amount: true),
      field('deposit_amount', amount: true),
      field('notes', optional: true),
    ],
    _ => [
      choice('contract_id', {
        for (final r in c.data['contracts']!)
          r['id']!: '#${r['id']} · ${c.leaseLabel(r)}',
      }),
      options('payment_type', ['rent', 'deposit', 'other']),
      field('amount', amount: true),
      date('payment_date'),
      options('payment_method', ['cash', 'bank', 'transfer']),
      if (v['payment_method'] != 'cash')
        field('reference_number', optional: true),
      field('notes', optional: true),
    ],
  };
  Future<void> save() async {
    if (c.saving.value || !form.currentState!.validate()) return;
    form.currentState!.save();
    final values = Map<String, Object?>.from(v)
      ..remove('id')
      ..remove('created_at')
      ..remove('updated_at');
    if (await c.commit(
          () => c.catalog.save(c.kind, values, id: widget.row?['id'] as int?),
        ) &&
        mounted) {
      Get.back();
      message('saved');
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: Material(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .88,
          ),
          child: Form(
            key: form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          (widget.row == null ? addKeys[c.kind]! : 'edit').tr,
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
                  for (final w in contents)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: w,
                    ),
                  Obx(
                    () => FilledButton(
                      onPressed: c.saving.value ? null : save,
                      child: Text('save'.tr),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
