part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

final class HomeStartedEvent extends HomeEvent {
  const HomeStartedEvent();
}

final class HomeDollarWebSocketUpdateEvent extends HomeEvent {
  const HomeDollarWebSocketUpdateEvent({required this.data});

  final DollarUpdateModel data;
  @override
  List<Object> get props => [data];
}

