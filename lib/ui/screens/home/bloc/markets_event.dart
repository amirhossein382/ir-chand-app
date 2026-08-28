part of 'markets_bloc.dart';

sealed class MarketsEvent extends Equatable {
  const MarketsEvent();

  @override
  List<Object> get props => [];
}

final class MarketInitialEvent extends MarketsEvent {
  const MarketInitialEvent();
}

final class MarketsCategoryChangedEvent extends MarketsEvent {
  final MarketCategory category;

  const MarketsCategoryChangedEvent({required this.category});
}
