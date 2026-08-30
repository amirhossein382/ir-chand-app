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
          await Future.delayed(const Duration(seconds: 5));
          emit(HomeSuccessState(dollar: marketDollarResponseModel));
        } catch (e) {
          emit(HomeErrorState(error: e.toString()));
        }
      }
    });
  }
}
