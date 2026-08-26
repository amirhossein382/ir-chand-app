part of 'home_bloc.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

final class HomeInitialState extends HomeState {}

final class HomeErrorState extends HomeState {
  final String error;

  const HomeErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

final class HomeSuccessState extends HomeState {
  final MarketsResponseModel markets;
  final MarketDollarResponseModel dollar;

  const HomeSuccessState({required this.markets, required this.dollar});

  @override
  List<Object> get props => [markets, dollar];
}

final class HomeLoadMoreInitialState extends HomeState {}

final class HomeLoadMoreErrorState extends HomeState {
  final String error;

  const HomeLoadMoreErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

final class HomeLoadMoreSuccessState extends HomeState {
  final MarketsResponseModel data;

  const HomeLoadMoreSuccessState({required this.data});
  @override
  List<Object> get props => [data];
}
