part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

final class HomeStartedEvent extends HomeEvent {
  final String category;
  final int cursor;
  final int limit;

  const HomeStartedEvent({
    this.category = 'all',
    this.cursor = 0,
    this.limit = 20,
  });

  @override
  List<Object> get props => [category, cursor, limit];
}

final class HomeLoadMoreEvent extends HomeEvent {
  final String category;
  final int cursor;
  final int limit;
  const HomeLoadMoreEvent({
    required this.category,
    required this.cursor,
    required this.limit,
  });
}
