import 'dart:convert';

import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/data/network/api_endpoints.dart';
import 'package:flutter_application/data/network/dio_client.dart';
import 'package:hive_flutter/adapters.dart';

abstract interface class IMarketListDataSource {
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

class MarketsListDataSource implements IMarketListDataSource {
  static const String boxName = 'markets_cache';
  static const String marketsKey = 'markets';
  static const String dollarKey = 'dollar';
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

  @override
  Future<void> cacheMarkets(MarketsResponseModel markets) async {
    final box = await Hive.openBox<String>(boxName);

    await box.put(marketsKey, jsonEncode(markets.toJson()));
  }

  @override
  Future<MarketsResponseModel?> getCachedMarkets() async {
    final box = await Hive.openBox<String>(boxName);

    final cachedData = box.get(marketsKey);

    if (cachedData == null) {
      return null;
    }

    return MarketsResponseModel.fromJson(
      jsonDecode(cachedData) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> cacheDollar(MarketDollarResponseModel dollar) async {
    final box = await Hive.openBox<String>(boxName);

    await box.put(dollarKey, jsonEncode(dollar.toJson()));
  }

  @override
  Future<MarketDollarResponseModel?> getCachedDollar() async {
    final box = await Hive.openBox<String>(boxName);

    final cachedData = box.get(dollarKey);

    if (cachedData == null) {
      return null;
    }

    return MarketDollarResponseModel.fromJson(
      jsonDecode(cachedData) as Map<String, dynamic>,
    );
  }
}
