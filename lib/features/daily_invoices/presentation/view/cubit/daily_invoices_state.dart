import 'package:equatable/equatable.dart';
import 'package:my_template/features/daily_invoices/data/models/daily_invoice_models.dart';

class DailyInvoicesState extends Equatable {
  final DailyInvoicesData data;

  const DailyInvoicesState({required this.data});

  @override
  List<Object?> get props => [data];
}
