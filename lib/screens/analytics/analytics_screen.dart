import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/firebase/auth_service.dart';
import '../../services/firebase/firestore_service.dart';
import '../../config/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              // TODO: Select date range
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppTheme.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Total Spent',
                    '\$1,234.56',
                    Icons.payments,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: _buildSummaryCard(
                    'Receipts',
                    '42',
                    Icons.receipt_long,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Avg/Receipt',
                    '\$29.39',
                    Icons.trending_up,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: _buildSummaryCard(
                    'This Month',
                    '\$456.78',
                    Icons.calendar_today,
                    Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingXL),

            // Spending by Category
            Text(
              'Spending by Category',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Card(
              child: Padding(
                padding: AppTheme.cardPadding,
                child: SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: _buildPieChartSections(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Monthly Trend
            Text(
              'Monthly Trend',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Card(
              child: Padding(
                padding: AppTheme.cardPadding,
                child: SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      lineBarsData: [
                        LineChartBarData(
                          spots: _buildLineChartSpots(),
                          isCurved: true,
                          color: Theme.of(context).colorScheme.primary,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                      titlesData: const FlTitlesData(show: false),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Top Merchants
            Text(
              'Top Merchants',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppTheme.spacingM),
            _buildMerchantCard('Starbucks', '\$145.67', 12),
            _buildMerchantCard('Walmart', '\$234.89', 8),
            _buildMerchantCard('Target', '\$89.45', 5),
            _buildMerchantCard('McDonald\'s', '\$67.23', 9),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: AppTheme.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    return [
      PieChartSectionData(
        value: 35,
        title: 'Food',
        color: Colors.blue,
        radius: 50,
      ),
      PieChartSectionData(
        value: 25,
        title: 'Shopping',
        color: Colors.green,
        radius: 50,
      ),
      PieChartSectionData(
        value: 20,
        title: 'Transport',
        color: Colors.orange,
        radius: 50,
      ),
      PieChartSectionData(
        value: 20,
        title: 'Other',
        color: Colors.purple,
        radius: 50,
      ),
    ];
  }

  List<FlSpot> _buildLineChartSpots() {
    return [
      const FlSpot(0, 100),
      const FlSpot(1, 150),
      const FlSpot(2, 120),
      const FlSpot(3, 180),
      const FlSpot(4, 160),
      const FlSpot(5, 200),
    ];
  }

  Widget _buildMerchantCard(String name, String amount, int count) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(name[0]),
        ),
        title: Text(name),
        subtitle: Text('$count receipts'),
        trailing: Text(
          amount,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}
