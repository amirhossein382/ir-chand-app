abstract final class ApiEndpoints {
  static const String markets = '/markets';

  static String marketDetail(String symbol) {
    return '/markets/$symbol';
  }

  static String marketDollar() {
    return '/markets/dollar';
  }static String health() {
    return '/';
  }
}
