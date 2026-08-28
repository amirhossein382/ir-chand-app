import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/data/enums.dart';
import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/data/repositories/market_list_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'markets_event.dart';
part 'markets_state.dart';

class MarketsBloc extends Bloc<MarketsEvent, MarketsState> {
  MarketsBloc() : super(MarketsInitialState()) {
    on<MarketsEvent>((event, emit) async {
      if (event is MarketInitialEvent) {
        try {
          final MarketsResponseModel marketDollarResponseModel =
              await marketListRepository.getMarkets();
          sleep(const Duration(seconds: 5));
          emit(MarketsSuccessState(data: marketDollarResponseModel));
        } catch (e) {
          emit(MarketsErrorState(error: e.toString()));
        }
      }
      if (event is MarketsCategoryChangedEvent) {
        emit(MarketsCategoryChangedLoadingState());
        try {
          final markets = await marketListRepository.getMarkets(
            category: event.category.value.toLowerCase(),
          );
          emit(MarketsCategoryChangedSuccessState(data: markets));
        } catch (e) {
          debugPrint(event.category.value);
          debugPrint(e.toString());
          emit(MarketsCategoryChangedErrorState(error: e.toString()));
        }
      }
    });
  }
}
