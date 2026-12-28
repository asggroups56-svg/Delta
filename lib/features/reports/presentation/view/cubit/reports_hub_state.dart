import 'package:equatable/equatable.dart';

class ReportsHubState extends Equatable {
  final String query;
  final Set<String> expandedCategories;

  const ReportsHubState({
    this.query = '',
    this.expandedCategories = const <String>{},
  });

  bool isExpanded(String categoryKey) =>
      expandedCategories.contains(categoryKey);

  ReportsHubState copyWith({
    String? query,
    Set<String>? expandedCategories,
  }) {
    return ReportsHubState(
      query: query ?? this.query,
      expandedCategories: expandedCategories ?? this.expandedCategories,
    );
  }

  @override
  List<Object?> get props => [query, expandedCategories];
}
