import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/date_service.dart';
import '../widgets/summary_card.dart';
import '../widgets/daily_bar_chart.dart';
import 'add_record_page.dart';
import 'statistics_page.dart';
import 'history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _db = DatabaseService();
  double _currentTotal = 0;
  double _previousTotal = 0;
  Map<String, double> _dailyData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final (year, month) = DateService.currentYearMonth();
      final (prevYear, prevMonth) = DateService.previousMonth(year, month);

      _currentTotal = await _db.getMonthTotal(year, month);
      _previousTotal = await _db.getMonthTotal(prevYear, prevMonth);
      _dailyData = await _db.getDailySummary(year, month);
    } catch (e) {
      // ignore load errors
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final (year, month) = DateService.currentYearMonth();

    return Scaffold(
      appBar: AppBar(
        title: const Text('记账'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: '统计',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const StatisticsPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: '历史记录',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SummaryCard(
                      currentMonthTotal: _currentTotal,
                      previousMonthTotal: _previousTotal,
                      monthLabel: DateService.monthLabel(year, month),
                    ),
                    const SizedBox(height: 8),
                    DailyBarChart(
                      dailyData: _dailyData,
                      year: year,
                      month: month,
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddRecordPage()),
          );
          _loadData();
        },
        icon: const Icon(Icons.add),
        label: const Text('添加记录'),
      ),
    );
  }
}
