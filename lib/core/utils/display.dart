import 'package:get/get.dart';
import 'package:intl/intl.dart';

String money(Object? n) =>
    "${NumberFormat('#,##0.##', Get.locale?.languageCode ?? 'ar').format(n as num)} ${'yer'.tr}";
