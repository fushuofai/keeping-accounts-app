import 'package:intl/intl.dart';

class DateService {
  /// 获取今天的日期字符串 yyyy-MM-dd
  static String todayString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  /// 获取当前月份的第一天和最后一天
  static (String firstDay, String lastDay) getMonthRange(int year, int month) {
    final first = DateTime(year, month, 1);
    final last = DateTime(year, month + 1, 0);
    return (
      DateFormat('yyyy-MM-dd').format(first),
      DateFormat('yyyy-MM-dd').format(last),
    );
  }

  /// 上个月的年月
  static (int year, int month) previousMonth(int year, int month) {
    if (month == 1) {
      return (year - 1, 12);
    }
    return (year, month - 1);
  }

  /// 格式化金额: ￥1,234.00
  static String formatAmount(double amount) {
    return '¥${NumberFormat('#,##0.00', 'zh_CN').format(amount)}';
  }

  /// 获取当前年月
  static (int year, int month) currentYearMonth() {
    final now = DateTime.now();
    return (now.year, now.month);
  }

  /// 获取月份的中文显示
  static String monthLabel(int year, int month) {
    return '$year年${month}月';
  }

  /// 获取年份的中文显示
  static String yearLabel(int year) {
    return '${year}年';
  }

  /// 简洁金额显示：万以上显示 X.XX 万
  static String formatAmountShort(double amount) {
    if (amount >= 10000) {
      return '¥${(amount / 10000).toStringAsFixed(2)}万';
    }
    return formatAmount(amount);
  }

  /// 获取某个月的天数
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }
}
