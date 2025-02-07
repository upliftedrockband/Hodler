import 'package:equatable/equatable.dart';
import '../../../transactions/domain/transaction_info_dto.dart';

class PortfolioInfoDto extends Equatable {
  final String id;
  final List<TransactionInfoDto> transactions;

  const PortfolioInfoDto({
    required this.id,
    required this.transactions,
  });

  @override
  List<Object?> get props => [id, transactions];
}
