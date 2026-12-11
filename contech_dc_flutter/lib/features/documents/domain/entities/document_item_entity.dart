import 'package:equatable/equatable.dart';

class DocumentItemEntity extends Equatable {
  final String id;
  final String? uniqueId;
  final String? irNo;
  final String? sdNo;
  final String? revNo;
  final String? displayNumber;
  final dynamic serialNumber;
  final String project;
  final String department;
  final String requestType;
  final String desc;
  final String location;
  final String? locationType;
  final String? floor;
  final String? category;
  final String? testAge;
  final String user;
  final bool isDone;
  final bool isArchived;
  final String? action;
  final String? actionUpdatedBy;
  final String? actionUpdatedAt;
  final List<String> refDrawings;
  final String? refMethod;
  final String? sentAt;
  final String? createdAt;
  final String? receivedDate;
  final String? downloadedAt;
  final String? downloadedBy;
  final String? parentDocumentId;
  final String? parentDocumentNumber;
  final int? revisionNumber;
  final String? userRevNumber;
  final bool isRevision;
  final bool isCpr;

  const DocumentItemEntity({
    required this.id,
    this.uniqueId,
    this.irNo,
    this.sdNo,
    this.revNo,
    this.displayNumber,
    this.serialNumber,
    required this.project,
    required this.department,
    required this.requestType,
    required this.desc,
    required this.location,
    this.locationType,
    this.floor,
    this.category,
    this.testAge,
    required this.user,
    required this.isDone,
    required this.isArchived,
    this.action,
    this.actionUpdatedBy,
    this.actionUpdatedAt,
    this.refDrawings = const [],
    this.refMethod,
    this.sentAt,
    this.createdAt,
    this.receivedDate,
    this.downloadedAt,
    this.downloadedBy,
    this.parentDocumentId,
    this.parentDocumentNumber,
    this.revisionNumber,
    this.userRevNumber,
    this.isRevision = false,
    this.isCpr = false,
  });

  String get documentNumber {
    if (revNo != null && revNo!.isNotEmpty) return revNo!;
    if (irNo != null && irNo!.isNotEmpty) return irNo!;
    if (sdNo != null && sdNo!.isNotEmpty) return sdNo!;
    if (displayNumber != null && displayNumber!.isNotEmpty) return displayNumber!;
    return id.substring(0, 8);
  }

  String get effectiveDate {
    if (sentAt != null && sentAt!.isNotEmpty) return sentAt!;
    if (receivedDate != null && receivedDate!.isNotEmpty) return receivedDate!;
    if (createdAt != null && createdAt!.isNotEmpty) return createdAt!;
    return '-';
  }

  @override
  List<Object?> get props => [
        id,
        irNo,
        sdNo,
        revNo,
        project,
        department,
        requestType,
        desc,
        location,
        user,
        isDone,
        isArchived,
        action,
      ];
}
