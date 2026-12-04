import 'package:flutter_application/ui/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
    return Column(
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
    );
  }
}
