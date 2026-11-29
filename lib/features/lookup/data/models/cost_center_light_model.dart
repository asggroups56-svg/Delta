/// One cost center as returned by `CostCenter/GetLight`.
///
/// The endpoint returns a flat list where every center points at its parent
/// through [centerParent]. [buildCostCentersForest] turns that list into the
/// expandable tree shown on the Accounts page.
class CostCenterLightModel {
  final int costCenterNo;
  final String centerName;
  final int? centerParent;
  final int? centerType;
  final int? centerKind;
  final int? centerLevel;
  final double? debit;
  final double? credit;

  const CostCenterLightModel({
    required this.costCenterNo,
    required this.centerName,
    this.centerParent,
    this.centerType,
    this.centerKind,
    this.centerLevel,
    this.debit,
    this.credit,
  });

  factory CostCenterLightModel.fromJson(Map<String, dynamic> json) {
    return CostCenterLightModel(
      costCenterNo: _asInt(json['costCenterNo']) ?? 0,
      centerName: (json['centerName'] as String?)?.trim() ?? '',
      centerParent: _asInt(json['centerParent']),
      centerType: _asInt(json['centerType']),
      centerKind: _asInt(json['centerKind']),
      centerLevel: _asInt(json['centerLevel']),
      debit: _asDouble(json['debit']),
      credit: _asDouble(json['credit']),
    );
  }

  Map<String, dynamic> toJson() => {
    'costCenterNo': costCenterNo,
    'centerName': centerName,
    'centerParent': centerParent,
    'centerType': centerType,
    'centerKind': centerKind,
    'centerLevel': centerLevel,
    'debit': debit,
    'credit': credit,
  };
}

/// A node in the cost-center hierarchy.
class CostCentersTreeNode {
  final CostCenterLightModel center;
  final List<CostCentersTreeNode> children;

  const CostCentersTreeNode({
    required this.center,
    this.children = const <CostCentersTreeNode>[],
  });
}

/// Builds the cost-center hierarchy from the flat list returned by the endpoint.
///
/// Centers whose parent is not part of the current page/result are treated as
/// roots so paged or filtered responses never lose rows.
List<CostCentersTreeNode> buildCostCentersForest(
  List<CostCenterLightModel> centers,
) {
  final byNumber = <int, CostCenterLightModel>{};
  for (final center in centers) {
    byNumber[center.costCenterNo] = center;
  }

  final unique = byNumber.values.toList();
  final childrenByParent = <int, List<CostCenterLightModel>>{};
  final roots = <CostCenterLightModel>[];

  for (final center in unique) {
    final parent = center.centerParent;
    if (parent != null &&
        parent != center.costCenterNo &&
        byNumber.containsKey(parent)) {
      childrenByParent
          .putIfAbsent(parent, () => <CostCenterLightModel>[])
          .add(center);
    } else {
      roots.add(center);
    }
  }

  int byCostCenterNo(CostCenterLightModel a, CostCenterLightModel b) =>
      a.costCenterNo.compareTo(b.costCenterNo);

  roots.sort(byCostCenterNo);
  for (final children in childrenByParent.values) {
    children.sort(byCostCenterNo);
  }

  final visited = <int>{};
  CostCentersTreeNode buildNode(CostCenterLightModel center) {
    visited.add(center.costCenterNo);
    final children = <CostCentersTreeNode>[];
    for (final child
        in childrenByParent[center.costCenterNo] ??
            const <CostCenterLightModel>[]) {
      if (visited.contains(child.costCenterNo)) continue;
      children.add(buildNode(child));
    }
    return CostCentersTreeNode(center: center, children: children);
  }

  final forest = <CostCentersTreeNode>[
    for (final root in roots) buildNode(root),
  ];

  // Defensive: a malformed parent cycle would otherwise hide centers.
  for (final center in unique..sort(byCostCenterNo)) {
    if (!visited.contains(center.costCenterNo)) {
      forest.add(buildNode(center));
    }
  }

  return forest;
}

class CostCenterLightResponse {
  final List<CostCenterLightModel> costCenters;
  final bool hasMore;
  final bool success;
  final String message;
  final int totalRecords;

  const CostCenterLightResponse({
    required this.costCenters,
    required this.hasMore,
    required this.success,
    required this.message,
    required this.totalRecords,
  });

  factory CostCenterLightResponse.fromJson(Map<String, dynamic> json) {
    final list = json['costCenters'] as List? ?? [];
    return CostCenterLightResponse(
      costCenters: list
          .whereType<Map<String, dynamic>>()
          .map(CostCenterLightModel.fromJson)
          .toList(),
      hasMore: json['hasMore'] as bool? ?? false,
      success: json['success'] as bool? ?? true,
      message: (json['message'] as String?) ?? '',
      totalRecords: _asInt(json['totalRecords']) ?? list.length,
    );
  }
}

/// Flat centers plus the tree built from them, used by the Accounts page.
class CostCentersTreeResponse {
  final List<CostCenterLightModel> centers;
  final List<CostCentersTreeNode> forest;
  final bool hasMore;
  final bool success;
  final String message;
  final int totalRecords;

  const CostCentersTreeResponse({
    required this.centers,
    required this.forest,
    required this.hasMore,
    required this.success,
    required this.message,
    required this.totalRecords,
  });

  factory CostCentersTreeResponse.fromJson(Map<String, dynamic> json) {
    final raw = _pickCentersList(json);
    final centers = raw
        .whereType<Map<String, dynamic>>()
        .map(CostCenterLightModel.fromJson)
        .toList();

    return CostCentersTreeResponse(
      centers: centers,
      forest: buildCostCentersForest(centers),
      hasMore: json['hasMore'] as bool? ?? false,
      success: json['success'] as bool? ?? true,
      message: (json['message'] as String?) ?? '',
      totalRecords: _asInt(json['totalRecords']) ?? centers.length,
    );
  }
}

List<dynamic> _pickCentersList(Map<String, dynamic> json) {
  for (final key in const ['costCenters', 'centers', 'costCenterTree']) {
    final value = json[key];
    if (value is List) return value;
  }
  return const <dynamic>[];
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? _asDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
