
import 'package:flutter/material.dart';

import '../helpers/pengaturan_helper.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final waspadaAir = TextEditingController(text: '50');
  final siagaAir = TextEditingController(text: '100');

  final waspadaTanah = TextEditingController(text: '5');
  final siagaTanah = TextEditingController(text: '10');

  final waspadaHujan = TextEditingController(text: '50');
  final siagaHujan = TextEditingController(text: '100');

  @override
  void initState() {
    super.initState();
    muatPengaturan();
  }

  Future<void> muatPengaturan() async {
    final data = await Future.wait([
      PengaturanHelper.ambilNilai(
        PengaturanHelper.kunciWaspadaAir, 50),
      PengaturanHelper.ambilNilai(
        PengaturanHelper.kunciSiagaAir, 100),
      PengaturanHelper.ambilNilai(
        PengaturanHelper.kunciWaspadaTanah, 5),
      PengaturanHelper.ambilNilai(
        PengaturanHelper.kunciSiagaTanah, 10),
      PengaturanHelper.ambilNilai(
        PengaturanHelper.kunciWaspadaHujan, 50),
      PengaturanHelper.ambilNilai(
        PengaturanHelper.kunciSiagaHujan, 100),
    ]);

    if (!mounted) return;

    setState(() {
      waspadaAir.text = data[0].toString();
      siagaAir.text = data[1].toString();

      waspadaTanah.text = data[2].toString();
      siagaTanah.text = data[3].toString();

      waspadaHujan.text = data[4].toString();
      siagaHujan.text = data[5].toString();
    });
  }

  Widget inputNilai(
    String label,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Future<void> simpanPengaturan() async {
    final wa = double.tryParse(waspadaAir.text);
    final sa = double.tryParse(siagaAir.text);
    final wt = double.tryParse(waspadaTanah.text);
    final st = double.tryParse(siagaTanah.text);
    final wh = double.tryParse(waspadaHujan.text);
    final sh = double.tryParse(siagaHujan.text);

    if (wa == null || sa == null ||
        wt == null || st == null ||
        wh == null || sh == null ||
        wa >= sa || wt >= st || wh >= sh) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Periksa kembali nilai ambang batas.'),
        ),
      );
      return;
    }

    await PengaturanHelper.simpanAmbangBatas(
      waspadaAir: wa,
      siagaAir: sa,
      waspadaTanah: wt,
      siagaTanah: st,
      waspadaHujan: wh,
      siagaHujan: sh,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan berhasil disimpan.'),
      ),
    );
  }

  @override
  void dispose() {
    waspadaAir.dispose();
    siagaAir.dispose();
    waspadaTanah.dispose();
    siagaTanah.dispose();
    waspadaHujan.dispose();
    siagaHujan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Ambang Batas'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Ketinggian Air',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          inputNilai('Batas Waspada', waspadaAir),
          const SizedBox(height: 8),
          inputNilai('Batas Siaga', siagaAir),

          const SizedBox(height: 20),

          const Text(
            'Pergeseran Tanah',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          inputNilai('Batas Waspada', waspadaTanah),
          const SizedBox(height: 8),
          inputNilai('Batas Siaga', siagaTanah),

          const SizedBox(height: 20),

          const Text(
            'Curah Hujan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          inputNilai('Batas Waspada', waspadaHujan),
          const SizedBox(height: 8),
          inputNilai('Batas Siaga', siagaHujan),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: simpanPengaturan,
            child: const Text('Simpan Pengaturan'),
          ),
        ],
      ),
    );
  }
}
