import 'package:get_storage/get_storage.dart';
import '../model/gold_price_model.dart';

class LocalService {
  static const _historyKey = 'gold_price_history';
  final _storage = GetStorage();

  List<GoldPriceDayModel> getHistory() {
    final data = _storage.read<List>(_historyKey) ?? [];
    return data
        .map((e) => GoldPriceDayModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  void saveHistory(List<GoldPriceDayModel> history) {
    _storage.write(_historyKey, history.map((h) => h.toJson()).toList());
  }

  void mergeSave(List<GoldPriceDayModel> newData) {
    final existing = getHistory();
    final map = <String, GoldPriceDayModel>{};

    for (final item in existing) {
      map[_dateKey(item.date)] = item;
    }
    for (final item in newData) {
      map[_dateKey(item.date)] = item;
    }

    final merged = map.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    saveHistory(merged);
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
