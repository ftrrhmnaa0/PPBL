import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/loan_cubit.dart';
import '../cubits/loan_state.dart';

class LoanPage extends StatefulWidget {
  const LoanPage({super.key});

  @override
  State<LoanPage> createState() => _LoanPageState();
}

class _LoanPageState extends State<LoanPage> {
  @override
  void initState() {
    super.initState();
    context.read<LoanCubit>().loadLoans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman Saya')),
      body: BlocBuilder<LoanCubit, LoanState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.loans.isEmpty) {
            return const Center(
              child: Text('Belum ada peminjaman'),
            );
          }

          return ListView.builder(
            itemCount: state.loans.length,
            itemBuilder: (context, index) {
              final loan = state.loans[index];

              return Card(
                child: ListTile(
                  title: Text('Buku ID: ${loan.bookId}'),
                  subtitle: Text(
                    'Tanggal: ${loan.tanggalPinjam}\n'
                    'Status: ${loan.status}',
                  ),
                  trailing: loan.status == 'Dipinjam'
                      ? IconButton(
                          icon: const Icon(Icons.check),
                          onPressed: () {
                            context.read<LoanCubit>()
                                .returnBook(loan.id);
                          },
                        )
                      : IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            context.read<LoanCubit>()
                                .deleteLoan(loan.id);
                          },
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}