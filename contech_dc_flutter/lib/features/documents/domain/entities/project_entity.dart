import 'package:equatable/equatable.dart';

class ProjectEntity extends Equatable {
  final String name;
  final String description;
  final Map<String, dynamic> counters;

  const ProjectEntity({
    required this.name,
    required this.description,
    this.counters = const {},
  });

  @override
  List<Object?> get props => [name, description, counters];
}
