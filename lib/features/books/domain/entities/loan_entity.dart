import 'package:equatable/equatable.dart';

class LoanEntity extends Equatable {
  final int id;
  final int bookId;
  final String borrower;
  final DateTime loanDate;
  final DateTime? dueDate;
  final DateTime? returnDate;
  final String status;

  const LoanEntity({
    required this.id,
    required this.bookId,
    required this.borrower,
    required this.loanDate,
    this.dueDate,
    this.returnDate,
    required this.status,
  });

  bool get isOverdue =>
      status == "active" &&
      dueDate != null &&
      dueDate!.isBefore(DateTime.now());

  bool get isReturned => returnDate != null;

  @override
  List<Object?> get props =>
      [id, bookId, borrower, loanDate, dueDate, returnDate, status];
}