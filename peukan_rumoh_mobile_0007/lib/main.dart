import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'services/api_service.dart';

import 'cubits/auth_cubit.dart';
import 'cubits/product_cubit.dart';
import 'cubits/order_cubit.dart';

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
          create: (_) => ProductCubit(api),
        ),
        BlocProvider(
          create: (_) => OrderCubit(api),
        ),
      ],
      child: const PeukanRumohApp(),
    ),
  );
}

class PeukanRumohApp extends StatelessWidget {
  const PeukanRumohApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Peukan Rumoh',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}