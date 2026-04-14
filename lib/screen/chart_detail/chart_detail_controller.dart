import 'package:get/get.dart';
import '../../model/gold_price_model.dart';
import '../../service/api_service.dart';
import '../../service/local_service.dart';

enum ChartRange {
  week('5d', '5 Ngày'),
  month('1mo', '1 Tháng'),
  threeMonth('3mo', '3 Tháng'),
  sixMonth('6mo', '6 Tháng'),
  year('1y', '1 Năm');

  const ChartRange(this.apiRange, this.label);
  final String apiRange;
  final String label;
}

class ChartDetailController extends GetxController {
  final _apiService = ApiService();
  final _localService = LocalService();

  var selectedRange = ChartRange.month.obs;
  var allData = <GoldPriceDayModel>[].obs;
  var isLoading = false.obs;
  var selectedIndex = Rxn<int>();

  @override
  void onInit() {
    super.onInit();
    // Load cached data first
    final cached = _localService.getHistory();
    if (cached.isNotEmpty) allData.assignAll(cached);
    fetchRange(ChartRange.month);
  }

  Future<void> fetchRange(ChartRange range) async {
    selectedRange.value = range;
    selectedIndex.value = null;
    isLoading.value = true;

    final response = await _apiService.fetchGoldPrice(range: range.apiRange);
    if (response != null && response.history.isNotEmpty) {
      _localService.mergeSave(response.history);
      allData.assignAll(response.history);
    }

    isLoading.value = false;
  }

  void selectIndex(int index) {
    if (index >= 0 && index < allData.length) {
      selectedIndex.value = index;
    }
  }

  void clearSelection() => selectedIndex.value = null;

  GoldPriceDayModel? get selectedDay {
    final idx = selectedIndex.value;
    if (idx == null || idx >= allData.length) return null;
    return allData[idx];
  }

  GoldPriceDayModel? get selectedDayPrev {
    final idx = selectedIndex.value;
    if (idx == null || idx <= 0) return null;
    return allData[idx - 1];
  }

  double get minPrice {
    if (allData.isEmpty) return 0;
    return allData.map((d) => d.price).reduce((a, b) => a < b ? a : b);
  }

  double get maxPrice {
    if (allData.isEmpty) return 0;
    return allData.map((d) => d.price).reduce((a, b) => a > b ? a : b);
  }

  double get overallChange {
    if (allData.length < 2) return 0;
    return allData.last.price - allData.first.price;
  }

  double get overallChangePercent {
    if (allData.length < 2 || allData.first.price == 0) return 0;
    return (overallChange / allData.first.price) * 100;
  }
}
