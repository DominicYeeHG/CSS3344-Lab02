import 'package:flutter/material.dart';

import 'viewmodels/cruise_booking_viewmodel.dart';
import 'views/cruise_booking_screen.dart';

void main() {
  runApp(const CruiseApp());
}

class CruiseApp extends StatefulWidget {
  const CruiseApp({super.key});

  @override
  State<CruiseApp> createState() => _CruiseAppState();
}

class _CruiseAppState extends State<CruiseApp> {
  final CruiseBookingViewModel _viewModel = CruiseBookingViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return MaterialApp(
          title: 'Rajang River Cruise',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: _viewModel.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: CruiseBookingScreen(
            viewModel: _viewModel,
          ),
        );
      },
    );
  }
}