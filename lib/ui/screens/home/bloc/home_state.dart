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
  final MarketDollarResponseModel dollar;
  final MarketsResponseModel markets;

  const HomeSuccessState({required this.dollar, required this.markets});

  @override
  List<Object> get props => [dollar];
}

final class HomeEmptyState extends HomeState {}

final class HomeDollarWebSocketUpdateState extends HomeState {
  final MarketDollarResponseModel dollar;

  const HomeDollarWebSocketUpdateState({required this.dollar});

  @override
  List<Object> get props => [dollar];
}
