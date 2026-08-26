import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_application/data/models/markets_models.dart';
import 'package:flutter_application/data/repositories/market_list_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitialState()) {
    on<HomeEvent>((event, emit) async {
      if (event is HomeStartedEvent) {
        try {
          final MarketDollarResponseModel marketDollarResponseModel =
              await marketListRepository.getMarketDollar();
          final MarketsResponseModel marketsResponseModel =
              await marketListRepository.getMarkets(
                category: event.category,
                cursor: event.cursor,
                limit: event.limit,
              );

          sleep(const Duration(seconds: 3));
          emit(
            HomeSuccessState(
              markets: marketsResponseModel,
              dollar: marketDollarResponseModel,
            ),
          );
        } catch (e) {
          emit(HomeErrorState(error: e.toString()));
        }
      } else if (event is HomeLoadMoreEvent) {
        emit(HomeLoadMoreInitialState());
        try {
          final MarketsResponseModel marketsResponseModel =
              await marketListRepository.getMarkets(
                category: event.category,
                cursor: event.cursor,
                limit: event.limit,
              );

          emit(HomeLoadMoreSuccessState(data: marketsResponseModel));
        } catch (e) {
          emit(HomeLoadMoreErrorState(error: e.toString()));
        }
      }
    });
  }
}
