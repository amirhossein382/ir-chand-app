import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/data/enums.dart';
import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/data/repositories/market_list_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'markets_event.dart';
part 'markets_state.dart';

String category = "all";

class MarketsBloc extends Bloc<MarketsEvent, MarketsState> {
  MarketsBloc() : super(MarketsInitialState()) {
    on<MarketsEvent>((event, emit) async {
      if (event is MarketInitialEvent) {
        try {
          final MarketsResponseModel marketsResponseModel =
              await marketListRepository.getMarkets();
          await marketListRepository.cacheMarkets(marketsResponseModel);
          await Future.delayed(const Duration(seconds: 5));
          emit(MarketsSuccessState(data: marketsResponseModel));
        } catch (e) {
          try {
            final MarketsResponseModel? cachedMarkets =
                await marketListRepository.getCachedMarkets();
            if (cachedMarkets == null) {
              emit(MarketsEmptyState());
            } else {
              emit(MarketsSuccessState(data: cachedMarkets));
            }
          } catch (e) {
            emit(MarketsErrorState(error: e.toString()));
          }
        }
      } else if (event is MarketsCategoryChangedEvent) {
        emit(MarketsCategoryChangedLoadingState());
        try {
          category = event.category.value.toLowerCase();
          final markets = await marketListRepository.getMarkets(
            category: event.category.value.toLowerCase(),
          );
          emit(MarketsCategoryChangedSuccessState(data: markets));
        } catch (e) {
          debugPrint(event.category.value);
          debugPrint(e.toString());
          emit(MarketsCategoryChangedErrorState(error: e.toString()));
        }
      } else if (event is MarketsLoadMoreEvent) {
        try {
          final MarketsResponseModel marketsResponseModel =
              await marketListRepository.getMarkets(
                category: category,
                cursor: event.nextCursor,
              );
          event.completer.complete();
          emit(MarketsLoadMoreSuccessState(data: marketsResponseModel));
        } catch (e) {
          event.completer.completeError(e);
          emit(MarketsLoadMoreErrorState(error: e.toString()));
        }
      }
    });
  }
}
