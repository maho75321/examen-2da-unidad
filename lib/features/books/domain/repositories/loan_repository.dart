import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/loan_entity.dart';

abstract class LoanRepository {
  Stream<List<LoanEntity>> watchAllLoans();

  Future<Either<Failure, List<LoanEntity>>> getActiveLoans();

  Future<Either<Failure, LoanEntity>> createLoan({
    required int bookId,
    required String borrower,
    DateTime? dueDate,
  });

  Future<Either<Failure, void>> returnBook(int loanId, int bookId);
}