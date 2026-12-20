import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import 'login_page.dart';
import 'book_detail_page.dart';
import 'book_form_page.dart';
import 'loan_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<BookCubit>().loadBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiPustaka'),
        actions: [
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              if (state.user == null) {
                return TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginPage(),
                      ),
                    );
                  },
                  child: const Text('Login'),
                );
              }

              return PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'loan',
                    child: Text('Peminjaman Saya'),
                  ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Text('Logout'),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 'loan') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoanPage(),
                      ),
                    );
                  } else {
                    await context.read<AuthCubit>().logout();
                  }
                },
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<BookCubit, BookState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.errorText != null) {
            return Center(child: Text(state.errorText!));
          }

          return RefreshIndicator(
            onRefresh: () => context.read<BookCubit>().loadBooks(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.books.length,
              itemBuilder: (context, index) {
                final book = state.books[index];

                return Card(
                  child: ListTile(
                    title: Text(book.judul),
                    subtitle: Text(
                      '${book.penulis} • Stok: ${book.stok}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookDetailPage(book: book),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton:
          context.watch<AuthCubit>().state.user == null
              ? null
              : FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BookFormPage(),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                ),
    );
  }
}