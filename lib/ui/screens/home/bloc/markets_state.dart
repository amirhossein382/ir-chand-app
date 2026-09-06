part of 'markets_bloc.dart';

sealed class MarketsState extends Equatable {
  const MarketsState();

  @override
  List<Object> get props => [];
}

final class MarketsInitialState extends MarketsState {}

final class MarketsSuccessState extends MarketsState {
  final MarketsResponseModel data;

  const MarketsSuccessState({required this.data});
  @override
  List<Object> get props => [data];
}

final class MarketsErrorState extends MarketsState {
  final String error;

  const MarketsErrorState({required this.error});
  @override
  List<Object> get props => [error];
}

final class MarketsEmptyState extends MarketsState {}

final class MarketsCategoryChangedLoadingState extends MarketsState {}

final class MarketsCategoryChangedErrorState extends MarketsState {
  final String error;

  const MarketsCategoryChangedErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

final class MarketsCategoryChangedSuccessState extends MarketsState {
  final MarketsResponseModel data;

  const MarketsCategoryChangedSuccessState({required this.data});

  @override
  List<Object> get props => [data];
}

final class MarketsLoadMoreErrorState extends MarketsState {
  final String error;

  const MarketsLoadMoreErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

final class MarketsLoadMoreSuccessState extends MarketsState {
  final MarketsResponseModel data;

  const MarketsLoadMoreSuccessState({required this.data});

  @override
  List<Object> get props => [data];
}
