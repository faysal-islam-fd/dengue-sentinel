import 'package:flutter/material.dart';
import '../../core/design_tokens.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'contact_screen.dart';
import 'larva_report_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  
  void switchToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }
  
  final List<Widget> _screens = [
    const HomeScreen(),
    const MapScreen(),
    const AnalyticsScreen(),
    const LarvaReportScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bug_report),
            label: 'Report',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _selectedFilter = 'All';
  bool _showMLPredictions = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.map, color: AppColors.primary, size: 24),
            SizedBox(width: 8),
            Text(
              'Risk Map',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showMLPredictions ? Icons.psychology : Icons.psychology_outlined,
              color: _showMLPredictions ? AppColors.accentAmber : AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() {
                _showMLPredictions = !_showMLPredictions;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.layers, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Bar
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All', Icons.apps),
                        const SizedBox(width: 8),
                        _buildFilterChip('High Risk', Icons.warning, AppColors.error),
                        const SizedBox(width: 8),
                        _buildFilterChip('ML Hotspots', Icons.psychology, AppColors.accentAmber),
                        const SizedBox(width: 8),
                        _buildFilterChip('Recent Cases', Icons.coronavirus, AppColors.accentCoral),
                        const SizedBox(width: 8),
                        _buildFilterChip('Weather', Icons.cloud, AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Map Container
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Stack(
                children: [
                  // Map Placeholder with Grid
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.surface,
                          AppColors.surfaceAlt.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                    child: CustomPaint(
                      painter: MapGridPainter(),
                    ),
                  ),

                  // Risk Zones
                  if (_showMLPredictions) ...[
                    Positioned(
                      top: 80,
                      left: 60,
                      child: _buildRiskZone('High Risk\nML Prediction', AppColors.error, 0.8),
                    ),
                    Positioned(
                      top: 200,
                      right: 80,
                      child: _buildRiskZone('Moderate Risk', AppColors.accentAmber, 0.6),
                    ),
                    Positioned(
                      bottom: 120,
                      left: 100,
                      child: _buildRiskZone('Low Risk', AppColors.success, 0.4),
                    ),
                  ],

                  // Hotspot Markers
                  Positioned(
                    top: 120,
                    left: 80,
                    child: _buildHotspotMarker('Sector 21', 15, AppColors.error),
                  ),
                  Positioned(
                    top: 180,
                    right: 120,
                    child: _buildHotspotMarker('Mall Area', 8, AppColors.accentAmber),
                  ),
                  Positioned(
                    bottom: 160,
                    left: 140,
                    child: _buildHotspotMarker('School Zone', 3, AppColors.success),
                  ),
                  Positioned(
                    top: 250,
                    left: 200,
                    child: _buildHotspotMarker('Hospital', 12, AppColors.accentCoral),
                  ),

                  // ML Prediction Overlay
                  if (_showMLPredictions)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.bg.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.accentAmber.withValues(alpha: 0.3)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.psychology, color: AppColors.accentAmber, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'AI Predictions',
                                  style: TextStyle(
                                    color: AppColors.accentAmber,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            Text(
                              '94.2% Confidence',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Legend
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bg.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Legend',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildLegendItem(AppColors.error, 'High Risk'),
                          _buildLegendItem(AppColors.accentAmber, 'Medium Risk'),
                          _buildLegendItem(AppColors.success, 'Low Risk'),
                          if (_showMLPredictions)
                            _buildLegendItem(AppColors.accentAmber, 'ML Prediction'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Stats Summary
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMapStat('38', 'Total Hotspots', AppColors.primary),
                _buildMapStat('15', 'High Risk', AppColors.error),
                _buildMapStat('73%', 'ML Accuracy', AppColors.accentAmber),
                _buildMapStat('2.1km', 'Nearest Risk', AppColors.success),
              ],
            ),
          ),
        ],
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? chipColor.withValues(alpha: 0.2) 
              : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? chipColor 
                : AppColors.surfaceAlt,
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

  Widget _buildRiskZone(String label, Color color, double opacity) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity * 0.3),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: color.withValues(alpha: opacity), width: 2),
      ),
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildHotspotMarker(String location, int cases, Color color) {
    return GestureDetector(
      onTap: () {
        // Show hotspot details
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  cases.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              location,
              style: TextStyle(
                color: color,
                fontSize: 8,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.surfaceAlt.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    // Draw grid lines
    for (int i = 0; i < 10; i++) {
      final x = (size.width / 10) * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      
      final y = (size.height / 10) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with TickerProviderStateMixin {
  late AnimationController _chartAnimationController;
  String _selectedTimeframe = '7 Days';

  @override
  void initState() {
    super.initState();
    _chartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _chartAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.analytics, color: AppColors.accentAmber, size: 24),
            SizedBox(width: 8),
            Text(
              'Analytics',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.psychology, color: AppColors.accentAmber),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ML Model Performance
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.accentAmber.withValues(alpha: 0.1),
                    AppColors.primary.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentAmber.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.psychology, color: AppColors.accentAmber, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'ML Model Performance',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMLMetric('Accuracy', '94.2%', AppColors.success),
                      ),
                      Expanded(
                        child: _buildMLMetric('Precision', '91.8%', AppColors.primary),
                      ),
                      Expanded(
                        child: _buildMLMetric('Recall', '89.5%', AppColors.accentAmber),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.success, size: 16),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Model last updated: 2 hours ago | Next training: 4 hours',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Time Range Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Dengue Trends',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTimeframeChip('7 Days'),
                      _buildTimeframeChip('30 Days'),
                      _buildTimeframeChip('3 Months'),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Cases Trend Chart
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cases Over Time',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.trending_up, color: AppColors.error, size: 16),
                          SizedBox(width: 4),
                          Text(
                            '+23% this week',
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _chartAnimationController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: CasesChartPainter(_chartAnimationController.value),
                          size: const Size(double.infinity, double.infinity),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Risk Factors Analysis
            const Text(
              'Risk Factors Analysis',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildRiskFactorCard(
                    'Weather',
                    'High Impact',
                    '78%',
                    Icons.wb_sunny,
                    AppColors.accentAmber,
                    'Humidity & Temperature',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildRiskFactorCard(
                    'Population',
                    'Medium Impact',
                    '54%',
                    Icons.people,
                    AppColors.primary,
                    'Density & Movement',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildRiskFactorCard(
                    'Breeding Sites',
                    'High Impact',
                    '82%',
                    Icons.water_drop,
                    AppColors.accentCoral,
                    'Standing Water',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildRiskFactorCard(
                    'Season',
                    'Low Impact',
                    '31%',
                    Icons.calendar_today,
                    AppColors.success,
                    'Monsoon Pattern',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Prediction Accuracy
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.track_changes, color: AppColors.primary, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Prediction vs Reality',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildPredictionStat('Last Week', '94%', 'Accurate', AppColors.success),
                      _buildPredictionStat('This Week', '91%', 'Accurate', AppColors.primary),
                      _buildPredictionStat('Next Week', '73%', 'Predicted', AppColors.accentAmber),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Hotspot Analysis
            const Text(
              'Hotspot Analysis',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildHotspotItem('Sector 21', 15, 'High', AppColors.error, '+8 from last week'),
                  const SizedBox(height: 12),
                  _buildHotspotItem('Mall Area', 8, 'Medium', AppColors.accentAmber, '+3 from last week'),
                  const SizedBox(height: 12),
                  _buildHotspotItem('Hospital Zone', 12, 'High', AppColors.error, '+5 from last week'),
                  const SizedBox(height: 12),
                  _buildHotspotItem('School District', 3, 'Low', AppColors.success, 'No change'),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeframeChip(String label) {
    final isSelected = _selectedTimeframe == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTimeframe = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildMLMetric(String label, String value, Color color) {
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

  Widget _buildRiskFactorCard(
    String title,
    String impact,
    String percentage,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            percentage,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            impact,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionStat(String period, String accuracy, String status, Color color) {
    return Column(
      children: [
        Text(
          accuracy,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          period,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          status,
          style: TextStyle(
            color: color,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildHotspotItem(String location, int cases, String risk, Color color, String trend) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              cases.toString(),
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    location,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      risk,
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                trend,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CasesChartPainter extends CustomPainter {
  final double animationValue;

  CasesChartPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.error
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = AppColors.error.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    // Sample data points (simulating case trends)
    final dataPoints = [
      Offset(0, size.height * 0.8),
      Offset(size.width * 0.15, size.height * 0.7),
      Offset(size.width * 0.3, size.height * 0.6),
      Offset(size.width * 0.45, size.height * 0.4),
      Offset(size.width * 0.6, size.height * 0.3),
      Offset(size.width * 0.75, size.height * 0.2),
      Offset(size.width * 0.9, size.height * 0.1),
    ];

    // Animate the line drawing
    final animatedPoints = dataPoints.take((dataPoints.length * animationValue).ceil()).toList();
    
    if (animatedPoints.length > 1) {
      final path = Path();
      path.moveTo(animatedPoints.first.dx, animatedPoints.first.dy);
      
      for (int i = 1; i < animatedPoints.length; i++) {
        path.lineTo(animatedPoints[i].dx, animatedPoints[i].dy);
      }
      
      // Fill area under curve
      final fillPath = Path.from(path);
      fillPath.lineTo(animatedPoints.last.dx, size.height);
      fillPath.lineTo(0, size.height);
      fillPath.close();
      
      canvas.drawPath(fillPath, fillPaint);
      canvas.drawPath(path, paint);
      
      // Draw data points
      for (final point in animatedPoints) {
        canvas.drawCircle(point, 4, Paint()..color = AppColors.error);
        canvas.drawCircle(point, 2, Paint()..color = Colors.white);
      }
    }
  }

  @override
  bool shouldRepaint(CasesChartPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
