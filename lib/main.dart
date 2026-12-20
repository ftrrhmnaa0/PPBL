
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/sensor_cubit.dart';
import 'pages/dashboard_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const AiotApp());
}

class AiotApp extends StatelessWidget {
  const AiotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SensorCubit(),
        ),
      ],
      child: MaterialApp(
        title: 'AIoT Peringatan Dini',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const DashboardPage(),
      ),
    );
  }
}
