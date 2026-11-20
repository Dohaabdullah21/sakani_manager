// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/navigation.dart';
import '../../../../core/widgets/record_form.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/display.dart';
import '../controllers/home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          Image.asset('assets/images/sakani.png', width: 36),
          const SizedBox(width: 10),
          Text('sakani'.tr),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'settings'.tr,
          onPressed: () async {
            await Get.toNamed('/settings');
            await controller.refreshData();
          },
          icon: const Icon(Icons.tune),
        ),
      ],
    ),
    bottomNavigationBar: const MainNav(0),
    body: SafeArea(
      child: controller.obx(
        (s) => dashboard(context, s!),
        onLoading: const Center(child: CircularProgressIndicator()),
        onEmpty: Builder(
          builder: (ctx) => dashboard(ctx, controller.state ?? {}),
        ),
        onError: (_) => Center(
          child: TextButton(
            onPressed: controller.refreshData,
            child: Text('retry'.tr),
          ),
        ),
      ),
    ),
  );
  Widget dashboard(
    BuildContext context,
    Map<String, Object?> data,
  ) => RefreshIndicator(
    onRefresh: controller.refreshData,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      children: [
        Text('home'.tr, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.navy,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.slate),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.apartment_rounded,
                color: AppTheme.sand,
                size: 36,
              ),
              const SizedBox(height: 16),
              Text('revenue'.tr, style: const TextStyle(color: Colors.white70)),
              Text(
                money(data['revenue'] ?? 0),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 34,
                ),
              ),
              const Divider(color: AppTheme.slate),
              Text(
                "${'activeContracts'.tr}  ·  ${data['active'] ?? 0}",
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GetBuilder<HomeController>(
          id: 'statistics',
          builder: (c) => LayoutBuilder(
            builder: (ctx, box) => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final key in [
                  'properties',
                  'available',
                  'rented',
                  'active',
                ])
                  SizedBox(
                    width: box.maxWidth < 270
                        ? box.maxWidth
                        : (box.maxWidth - 10) / 2,
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${c.state?[key] ?? 0}',
                              style: Theme.of(ctx).textTheme.headlineSmall,
                            ),
                            Text(
                              (key == 'active' ? 'activeContracts' : key).tr,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('quick'.tr, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final e in addKeys.entries)
          Card(
            child: ListTile(
              leading: Icon(tabIcons[addKeys.keys.toList().indexOf(e.key) + 1]),
              title: Text(e.value.tr),
              trailing: const Icon(Icons.add),
              onTap: () => Get.offAllNamed('/${e.key}', arguments: 'add'),
            ),
          ),
        if (data['properties'] == 0 && data['tenants'] == 0)
          Text('homeEmpty'.tr),
      ],
    ),
  );
}
