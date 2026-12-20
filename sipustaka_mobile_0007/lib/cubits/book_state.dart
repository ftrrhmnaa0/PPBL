import '../models/book.dart';

class BookState {
  final List<Book> books;
  final bool isLoading;
  final bool isSaving;
  final String? message;
  final String? errorText;
  final bool isError;

  const BookState({
    this.books = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.message,
    this.errorText,
    this.isError = false,
  });
}