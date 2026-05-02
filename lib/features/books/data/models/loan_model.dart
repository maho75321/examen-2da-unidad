
import '../../../../core/database/app_database.dart';
import '../../domain/entities/loan_entity.dart';

class LoanModel extends LoanEntity {
  const LoanModel({
    required super.id,
    required super.bookId,
    required super.borrower,
    required super.loanDate,
    super.dueDate,
    super.returnDate,
    required super.status,
  });

  factory LoanModel.fromDrift(Loan row) => LoanModel(
        id: row.id,
        bookId: row.bookId,
        borrower: row.borrower,
        loanDate: DateTime.fromMillisecondsSinceEpoch(row.loanDate),
        dueDate: row.dueDate != null
            ? DateTime.fromMillisecondsSinceEpoch(row.dueDate!)
            : null,
        returnDate: row.returnDate != null
            ? DateTime.fromMillisecondsSinceEpoch(row.returnDate!)
            : null,
        status: row.status,
      );
}