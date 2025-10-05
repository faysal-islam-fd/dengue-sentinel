import 'package:flutter/material.dart';
import '../../core/design_tokens.dart';

class ActivityDetailsScreen extends StatefulWidget {
  const ActivityDetailsScreen({super.key});

  @override
  State<ActivityDetailsScreen> createState() => _ActivityDetailsScreenState();
}

class _ActivityDetailsScreenState extends State<ActivityDetailsScreen> {
  String _selectedFilter = 'All';

  final List<ActivityItem> _activities = [
    ActivityItem(
      id: '1',
      title: 'Risk level increased to MODERATE',
      subtitle: 'Based on 3 new factors detected',
      time: DateTime.now().subtract(const Duration(hours: 2)),
      type: ActivityType.risk,
      details: 'ML algorithm detected increased breeding sites, higher temperature, and new case clusters in your area.',
      location: 'Sector 21, Your Area',
      confidence: 94.2,
    ),
    ActivityItem(
      id: '2',
      title: 'New case reported in Sector 21',
      subtitle: '0.8 km from your location',
      time: DateTime.now().subtract(const Duration(hours: 5)),
      type: ActivityType.caseReport,
      details: 'A confirmed dengue case has been reported. Health authorities are monitoring the situation.',
      location: 'Sector 21, Block A',
      confidence: null,
    ),
    ActivityItem(
      id: '3',
      title: 'Weather alert: High humidity',
      subtitle: 'Ideal breeding conditions detected',
      time: DateTime.now().subtract(const Duration(hours: 8)),
      type: ActivityType.weather,
      details: 'Current humidity levels (78%) combined with temperature (32°C) create optimal mosquito breeding conditions.',
      location: 'Your Area',
      confidence: 89.5,
    ),
    ActivityItem(
      id: '4',
      title: 'ML model accuracy improved',
      subtitle: 'New training data incorporated',
      time: DateTime.now().subtract(const Duration(hours: 12)),
      type: ActivityType.system,
      details: 'The AI prediction model has been updated with recent case data, improving accuracy by 2.3%.',
      location: 'System Update',
      confidence: 96.8,
    ),
    ActivityItem(
      id: '5',
      title: 'Daily health check completed',
      subtitle: 'No symptoms reported',
      time: DateTime.now().subtract(const Duration(days: 1)),
      type: ActivityType.health,
      details: 'You successfully completed your daily health assessment with no concerning symptoms.',
      location: 'Personal Health',
      confidence: null,
    ),
    ActivityItem(
      id: '6',
      title: 'Breeding site eliminated',
      subtitle: 'Community action successful',
      time: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
      type: ActivityType.prevention,
      details: 'Local authorities successfully eliminated standing water sources in the school compound.',
      location: 'School Zone, Sector 22',
      confidence: null,
    ),
    ActivityItem(
      id: '7',
      title: 'Risk prediction updated',
      subtitle: 'Weekly forecast available',
      time: DateTime.now().subtract(const Duration(days: 2)),
      type: ActivityType.prediction,
      details: '7-day dengue outbreak probability calculated using latest environmental and epidemiological data.',
      location: 'Area-wide Analysis',
      confidence: 91.7,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filteredActivities = _selectedFilter == 'All'
        ? _activities
        : _activities.where((a) => a.type.name == _selectedFilter.toLowerCase()).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            Icon(Icons.timeline, color: AppColors.primary, size: 24),
            SizedBox(width: 8),
            Text(
              'Activity Timeline',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.textPrimary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Summary
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.1),
                  AppColors.primaryDark.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Total Events', _activities.length.toString(), AppColors.primary),
                _buildStatItem('Today', _activities.where((a) => _isToday(a.time)).length.toString(), AppColors.accentAmber),
                _buildStatItem('High Priority', _activities.where((a) => a.type == ActivityType.risk || a.type == ActivityType.caseReport).length.toString(), AppColors.error),
                _buildStatItem('ML Insights', _activities.where((a) => a.confidence != null).length.toString(), AppColors.accentAmber),
              ],
            ),
          ),

          // Filter Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All', Icons.apps),
                  const SizedBox(width: 8),
                  _buildFilterChip('Risk', Icons.warning, AppColors.accentAmber),
                  const SizedBox(width: 8),
                  _buildFilterChip('CaseReport', Icons.coronavirus, AppColors.accentCoral),
                  const SizedBox(width: 8),
                  _buildFilterChip('Weather', Icons.wb_sunny, AppColors.primary),
                  const SizedBox(width: 8),
                  _buildFilterChip('Health', Icons.favorite, AppColors.success),
                  const SizedBox(width: 8),
                  _buildFilterChip('System', Icons.psychology, AppColors.accentAmber),
                ],
              ),
            ),
          ),

          // Activity Timeline
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredActivities.length,
              itemBuilder: (context, index) {
                final activity = filteredActivities[index];
                final isLast = index == filteredActivities.length - 1;
                return _buildActivityCard(activity, isLast);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, IconData icon, [Color? color]) {
    final isSelected = _selectedFilter == label;
    final chipColor = color ?? AppColors.primary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected 
              ? chipColor.withValues(alpha: 0.2) 
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? chipColor : AppColors.surfaceAlt,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? chipColor : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? chipColor : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(ActivityItem activity, bool isLast) {
    return InkWell(
      onTap: () => _showActivityDetails(activity),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline indicator
            Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: activity.type.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: activity.type.color, width: 2),
                  ),
                  child: Icon(
                    activity.type.icon,
                    color: activity.type.color,
                    size: 24,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: AppColors.surfaceAlt,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            
            // Content
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: activity.type.color.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            activity.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (activity.confidence != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accentAmber.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.psychology, size: 12, color: AppColors.accentAmber),
                                const SizedBox(width: 2),
                                Text(
                                  '${activity.confidence!.toInt()}%',
                                  style: const TextStyle(
                                    color: AppColors.accentAmber,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(activity.time),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.location_on, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            activity.location,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActivityDetails(ActivityItem activity) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: activity.type.color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      activity.type.icon,
                      color: activity.type.color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _formatTime(activity.time),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const Divider(color: AppColors.surfaceAlt),
            
            // Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Details',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activity.details,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    if (activity.confidence != null) ...[
                      Row(
                        children: [
                          const Icon(Icons.psychology, color: AppColors.accentAmber, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'AI Confidence: ${activity.confidence!.toInt()}%',
                            style: const TextStyle(
                              color: AppColors.accentAmber,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          activity.location,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}

class ActivityItem {
  final String id;
  final String title;
  final String subtitle;
  final DateTime time;
  final ActivityType type;
  final String details;
  final String location;
  final double? confidence;

  ActivityItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
    required this.details,
    required this.location,
    this.confidence,
  });
}

enum ActivityType {
  risk(Icons.warning, AppColors.accentAmber),
  caseReport(Icons.coronavirus, AppColors.accentCoral),
  weather(Icons.wb_sunny, AppColors.primary),
  health(Icons.favorite, AppColors.success),
  system(Icons.psychology, AppColors.accentAmber),
  prevention(Icons.shield, AppColors.success),
  prediction(Icons.trending_up, AppColors.primary);

  const ActivityType(this.icon, this.color);
  final IconData icon;
  final Color color;
}
