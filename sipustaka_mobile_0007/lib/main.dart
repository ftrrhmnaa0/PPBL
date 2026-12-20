import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'services/api_service.dart';

import 'cubits/auth_cubit.dart';
import 'cubits/book_cubit.dart';
import 'cubits/loan_cubit.dart';

import 'pages/home_page.dart';

void main() {
  final api = ApiService();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthCubit(api)..checkLogin(),
        ),
        BlocProvider(
          create: (_) => BookCubit(api),
        ),
        BlocProvider(
          create: (_) => LoanCubit(api),
        ),
      ],
      child: const SiPustakaApp(),
    ),
  );
}

class SiPustakaApp extends StatelessWidget {
  const SiPustakaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SiPustaka',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}