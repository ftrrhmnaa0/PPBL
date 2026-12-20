import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/loan.dart';
import '../services/api_service.dart';
import 'loan_state.dart';

class LoanCubit extends Cubit<LoanState> {
  final ApiService api;

  LoanCubit(this.api) : super(const LoanState());

  Future<void> loadLoans() async {
    emit(LoanState(
      loans: state.loans,
      isLoading: true,
    ));

    try {
      final loans = await api.getLoans();
      emit(LoanState(loans: loans));
    } on ApiException catch (e) {
      emit(LoanState(
        loans: state.loans,
        message: e.message,
        isError: true,
      ));
    }
  }

  Future<bool> borrowBook(int bookId) async {
    emit(LoanState(
      loans: state.loans,
      isSaving: true,
    ));

    try {
      final loan = await api.createLoan(bookId);

      emit(LoanState(
        loans: [loan, ...state.loans],
        message: 'Buku berhasil dipinjam',
      ));

      return true;
    } on ApiException catch (e) {
      emit(LoanState(
        loans: state.loans,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }

  Future<bool> returnBook(int id) async {
    emit(LoanState(
      loans: state.loans,
      isSaving: true,
    ));

    try {
      final updated = await api.updateLoan(id);

      final loans = state.loans.map((loan) {
        return loan.id == id ? updated : loan;
      }).toList();

      emit(LoanState(
        loans: loans,
        message: 'Buku berhasil dikembalikan',
      ));

      return true;
    } on ApiException catch (e) {
      emit(LoanState(
        loans: state.loans,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }

  Future<bool> deleteLoan(int id) async {
    emit(LoanState(
      loans: state.loans,
      isSaving: true,
    ));

    try {
      await api.deleteLoan(id);

      final loans = state.loans
          .where((loan) => loan.id != id)
          .toList();

      emit(LoanState(
        loans: loans,
        message: 'Peminjaman berhasil dihapus',
      ));

      return true;
    } on ApiException catch (e) {
      emit(LoanState(
        loans: state.loans,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }
}