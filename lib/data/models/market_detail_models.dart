class MarketPointModel {
  final int time;
  final double price;
  final double? high;
  final double? low;

  const MarketPointModel({
    required this.time,
    required this.price,
    this.high,
    this.low,
  });

  factory MarketPointModel.fromJson(Map<String, dynamic> json) {
    return MarketPointModel(
      time: json['time'] as int,
      price: (json['price'] as num).toDouble(),
      high: (json['high'] as num?)?.toDouble(),
      low: (json['low'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'time': time, 'price': price, 'high': high, 'low': low};
  }
}

class MarketDetailResponseModel {
  final double? high;
  final double? low;
  final List<MarketPointModel> points;

  const MarketDetailResponseModel({this.high, this.low, required this.points});

  factory MarketDetailResponseModel.fromJson(Map<String, dynamic> json) {
    return MarketDetailResponseModel(
      high: (json['high'] as num?)?.toDouble(),
      low: (json['low'] as num?)?.toDouble(),
      points: (json['points'] as List<dynamic>)
          .map(
            (point) => MarketPointModel.fromJson(point as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'high': high,
      'low': low,
      'points': points.map((point) => point.toJson()).toList(),
    };
  }
}
