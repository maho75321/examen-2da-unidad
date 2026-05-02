// lib/features/books/presentation/controllers/books_controller.dart
//
// ══════════════════════════════════════════════════════
//  ⚠️  IMPLEMENTACIÓN PARCIAL — completar los TODO
// ══════════════════════════════════════════════════════
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repositories/book_repository.dart';
import '../../../../core/di/injection_container.dart';

// ERROR CORREGIDO: imports faltantes para Loan
import '../../domain/entities/loan_entity.dart';
import '../../domain/repositories/loan_repository.dart';

// ── Provider: filtro de género activo ─────────────────
final selectedGenreProvider = StateProvider<String?>((ref) => null);

// ── Provider: lista filtrada por género ───────────────
final filteredBooksProvider = Provider<AsyncValue<List<BookEntity>>>((ref) {
  // ERROR CORREGIDO: implementación mínima funcional
  final booksAsync = ref.watch(booksStreamProvider);
  final genre = ref.watch(selectedGenreProvider);

  return booksAsync.whenData((books) {
    if (genre == null) return books;
    return books.where((b) => b.genre == genre).toList();
  });
});

// ── StreamProvider: stream reactivo desde Drift ───────
final booksStreamProvider = StreamProvider<List<BookEntity>>((ref) {
  return sl<BookRepository>().watchAllBooks();
});

// ── StreamProvider: solo libros disponibles ───────────
final availableBooksProvider = StreamProvider<List<BookEntity>>((ref) {
  return sl<BookRepository>().watchAvailableBooks();
});

// ── Provider: conteo de libros disponibles ────────────
final availableCountProvider = Provider<int>((ref) {
  // ERROR CORREGIDO
  return ref.watch(availableBooksProvider).valueOrNull?.length ?? 0;
});

// ── AsyncNotifier: operaciones CRUD de libros ─────────
class BooksController extends AsyncNotifier<List<BookEntity>> {
  @override
  Future<List<BookEntity>> build() async {
    final stream = sl<BookRepository>().watchAllBooks();
    ref.onDispose(() {});
    return await stream.first;
  }

  Future<void> addBook({
    required String title,
    required String author,
    String? isbn,
    required int year,
    required String genre,
  }) async {
    // TODO L
    throw UnimplementedError('TODO L: implementar addBook en controller');
  }

  Future<void> deleteBook(int id) async {
    // TODO M
    throw UnimplementedError('TODO M: implementar deleteBook en controller');
  }

  // ✅ COMPLETO — refresh forzado
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final stream = sl<BookRepository>().watchAllBooks();
      return await stream.first;
    });
  }
}

final booksControllerProvider =
    AsyncNotifierProvider<BooksController, List<BookEntity>>(
  BooksController.new,
);

// ─────────────────────────────────────────────────────
// LoansController
// ─────────────────────────────────────────────────────
final loansStreamProvider = StreamProvider<List<LoanEntity>>((ref) {
  return sl<LoanRepository>().watchAllLoans(); // ERROR CORREGIDO
});

class LoansController extends AsyncNotifier<List<LoanEntity>> {
  @override
  Future<List<LoanEntity>> build() async {
    return await sl<LoanRepository>().watchAllLoans().first; // ERROR CORREGIDO
  }

  // TODO N
  // TODO O
}

final loansControllerProvider =
    AsyncNotifierProvider<LoansController, List<LoanEntity>>(
  LoansController.new,
);