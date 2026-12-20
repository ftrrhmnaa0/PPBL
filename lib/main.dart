
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'helpers/hive_helper.dart';
import 'cubit/sensor_cubit.dart';

import 'pages/dashboard_page.dart';
import 'pages/riwayat_sensor_page.dart';
import 'pages/pengaturan_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveHelper.init();

  runApp(const AiotApp());
}

class AiotApp extends StatelessWidget {
  const AiotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SensorCubit()..muatData(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Peringatan Dini Bencana',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
          ),
          useMaterial3: true,
        ),
        home: const HalamanUtama(),
      ),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int indeks = 0;

  final halaman = const [
    DashboardPage(),
    RiwayatSensorPage(),
    PengaturanPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: indeks,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: indeks,
        onDestinationSelected: (nilai) {
          setState(() {
            indeks = nilai;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
  