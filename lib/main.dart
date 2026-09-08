// import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/data/network/dio_client.dart';
import 'package:flutter_application/ui/screens/home/bloc/home_bloc.dart';
import 'package:flutter_application/ui/screens/home/bloc/markets_bloc.dart';
import 'package:flutter_application/ui/screens/home/home.dart';
import 'package:flutter_application/ui/network.dart';
import 'package:flutter_application/ui/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/adapters.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  var box = await Hive.openBox('markets_cache');

  await box.deleteFromDisk();
  debugPrint('boxes: ${Hive.isBoxOpen('markets_cache')}');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeCubit(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'IrChand',
            theme: _lightTheme(),
            darkTheme: _darkTheme(),
            themeMode: themeMode,
            home: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) => NetworkCubit(
                    dio: DioClient(),
                    connectivity: Connectivity(),
                  )..checkConnection(),
                ),
                BlocProvider(
                  create: (context) =>
                      HomeBloc()..add(const HomeStartedEvent()),
                ),
                BlocProvider(create: (context) => MarketsBloc()),
              ],
              child: const HomeScreen(),
            ),
          );
        },
      ),
    );
  }

  ThemeData _darkTheme() {
    return ThemeData(
      colorScheme: const .dark(),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(CircleBorder()),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(18)),
          backgroundColor: const WidgetStatePropertyAll(
            Color.fromARGB(255, 35, 35, 35),
          ),
          foregroundColor: WidgetStatePropertyAll(
            AppTheme.darkSecondryTextColor,
          ),
          // side: WidgetStatePropertyAll(
          //   BorderSide(color: AppTheme.lightSecondryTextColor, width: 0),
          // ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: AppTheme.darkSecondryTextColor),
        prefixIconColor: AppTheme.darkSecondryTextColor,
        fillColor: const Color.fromARGB(255, 35, 35, 35),
        filled: true,
        // focusedBorder: OutlineInputBorder(
        //   borderRadius: const BorderRadius.all(Radius.circular(24)),
        //   borderSide: BorderSide(
        //     width: .5,
        //     color: AppTheme.darkSecondryTextColor,
        //   ),
        // ),
        // enabledBorder: OutlineInputBorder(
        //   borderRadius: const BorderRadius.all(Radius.circular(24)),
        //   borderSide: BorderSide(
        //     width: .5,
        //     color: AppTheme.darkSecondryTextColor,
        //   ),
        // ),
      ),
    );
  }

  ThemeData _lightTheme() {
    return ThemeData(
      colorScheme: const .light(),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(CircleBorder()),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(18)),
          backgroundColor: const WidgetStatePropertyAll(
            Color.fromARGB(255, 243, 243, 243),
          ),
          foregroundColor: WidgetStatePropertyAll(
            AppTheme.lightSecondryTextColor,
          ),
          // side: WidgetStatePropertyAll(
          //   BorderSide(color: AppTheme.lightSecondryTextColor, width: 0),
          // ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: AppTheme.lightSecondryTextColor),
        prefixIconColor: AppTheme.lightSecondryTextColor,
        fillColor: const Color.fromARGB(255, 243, 243, 243),
        filled: true,
        // focusedBorder: OutlineInputBorder(
        //   borderRadius: const BorderRadius.all(Radius.circular(24)),
        //   borderSide: BorderSide(
        //     width: 0,
        //     color: AppTheme.lightSecondryTextColor,
        //   ),
        // ),
        // enabledBorder: OutlineInputBorder(
        //   borderRadius: const BorderRadius.all(Radius.circular(24)),
        //   borderSide: BorderSide(
        //     width: 0,
        //     color: AppTheme.lightSecondryTextColor,
        //   ),
        // ),
      ),
    );
  }
}
