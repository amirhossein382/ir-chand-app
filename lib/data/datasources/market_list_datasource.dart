import 'package:flutter_application/data/markets_models.dart';
import 'package:flutter_application/data/network/api_endpoints.dart';
import 'package:flutter_application/data/network/dio_client.dart';

class MarketsListDataSource {
  final DioClient dioClient;

  MarketsListDataSource({required this.dioClient});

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
}
