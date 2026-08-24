import 'package:flutter_application/data/datasources/market_list_datasource.dart';
import 'package:flutter_application/data/markets_models.dart';

abstract interface class IMarketListRepository {
  Future<MarketsResponseModel> getMarkets({
    String category = 'all',
    int cursor = 0,
    int limit = 20,
  });
}

class MarketListRepository implements IMarketListRepository {
  final MarketsListDataSource dataSource;

  MarketListRepository({required this.dataSource});

  @override
  Future<MarketsResponseModel> getMarkets({
    String category = 'all',
    int cursor = 0,
    int limit = 20,
  }) {
    return dataSource.getMarkets(
      category: category,
      cursor: cursor,
      limit: limit,
    );
  }
}
