import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/data/models/market_websocket_models.dart';
import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/data/repositories/market_list_repository.dart';
import 'package:flutter_application/data/repositories/market_websocket_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  StreamSubscription<DollarUpdateModel>? _dollarWebSocketSubscription;
  HomeBloc() : super(HomeInitialState()) {
    on<HomeEvent>((event, emit) async {
      if (event is HomeStartedEvent) {
        try {
          final MarketDollarResponseModel marketDollarResponseModel =
              await marketListRepository.getMarketDollar();
          await marketListRepository.cacheDollar(marketDollarResponseModel);
          final MarketsResponseModel marketsResponseModel =
              await marketListRepository.getMarkets();
          await marketListRepository.cacheMarkets(marketsResponseModel);
          await Future.delayed(const Duration(seconds: 5));
          emit(
            HomeSuccessState(
              dollar: marketDollarResponseModel,
              markets: marketsResponseModel,
            ),
          );
          await _startDollarWebSocket();
        } catch (e) {
          try {
            final MarketDollarResponseModel? marketDollarResponseModelCache =
                await marketListRepository.getCachedDollar();
            final MarketsResponseModel? cachedMarkets =
                await marketListRepository.getCachedMarkets();
            if (marketDollarResponseModelCache == null ||
                cachedMarkets == null) {
              emit(HomeEmptyState());
            } else {
              emit(
                HomeSuccessState(
                  dollar: marketDollarResponseModelCache,
                  markets: cachedMarkets,
                ),
              );
            }
          } catch (e) {
            emit(HomeErrorState(error: e.toString()));
          }
        }
      } else if (event is HomeDollarWebSocketUpdateEvent) {
        if (state is HomeSuccessState) {
          final currentState = state as HomeSuccessState;
          final currentDollar = currentState.dollar;

          final updatedDollar = MarketDollarResponseModel(
            marketModel: MarketModel(
              symbol: currentDollar.marketModel.symbol,
              name: currentDollar.marketModel.name,
              iconPath: currentDollar.marketModel.iconPath,
              price: event.data.price,
              changePercent: event.data.changePercent,
            ),
            chart: event.data.chart,
          );

          emit(
            HomeSuccessState(
              dollar: updatedDollar,
              markets: currentState.markets,
            ),
          );
        }
      }
    });
  }
  Future<void> _startDollarWebSocket() async {
    await _dollarWebSocketSubscription?.cancel();

    _dollarWebSocketSubscription = marketsWebSocketRepository
        .connectDollarWebSocket()
        .listen(
          (data) {
            add(HomeDollarWebSocketUpdateEvent(data: data));
          },
          onError: (error) {
            debugPrint('Dollar WebSocket error: $error');
          },
        );
  }

  @override
  Future<void> close() async {
    await _dollarWebSocketSubscription?.cancel();
    await marketsWebSocketRepository.disconnectDollarWebSocket();

    return super.close();
  }
}
