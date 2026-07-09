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
  double _yearTotal = 0;
  double _previousYearTotal = 0;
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
      _yearTotal = await _db.getYearTotal(year);
      _previousYearTotal = await _db.getYearTotal(year - 1);
      _dailyData = await _db.getDailySummary(year, month);
    } catch (e) {
      // ignore load errors
    }
    if (mounted) setState(() => _loading = false);
  }

  Widget _buildYearSummary() {
    final (year, _) = DateService.currentYearMonth();
    final diff = _yearTotal - _previousYearTotal;
    final isUp = diff >= 0;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.blue.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.trending_up, color: Colors.blue, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${DateService.yearLabel(year)} 年度总计',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateService.formatAmount(_yearTotal),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  if (_previousYearTotal > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          Icon(
                            isUp ? Icons.arrow_upward : Icons.arrow_downward,
                            size: 16,
                            color: isUp ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${isUp ? '+' : ''}${DateService.formatAmountShort(diff)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: isUp ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            ' 比去年',
                            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
                    _buildYearSummary(),
                    const SizedBox(height: 8),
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
