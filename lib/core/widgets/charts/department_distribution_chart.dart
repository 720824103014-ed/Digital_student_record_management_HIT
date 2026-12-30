import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../models/department.dart';

/// Donut chart and legend showing student distribution across departments.
class DepartmentDistributionChart extends StatefulWidget {
  const DepartmentDistributionChart({super.key, required this.departments});

  final List<DepartmentInfo> departments;

  @override
  State<DepartmentDistributionChart> createState() =>
      _DepartmentDistributionChartState();
}

class _DepartmentDistributionChartState
    extends State<DepartmentDistributionChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final total = widget.departments.fold<int>(
      0,
      (sum, d) => sum + d.totalStudents,
    );
    if (total == 0) {
      return const Center(child: Text('No department student data'));
    }

    final selectedDept =
        _selectedIndex != null && _selectedIndex! < widget.departments.length
        ? widget.departments[_selectedIndex!]
        : null;

    return Column(
      children: [
        SizedBox(
          height: 175,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(165, 165),
                painter: _DonutPainter(
                  departments: widget.departments,
                  total: total,
                  selectedIndex: _selectedIndex,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedDept != null
                        ? '${selectedDept.totalStudents}'
                        : '$total',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    selectedDept != null ? selectedDept.code : 'Total Students',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: List.generate(widget.departments.length, (i) {
            final d = widget.departments[i];
            final pct = (d.totalStudents / total) * 100;
            final color =
                AppColors.chartPalette[i % AppColors.chartPalette.length];
            final isSelected = _selectedIndex == i;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedIndex = isSelected ? null : i;
                });
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryLight
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${d.code} — ${d.name}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${d.totalStudents} (${pct.toStringAsFixed(1)}%)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.departments,
    required this.total,
    required this.selectedIndex,
  });

  final List<DepartmentInfo> departments;
  final int total;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    var startAngle = -math.pi / 2;

    for (var i = 0; i < departments.length; i++) {
      final sweep = (departments[i].totalStudents / total) * 2 * math.pi;
      final isSelected = selectedIndex == i;
      final paint = Paint()
        ..color = AppColors.chartPalette[i % AppColors.chartPalette.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 24 : 20
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + 0.02,
        math.max(0.01, sweep - 0.04),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.departments != departments ||
      oldDelegate.selectedIndex != selectedIndex;
}
