import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/date_service.dart';
import '../widgets/daily_bar_chart.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  final _db = DatabaseService();
  late int _year;
  late int _month;
  double _total = 0;
  Map<String, double> _dailyData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _loadMonthData();
  }

  Future<void> _loadMonthData() async {
    setState(() => _loading = true);
    try {
      _total = await _db.getMonthTotal(_year, _month);
      _dailyData = await _db.getDailySummary(_year, _month);
    } catch (e) {
      // ignore
    }
    if (mounted) setState(() => _loading = false);
  }

  void _goPreviousMonth() {
    setState(() {
      if (_month == 1) {
        _year--;
        _month = 12;
      } else {
        _month--;
      }
    });
    _loadMonthData();
  }

  void _goNextMonth() {
    final now = DateTime.now();
    final currentYear = now.year;
    final currentMonth = now.month;

    if (_year == currentYear && _month == currentMonth) {
      // 不能超过当前月
      return;
    }
    setState(() {
      if (_month == 12) {
        _year++;
        _month = 1;
      } else {
        _month++;
      }
    });
    _loadMonthData();
  }

  @override
  Widget build(BuildContext context) {
    final days = DateService.daysInMonth(_year, _month);
    final dailyAvg = days > 0 ? _total / days : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('统计'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 月份切换
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _goPreviousMonth,
                      ),
                      Text(
                        DateService.monthLabel(_year, _month),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _goNextMonth,
                      ),
                    ],
                  ),
                ),
                // 统计数据
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: '月总收入',
                          amount: _total,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: '日均收入',
                          amount: dailyAvg,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // 柱状图
                Expanded(
                  child: DailyBarChart(
                    dailyData: _dailyData,
                    year: _year,
                    month: _month,
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _StatCard({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              DateService.formatAmount(amount),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
