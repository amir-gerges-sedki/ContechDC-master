import 'package:equatable/equatable.dart';
import '../../../domain/entities/document_item_entity.dart';
import '../../../domain/entities/project_entity.dart';

enum EngineerStatus { initial, loading, success, failure }

class EngineerState extends Equatable {
  final EngineerStatus status;
  final List<ProjectEntity> projects;
  final List<String> locations;
  final Map<String, List<String>> descriptions;
  final List<DocumentItemEntity> records;
  final bool isSubmitting;
  final String? submissionSuccessNumber;
  final String? errorMessage;
  final bool todayOnly;

  const EngineerState({
    this.status = EngineerStatus.initial,
    this.projects = const [],
    this.locations = const [],
    this.descriptions = const {},
    this.records = const [],
    this.isSubmitting = false,
    this.submissionSuccessNumber,
    this.errorMessage,
    this.todayOnly = false,
  });

  EngineerState copyWith({
    EngineerStatus? status,
    List<ProjectEntity>? projects,
    List<String>? locations,
    Map<String, List<String>>? descriptions,
    List<DocumentItemEntity>? records,
    bool? isSubmitting,
    String? submissionSuccessNumber,
    String? errorMessage,
    bool? todayOnly,
  }) {
    return EngineerState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      locations: locations ?? this.locations,
      descriptions: descriptions ?? this.descriptions,
      records: records ?? this.records,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionSuccessNumber: submissionSuccessNumber,
      errorMessage: errorMessage,
      todayOnly: todayOnly ?? this.todayOnly,
    );
  }

  @override
  List<Object?> get props => [
        status,
        projects,
        locations,
        descriptions,
        records,
        isSubmitting,
        submissionSuccessNumber,
        errorMessage,
        todayOnly,
      ];
}
