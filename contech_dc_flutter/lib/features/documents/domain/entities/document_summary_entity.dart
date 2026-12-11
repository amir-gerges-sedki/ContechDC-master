import 'package:equatable/equatable.dart';

class DocumentSummaryEntity extends Equatable {
  final int total;
  final int pending;
  final int completed;
  final int downloaded;
  final Map<String, int> byType;
  final Map<String, int> byAction;
  final Map<String, int> byProject;
  final Map<String, int> byDepartment;

  const DocumentSummaryEntity({
    required this.total,
    required this.pending,
    required this.completed,
    this.downloaded = 0,
    this.byType = const {},
    this.byAction = const {},
    this.byProject = const {},
    this.byDepartment = const {},
  });

  @override
  List<Object?> get props => [
        total,
        pending,
        completed,
        downloaded,
        byType,
        byAction,
        byProject,
        byDepartment,
      ];
}
