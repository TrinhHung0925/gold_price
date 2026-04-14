import 'package:get/get.dart';
import '../../route.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    Get.offNamed(AppPage.home.routeName);
  }
}
