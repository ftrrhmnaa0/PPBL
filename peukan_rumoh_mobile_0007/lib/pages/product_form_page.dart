import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../models/upload_file.dart';

import '../models/product.dart';
import '../cubits/product_cubit.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product;

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController description;
  late TextEditingController price;
  late TextEditingController stock;

  UploadFile? image;

  @override
  void initState() {
    super.initState();

    name = TextEditingController(
      text: widget.product?.name ?? '',
    );
    description = TextEditingController(
      text: widget.product?.description ?? '',
    );
    price = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
    stock = TextEditingController(
      text: widget.product?.stock.toString() ?? '',
    );
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    price.dispose();
    stock.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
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
          content: Text('Ukuran gambar maksimal 2 MB'),
        ),
      );
      return;
    }

    setState(() {
      image = UploadFile(
        name: file.name,
        bytes: file.bytes!,
      );
    });
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

   final success = await context.read<ProductCubit>().saveProduct(
      id: widget.product?.id,
      fields: {
        'nama': name.text.trim(),
        'deskripsi': description.text.trim(),
        'harga': price.text.trim(),
        'stok': stock.text.trim(),
      },
      image: image,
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
          widget.product == null
              ? 'Tambah Produk'
              : 'Ubah Produk',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Nama Produk',
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: description,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                ),
              ),
              TextFormField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                ),
              ),
              TextFormField(
                controller: stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                ),
              ),
              OutlinedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Pilih Gambar Produk'),
              ),

              if (image != null)
                Image.memory(
                  image!.bytes,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: save,
                child: const Text('Simpan Produk'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}