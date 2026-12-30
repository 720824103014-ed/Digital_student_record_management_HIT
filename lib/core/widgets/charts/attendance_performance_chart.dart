import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../models/attendance_record.dart';
import '../../models/department.dart';

/// Displays Attendance Trends (line/area chart) and Department CGPA (bar chart).
class AttendancePerformanceChart extends StatefulWidget {
  const AttendancePerformanceChart({
    super.key,
    required this.monthlyTrends,
    required this.departments,
  });

  final List<MonthlyPerformancePoint> monthlyTrends;
  final List<DepartmentInfo> departments;

  @override
  State<AttendancePerformanceChart> createState() =>
      _AttendancePerformanceChartState();
}

class _AttendancePerformanceChartState
    extends State<AttendancePerformanceChart> {
  int _selectedMode = 0; // 0 = Attendance Trend, 1 = Department CGPA
  int? _highlightedIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<int>(
              segments: const [
                ButtonSegment<int>(
                  value: 0,
                  icon: Icon(Icons.show_chart_rounded, size: 16),
                  label: Text('Attendance Trend'),
                ),
                ButtonSegment<int>(
                  value: 1,
                  icon: Icon(Icons.bar_chart_rounded, size: 16),
                  label: Text('Dept CGPA'),
                ),
              ],
              selected: {_selectedMode},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedMode = selection.first;
                  _highlightedIndex = null;
                });
              },
            ),
            if (_highlightedIndex != null) _buildHighlightPill(),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 230,
          width: double.infinity,
          child: _selectedMode == 0
              ? _buildAttendanceLineChart()
              : _buildDepartmentCgpaChart(),
        ),
      ],
    );
  }

  Widget _buildHighlightPill() {
    if (_selectedMode == 0 &&
        _highlightedIndex! < widget.monthlyTrends.length) {
      final point = widget.monthlyTrends[_highlightedIndex!];
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '${point.monthLabel}: ${point.attendancePct.toStringAsFixed(1)}% attendance • ${point.averageGpa.toStringAsFixed(2)} GPA',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryDark,
          ),
        ),
      );
    }
    if (_selectedMode == 1 && _highlightedIndex! < widget.departments.length) {
      final dept = widget.departments[_highlightedIndex!];
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '${dept.code}: ${dept.avgCgpa.toStringAsFixed(2)} CGPA • ${dept.avgAttendancePct.toStringAsFixed(1)}% att.',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryDark,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildAttendanceLineChart() {
    if (widget.monthlyTrends.isEmpty) {
      return const Center(child: Text('No attendance trend data'));
    }
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (details) {
                  final count = widget.monthlyTrends.length;
                  if (count <= 1) return;
                  final step = constraints.maxWidth / count;
                  final index = (details.localPosition.dx / step)
                      .floor()
                      .clamp(0, count - 1);
                  setState(() => _highlightedIndex = index);
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _AttendanceLinePainter(
                    points: widget.monthlyTrends,
                    highlightedIndex: _highlightedIndex,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(widget.monthlyTrends.length, (i) {
            final point = widget.monthlyTrends[i];
            final active = _highlightedIndex == i;
            return InkWell(
              onTap: () => setState(() => _highlightedIndex = i),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  point.monthLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildDepartmentCgpaChart() {
    if (widget.departments.isEmpty) {
      return const Center(child: Text('No department academic data'));
    }
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (details) {
                  final count = widget.departments.length;
                  if (count == 0) return;
                  final step = constraints.maxWidth / count;
                  final index = (details.localPosition.dx / step)
                      .floor()
                      .clamp(0, count - 1);
                  setState(() => _highlightedIndex = index);
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _DepartmentBarPainter(
                    departments: widget.departments,
                    highlightedIndex: _highlightedIndex,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(widget.departments.length, (i) {
            final d = widget.departments[i];
            final active = _highlightedIndex == i;
            return InkWell(
              onTap: () => setState(() => _highlightedIndex = i),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  d.code,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _AttendanceLinePainter extends CustomPainter {
  _AttendanceLinePainter({
    required this.points,
    required this.highlightedIndex,
  });

  final List<MonthlyPerformancePoint> points;
  final int? highlightedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 38.0;
    const rightPad = 14.0;
    const topPad = 14.0;
    const bottomPad = 10.0;
    final chartWidth = math.max(10.0, size.width - leftPad - rightPad);
    final chartHeight = math.max(10.0, size.height - topPad - bottomPad);

    const minVal = 75.0;
    const maxVal = 100.0;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (final tick in [75, 80, 85, 90, 95, 100]) {
      final ratio = (tick - minVal) / (maxVal - minVal);
      final y = topPad + chartHeight * (1 - ratio);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      textPainter.text = TextSpan(
        text: '$tick%',
        style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(2, y - textPainter.height / 2));
    }

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? leftPad + chartWidth / 2
          : leftPad + (chartWidth * i / (points.length - 1));
      final clamped = points[i].attendancePct.clamp(minVal, maxVal);
      final y =
          topPad + chartHeight * (1 - (clamped - minVal) / (maxVal - minVal));
      offsets.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    final areaPath = Path()
      ..moveTo(offsets.first.dx, topPad + chartHeight)
      ..lineTo(offsets.first.dx, offsets.first.dy);

    for (var i = 1; i < offsets.length; i++) {
      final prev = offsets[i - 1];
      final curr = offsets[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      areaPath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    areaPath
      ..lineTo(offsets.last.dx, topPad + chartHeight)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: 0.24),
          AppColors.primary.withValues(alpha: 0.01),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));
    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    for (var i = 0; i < offsets.length; i++) {
      final isSelected = highlightedIndex == i;
      canvas.drawCircle(
        offsets[i],
        isSelected ? 6.5 : 4.5,
        Paint()..color = AppColors.cardBg,
      );
      canvas.drawCircle(
        offsets[i],
        isSelected ? 5 : 3.2,
        Paint()..color = isSelected ? AppColors.primaryDark : AppColors.primary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AttendanceLinePainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.highlightedIndex != highlightedIndex;
}

class _DepartmentBarPainter extends CustomPainter {
  _DepartmentBarPainter({
    required this.departments,
    required this.highlightedIndex,
  });

  final List<DepartmentInfo> departments;
  final int? highlightedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 32.0;
    const rightPad = 10.0;
    const topPad = 18.0;
    const bottomPad = 8.0;
    final chartWidth = math.max(10.0, size.width - leftPad - rightPad);
    final chartHeight = math.max(10.0, size.height - topPad - bottomPad);

    const maxCgpa = 10.0;
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (final tick in [0, 2, 4, 6, 8, 10]) {
      final y = topPad + chartHeight * (1 - tick / maxCgpa);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      textPainter.text = TextSpan(
        text: '$tick',
        style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(4, y - textPainter.height / 2));
    }

    final slotWidth = chartWidth / departments.length;
    final barWidth = math.min(34.0, slotWidth * 0.52);

    for (var i = 0; i < departments.length; i++) {
      final d = departments[i];
      final ratio = (d.avgCgpa / maxCgpa).clamp(0.0, 1.0);
      final barHeight = chartHeight * ratio;
      final left = leftPad + (i * slotWidth) + (slotWidth - barWidth) / 2;
      final top = topPad + chartHeight - barHeight;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      );

      final isSelected = highlightedIndex == i;
      final color = AppColors.chartPalette[i % AppColors.chartPalette.length];
      canvas.drawRRect(
        rect,
        Paint()..color = isSelected ? color : color.withValues(alpha: 0.88),
      );

      textPainter.text = TextSpan(
        text: d.avgCgpa.toStringAsFixed(1),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(left + (barWidth - textPainter.width) / 2, top - 15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DepartmentBarPainter oldDelegate) =>
      oldDelegate.departments != departments ||
      oldDelegate.highlightedIndex != highlightedIndex;
}
