import 'package:intl/intl.dart';

final formatter = NumberFormat('#,###');

class MarketsPagination {
  final bool? hasNext;
  final int? nextCursor;

  const MarketsPagination({required this.hasNext, required this.nextCursor});
}
