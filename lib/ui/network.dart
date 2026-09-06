// import 'dart:async';

import 'dart:async';

import 'package:flutter_application/data/network/api_endpoints.dart';
import 'package:flutter_application/data/network/dio_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

enum NetworkStatus {
  initial,
  checking,
  connected,
  disconnected,
  serverUnavailable,
}

class NetworkState {
  final NetworkStatus status;

  const NetworkState(this.status);
}

class NetworkCubit extends Cubit<NetworkState> {
  final DioClient dio;

  StreamSubscription<InternetStatus>? _subscription;

  Timer? _retryTimer;
  Timer? _circuitBreakerTimer;

  bool _isChecking = false;

  int _failureCount = 0;

  // حداکثر تعداد تلاش‌های متوالی
  static const int _maxRetries = 5;

  // فاصله retryها
  static const List<Duration> _retryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 20),
    Duration(seconds: 40),
    Duration(seconds: 60),
  ];

  // مدت زمانی که Circuit Breaker باز می‌ماند
  static const Duration _circuitOpenDuration = Duration(minutes: 1);

  // آیا Circuit Breaker باز است؟
  bool _circuitOpen = false;

  NetworkCubit({
    required this.dio,
  }) : super(const NetworkState(NetworkStatus.initial)) {
    _subscription = InternetConnection().onStatusChange.listen(
      _onInternetStatusChanged,
    );

    // وضعیت اولیه اینترنت را بررسی کن.
    checkConnection();
  }

  Future<void> _onInternetStatusChanged(
    InternetStatus status,
  ) async {
    if (status == InternetStatus.connected) {
      // اینترنت دوباره وصل شده.
      //
      // اگر Circuit باز نباشد، بلافاصله سرور را چک کن.
      if (!_circuitOpen) {
        _resetRetryState();
        await checkConnection();
      }
    } else {
      // اینترنت قطع شده.
      _cancelRetryTimer();

      emit(
        const NetworkState(
          NetworkStatus.disconnected,
        ),
      );
    }
  }

  Future<void> checkConnection() async {
    // اگر Cubit بسته شده باشد، کاری نکن.
    if (isClosed) return;

    // اگر قبلاً در حال check کردن هستیم،
    // درخواست دیگری ایجاد نکن.
    if (_isChecking) return;

    // اگر Circuit Breaker باز است،
    // فعلاً درخواست نزن.
    if (_circuitOpen) return;

    _isChecking = true;

    emit(
      const NetworkState(
        NetworkStatus.checking,
      ),
    );

    try {
      // ابتدا واقعاً اینترنت را بررسی کن.
      final hasInternet =
          await InternetConnection().hasInternetAccess;

      if (!hasInternet) {
        _cancelRetryTimer();

        emit(
          const NetworkState(
            NetworkStatus.disconnected,
          ),
        );

        return;
      }

      // حالا که اینترنت داریم،
      // Backend خودمان را بررسی می‌کنیم.
      final response = await dio.dio.get(
        ApiEndpoints.health(),
      );

      if (response.statusCode == 200) {
        _onServerAvailable();
      } else {
        _onServerUnavailable();
      }
    } catch (_) {
      _onServerUnavailable();
    } finally {
      _isChecking = false;
    }
  }

  void _onServerAvailable() {
    if (isClosed) return;

    // سرور دوباره در دسترس است.
    _failureCount = 0;

    _circuitOpen = false;

    _cancelRetryTimer();
    _cancelCircuitBreakerTimer();

    emit(
      const NetworkState(
        NetworkStatus.connected,
      ),
    );
  }

  void _onServerUnavailable() {
    if (isClosed) return;

    _failureCount++;

    emit(
      const NetworkState(
        NetworkStatus.serverUnavailable,
      ),
    );

    // اگر به حداکثر تلاش رسیده‌ایم،
    // Circuit Breaker را باز کن.
    if (_failureCount >= _maxRetries) {
      _openCircuitBreaker();
      return;
    }

    _scheduleRetry();
  }

  void _scheduleRetry() {
    _cancelRetryTimer();

    // چون failureCount بعد از failure افزایش پیدا کرده،
    // برای failure اول index صفر است.
    final int delayIndex = _failureCount - 1;

    final Duration delay = _retryDelays[delayIndex];

    _retryTimer = Timer(
      delay,
      () async {
        if (isClosed) return;

        // قبل از retry دوباره اینترنت را بررسی می‌کنیم.
        final hasInternet =
            await InternetConnection().hasInternetAccess;

        if (!hasInternet) {
          emit(
            const NetworkState(
              NetworkStatus.disconnected,
            ),
          );

          return;
        }

        await checkConnection();
      },
    );
  }

  void _openCircuitBreaker() {
    if (isClosed) return;

    _circuitOpen = true;

    _cancelRetryTimer();
    _cancelCircuitBreakerTimer();

    _circuitBreakerTimer = Timer(
      _circuitOpenDuration,
      () async {
        if (isClosed) return;

        // Half-open:
        // اجازه یک تلاش جدید بده.
        _circuitOpen = false;

        await checkConnection();
      },
    );
  }

  void _resetRetryState() {
    _failureCount = 0;

    _circuitOpen = false;

    _cancelRetryTimer();
    _cancelCircuitBreakerTimer();
  }

  void _cancelRetryTimer() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _cancelCircuitBreakerTimer() {
    _circuitBreakerTimer?.cancel();
    _circuitBreakerTimer = null;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();

    _cancelRetryTimer();
    _cancelCircuitBreakerTimer();

    return super.close();
  }
}