import '../../domain/entities/project_entity.dart';

class ProjectModel extends ProjectEntity {
  const ProjectModel({
    required super.name,
    required super.description,
    super.counters = const {},
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      counters: json['counters'] is Map<String, dynamic>
          ? json['counters'] as Map<String, dynamic>
          : {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'counters': counters,
    };
  }
}
