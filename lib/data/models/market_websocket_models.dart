import 'package:flutter_application/data/models/market_detail_models.dart';

class MarketUpdateItemModel {
  final String symbol;
  final int price;
  final double changePercent;

  const MarketUpdateItemModel({
    required this.symbol,
    required this.price,
    required this.changePercent,
  });

  factory MarketUpdateItemModel.fromJson(Map<String, dynamic> json) {
    return MarketUpdateItemModel(
      symbol: json['symbol'] as String,
      price: (json['price'] as num).toInt(),
      changePercent: (json['change_percent'] as num).toDouble(),
    );
  }
}

class MarketUpdateModel {
  final List<MarketUpdateItemModel> items;

  const MarketUpdateModel({required this.items});

  factory MarketUpdateModel.fromJson(Map<String, dynamic> json) {
    return MarketUpdateModel(
      items: (json['items'] as List)
          .map(
            (item) =>
                MarketUpdateItemModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class DollarUpdateModel {
  final String symbol;
  final int price;
  final double changePercent;
  final MarketDetailResponseModel chart;

  const DollarUpdateModel({
    required this.symbol,
    required this.price,
    required this.changePercent,
    required this.chart,
  });

  factory DollarUpdateModel.fromJson(Map<String, dynamic> json) {
    return DollarUpdateModel(
      symbol: json['symbol'] as String,
      price: (json['price'] as num).toInt(),
      changePercent: (json['change_percent'] as num).toDouble(),
      chart: MarketDetailResponseModel.fromJson(
        json['chart'] as Map<String, dynamic>,
      ),
    );
  }
}

class MarketWebSocketMessage {
  final String type;
  final MarketUpdateModel? update;

  const MarketWebSocketMessage({required this.type, this.update});

  factory MarketWebSocketMessage.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;

    return MarketWebSocketMessage(
      type: type,
      update: type == 'market_update' ? MarketUpdateModel.fromJson(json) : null,
    );
  }
}
