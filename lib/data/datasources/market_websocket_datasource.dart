import 'dart:convert';

import 'package:flutter_application/data/models/market_websocket_models.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

abstract interface class IMarketWebSocketDataSource {
  Stream<MarketUpdateModel> connectMarkets();

  Stream<DollarUpdateModel> connectDollar();

  Future<void> disconnectMarkets();

  Future<void> disconnectDollar();
}

class MarketsWebSocketDataSource implements IMarketWebSocketDataSource {
  MarketsWebSocketDataSource({required this.baseUrl});

  final String baseUrl;

  WebSocketChannel? _marketsChannel;
  WebSocketChannel? _dollarChannel;

  @override
  Stream<MarketUpdateModel> connectMarkets() {
    final uri = Uri.parse('$baseUrl/ws/markets');

    _marketsChannel = WebSocketChannel.connect(uri);

    return _marketsChannel!.stream.map((event) {
      final json = jsonDecode(event as String) as Map<String, dynamic>;

      return MarketUpdateModel.fromJson(json);
    });
  }

  @override
  Stream<DollarUpdateModel> connectDollar() {
    final uri = Uri.parse('$baseUrl/ws/dollar');

    _dollarChannel = WebSocketChannel.connect(uri);

    return _dollarChannel!.stream.map((event) {
      final json = jsonDecode(event as String) as Map<String, dynamic>;

      return DollarUpdateModel.fromJson(json['data'] as Map<String, dynamic>);
    });
  }

  @override
  Future<void> disconnectMarkets() async {
    await _marketsChannel?.sink.close();
    _marketsChannel = null;
  }

  @override
  Future<void> disconnectDollar() async {
    await _dollarChannel?.sink.close();
    _dollarChannel = null;
  }
}
