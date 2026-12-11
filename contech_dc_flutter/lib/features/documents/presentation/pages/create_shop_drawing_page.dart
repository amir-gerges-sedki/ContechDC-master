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

class CreateShopDrawingPage extends StatefulWidget {
  final UserEntity user;
  final VoidCallback onSuccess;

  const CreateShopDrawingPage({
    super.key,
    required this.user,
    required this.onSuccess,
  });

  @override
  State<CreateShopDrawingPage> createState() => _CreateShopDrawingPageState();
}

class _CreateShopDrawingPageState extends State<CreateShopDrawingPage> {
  String? _selectedProject;
  late String _selectedDepartment;
  final _subjectController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _selectedDepartment = widget.user.isEngineer && AppStrings.departments.contains(widget.user.department)
        ? widget.user.department
        : 'Civil';

    final engineerCubit = context.read<EngineerCubit>();
    if (engineerCubit.state.projects.isNotEmpty) {
      _selectedProject = engineerCubit.state.projects.first.name;
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_selectedProject == null || _selectedProject!.isEmpty) {
      setState(() => _validationError = 'Please select a project');
      return;
    }
    final subject = _subjectController.text.trim();
    if (subject.isEmpty) {
      setState(() => _validationError = 'Please enter a drawing subject');
      return;
    }

    setState(() => _validationError = null);

    final payload = {
      'project': _selectedProject,
      'department': _selectedDepartment,
      'subject': subject,
      'desc': _descController.text.trim().isNotEmpty ? _descController.text.trim() : subject,
      'location': _locationController.text.trim(),
    };

    final success = await context.read<EngineerCubit>().submitShopDrawing(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Shop Drawing submitted successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      widget.onSuccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EngineerCubit, EngineerState>(
      builder: (context, state) {
        if (_selectedProject == null && state.projects.isNotEmpty) {
          _selectedProject = state.projects.first.name;
        }

        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: const Text('New Shop Drawing (SD)'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ContechCard(
                  title: 'Shop Drawing Submittal',
                  subtitle: 'Register controlled technical shop drawings for review',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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

                      // Project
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
                        onChanged: (val) => setState(() => _selectedProject = val),
                      ),
                      const SizedBox(height: 20),

                      // Department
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
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedDepartment = val);
                        },
                      ),
                      const SizedBox(height: 20),

                      // Subject
                      ContechTextField(
                        controller: _subjectController,
                        label: 'Drawing Subject / Title',
                        hint: 'e.g. Ground Floor HVAC Duct Layout',
                      ),
                      const SizedBox(height: 20),

                      // Location / Area
                      ContechTextField(
                        controller: _locationController,
                        label: 'Building / Zone / Grid',
                        hint: 'e.g. Building B - Zones 1 to 4',
                      ),
                      const SizedBox(height: 20),

                      // Description
                      ContechTextField(
                        controller: _descController,
                        label: 'Drawing Sheets & Revisions Note',
                        hint: 'List drawing sheet numbers, scale, revision notes...',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 28),

                      ContechButton(
                        label: 'Submit Shop Drawing',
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
}
