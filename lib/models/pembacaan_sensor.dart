class PembacaanSensor {
  final int? id;
  final String jenisSensor;
  final double nilai;
  final String lokasiPos;
  final String waktu;

  PembacaanSensor({
    this.id,
    required this.jenisSensor,
    required this.nilai,
    required this.lokasiPos,
    required this.waktu,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'jenis_sensor': jenisSensor,
      'nilai': nilai,
      'lokasi_pos': lokasiPos,
      'waktu': waktu,
    };
  }

  factory PembacaanSensor.fromMap(Map<String, dynamic> map) {
    return PembacaanSensor(
      id: map['id'] as int?,
      jenisSensor: map['jenis_sensor'] as String,
      nilai: (map['nilai'] as num).toDouble(),
      lokasiPos: map['lokasi_pos'] as String,
      waktu: map['waktu'] as String,
    );
  }

  String get satuan {
    switch (jenisSensor) {
      case 'ketinggian_air':
        return 'cm';
      case 'pergeseran_tanah':
        return 'mm';
      default:
        return 'mm/jam';
    }
  }

  String get namaSensor {
    switch (jenisSensor) {
      case 'ketinggian_air':
        return 'Ketinggian Air';
      case 'pergeseran_tanah':
        return 'Pergeseran Tanah';
      default:
        return 'Curah Hujan';
    }
  }

  String get status {
    if (jenisSensor == 'ketinggian_air') {
      if (nilai < 100) return 'Aman';
      if (nilai < 150) return 'Waspada';
      return 'Siaga';
    }

    if (jenisSensor == 'pergeseran_tanah') {
      if (nilai < 2) return 'Aman';
      if (nilai < 5) return 'Waspada';
      return 'Siaga';
    }

    if (nilai < 20) return 'Aman';
    if (nilai < 50) return 'Waspada';
    return 'Siaga';
  }
}
  