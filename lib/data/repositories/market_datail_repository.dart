import 'package:flutter_application/data/enums.dart';
import 'package:flutter_application/data/models/market_detail_models.dart';

abstract interface class IMarketDetailRepository {
  Future<MarketDetailResponseModel> getMarketDetail({
    required String symbol,
    required MarketPeriod period,
  });
}

class MarketDetailRepository implements IMarketDetailRepository {
  final MarketDetailRepository dataSource;

  MarketDetailRepository({required this.dataSource});

  @override
  Future<MarketDetailResponseModel> getMarketDetail({
    required String symbol,
    required MarketPeriod period,
  }) {
    return dataSource.getMarketDetail(symbol: symbol, period: period);
  }
}
