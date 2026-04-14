class GoldPriceDayModel {
  final DateTime date;
  final double price;

  GoldPriceDayModel({required this.date, required this.price});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'price': price,
      };

  factory GoldPriceDayModel.fromJson(Map<String, dynamic> json) =>
      GoldPriceDayModel(
        date: DateTime.parse(json['date']),
        price: (json['price'] as num).toDouble(),
      );
}

class GoldPriceResponse {
  final double currentPrice;
  final double previousClose;
  final double change;
  final double changePercent;
  final List<GoldPriceDayModel> history;

  GoldPriceResponse({
    required this.currentPrice,
    required this.previousClose,
    required this.change,
    required this.changePercent,
    required this.history,
  });

  factory GoldPriceResponse.fromJson(Map<String, dynamic> json) {
    final result = json['chart']['result'][0];
    final meta = result['meta'];

    final currentPrice = (meta['regularMarketPrice'] as num).toDouble();
    final previousClose = (meta['chartPreviousClose'] as num).toDouble();
    final change = currentPrice - previousClose;
    final changePercent = previousClose != 0 ? (change / previousClose) * 100 : 0.0;

    final timestamps = List<dynamic>.from(result['timestamp'] ?? []);
    final closes = List<dynamic>.from(
        result['indicators']?['quote']?[0]?['close'] ?? []);

    final List<GoldPriceDayModel> history = [];
    for (int i = 0; i < timestamps.length; i++) {
      if (i < closes.length && closes[i] != null) {
        history.add(GoldPriceDayModel(
          date: DateTime.fromMillisecondsSinceEpoch(
              (timestamps[i] as int) * 1000),
          price: (closes[i] as num).toDouble(),
        ));
      }
    }

    return GoldPriceResponse(
      currentPrice: currentPrice,
      previousClose: previousClose,
      change: change,
      changePercent: changePercent.toDouble(),
      history: history,
    );
  }
}
