// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/about_controller.dart';

class AboutScreen extends GetView<AboutController> {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('about'.tr)),
    body: ListView(
      padding: const EdgeInsets.all(28),
      children: [
        Image.asset('assets/images/sakani.png', height: 100),
        Text(
          'sakani'.tr,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        Text(
          (controller.section == 'application' ? 'aboutText' : 'unknownSection')
              .tr,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
