// lib/core/database/app_database.dart
//
// ✔ CORREGIDO: inicialización para tests (factory forTesting)
// ✔ Tablas y DAOs consistentes con los tests
//

import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// ─────────────────────────────────────────────────────
// TABLA: books
// ─────────────────────────────────────────────────────
class Books extends Table {
  IntColumn  get id       => integer().autoIncrement()();
  TextColumn get title    => text().withLength(min: 1, max: 200)();
  TextColumn get author   => text()();
  TextColumn get isbn     => text().nullable()();
  IntColumn  get year     => integer().withDefault(const Constant(2000))();
  TextColumn get genre    => text().withDefault(const Constant('General'))();

  BoolColumn get available =>
      boolean().withDefault(const Constant(true))();

  IntColumn  get addedAt  => integer().named('added_at')();
}

// ─────────────────────────────────────────────────────
// TABLA: loans
// ─────────────────────────────────────────────────────
class Loans extends Table {
  IntColumn  get id         => integer().autoIncrement()();

  IntColumn  get bookId =>
      integer().named('book_id').references(Books, #id)();

  TextColumn get borrower   => text()();
  IntColumn  get loanDate   => integer().named('loan_date')();
  IntColumn  get dueDate    => integer().named('due_date').nullable()();
  IntColumn  get returnDate => integer().named('return_date').nullable()();
  TextColumn get status     =>
      text().withDefault(const Constant('active'))();
}

// ─────────────────────────────────────────────────────
// DAO: BooksDao
// ─────────────────────────────────────────────────────
@DriftAccessor(tables: [Books])
class BooksDao extends DatabaseAccessor<AppDatabase> with _$BooksDaoMixin {
  BooksDao(super.db);

  Future<List<Book>> getAllBooks() => select(books).get();

  Stream<List<Book>> watchAllBooks() => select(books).watch();

  Stream<List<Book>> watchAvailableBooks() =>
      (select(books)..where((b) => b.available.equals(true))).watch();

  Future<List<Book>> getByGenre(String genre) =>
      (select(books)..where((b) => b.genre.equals(genre))).get();

  Future<int> insertBook(BooksCompanion book) =>
      into(books).insert(book);

  Future<bool> updateBook(int id, BooksCompanion data) async {
    final updated = await (update(books)..where((b) => b.id.equals(id)))
        .write(data);
    return updated > 0;
  }

  Future<void> setAvailability(int id, bool available) async {
    await (update(books)..where((b) => b.id.equals(id)))
        .write(BooksCompanion(available: Value(available)));
  }

  Future<int> deleteBook(int id) {
    return (delete(books)..where((b) => b.id.equals(id))).go();
  }
}

// ─────────────────────────────────────────────────────
// DAO: LoansDao
// ─────────────────────────────────────────────────────
@DriftAccessor(tables: [Loans])
class LoansDao extends DatabaseAccessor<AppDatabase> with _$LoansDaoMixin {
  LoansDao(super.db);

  Stream<List<Loan>> watchAllLoans() => select(loans).watch();

  Future<List<Loan>> getActiveLoans() =>
      (select(loans)..where((l) => l.status.equals('active'))).get();

  Future<List<Loan>> getLoansByBook(int bookId) =>
      (select(loans)..where((l) => l.bookId.equals(bookId))).get();

  Future<int> insertLoan(LoansCompanion loan) =>
      into(loans).insert(loan);

  Future<void> returnLoan(int loanId) async {
    await (update(loans)..where((l) => l.id.equals(loanId)))
        .write(LoansCompanion(
          status: const Value('returned'),
          returnDate: Value(DateTime.now().millisecondsSinceEpoch),
        ));
  }
}

// ─────────────────────────────────────────────────────
// DATABASE
// ─────────────────────────────────────────────────────
@DriftDatabase(
  tables: [Books, Loans],
  daos:   [BooksDao, LoansDao],
)
class AppDatabase extends _$AppDatabase {

  // ✔ Producción
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  // 🔥 CLAVE PARA QUE LOS TESTS FUNCIONEN
  factory AppDatabase.forTesting(QueryExecutor executor) {
    return AppDatabase(executor);
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await customStatement('PRAGMA foreign_keys=ON');
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys=ON');
    },
  );

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'bibliotrack.db'));
      return NativeDatabase.createInBackground(file);
    });
  }
}