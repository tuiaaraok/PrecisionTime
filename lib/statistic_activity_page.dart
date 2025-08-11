import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

// Замените на реальные пути в вашем проекте:
import 'package:table_game/hive/hive_boxes.dart';
import 'package:table_game/hive/model/activity_model.dart';
import 'package:table_game/provider/theme_provider.dart';

class StatisticPage extends StatefulWidget {
  const StatisticPage({super.key});

  @override
  State<StatisticPage> createState() => _StatisticPageState();
}

class _StatisticPageState extends State<StatisticPage> {
  // true = Day, false = Week (последние 7 дней)
  bool _isDaySelected = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        child: SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Container(
                width: 343.w,
                height: 662.h,
                decoration: BoxDecoration(
                    color: context.read<ThemeProvider>().isDarkMode
                        ? Colors.black
                        : Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(10.r))),
                child: ValueListenableBuilder<Box<ActivityModel>>(
                  valueListenable:
                      Hive.box<ActivityModel>(HiveBoxes.activityModel)
                          .listenable(),
                  builder: (context, box, _) {
                    final allActivities = box.values.toList();

                    // Фильтруем по выбранному таймфрейму
                    final filtered = allActivities
                        .where((a) => _filterByTimeFrame(a.dateStarted))
                        .toList();

                    final timers = filtered.map((e) => e.timer).toList();

                    final total = timers.fold(Duration.zero,
                        (Duration prev, Duration cur) => prev + cur);

                    return StatisticContent(
                      activities: filtered,
                      timer: timers,
                      total: total,
                      isDaySelected: _isDaySelected,
                      onTimeFrameChanged: (bool isDay) {
                        setState(() {
                          _isDaySelected = isDay;
                        });
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _filterByTimeFrame(DateTime dateStarted) {
    // Если вы храните dateStarted в UTC — приводим к локальному времени
    final localStarted = dateStarted.toLocal();
    final now = DateTime.now();

    if (_isDaySelected) {
      // Текущий календарный день
      return localStarted.year == now.year &&
          localStarted.month == now.month &&
          localStarted.day == now.day;
    } else {
      // Последние 7 дней от текущего момента (включительно)
      final windowStart = now.subtract(const Duration(days: 7));
      // Возвращаем true если windowStart <= localStarted <= now
      return !localStarted.isBefore(windowStart) && !localStarted.isAfter(now);
    }
  }
}

class StatisticContent extends StatelessWidget {
  final List<ActivityModel> activities;
  final List<Duration> timer;
  final Duration total;
  final bool isDaySelected;
  final Function(bool) onTimeFrameChanged;

  const StatisticContent({
    super.key,
    required this.activities,
    required this.timer,
    required this.total,
    required this.isDaySelected,
    required this.onTimeFrameChanged,
  });

  String _formatDuration(Duration duration) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = two(duration.inHours);
    final minutes = two(duration.inMinutes.remainder(60));
    final seconds = two(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 24.h),
          // Переключатель Day / Week
          Container(
            width: 279.w,
            height: 44.h,
            decoration: BoxDecoration(
              color: context.read<ThemeProvider>().isDarkMode
                  ? Color(0xFF181818)
                  : const Color(0xFFF3F3F3),
              borderRadius: BorderRadius.all(Radius.circular(10.r)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => onTimeFrameChanged(true),
                  child: Container(
                    width: 132.w,
                    height: 36.h,
                    decoration: BoxDecoration(
                      color: isDaySelected
                          ? context.read<ThemeProvider>().isDarkMode
                              ? Colors.black
                              : Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.all(Radius.circular(10.r)),
                    ),
                    child: Center(
                      child: Text(
                        "Day",
                        style: TextStyle(
                            color: context.read<ThemeProvider>().isDarkMode
                                ? Colors.white
                                : Colors.black,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => onTimeFrameChanged(false),
                  child: Container(
                    width: 132.w,
                    height: 36.h,
                    decoration: BoxDecoration(
                      color: !isDaySelected
                          ? context.read<ThemeProvider>().isDarkMode
                              ? Colors.black
                              : Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.all(Radius.circular(10.r)),
                    ),
                    child: Center(
                      child: Text(
                        "Week",
                        style: TextStyle(
                            color: context.read<ThemeProvider>().isDarkMode
                                ? Colors.white
                                : Colors.black,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 39.h),
          SizedBox(
            width: 300.w,
            height: 300.h,
            child: CustomPaint(
              painter: LastCirclePainter(
                activities: activities,
                timer: timer,
                total: total,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Total time",
                      style: TextStyle(
                          fontSize: 12.sp,
                          color: context.read<ThemeProvider>().isDarkMode
                              ? Colors.white
                              : Colors.black)),
                  Text(
                    timer.isNotEmpty ? _formatDuration(total) : "00:00:00",
                    style: TextStyle(
                        fontSize: 62.sp,
                        color: context.read<ThemeProvider>().isDarkMode
                            ? Colors.white
                            : Colors.black),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: Column(
              children: [
                for (int i = 0; i < activities.length; i++) ...[
                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: SizedBox(
                      height: 32.h,
                      child: Row(
                        children: [
                          Container(
                            width: 8.w,
                            height: 22.h,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(4.r)),
                              color: _getCategoryInfo(activities[i].category)
                                  .color,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Text(
                            _getCategoryInfo(activities[i].category).name,
                            style: TextStyle(
                                color: context.read<ThemeProvider>().isDarkMode
                                    ? Colors.white
                                    : Colors.black,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400),
                          ),
                          const Spacer(),
                          Text(
                            _formatDuration(activities[i].timer),
                            style: TextStyle(
                                color: context.read<ThemeProvider>().isDarkMode
                                    ? Colors.white
                                    : Colors.black,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (activities.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: Text("No activities",
                        style:
                            TextStyle(fontSize: 14.sp, color: Colors.black45)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryInfo {
  final Color color;
  final String name;
  const CategoryInfo(this.color, this.name);
}

CategoryInfo _getCategoryInfo(String category) {
  switch (category) {
    case "Work":
      return const CategoryInfo(Color(0xFFFD5B71), "Work");
    case "Sleep":
      return const CategoryInfo(Color(0xFF9B51E0), "Sleep");
    case "Personal":
      return const CategoryInfo(Color(0xFF246BFD), "Personal");
    case "Sport":
      return const CategoryInfo(Color(0xFFFFA656), "Sport");
    case "Training":
      return const CategoryInfo(Color(0xFF07E092), "Training");
    default:
      return const CategoryInfo(Colors.black54, "Other");
  }
}

class LastCirclePainter extends CustomPainter {
  final List<ActivityModel> activities;
  final List<Duration> timer;
  final Duration total;

  LastCirclePainter({
    required this.activities,
    required this.timer,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = 12.w;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - strokeWidth;

    final backgroundPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Если total == 0, рисуем пустой круг (фон) и выходим
    if (total.inMilliseconds == 0 || timer.isEmpty) {
      canvas.drawCircle(center, radius, backgroundPaint);
      return;
    }

    // Подготовка paint'ов для сегментов
    final paints = <Paint>[];
    for (int i = 0; i < timer.length; i++) {
      final color = (i < activities.length)
          ? _getCategoryInfo(activities[i].category).color
          : Colors.grey;
      paints.add(Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round);
    }

    double startAngle = -pi / 2; // начинаем сверху
    for (int i = 0; i < timer.length; i++) {
      final segFraction = timer[i].inMilliseconds / total.inMilliseconds;
      final sweep = segFraction.clamp(0.0, 1.0) * 2 * pi;
      // Не рисуем нулевые сегменты
      if (sweep > 0) {
        canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
            startAngle, sweep, false, paints[i]);
      }
      startAngle += sweep;
    }

    // Если не покрыли полностью (по причине округлений), можно дорисовать фонной белой дугой оставшийся кусок
    final remaining = 2 * pi - (startAngle + pi / 2);
    if (remaining > 0.0001) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
          startAngle, remaining, false, backgroundPaint);
    }
  }

  @override
  bool shouldRepaint(covariant LastCirclePainter oldDelegate) {
    if (oldDelegate.total != total) return true;
    if (oldDelegate.timer.length != timer.length) return true;
    // быстрый check: сравним суммарные миллисекунды
    final oldSum =
        oldDelegate.timer.fold<int>(0, (p, c) => p + c.inMilliseconds);
    final newSum = timer.fold<int>(0, (p, c) => p + c.inMilliseconds);
    return oldSum != newSum;
  }
}
