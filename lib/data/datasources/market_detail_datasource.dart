import 'package:flutter_application/data/enums.dart';
import 'package:flutter_application/data/models/market_detail_models.dart';
import 'package:flutter_application/data/network/api_endpoints.dart';
import 'package:flutter_application/data/network/dio_client.dart';

class MarkectDetailDatasource {
  final DioClient dioClient;

  MarkectDetailDatasource({required this.dioClient});

  Future<MarketDetailResponseModel> getMarketDetail({
    required String symbol,
    required MarketPeriod period,
  }) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.marketDetail(symbol),
      queryParameters: {'period': period.value},
    );

    return MarketDetailResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
