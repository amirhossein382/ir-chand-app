import 'package:flutter_application/data/datasources/market_list_datasource.dart';
import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/data/network/dio_client.dart';

final MarketListRepository marketListRepository = MarketListRepository(
  dataSource: MarketsListDataSource(dioClient: DioClient()),
);

abstract interface class IMarketListRepository {
  Future<MarketsResponseModel> getMarkets({
    String category = 'all',
    int cursor = 0,
    int limit = 20,
  });

  Future<MarketDollarResponseModel> getMarketDollar();
  Future<MarketsResponseModel?> getCachedMarkets();
  Future<void> cacheMarkets(MarketsResponseModel markets);
  Future<void> cacheDollar(MarketDollarResponseModel dollar);
  Future<MarketDollarResponseModel?> getCachedDollar();
}

class MarketListRepository implements IMarketListRepository {
  final MarketsListDataSource dataSource;

  MarketListRepository({required this.dataSource});

  @override
  Future<MarketsResponseModel> getMarkets({
    String category = 'all',
    int cursor = 0,
    int limit = 20,
  }) async {
    return await dataSource.getMarkets(
      category: category,
      cursor: cursor,
      limit: limit,
    );
  }

  @override
  Future<MarketDollarResponseModel> getMarketDollar() async {
    return await dataSource.getMarketDollar();
  }

  @override
  Future<void> cacheDollar(MarketDollarResponseModel dollar) async {
    return await dataSource.cacheDollar(dollar);
  }

  @override
  Future<void> cacheMarkets(MarketsResponseModel markets) async {
    return await dataSource.cacheMarkets(markets);
  }

  @override
  Future<MarketDollarResponseModel?> getCachedDollar() async {
    return await dataSource.getCachedDollar();
  }

  @override
  Future<MarketsResponseModel?> getCachedMarkets() async {
    return await dataSource.getCachedMarkets();
  }
}
