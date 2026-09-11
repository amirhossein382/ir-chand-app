import 'package:flutter_application/data/datasources/market_websocket_datasource.dart';
import 'package:flutter_application/data/models/market_websocket_models.dart';
import 'package:flutter_application/data/network/api_config.dart';

final MarketsWebSocketRepository marketsWebSocketRepository =
    MarketsWebSocketRepository(
      webSocketDataSource: MarketsWebSocketDataSource(
        baseUrl: ApiConfig.webSocketBaseUrl,
      ),
    );

abstract interface class IMarketsWebSocketRepository {
  Stream<MarketUpdateModel> connectMarketsWebSocket();

  Stream<DollarUpdateModel> connectDollarWebSocket();

  Future<void> disconnectMarketsWebSocket();

  Future<void> disconnectDollarWebSocket();
}

class MarketsWebSocketRepository implements IMarketsWebSocketRepository {
  MarketsWebSocketRepository({required this.webSocketDataSource});

  final IMarketWebSocketDataSource webSocketDataSource;

  @override
  Stream<DollarUpdateModel> connectDollarWebSocket() {
    return webSocketDataSource.connectDollar();
  }

  @override
  Stream<MarketUpdateModel> connectMarketsWebSocket() {
    return webSocketDataSource.connectMarkets();
  }

  @override
  Future<void> disconnectDollarWebSocket() {
    return webSocketDataSource.disconnectDollar();
  }

  @override
  Future<void> disconnectMarketsWebSocket() {
    return webSocketDataSource.disconnectMarkets();
  }
}
