// 📝 IT Management Module - Get All Tickets Use Case
// Caso de uso para obtener todos los tickets

import 'package:dartz/dartz.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/it_ticket.dart';
import '../repositories/it_ticket_repository.dart';
import '../../core/failure.dart';

/// Caso de uso: Obtener todos los tickets
class GetAllTickets implements UseCase<List<ITTicket>, NoParams> {
  final ITTicketRepository repository;

  GetAllTickets({required this.repository});

  @override
  Future<Either<ITFailure, List<ITTicket>>> call(NoParams params) async {
    return await repository.getAllTickets();
  }
}
