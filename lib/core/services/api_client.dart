import 'package:get/get.dart';

class ApiClient extends GetConnect {
  final String? Function()? token;
  ApiClient({this.token});
  @override
  void onInit() {
    super.onInit();
    httpClient.addRequestModifier<dynamic>((request) {
      final value = token?.call();
      if (value != null) request.headers['Authorization'] = 'Bearer $value';
      return request;
    });
  }
}
