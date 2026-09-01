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

final class MarketsLoadMoreEvent extends MarketsEvent {
  final Completer<void> completer;
  final int nextCursor;

  const MarketsLoadMoreEvent({
    required this.nextCursor,
    required this.completer,
  });
}
