import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/contech_card.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/document_repository.dart';

class DcReportsPage extends StatefulWidget {
  final UserEntity user;
  final DocumentRepository repository;

  const DcReportsPage({
    super.key,
    required this.user,
    required this.repository,
  });

  @override
  State<DcReportsPage> createState() => _DcReportsPageState();
}

class _DcReportsPageState extends State<DcReportsPage> {
  bool _isLoading = true;
  Map<String, dynamic> _summaryData = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await widget.repository.getReportsSummary();
    if (mounted) {
      result.fold(
        onError: (f) => setState(() {
          _error = f.message;
          _isLoading = false;
        }),
        onSuccess: (data) => setState(() {
          _summaryData = data;
          _isLoading = false;
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _summaryData['filtered'] as Map<String, dynamic>? ?? {};
    final byType = filtered['byType'] as Map<String, dynamic>? ?? {};
    final byAction = filtered['byAction'] as Map<String, dynamic>? ?? {};
    final byStatus = filtered['byStatus'] as Map<String, dynamic>? ?? {};
    final total = filtered['total'] ?? 0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Reports & Analytical Register'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload Reports',
            onPressed: _loadReports,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Error: $_error', style: const TextStyle(color: AppColors.error)),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _loadReports, child: const Text('Retry')),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primaryNavy,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DOCUMENT CONTROL SUMMARY',
                                  style: TextStyle(
                                    color: AppColors.accentCyan,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Total Controlled Documents: $total',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Icon(Icons.analytics_outlined, color: AppColors.accentCyan.withOpacity(0.8), size: 36),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Breakdown By Type & Status
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 650;
                          final cardWidth = isNarrow ? constraints.maxWidth : (constraints.maxWidth - 16) / 2;

                          return Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              // Submittals by Type
                              SizedBox(
                                width: cardWidth,
                                child: ContechCard(
                                  title: 'Submittals by Type',
                                  subtitle: 'Volume breakdown across document collections',
                                  child: Column(
                                    children: byType.entries.map((entry) {
                                      final count = int.tryParse(entry.value.toString()) ?? 0;
                                      final ratio = total > 0 ? count / total : 0.0;
                                      return _barItem(
                                        label: entry.key,
                                        count: count,
                                        ratio: ratio,
                                        color: _typeColor(entry.key),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),

                              // Submittals by Action
                              SizedBox(
                                width: cardWidth,
                                child: ContechCard(
                                  title: 'Consultant Actions Breakdown',
                                  subtitle: 'Approved, remarks, and re-submittals',
                                  child: Column(
                                    children: byAction.entries.map((entry) {
                                      final count = int.tryParse(entry.value.toString()) ?? 0;
                                      final ratio = total > 0 ? count / total : 0.0;
                                      return _barItem(
                                        label: 'Action ${entry.key}',
                                        count: count,
                                        ratio: ratio,
                                        color: _actionColor(entry.key),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Status Breakdown
                      ContechCard(
                        title: 'Operational Status Register',
                        subtitle: 'Pending verification vs completed submittals',
                        child: Column(
                          children: byStatus.entries.map((entry) {
                            final count = int.tryParse(entry.value.toString()) ?? 0;
                            final ratio = total > 0 ? count / total : 0.0;
                            return _barItem(
                              label: entry.key,
                              count: count,
                              ratio: ratio,
                              color: entry.key.toLowerCase() == 'completed' ? AppColors.statusCompleted : AppColors.statusPending,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _barItem({
    required String label,
    required int count,
    required double ratio,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primaryNavy),
              ),
              Text(
                '$count (${(ratio * 100).toStringAsFixed(1)}%)',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type.toUpperCase()) {
      case 'IR':
        return AppColors.badgeIr;
      case 'CPR':
        return AppColors.badgeCpr;
      case 'TR':
        return AppColors.badgeTr;
      case 'SD':
        return AppColors.badgeSd;
      case 'REVISION':
        return AppColors.badgeRev;
      default:
        return AppColors.secondaryNavy;
    }
  }

  Color _actionColor(String action) {
    switch (action.toUpperCase()) {
      case 'A':
        return AppColors.actionA;
      case 'B':
        return AppColors.actionB;
      case 'C':
        return AppColors.actionC;
      case 'D':
        return AppColors.actionD;
      default:
        return AppColors.textMuted;
    }
  }
}
