import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/loan_cubit.dart';
import 'book_form_page.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;

  const BookDetailPage({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookFormPage(book: book),
                  ),
                );
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.judul,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text('Penulis: ${book.penulis}'),
            Text('Penerbit: ${book.penerbit}'),
            Text('Tahun Terbit: ${book.tahunTerbit}'),
            Text('Stok: ${book.stok}'),
            const SizedBox(height: 24),
            if (user != null)
              ElevatedButton(
                onPressed: () async {
                  final success = await context
                      .read<LoanCubit>()
                      .borrowBook(book.id);

                  if (context.mounted && success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Buku berhasil dipinjam'),
                      ),
                    );
                  }
                },
                child: const Text('Pinjam Buku'),
              ),
          ],
        ),
      ),
    );
  }
}