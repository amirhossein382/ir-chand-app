import 'package:flutter/material.dart';
import 'package:flutter_application/ui/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.themeData,
    required this.currentTime,
  });

  final ThemeData themeData;
  final DateTime currentTime;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: .center,
      children: [
        Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              "IrMarket",
              style: themeData.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "REAL TIME",
              style: themeData.textTheme.titleSmall?.apply(
                color: context.read<ThemeCubit>().secondryTextColor,
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Text(
              DateFormat('yyyy-MM-dd').format(currentTime),
              style: themeData.textTheme.titleMedium?.apply(
                color: context.read<ThemeCubit>().secondryTextColor,
              ),
            ),
            Text(
              DateFormat('HH:mm').format(currentTime),
              style: themeData.textTheme.titleMedium?.apply(
                color: context.read<ThemeCubit>().secondryTextColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
