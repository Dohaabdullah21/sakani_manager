# سكني | Sakani

تطبيق Android محلي لإدارة عمارة سكنية واحدة. يبدأ بسجل فارغ وبواجهة عربية. من لوحة التحكم أضف شقة ومستأجرًا، ثم أنشئ عقدًا وسجّل التحصيل بالريال اليمني. يمكن إدخال مجموعة بيانات مترابطة للعرض الجامعي من الإعدادات.

## التشغيل على Windows وVS Code

1. فك ضغط الحزمة وافتح مجلد `sakani_manager` الذي يحتوي على `pubspec.yaml`.
2. ثبّت Flutter المستقر (إصدار التطوير 3.50.1)، وأضف `flutter/bin` إلى PATH. ثبّت إضافتي Flutter وDart في VS Code.
3. من Android Studio ثبّت Android SDK Platform 36 وPlatform Tools وCommand-line Tools. يحتاج Gradle إلى JDK كامل؛ يمكن استخدام JDK 21 أو JDK المرفق مع إصدار حديث من Android Studio.
4. افتح Terminal داخل مجلد المشروع وشغّل الأوامر التالية. يحتاج تجهيز الاعتماديات وأدوات البناء أول مرة إلى الإنترنت.

```powershell
flutter doctor -v
flutter doctor --android-licenses
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

**Android Emulator** — من Device Manager في Android Studio أنشئ جهازًا افتراضيًا يعمل بنظام Android 7.0 أو أحدث، ثم شغّله واختره من شريط الحالة في VS Code واضغط F5.

**LDPlayer** — اختر نسخة Android حديثة تدعم 64 بت. فعّل تصحيح ADB المحلي من إعدادات المحاكي وأعد تشغيله. استخدم منفذ المثيل الذي يعرضه LDPlayer، مثل `adb connect 127.0.0.1:5555` إذا كان هذا هو منفذه. اعرض الأجهزة عبر `flutter devices` ثم استخدم `flutter run -d DEVICE_ID` مع المعرّف الظاهر.

**ملف التثبيت** — نفّذ `flutter build apk --debug`. يوجد الناتج في `build/app/outputs/flutter-apk/app-debug.apk`.

## استخدام التطبيق أثناء العرض

- أضف شقة في الدور 1 برقم 1 ليظهر رمزها `1_1`. اختر التأثيث والحالة وأدخل الإيجار والحي وبيانات المالك. افتح البطاقة للتفاصيل أو التعديل أو الحذف.
- أضف المستأجر ثم أنشئ العقد من الإجراءات السريعة. تعرض قائمة الشقق المتاحة وحدها. ينسخ النموذج إيجار الشقة ويمكن تعديل قيمة العقد.
- افتح تفاصيل العقد لمراجعة مواعيد الدفعات ورصيد القسط التالي. يسدد مبلغ الإيجار أقدم قسط أولًا. يوقف الإنهاء أو الإلغاء احتساب الدورات التالية.
- اختر العقد وطريقة الدفع. يعرض التحويل حقل رقم العملية الاختياري. تظهر دفعة التأمين ضمن التحصيل العام، وتحتسب بطاقة إيرادات الرئيسية الإيجارات فقط.
- من الإعدادات اختر اللغة والثيم وحدّد رمزًا من 4 إلى 8 أرقام. أغلق عملية التطبيق وافتحه للتحقق من شاشة القفل. يتطلب تغيير الرمز أو تعطيله إدخال الرمز الحالي.

## دليل المجلدات

| المكان | المحتوى |
|---|---|
| android/ | مشروع Gradle وActivity وأيقونات Android |
| assets/images/ | شعار سكني |
| lib/core/ | الخدمات والتخزين والثيم والترجمة والحساب والنماذج المشتركة |
| lib/features/ | وحدات الشقق والمستأجرين والعقود والمدفوعات والإعدادات وباقي الشاشات |
| lib/routes/ | المسارات والحارس والحقن الأولي |
| test/ | اختبارات الوحدات والواجهات وSQLite وبيانات الاختبار المعزولة |
| docs/ | المخطط التنفيذي ووثائق المعمارية وقواعد الحساب |

## متطلبات Flutter 2 العشرة

| المتطلب | التطبيق داخل المشروع |
|---|---|
| 1. Clean Architecture | لكل وحدة بيانات كيان وعقد مستودع في domain وتنفيذ محلي في data وواجهة في presentation. |
| 2. GetX Services | يبدأ main.dart بتهيئة StorageService عبر Get.putAsync ثم يسجل SessionService بصورة دائمة. |
| 3. Settings Repository | features/settings/domain/repositories وdata/repositories يعزلان قراءة وكتابة الإعدادات عن Controllers. |
| 4. Dependency Injection | routes/initial_binding.dart يسجل المصانع باستخدام lazyPut وfenix. لكل مسار Binding، ويستخدم About صيغة BindingsBuilder. |
| 5. Localization | core/locale/strings.dart، مفاتيح .tr، قائمة لغات Get.bottomSheet ثم Get.updateLocale. |
| 6. Theme | settings_controller.dart يدير RxBool وWorker من نوع ever. يراقب Obx مفتاح التبديل ويطبّق Get.changeThemeMode المظهر. |
| 7. PIN | pin_controller.dart وpin_vault.dart وroutes/pin_guard.dart تنفذ الإدخال والتحقق والحماية. |
| 8. HomeController | StateMixin وcontroller.obx لحالات العرض، وGetBuilder مع update لمجموعة statistics. |
| 9. Navigation | app_pages.dart وapp_routes.dart، مسار about/:section، وGet.parameters في AboutController، وصفحة 404. |
| 10. API Client | core/services/api_client.dart يعرّف GetConnect قابلًا لحقن مزوّد رمز المصادقة. |

تستخدم جداول الشقق والمستأجرين والعقود والمدفوعات علاقات ومفاتيح خارجية وفهارس. راجع [شرح قاعدة البيانات](docs/database_design.md) و[المخطط التنفيذي](docs/schema.sql).

## معالجة مشكلات التشغيل

| العارض | الإجراء |
|---|---|
| Flutter غير معروف في Terminal | تحقق من PATH وأعد فتح VS Code. |
| لم يظهر المحاكي | راجع adb devices، وأعد تشغيل خادم adb، وتحقق من خيار التصحيح في المحاكي. |
| تعذر بناء Android | راجع flutter doctor -v وتراخيص SDK وتوفر JDK كامل ومساحة لأدوات NDK وGradle. |
| تعذر تنزيل الاعتماديات عند الإعداد | افحص اتصال الجهاز بمستودعات pub.dev وGoogle Maven وGradle ثم أعد الأمر. |
| لا تظهر شقة في نموذج العقد | تحقق من حالة الشقة ووجود مستأجر. أنهِ العقد السابق قبل إعادة التأجير. |
| تعذر حذف سجل | تحتفظ قاعدة البيانات بعلاقات العقود وسجل التحصيل حتى بعد الإنهاء. |
