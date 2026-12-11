import '../../domain/entities/document_item_entity.dart';

class DocumentItemModel extends DocumentItemEntity {
  const DocumentItemModel({
    required super.id,
    super.uniqueId,
    super.irNo,
    super.sdNo,
    super.revNo,
    super.displayNumber,
    super.serialNumber,
    required super.project,
    required super.department,
    required super.requestType,
    required super.desc,
    required super.location,
    super.locationType,
    super.floor,
    super.category,
    super.testAge,
    required super.user,
    required super.isDone,
    required super.isArchived,
    super.action,
    super.actionUpdatedBy,
    super.actionUpdatedAt,
    super.refDrawings = const [],
    super.refMethod,
    super.sentAt,
    super.createdAt,
    super.receivedDate,
    super.downloadedAt,
    super.downloadedBy,
    super.parentDocumentId,
    super.parentDocumentNumber,
    super.revisionNumber,
    super.userRevNumber,
    super.isRevision = false,
    super.isCpr = false,
  });

  factory DocumentItemModel.fromJson(Map<String, dynamic> json) {
    List<String> drawings = [];
    if (json['refDrawings'] is List) {
      drawings = (json['refDrawings'] as List).map((e) => e.toString()).toList();
    } else if (json['refSD'] != null) {
      drawings = [json['refSD'].toString()];
    }

    final reqType = (json['requestType'] ??
            (json['isCPR'] == true ? 'CPR' : (json['sdNo'] != null ? 'SD' : (json['isRevision'] == true ? 'REVISION' : 'IR'))))
        .toString()
        .toUpperCase();

    final isRev = json['isRevision'] == true || reqType == 'REVISION';
    final isCp = json['isCPR'] == true || reqType == 'CPR';

    return DocumentItemModel(
      id: (json['id'] ?? json['uniqueId'] ?? '').toString(),
      uniqueId: json['uniqueId']?.toString(),
      irNo: json['irNo']?.toString(),
      sdNo: json['sdNo']?.toString(),
      revNo: json['revNo']?.toString(),
      displayNumber: json['displayNumber']?.toString(),
      serialNumber: json['serialNumber'],
      project: (json['project'] ?? '').toString(),
      department: (json['department'] ?? 'Civil').toString(),
      requestType: reqType,
      desc: (json['desc'] ?? json['revNote'] ?? json['subject'] ?? '').toString(),
      location: (json['location'] ?? json['floor'] ?? '').toString(),
      locationType: json['locationType']?.toString(),
      floor: json['floor']?.toString(),
      category: json['category']?.toString(),
      testAge: json['testAge']?.toString(),
      user: (json['user'] ?? json['username'] ?? '').toString(),
      isDone: json['isDone'] == true,
      isArchived: json['isArchived'] == true,
      action: json['action']?.toString(),
      actionUpdatedBy: json['actionUpdatedBy']?.toString(),
      actionUpdatedAt: json['actionUpdatedAt']?.toString(),
      refDrawings: drawings,
      refMethod: json['refMethod']?.toString() ?? json['RefMethod']?.toString(),
      sentAt: json['sentAt']?.toString(),
      createdAt: json['createdAt']?.toString(),
      receivedDate: json['receivedDate']?.toString(),
      downloadedAt: json['downloadedAt']?.toString(),
      downloadedBy: json['downloadedBy']?.toString(),
      parentDocumentId: json['parentDocumentId']?.toString(),
      parentDocumentNumber: json['parentDocumentNumber']?.toString(),
      revisionNumber: json['revisionNumber'] is int
          ? json['revisionNumber'] as int
          : int.tryParse(json['revisionNumber']?.toString() ?? ''),
      userRevNumber: json['userRevNumber']?.toString() ?? json['revText']?.toString(),
      isRevision: isRev,
      isCpr: isCp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uniqueId': uniqueId,
      'irNo': irNo,
      'sdNo': sdNo,
      'revNo': revNo,
      'displayNumber': displayNumber,
      'project': project,
      'department': department,
      'requestType': requestType,
      'desc': desc,
      'location': location,
      'user': user,
      'isDone': isDone,
      'isArchived': isArchived,
      'action': action,
      'refDrawings': refDrawings,
      'refMethod': refMethod,
      'sentAt': sentAt,
      'receivedDate': receivedDate,
    };
  }
}
