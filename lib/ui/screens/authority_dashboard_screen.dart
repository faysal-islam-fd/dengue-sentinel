import 'package:flutter/material.dart';
import '../../core/design_tokens.dart';
import '../../models/larva_report.dart';
import '../../core/services/larva_report_service.dart';
import '../widgets/shared_button_styles.dart';

class AuthorityDashboardScreen extends StatefulWidget {
  const AuthorityDashboardScreen({super.key});

  @override
  State<AuthorityDashboardScreen> createState() => _AuthorityDashboardScreenState();
}

class _AuthorityDashboardScreenState extends State<AuthorityDashboardScreen> {
  final LarvaReportService _reportService = LarvaReportService();
  
  List<LarvaReport> _reports = [];
  bool _isLoading = false;
  String _selectedDistrict = 'Dhaka';
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final reports = await _reportService.getReportsByDistrict(_selectedDistrict);
      setState(() {
        _reports = reports;
      });
    } catch (e) {
      _showErrorSnackBar('Failed to load reports: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showReportDetails(LarvaReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Report Details',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Report ID', report.id),
              _buildDetailRow('District', report.district),
              _buildDetailRow('Address', report.address),
              _buildDetailRow('Water Source', report.waterSource),
              _buildDetailRow('Water Condition', report.waterCondition),
              _buildDetailRow('Larva Count', report.larvaCount.toString()),
              _buildDetailRow('Urgency', report.urgencyDisplayName),
              _buildDetailRow('AI Classification', report.aiClassification),
              _buildDetailRow('AI Confidence', '${(double.parse(report.aiConfidence) * 100).toStringAsFixed(1)}%'),
              _buildDetailRow('Status', report.statusDisplayName),
              _buildDetailRow('Report Date', report.reportDate.toString()),
              if (report.description.isNotEmpty)
                _buildDetailRow('Description', report.description),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (report.status == 'pending')
            ElevatedButton(
              onPressed: () => _verifyReport(report, true),
              style: AppButtonStyles.primaryButton,
              child: const Text('Verify'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _verifyReport(LarvaReport report, bool verified) async {
    // In a real app, this would call the API to verify the report
    setState(() {
      final index = _reports.indexWhere((r) => r.id == report.id);
      if (index != -1) {
        _reports[index] = report.copyWith(
          status: verified ? 'verified' : 'rejected',
          authorityNotes: verified ? 'Report verified by authority' : 'Report rejected',
        );
      }
    });
    
    Navigator.of(context).pop();
    _showErrorSnackBar('Report ${verified ? 'verified' : 'rejected'} successfully');
  }

  List<LarvaReport> get _filteredReports {
    if (_selectedStatus == 'all') {
      return _reports;
    }
    return _reports.where((report) => report.status == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Authority Dashboard',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Column(
        children: [
          // Filters
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedDistrict,
                    decoration: const InputDecoration(
                      labelText: 'District',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi', 'Khulna', 'Barisal', 'Rangpur', 'Mymensingh']
                        .map((district) => DropdownMenuItem(
                              value: district,
                              child: Text(district),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedDistrict = value!;
                      });
                      _loadReports();
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('All')),
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                      DropdownMenuItem(value: 'verified', child: Text('Verified')),
                      DropdownMenuItem(value: 'action_taken', child: Text('Action Taken')),
                      DropdownMenuItem(value: 'resolved', child: Text('Resolved')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Reports List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredReports.isEmpty
                    ? const Center(
                        child: Text(
                          'No reports found',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredReports.length,
                        itemBuilder: (context, index) {
                          final report = _filteredReports[index];
                          return _buildReportCard(report);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(LarvaReport report) {
    Color statusColor;
    switch (report.status) {
      case 'pending':
        statusColor = AppColors.warning;
        break;
      case 'verified':
        statusColor = AppColors.primary;
        break;
      case 'action_taken':
        statusColor = AppColors.success;
        break;
      case 'resolved':
        statusColor = AppColors.textSecondary;
        break;
      default:
        statusColor = AppColors.textSecondary;
    }

    Color urgencyColor;
    switch (report.urgencyLevel) {
      case 'critical':
        urgencyColor = AppColors.error;
        break;
      case 'high':
        urgencyColor = AppColors.warning;
        break;
      case 'medium':
        urgencyColor = AppColors.primary;
        break;
      case 'low':
        urgencyColor = AppColors.success;
        break;
      default:
        urgencyColor = AppColors.textSecondary;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      child: InkWell(
        onTap: () => _showReportDetails(report),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Report #${report.id}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      report.statusDisplayName,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                report.address,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: urgencyColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${report.urgencyLevel.toUpperCase()} PRIORITY',
                      style: TextStyle(
                        color: urgencyColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${report.larvaCount} larva',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'AI: ${(double.parse(report.aiConfidence) * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Water Source: ${report.waterSource} • ${report.waterCondition}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              if (report.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  report.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


