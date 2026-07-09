import 'package:flutter/material.dart';
import '../models/work_record.dart';
import '../services/database_service.dart';
import '../services/date_service.dart';
import 'add_record_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _db = DatabaseService();
  List<WorkRecord> _records = [];
  bool _loading = true;

  // 按年月分组的记录
  Map<String, List<WorkRecord>> _groupedRecords = {};

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _loading = true);
    try {
      _records = await _db.getAllRecords();
      _groupRecords();
    } catch (e) {
      // ignore
    }
    if (mounted) setState(() => _loading = false);
  }

  void _groupRecords() {
    _groupedRecords = {};
    for (final record in _records) {
      // 从日期中提取年月
      final ym = record.date.substring(0, 7); // yyyy-MM
      _groupedRecords.putIfAbsent(ym, () => []).add(record);
    }
  }

  Future<void> _deleteRecord(WorkRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除 ${record.date} 的这笔记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _db.deleteRecord(record.id!);
      _loadRecords();
    }
  }

  String _monthLabel(String ym) {
    final parts = ym.split('-');
    return '${parts[0]}年${int.parse(parts[1])}月';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('历史记录'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        '暂无记录',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddRecordPage(),
                            ),
                          );
                          _loadRecords();
                        },
                        child: const Text('添加第一条记录'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: _groupedRecords.keys.length,
                  itemBuilder: (context, index) {
                    final ym = _groupedRecords.keys.elementAt(index);
                    final records = _groupedRecords[ym]!;
                    final monthTotal =
                        records.fold<double>(0, (sum, r) => sum + r.finalAmount);

                    return _buildMonthGroup(ym, records, monthTotal);
                  },
                ),
    );
  }

  Widget _buildMonthGroup(
    String ym,
    List<WorkRecord> records,
    double monthTotal,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 月份标题
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.grey.withOpacity(0.08),
          child: Row(
            children: [
              Text(
                _monthLabel(ym),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Text(
                '合计: ${DateService.formatAmount(monthTotal)}',
                style: TextStyle(
                  color: Colors.green[700],
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        // 记录列表
        ...records.map((record) => _buildRecordTile(record)),
      ],
    );
  }

  Widget _buildRecordTile(WorkRecord record) {
    return Dismissible(
      key: Key('record_${record.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        await _deleteRecord(record);
        return false;
      },
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              record.isUnitPriceMode ? Colors.orange.withOpacity(0.2) : Colors.blue.withOpacity(0.2),
          child: Icon(
            record.isUnitPriceMode ? Icons.shopping_cart : Icons.monetization_on,
            color: record.isUnitPriceMode ? Colors.orange : Colors.blue,
            size: 20,
          ),
        ),
        title: Text(
          DateService.formatAmount(record.finalAmount),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Text(
          '${record.date}  ${record.note.isNotEmpty ? record.note : ''}',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          record.inputModeLabel,
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
        isThreeLine: record.note.isNotEmpty,
        onTap: () => _editRecord(record),
      ),
    );
  }

  Future<void> _editRecord(WorkRecord record) async {
    // 打开添加页并预填数据（简化处理：弹出编辑对话框）
    final dateCtl = TextEditingController(text: record.date);
    final amountCtl = TextEditingController(
      text: record.amount?.toStringAsFixed(2) ?? '',
    );
    final unitPriceCtl = TextEditingController(
      text: record.unitPrice?.toStringAsFixed(2) ?? '',
    );
    final qtyCtl = TextEditingController(
      text: record.quantity?.toStringAsFixed(2) ?? '',
    );
    final noteCtl = TextEditingController(text: record.note);
    bool isUnitMode = record.isUnitPriceMode;

    final changed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('编辑记录'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dateCtl,
                decoration: const InputDecoration(
                  labelText: '日期 (yyyy-MM-dd)',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 12),
              if (!isUnitMode)
                TextField(
                  controller: amountCtl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '金额',
                    prefixIcon: Icon(Icons.monetization_on),
                    prefixText: '¥ ',
                  ),
                )
              else ...[
                TextField(
                  controller: unitPriceCtl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '单价',
                    prefixIcon: Icon(Icons.attach_money),
                    prefixText: '¥ ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '数量',
                    prefixIcon: Icon(Icons.numbers),
                    suffixText: '件',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: noteCtl,
                decoration: const InputDecoration(
                  labelText: '备注',
                  prefixIcon: Icon(Icons.note),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (changed == true) {
      final parsedDate = dateCtl.text.trim();
      if (parsedDate.isEmpty) return;

      double finalAmount;
      if (isUnitMode) {
        final up = double.tryParse(unitPriceCtl.text) ?? 0;
        final q = double.tryParse(qtyCtl.text) ?? 0;
        finalAmount = up * q;
      } else {
        finalAmount = double.tryParse(amountCtl.text) ?? 0;
      }

      if (finalAmount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('金额必须大于0')),
        );
        return;
      }

      final updated = WorkRecord(
        id: record.id,
        date: parsedDate,
        amount: isUnitMode ? null : finalAmount,
        unitPrice: isUnitMode ? double.tryParse(unitPriceCtl.text) : null,
        quantity: isUnitMode ? double.tryParse(qtyCtl.text) : null,
        finalAmount: finalAmount,
        note: noteCtl.text.trim(),
        createdAt: record.createdAt,
      );

      await _db.updateRecord(updated);
      _loadRecords();
    }
  }
}
