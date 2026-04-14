import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/gold_price_model.dart';

class ApiService {
  static const _symbol = 'GC%3DF'; // GC=F (Gold Futures)
  static const _baseUrl =
      'https://query1.finance.yahoo.com/v8/finance/chart/$_symbol';

  Future<GoldPriceResponse?> fetchGoldPrice({String range = '1mo'}) async {
    try {
      final uri = Uri.parse('$_baseUrl?interval=1d&range=$range');
      final response = await http.get(uri, headers: {
        'User-Agent':
            'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final result = data['chart']?['result'];
        if (result != null && (result as List).isNotEmpty) {
          return GoldPriceResponse.fromJson(data);
        }
      }
    } catch (e) {
      // Return null on error - caller will use cached data
    }
    return null;
  }
}
