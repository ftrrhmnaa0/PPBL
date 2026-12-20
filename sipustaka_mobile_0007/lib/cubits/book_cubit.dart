import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

class BookCubit extends Cubit<BookState> {
  final ApiService api;

  BookCubit(this.api) : super(const BookState());

  Future<void> loadBooks() async {
    emit(BookState(
      books: state.books,
      isLoading: true,
    ));

    try {
      final books = await api.getBooks();
      emit(BookState(books: books));
    } on ApiException catch (e) {
      emit(BookState(
        books: state.books,
        errorText: e.message,
      ));
    }
  }

  Future<bool> saveBook({
    int? id,
    required Map<String, String> fields,
    UploadFile? cover,
  }) async {
    emit(BookState(
      books: state.books,
      isSaving: true,
    ));

    try {
      final book = await api.saveBook(
        id: id,
        fields: fields,
        cover: cover,
      );

      final books = [...state.books];

      if (id == null) {
        books.insert(0, book);
      } else {
        final index = books.indexWhere((e) => e.id == id);
        if (index != -1) books[index] = book;
      }

      emit(BookState(
        books: books,
        message: id == null
            ? 'Buku berhasil ditambahkan'
            : 'Buku berhasil diubah',
      ));

      return true;
    } on ApiException catch (e) {
      emit(BookState(
        books: state.books,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }

  Future<bool> deleteBook(int id) async {
    emit(BookState(
      books: state.books,
      isSaving: true,
    ));

    try {
      await api.deleteBook(id);

      final books = state.books
          .where((book) => book.id != id)
          .toList();

      emit(BookState(
        books: books,
        message: 'Buku berhasil dihapus',
      ));

      return true;
    } on ApiException catch (e) {
      emit(BookState(
        books: state.books,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }
}