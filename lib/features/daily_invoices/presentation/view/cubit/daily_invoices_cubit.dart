import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_template/features/daily_invoices/data/models/daily_invoice_models.dart';
import 'package:my_template/features/daily_invoices/presentation/view/cubit/daily_invoices_state.dart';

/// UI-only cubit for the Daily Invoices screen. Mock data now, API later.
class DailyInvoicesCubit extends Cubit<DailyInvoicesState> {
  DailyInvoicesCubit()
    : super(const DailyInvoicesState(data: DailyInvoicesData.mock));
}
