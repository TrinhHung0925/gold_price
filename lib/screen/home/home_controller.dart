import 'package:get/get.dart';
import '../../model/gold_price_model.dart';
import '../../service/api_service.dart';
import '../../service/local_service.dart';

class HomeController extends GetxController {
  final _apiService = ApiService();
  final _localService = LocalService();

  var currentPrice = 0.0.obs;
  var previousClose = 0.0.obs;
  var change = 0.0.obs;
  var changePercent = 0.0.obs;
  var isLoading = true.obs;
  var hasError = false.obs;
  var historyData = <GoldPriceDayModel>[].obs;
  var lastUpdated = ''.obs;
  var selectedDayIndex = Rxn<int>(); // null = không chọn ngày nào

  bool get isPositive => change.value >= 0;

  void selectDay(int index) {
    final data = chartData;
    if (index >= 0 && index < data.length) {
      selectedDayIndex.value = index;
    }
  }

  void clearSelection() {
    selectedDayIndex.value = null;
  }

  GoldPriceDayModel? get selectedDay {
    final idx = selectedDayIndex.value;
    final data = chartData;
    if (idx == null || idx < 0 || idx >= data.length) return null;
    return data[idx];
  }

  GoldPriceDayModel? get selectedDayPrev {
    final idx = selectedDayIndex.value;
    final data = chartData;
    if (idx == null || idx <= 0 || idx >= data.length) return null;
    return data[idx - 1];
  }

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    hasError.value = false;

    // Load cached data first for instant display
    final cached = _localService.getHistory();
    if (cached.isNotEmpty) {
      historyData.assignAll(cached);
    }

    // Fetch fresh data from API
    final response = await _apiService.fetchGoldPrice(range: '1mo');

    if (response != null) {
      currentPrice.value = response.currentPrice;
      previousClose.value = response.previousClose;
      change.value = response.change;
      changePercent.value = response.changePercent;

      // Merge API history into local storage
      if (response.history.isNotEmpty) {
        _localService.mergeSave(response.history);
        historyData.assignAll(_localService.getHistory());
      }

      final now = DateTime.now();
      lastUpdated.value =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    } else {
      // Use cached data if API fails
      if (cached.isNotEmpty) {
        final last = cached.last;
        currentPrice.value = last.price;
        if (cached.length >= 2) {
          final prev = cached[cached.length - 2];
          change.value = last.price - prev.price;
          changePercent.value = prev.price != 0
              ? ((last.price - prev.price) / prev.price) * 100
              : 0;
          previousClose.value = prev.price;
        }
      } else {
        hasError.value = true;
      }
    }

    isLoading.value = false;
  }

  List<GoldPriceDayModel> get chartData {
    final data = historyData.toList();
    if (data.length > 30) return data.sublist(data.length - 30);
    return data;
  }
}
