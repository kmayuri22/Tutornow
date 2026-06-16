import 'package:flutter/material.dart';
import '../shared/components.dart';

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({Key? key}) : super(key: key);

  @override
  Widget build(context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Revenue & Performance'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Revenue Growth Visual Mock
          Text('Monthly Revenue Trends', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Platform Fees (15%)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text('+24% vs last month', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),
                // Custom visual representation of a bar chart
                SizedBox(
                  height: 100,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildBar(context, 'Jan', 0.4),
                      _buildBar(context, 'Feb', 0.55),
                      _buildBar(context, 'Mar', 0.48),
                      _buildBar(context, 'Apr', 0.7),
                      _buildBar(context, 'May', 0.85),
                      _buildBar(context, 'Jun', 0.95),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Subject performance Breakdown
          Text('Popular Subjects Distribution', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _buildProgressItem(context, 'Mathematics', 0.42, Colors.blue),
                const SizedBox(height: 14),
                _buildProgressItem(context, 'Physics', 0.28, Colors.violet),
                const SizedBox(height: 14),
                _buildProgressItem(context, 'Computer Science', 0.18, Colors.emerald),
                const SizedBox(height: 14),
                _buildProgressItem(context, 'Chemistry', 0.12, Colors.orange),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBar(BuildContext context, String label, double factor) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 24,
          height: 80 * factor,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildProgressItem(BuildContext context, String title, double pct, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            Text('${(pct * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.12),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            widthFactor: pct,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        )
      ],
    );
  }
}
