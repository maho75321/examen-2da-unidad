// lib/features/books/domain/entities/book_entity.dart
//
// ══════════════════════════════════════════════════════
//  ⚠️  IMPLEMENTACIÓN INCOMPLETA
//      Completa los métodos marcados con // TODO
// ══════════════════════════════════════════════════════
import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final int    id;
  final String title;
  final String author;
  final String? isbn;
  final int    year;
  final String genre;
  final bool   available;
  final DateTime addedAt;

  const BookEntity({
    required this.id,
    required this.title,
    required this.author,
    this.isbn,
    required this.year,
    required this.genre,
    required this.available,
    required this.addedAt,
  });

  // ── Reglas de negocio ──────────────────────────────

  /// TODO A: Retorna true si el libro fue publicado hace más de 50 años.
  bool get isClassic {
    return (DateTime.now().year - year) > 50; // ERROR CORREGIDO
  }

  /// TODO B: Retorna una etiqueta de estado
  String get statusLabel {
    return available ? "Disponible" : "Prestado"; // ERROR CORREGIDO
  }

  /// TODO C: Retorna el año como String con prefijo "Año: "
  String get yearLabel {
    return "Año: $year"; // ERROR CORREGIDO
  }

  @override
  List<Object?> get props =>
      [id, title, author, isbn, year, genre, available, addedAt];
}

