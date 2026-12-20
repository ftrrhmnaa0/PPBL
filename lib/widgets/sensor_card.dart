
import 'package:flutter/material.dart';

import '../models/pembacaan_sensor.dart';

class SensorCard extends StatelessWidget {
  final PembacaanSensor pembacaan;

  const SensorCard({
    super.key,
    required this.pembacaan,
  });

  @override
  Widget build(BuildContext context) {
    final warna = pembacaan.status == 'Aman'
        ? Colors.green
        : pembacaan.status == 'Waspada'
            ? Colors.orange
            : Colors.red;

    return Card(
      child: ListTile(
        leading: Icon(
          Icons.sensors,
          color: warna,
          size: 32,
        ),
        title: Text(pembacaan.namaSensor),
        subtitle: Text(
          '${pembacaan.lokasiPos}\n'
          'Status: ${pembacaan.status}',
        ),
        isThreeLine: true,
        trailing: Text(
          '${pembacaan.nilai} ${pembacaan.satuan}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: warna,
          ),
        ),
      ),
    );
  }
}
