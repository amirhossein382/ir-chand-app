import 'package:flutter_application/data/models/market_detail_models.dart';

class MarketModel {
  final String symbol;
  final String name;
  final String iconPath;
  final int price;
  final double changePercent;

  const MarketModel({
    required this.symbol,
    required this.name,
    required this.iconPath,
    required this.price,
    required this.changePercent,
  });

  factory MarketModel.fromJson(Map<String, dynamic> json) {
    return MarketModel(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      iconPath: json['icon_path'] as String,
      price: (json['price'] as num).toInt(),
      changePercent: (json['change_percent'] as num).toDouble(),
    );
  }
  

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'icon_path': iconPath,
      'price': price,
      'change_percent': changePercent,
    };
  }
}

class MarketsResponseModel {
  final List<MarketModel> items;
  final int? nextCursor;
  final bool hasNext;

  const MarketsResponseModel({
    required this.items,
    required this.nextCursor,
    required this.hasNext,
  });

  factory MarketsResponseModel.fromJson(Map<String, dynamic> json) {
    return MarketsResponseModel(
      items: (json['items'] as List<dynamic>)
          .map((item) => MarketModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      nextCursor: json['next_cursor'] as int?,
      hasNext: json['has_next'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
      'next_cursor': nextCursor,
      'has_next': hasNext,
    };
  }
}

class MarketDollarResponseModel {
  final MarketModel marketModel;
  final MarketDetailResponseModel chart;

  MarketDollarResponseModel({required this.chart, required this.marketModel});

  factory MarketDollarResponseModel.fromJson(Map<String, dynamic> json) {
    return MarketDollarResponseModel(
      chart: MarketDetailResponseModel.fromJson(
        json['chart'] as Map<String, dynamic>,
      ),
      marketModel: MarketModel.fromJson(json),
    );
  }
   Map<String, dynamic> toJson() {
    return {
      ...marketModel.toJson(),
      'chart': chart.toJson(),
    };
  }
}
