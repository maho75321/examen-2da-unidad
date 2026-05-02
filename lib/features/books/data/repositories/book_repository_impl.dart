// lib/features/books/data/repositories/book_repository_impl.dart
//
// ══════════════════════════════════════════════════════
//  ⚠️  IMPLEMENTACIÓN INCOMPLETA — completar los TODO
// ══════════════════════════════════════════════════════
import 'package:dartz/dartz.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repositories/book_repository.dart';
import '../models/book_model.dart';
import 'package:drift/drift.dart'; // ERROR CORREGIDO

// ERROR CORREGIDO: imports faltantes
import '../../domain/entities/loan_entity.dart';
import '../../domain/repositories/loan_repository.dart';
import '../models/loan_model.dart';

class BookRepositoryImpl implements BookRepository {
  final BooksDao _booksDao;

  BookRepositoryImpl(this._booksDao);

  @override
  Stream<List<BookEntity>> watchAllBooks() =>
      _booksDao.watchAllBooks().map(
          (rows) => rows.map((e) => BookModel.fromDrift(e)).toList());

  @override
  Stream<List<BookEntity>> watchAvailableBooks() =>
      _booksDao.watchAvailableBooks().map(
          (rows) => rows.map((e) => BookModel.fromDrift(e)).toList());

  @override
  Future<Either<Failure, List<BookEntity>>> getByGenre(String genre) async {
    try {
      final rows = await _booksDao.getByGenre(genre);
      return Right(rows.map((e) => BookModel.fromDrift(e)).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BookEntity>> addBook({
    required String title,
    required String author,
    String? isbn,
    required int year,
    required String genre,
  }) async {
    // TODO F

    if (title.trim().isEmpty || author.trim().isEmpty) {
      return Left(ValidationFailure('Título y autor son obligatorios')); // ERROR CORREGIDO
    }

    try {
      final now = DateTime.now().millisecondsSinceEpoch;

      final id = await _booksDao.insertBook(
        BooksCompanion(
          title: Value(title),
          author: Value(author),
          isbn: isbn != null ? Value(isbn) : const Value.absent(),
          year: Value(year),
          genre: Value(genre),
          addedAt: Value(now),
        ),
      );

      final book = Book(
        id: id,
        title: title,
        author: author,
        isbn: isbn,
        year: year,
        genre: genre,
        available: true,
        addedAt: now,
      );

      return Right(BookModel.fromDrift(book));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateBook(int id,
      {String? title, String? author, String? isbn, int? year, String? genre}) async {
    try {
      await _booksDao.updateBook(
        id,
        BooksCompanion(
          title: title != null ? Value(title) : const Value.absent(),
          author: author != null ? Value(author) : const Value.absent(),
          isbn: isbn != null ? Value(isbn) : const Value.absent(),
          year: year != null ? Value(year) : const Value.absent(),
          genre: genre != null ? Value(genre) : const Value.absent(),
        ),
      );

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBook(int id) async {
    try {
      await _booksDao.deleteBook(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}

// ─────────────────────────────────────────────────────
// LoanRepositoryImpl
// ─────────────────────────────────────────────────────
class LoanRepositoryImpl implements LoanRepository {
  final LoansDao _loansDao;
  final BooksDao _booksDao;

  LoanRepositoryImpl(this._loansDao, this._booksDao);

  @override
  Stream<List<LoanEntity>> watchAllLoans() =>
      _loansDao.watchAllLoans().map(
          (rows) => rows.map((e) => LoanModel.fromDrift(e)).toList()); // ERROR CORREGIDO

  @override
  Future<Either<Failure, List<LoanEntity>>> getActiveLoans() async {
    try {
      final rows = await _loansDao.getActiveLoans();
      return Right(rows.map((e) => LoanModel.fromDrift(e)).toList()); // ERROR CORREGIDO
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LoanEntity>> createLoan({
    required int bookId,
    required String borrower,
    DateTime? dueDate,
  }) async {
    if (borrower.trim().isEmpty) {
      return Left(ValidationFailure('El nombre del prestatario es obligatorio')); // ERROR CORREGIDO
    }

    try {
      final now = DateTime.now().millisecondsSinceEpoch;

      final id = await _loansDao.insertLoan(
        LoansCompanion(
          bookId: Value(bookId),
          borrower: Value(borrower),
          loanDate: Value(now),
          dueDate: dueDate != null
              ? Value(dueDate.millisecondsSinceEpoch)
              : const Value.absent(),
        ),
      );

      await _booksDao.setAvailability(bookId, false);

      final loan = Loan(
        id: id,
        bookId: bookId,
        borrower: borrower,
        loanDate: now,
        dueDate: dueDate?.millisecondsSinceEpoch,
        returnDate: null,
        status: 'active',
      );

      return Right(LoanModel.fromDrift(loan));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> returnBook(int loanId, int bookId) async {
    try {
      await _loansDao.returnLoan(loanId);
      await _booksDao.setAvailability(bookId, true);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}