import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../models/upload_file.dart';



import '../models/book.dart';
import '../cubits/book_cubit.dart';

class BookFormPage extends StatefulWidget {
  final Book? book;

  const BookFormPage({super.key, this.book});

  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController judul;
  late TextEditingController penulis;
  late TextEditingController penerbit;
  late TextEditingController tahun;
  late TextEditingController stok;

  UploadFile? cover;

  @override
  void initState() {
    super.initState();

    judul = TextEditingController(text: widget.book?.judul ?? '');
    penulis = TextEditingController(text: widget.book?.penulis ?? '');
    penerbit = TextEditingController(text: widget.book?.penerbit ?? '');
    tahun = TextEditingController(
      text: widget.book?.tahunTerbit.toString() ?? '',
    );
    stok = TextEditingController(
      text: widget.book?.stok.toString() ?? '',
    );
  }

  Future<void> pickCover() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      withData: true,
    );

    if (result == null) return;

    final file = result.files.single;

    if (file.bytes == null) return;

    if (file.size > 2 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ukuran sampul maksimal 2 MB'),
        ),
      );
      return;
    }

    setState(() {
      cover = UploadFile(
        name: file.name,
        bytes: file.bytes!,
      );
    });
  }

  @override
  void dispose() {
    judul.dispose();
    penulis.dispose();
    penerbit.dispose();
    tahun.dispose();
    stok.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    final success = await context.read<BookCubit>().saveBook(
      id: widget.book?.id,
      fields: {
        'judul': judul.text,
        'penulis': penulis.text,
        'penerbit': penerbit.text,
        'tahun_terbit': tahun.text,
        'stok': stok.text,
      },
      cover: cover,
    );

    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.book == null ? 'Tambah Buku' : 'Ubah Buku',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: judul,
                decoration: const InputDecoration(
                  labelText: 'Judul Buku',
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: penulis,
                decoration: const InputDecoration(
                  labelText: 'Penulis',
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: penerbit,
                decoration: const InputDecoration(
                  labelText: 'Penerbit',
                ),
              ),
              TextFormField(
                controller: tahun,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tahun Terbit',
                ),
              ),
              TextFormField(
                controller: stok,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                ),
              ),
              OutlinedButton.icon(
                onPressed: pickCover,
                icon: const Icon(Icons.image),
                label: const Text('Pilih Sampul Buku'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: save,
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}