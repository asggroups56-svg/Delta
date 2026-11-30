/// Represents an assistant code item returned by `AssistantCode/Get`.
class AssistantCodeTreeModel {
  final int assCode;
  final String assName;
  final String? eassName;
  final int? mainAccountNo;
  final int? accountType;
  final int accountLevel;
  final int? assParent;
  final double? debit;
  final double? credit;

  const AssistantCodeTreeModel({
    required this.assCode,
    required this.assName,
    this.eassName,
    this.mainAccountNo,
    this.accountType,
    this.accountLevel = 1,
    this.assParent,
    this.debit,
    this.credit,
  });

  factory AssistantCodeTreeModel.fromJson(Map<String, dynamic> json) {
    final normalized = <String, dynamic>{
      for (final entry in json.entries)
        entry.key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''):
            entry.value,
    };

    int? parseCode(dynamic raw) {
      if (raw == null) return null;
      if (raw is num) return raw.toInt();
      return int.tryParse(raw.toString().trim());
    }

    double? parseDouble(dynamic raw) {
      if (raw == null) return null;
      if (raw is double) return raw;
      if (raw is num) return raw.toDouble();
      return double.tryParse(raw.toString().trim());
    }

    // Code resolution
    final code = parseCode(normalized['asscode']) ??
        parseCode(normalized['assistantcode']) ??
        parseCode(normalized['code']) ??
        parseCode(normalized['accountno']) ??
        0;

    // Name resolution
    final name = (normalized['assname'] ??
            normalized['assistantname'] ??
            normalized['name'] ??
            normalized['accountname'] ??
            code.toString())
        .toString()
        .trim();

    final ename = (normalized['eassname'] ??
            normalized['assename'] ??
            normalized['assistantename'] ??
            normalized['ename'])
        ?.toString()
        .trim();

    final mainAcc = parseCode(normalized['mainaccountno']) ??
        parseCode(normalized['mainaccount']) ??
        parseCode(normalized['accountno']);

    final type = parseCode(normalized['accounttype']) ??
        parseCode(normalized['type']) ??
        parseCode(normalized['asstype']);

    final level = parseCode(normalized['accountlevel']) ??
        parseCode(normalized['level']) ??
        parseCode(normalized['asslevel']) ??
        1;

    final parent = parseCode(normalized['assparent']) ??
        parseCode(normalized['parentcode']) ??
        parseCode(normalized['parentasscode']) ??
        parseCode(normalized['parent']);

    final deb = parseDouble(normalized['debit']);
    final cred = parseDouble(normalized['credit']);

    return AssistantCodeTreeModel(
      assCode: code,
      assName: name,
      eassName: ename,
      mainAccountNo: mainAcc,
      accountType: type,
      accountLevel: level,
      assParent: parent,
      debit: deb,
      credit: cred,
    );
  }

  /// Returns localized display name.
  String nameFor({required bool isArabic}) {
    if (!isArabic && eassName != null && eassName!.isNotEmpty) {
      return eassName!;
    }
    return assName;
  }
}

/// A node in the assistant codes hierarchy.
class AssistantCodesTreeNode {
  final AssistantCodeTreeModel code;
  final List<AssistantCodesTreeNode> children;

  const AssistantCodesTreeNode({
    required this.code,
    this.children = const <AssistantCodesTreeNode>[],
  });
}

/// Builds the assistant code hierarchy from a flat list.
List<AssistantCodesTreeNode> buildAssistantCodesForest(
  List<AssistantCodeTreeModel> codes,
) {
  final byNumber = <int, AssistantCodeTreeModel>{};
  for (final item in codes) {
    byNumber[item.assCode] = item;
  }

  final unique = byNumber.values.toList();
  final childrenByParent = <int, List<AssistantCodeTreeModel>>{};
  final roots = <AssistantCodeTreeModel>[];

  for (final item in unique) {
    final parent = item.assParent;
    if (parent != null &&
        parent != item.assCode &&
        byNumber.containsKey(parent)) {
      childrenByParent
          .putIfAbsent(parent, () => <AssistantCodeTreeModel>[])
          .add(item);
    } else {
      roots.add(item);
    }
  }

  int byAssCode(AssistantCodeTreeModel a, AssistantCodeTreeModel b) =>
      a.assCode.compareTo(b.assCode);

  roots.sort(byAssCode);
  for (final children in childrenByParent.values) {
    children.sort(byAssCode);
  }

  final visited = <int>{};

  AssistantCodesTreeNode buildNode(AssistantCodeTreeModel item) {
    visited.add(item.assCode);
    final children = <AssistantCodesTreeNode>[];
    for (final child
        in childrenByParent[item.assCode] ??
            const <AssistantCodeTreeModel>[]) {
      if (visited.contains(child.assCode)) continue;
      children.add(buildNode(child));
    }
    return AssistantCodesTreeNode(code: item, children: children);
  }

  final forest = <AssistantCodesTreeNode>[
    for (final root in roots) buildNode(root),
  ];

  for (final item in unique..sort(byAssCode)) {
    if (!visited.contains(item.assCode)) {
      forest.add(buildNode(item));
    }
  }

  return forest;
}

/// Response returned by `AssistantCode/Get`.
class AssistantCodesTreeResponse {
  final List<AssistantCodeTreeModel> assistantCodes;
  final List<AssistantCodesTreeNode> forest;
  final int companyDecimalPlaces;
  final int companyModName;
  final bool canAdd;
  final bool canEdit;
  final bool canDelete;
  final bool hasRecords;
  final int totalRecords;
  final bool? hasMoreRecords;
  final int page;
  final int pageSize;
  final bool success;
  final String message;
  final bool hasMore;

  const AssistantCodesTreeResponse({
    required this.assistantCodes,
    required this.forest,
    required this.companyDecimalPlaces,
    required this.companyModName,
    required this.canAdd,
    required this.canEdit,
    required this.canDelete,
    required this.hasRecords,
    required this.totalRecords,
    required this.hasMoreRecords,
    required this.page,
    required this.pageSize,
    required this.success,
    required this.message,
    required this.hasMore,
  });

  factory AssistantCodesTreeResponse.fromJson(dynamic response) {
    if (response is! Map) {
      return const AssistantCodesTreeResponse(
        assistantCodes: [],
        forest: [],
        companyDecimalPlaces: 2,
        companyModName: 1,
        canAdd: false,
        canEdit: false,
        canDelete: false,
        hasRecords: false,
        totalRecords: 0,
        hasMoreRecords: null,
        page: 1,
        pageSize: 10,
        success: false,
        message: '',
        hasMore: false,
      );
    }

    final json = Map<String, dynamic>.from(response);
    final rawList = json['assistantCodes'] ?? json['codes'] ?? json['items'];
    final List<AssistantCodeTreeModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map) {
          try {
            list.add(AssistantCodeTreeModel.fromJson(Map<String, dynamic>.from(item)));
          } catch (_) {}
        }
      }
    }

    final page = _asInt(json['page']) ?? 1;
    final pageSize = _asInt(json['pageSize']) ?? 10;
    final totalRecords = _asInt(json['totalRecords']) ?? list.length;
    final hasRecords = json['hasRecords'] as bool? ?? list.isNotEmpty;
    final hasMoreRecords = json['hasMoreRecords'] as bool?;

    final hasMore = hasMoreRecords ??
        (hasRecords &&
            list.length >= pageSize &&
            (totalRecords == 0 || (page * pageSize < totalRecords)));

    return AssistantCodesTreeResponse(
      assistantCodes: list,
      forest: buildAssistantCodesForest(list),
      companyDecimalPlaces: _asInt(json['companyDecimalPlaces']) ?? 2,
      companyModName: _asInt(json['companyModName']) ?? 1,
      canAdd: json['canAdd'] as bool? ?? false,
      canEdit: json['canEdit'] as bool? ?? false,
      canDelete: json['canDelete'] as bool? ?? false,
      hasRecords: hasRecords,
      totalRecords: totalRecords,
      hasMoreRecords: hasMoreRecords,
      page: page,
      pageSize: pageSize,
      success: json['success'] as bool? ?? true,
      message: json['message']?.toString() ?? '',
      hasMore: hasMore,
    );
  }
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}
