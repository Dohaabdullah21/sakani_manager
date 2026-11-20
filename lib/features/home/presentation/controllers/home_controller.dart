import 'dart:async';
import 'package:get/get.dart';
import '../../domain/repositories/dashboard_repository.dart';

class HomeController extends GetxController
    with StateMixin<Map<String, Object?>> {
  final DashboardRepository repo;
  HomeController(this.repo);
  Timer? timer;
  @override
  void onInit() {
    super.onInit();
    refreshData();
    timer = Timer.periodic(const Duration(minutes: 1), (_) => refreshData());
  }

  Future<void> refreshData() async {
    try {
      final totals = await repo.totals();
      if (isClosed) return;
      change(
        totals,
        status: totals['properties'] == 0 && totals['tenants'] == 0
            ? RxStatus.empty()
            : RxStatus.success(),
      );
      update(['statistics']);
    } catch (e) {
      if (!isClosed) change(null, status: RxStatus.error('failure'));
    }
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}
