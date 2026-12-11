import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/contech_button.dart';
import '../../../../core/widgets/contech_card.dart';
import '../../../../core/widgets/contech_text_field.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../cubit/engineer/engineer_cubit.dart';
import '../cubit/engineer/engineer_state.dart';

class CreateInspectionPage extends StatefulWidget {
  final UserEntity user;
  final String initialType;
  final VoidCallback onSuccess;

  const CreateInspectionPage({
    super.key,
    required this.user,
    this.initialType = 'IR',
    required this.onSuccess,
  });

  @override
  State<CreateInspectionPage> createState() => _CreateInspectionPageState();
}

class _CreateInspectionPageState extends State<CreateInspectionPage> {
  late String _selectedType;
  String? _selectedProject;
  late String _selectedDepartment;
  String? _selectedLocation;
  final _customLocationController = TextEditingController();
  final _descController = TextEditingController();
  final _refDrawingInputController = TextEditingController();
  final _refMethodController = TextEditingController();
  final List<String> _refDrawings = [];
  String _selectedTestAge = '7 Days';
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType.toUpperCase();
    _selectedDepartment = widget.user.isEngineer && AppStrings.departments.contains(widget.user.department)
        ? widget.user.department
        : 'Civil';

    final engineerCubit = context.read<EngineerCubit>();
    if (engineerCubit.state.projects.isNotEmpty) {
      _selectedProject = engineerCubit.state.projects.first.name;
      _onProjectChanged(_selectedProject!);
    }
  }

  void _onProjectChanged(String project) {
    setState(() {
      _selectedProject = project;
      _selectedLocation = null;
    });
    final cubit = context.read<EngineerCubit>();
    cubit.loadLocations(project, requestType: _selectedType);
    cubit.loadDescriptions(
      requestType: _selectedType,
      department: _selectedDepartment,
      project: project,
    );
  }

  void _onTypeChanged(String type) {
    setState(() {
      _selectedType = type;
      if (type == 'CPR') {
        _selectedDepartment = 'Civil';
      }
    });
    if (_selectedProject != null) {
      _onProjectChanged(_selectedProject!);
    }
  }

  void _addRefDrawing() {
    final text = _refDrawingInputController.text.trim();
    if (text.isNotEmpty && !_refDrawings.contains(text)) {
      if (_refDrawings.length >= 20) {
        setState(() => _validationError = 'Maximum 20 drawing references allowed');
        return;
      }
      setState(() {
        _refDrawings.add(text);
        _refDrawingInputController.clear();
        _validationError = null;
      });
    }
  }

  void _submit() async {
    if (_selectedProject == null || _selectedProject!.isEmpty) {
      setState(() => _validationError = 'Please select a project');
      return;
    }

    final location = _selectedLocation ?? _customLocationController.text.trim();
    if (location.isEmpty) {
      setState(() => _validationError = 'Please select or enter a location');
      return;
    }

    final desc = _descController.text.trim();
    if (desc.isEmpty && _selectedType != 'TR') {
      setState(() => _validationError = 'Please enter a description');
      return;
    }

    setState(() => _validationError = null);

    final payload = {
      'project': _selectedProject,
      'department': _selectedDepartment,
      'requestType': _selectedType,
      'location': location,
      'desc': desc,
      'refDrawings': _refDrawings,
      if (_refMethodController.text.trim().isNotEmpty)
        'refMethod': _refMethodController.text.trim(),
      if (_selectedType == 'TR') ...{
        'category': desc.isNotEmpty ? desc : 'Concrete Cube Test',
        'testAge': _selectedTestAge,
      },
    };

    final success = await context.read<EngineerCubit>().submitInspection(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Request submitted successfully! Number assigned.'),
          backgroundColor: AppColors.success,
        ),
      );
      widget.onSuccess();
    }
  }

  @override
  void dispose() {
    _customLocationController.dispose();
    _descController.dispose();
    _refDrawingInputController.dispose();
    _refMethodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EngineerCubit, EngineerState>(
      builder: (context, state) {
        if (_selectedProject == null && state.projects.isNotEmpty) {
          _selectedProject = state.projects.first.name;
          _onProjectChanged(_selectedProject!);
        }

        final locations = state.locations;
        final baseDescs = state.descriptions['base'] ?? [];

        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: Text('New $_selectedType Request'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ContechCard(
                  title: 'Request Details',
                  subtitle: 'Fill in the controlled inspection submittal form',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Validation Error
                      if (_validationError != null || state.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFCA5A5)),
                          ),
                          child: Text(
                            _validationError ?? state.errorMessage!,
                            style: const TextStyle(color: Color(0xFF991B1B), fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Type Selector
                      const Text(
                        'REQUEST TYPE',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _typeOption('IR', 'Inspection Request'),
                          const SizedBox(width: 8),
                          _typeOption('CPR', 'Concrete Pouring'),
                          const SizedBox(width: 8),
                          _typeOption('TR', 'Test Report'),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Project Selector
                      const Text(
                        'PROJECT',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedProject,
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                        items: state.projects.map((p) {
                          return DropdownMenuItem(value: p.name, child: Text(p.name));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) _onProjectChanged(val);
                        },
                      ),
                      const SizedBox(height: 20),

                      // Discipline / Department
                      const Text(
                        'DISCIPLINE',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedDepartment,
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                        items: AppStrings.departments.map((dept) {
                          return DropdownMenuItem(value: dept, child: Text(dept));
                        }).toList(),
                        onChanged: _selectedType == 'CPR'
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _selectedDepartment = val);
                                  if (_selectedProject != null) _onProjectChanged(_selectedProject!);
                                }
                              },
                      ),
                      const SizedBox(height: 20),

                      // Location
                      const Text(
                        'LOCATION',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      if (locations.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          value: _selectedLocation,
                          hint: const Text('Select configured project location'),
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                          items: locations.map((loc) {
                            return DropdownMenuItem(value: loc, child: Text(loc, maxLines: 1, overflow: TextOverflow.ellipsis));
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedLocation = val),
                        ),
                        const SizedBox(height: 10),
                      ],
                      ContechTextField(
                        controller: _customLocationController,
                        hint: locations.isNotEmpty ? 'Or enter custom specific location...' : 'Enter location / zone / grid / floor',
                        onChanged: (val) {
                          if (val.isNotEmpty && _selectedLocation != null) {
                            setState(() => _selectedLocation = null);
                          }
                        },
                      ),
                      const SizedBox(height: 20),

                      // Description
                      const Text(
                        'DESCRIPTION OF WORK',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      if (baseDescs.isNotEmpty) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: baseDescs.take(8).map((desc) {
                            return ActionChip(
                              label: Text(desc, style: const TextStyle(fontSize: 11)),
                              backgroundColor: AppColors.surfaceMuted,
                              onPressed: () {
                                _descController.text = desc;
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                      ],
                      ContechTextField(
                        controller: _descController,
                        hint: 'Detailed scope of inspection or test...',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 20),

                      // TR Specific: Test Age
                      if (_selectedType == 'TR') ...[
                        const Text(
                          'TEST AGE',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: '7 Days', label: Text('7 Days')),
                            ButtonSegment(value: '28 Days', label: Text('28 Days')),
                          ],
                          selected: {_selectedTestAge},
                          onSelectionChanged: (set) => setState(() => _selectedTestAge = set.first),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Reference Drawings (SD)
                      if (_selectedType != 'CPR') ...[
                        const Text(
                          'ATTACHED SHOP DRAWING REFERENCES (SD)',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ContechTextField(
                                controller: _refDrawingInputController,
                                hint: 'e.g. BADYA-SD-ARCH-001',
                              ),
                            ),
                            const SizedBox(width: 8),
                            ContechButton(
                              label: 'Add SD',
                              icon: Icons.add,
                              variant: ContechButtonVariant.secondary,
                              onPressed: _addRefDrawing,
                            ),
                          ],
                        ),
                        if (_refDrawings.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _refDrawings.map((sd) {
                              return Chip(
                                label: Text(sd, style: const TextStyle(fontSize: 11)),
                                onDeleted: () {
                                  setState(() => _refDrawings.remove(sd));
                                },
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 20),
                        ContechTextField(
                          controller: _refMethodController,
                          label: 'Method Statement Reference (Optional)',
                          hint: 'e.g. MS-CIVIL-042',
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Submit Button
                      ContechButton(
                        label: 'Submit Controlled $_selectedType',
                        isLoading: state.isSubmitting,
                        onPressed: state.isSubmitting ? null : _submit,
                        height: 48,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _typeOption(String type, String title) {
    final isSelected = _selectedType == type;

    return Expanded(
      child: Material(
        color: isSelected ? AppColors.primaryNavy : AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: isSelected ? AppColors.primaryNavy : AppColors.border),
        ),
        child: InkWell(
          onTap: () => _onTypeChanged(type),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Column(
              children: [
                Text(
                  type,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: isSelected ? Colors.white : AppColors.primaryNavy,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    color: isSelected ? const Color(0xFFCBD5E1) : AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
