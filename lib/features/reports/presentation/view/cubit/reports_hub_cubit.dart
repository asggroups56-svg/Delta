import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_template/features/reports/presentation/view/cubit/reports_hub_state.dart';

/// Search and expansion state for the Reports hub screen.
class ReportsHubCubit extends Cubit<ReportsHubState> {
  ReportsHubCubit() : super(const ReportsHubState());

  /// Updates the search query. While searching every category is auto-expanded
  /// so matching reports are immediately visible; clearing it collapses all.
  void updateQuery(String value, {required Iterable<String> categoryKeys}) {
    final query = value.trim();
    if (query == state.query) return;
    emit(
      ReportsHubState(
        query: query,
        expandedCategories: query.isEmpty
            ? const <String>{}
            : categoryKeys.toSet(),
      ),
    );
  }

  void clearQuery() {
    if (state.query.isEmpty && state.expandedCategories.isEmpty) return;
    emit(const ReportsHubState());
  }

  void toggleCategory(String key) {
    final next = Set<String>.from(state.expandedCategories);
    if (!next.add(key)) next.remove(key);
    emit(state.copyWith(expandedCategories: next));
  }
}
