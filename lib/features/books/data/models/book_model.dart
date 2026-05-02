// lib/features/books/data/models/book_model.dart
import '../../../../core/database/app_database.dart';
import '../../domain/entities/book_entity.dart';
import 'package:drift/drift.dart'; // ERROR CORREGIDO

class BookModel extends BookEntity {
  const BookModel({
    required super.id,
    required super.title,
    required super.author,
    super.isbn,
    required super.year,
    required super.genre,
    required super.available,
    required super.addedAt,
  });

  factory BookModel.fromDrift(Book row) => BookModel(
        id: row.id,
        title: row.title,
        author: row.author,
        isbn: row.isbn,
        year: row.year,
        genre: row.genre,
        available: row.available,
        addedAt: DateTime.fromMillisecondsSinceEpoch(row.addedAt),
      );

  BooksCompanion toDriftCompanion() => BooksCompanion.insert(
        title: title,
        author: author,
        isbn: isbn != null
            ? Value(isbn)
            : const Value.absent(), // ERROR CORREGIDO
        year: Value(year),
        genre: Value(genre),
        addedAt: DateTime.now().millisecondsSinceEpoch,
      );
}