import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/data/network/api_endpoints.dart';
import 'package:flutter_application/data/network/dio_client.dart';

abstract interface class IMarketListDataSource {
  Future<MarketsResponseModel> getMarkets({
    String category = 'all',
    int cursor = 0,
    int limit = 20,
  });

  Future<MarketDollarResponseModel> getMarketDollar();
}

class MarketsListDataSource implements IMarketListDataSource {
  final DioClient dioClient;

  MarketsListDataSource({required this.dioClient});

  @override
  Future<MarketsResponseModel> getMarkets({
    String category = 'all',
    int cursor = 0,
    int limit = 20,
  }) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.markets,
      queryParameters: {'category': category, 'cursor': cursor, 'limit': limit},
    );

    return MarketsResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<MarketDollarResponseModel> getMarketDollar() async {
    final response = await dioClient.dio.get(ApiEndpoints.marketDollar());
    return MarketDollarResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
