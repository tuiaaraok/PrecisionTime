import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:table_game/hive/hive_boxes.dart';

import 'package:table_game/hive/model/activity_model.dart';
import 'package:table_game/menu_page.dart';
import 'package:table_game/provider/theme_provider.dart';
import 'package:table_game/setting_page.dart';

class CurrentActivityPage extends StatefulWidget {
  const CurrentActivityPage({super.key});

  @override
  State<CurrentActivityPage> createState() => _CurrentActivityPageState();
}

class _CurrentActivityPageState extends State<CurrentActivityPage> {
  ActivityModel? _currentActivity;
  bool _isCurrentActivityRunning = false;

  void setCurrentActivity(ActivityModel activity) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _currentActivity = activity;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: Column(
            children: [
              SizedBox(
                width: 343.w,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                const SettingsPage(),
                          ),
                        );
                      },
                      child: Icon(
                        Icons.settings,
                        color: context.read<ThemeProvider>().isDarkMode
                            ? Colors.white
                            : Colors.black,
                      )),
                ),
              ),
              SizedBox(
                height: 19.h,
              ),
              CurrentStopWatchWidget(
                activity: _currentActivity,
                isRunning: _isCurrentActivityRunning,
                onSave: (Duration duration) {
                  // Save the updated duration to Hive
                  if (_currentActivity != null) {
                    final box =
                        Hive.box<ActivityModel>(HiveBoxes.activityModel);
                    int index = box.values
                        .toList()
                        .indexWhere((element) => element == _currentActivity);
                    if (index != -1) {
                      final updatedActivity = ActivityModel(
                          category: _currentActivity!.category,
                          dateStarted: _currentActivity!.dateStarted,
                          name: _currentActivity!.name,
                          timer: duration);
                      box.putAt(index, updatedActivity);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        setState(() {
                          _currentActivity = updatedActivity;
                        });
                      });
                    }
                  }
                },
                onToggleRunning: (bool isRunning) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _isCurrentActivityRunning = isRunning;
                    });
                  });
                },
              ),
              SizedBox(
                height: 51.34.h,
              ),
              SizedBox(
                width: 343.w,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Current activity",
                      style: TextStyle(
                          color: context.read<ThemeProvider>().isDarkMode
                              ? Colors.white
                              : Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: 24.sp),
                    ),
                    GestureDetector(
                      onTap: () {
                        AuthViewInherited.of(context)
                            .onItemTapped(CurrentMenuState.statistic);
                        setState(() {});
                      },
                      child: Text(
                        "See all",
                        style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 18.sp,
                            color: Color(0xFF1280CE)),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 12.h,
              ),
              ValueListenableBuilder(
                valueListenable:
                    Hive.box<ActivityModel>(HiveBoxes.activityModel)
                        .listenable(),
                builder: (context, Box<ActivityModel> box, _) {
                  return Column(
                    children: box.values.map((activity) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        child: GestureDetector(
                          onTap: () {
                            setCurrentActivity(activity);
                            _isCurrentActivityRunning =
                                false; // Reset running state
                          },
                          child: ElementListStopWatchWidget(
                            nameActivity: activity.name,
                            nameCategory: activity.category,
                            colorCategory: _getCategoryColor(activity.category),
                            time: activity.timer,
                            isRunning: _currentActivity == activity &&
                                _isCurrentActivityRunning,
                            onSelected: () {
                              setCurrentActivity(activity);
                              _isCurrentActivityRunning = false;
                            },
                            onToggleRunning: (bool isRunning) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                setState(() {
                                  _isCurrentActivityRunning = isRunning;
                                });
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper function to get the color based on category
  Color _getCategoryColor(String category) {
    switch (category) {
      case "Work":
        return const Color(0xFFFD5B71);
      case "Sleep":
        return const Color(0xFF9B51E0);
      case "Personal":
        return const Color(0xFF246BFD);
      case "Sport":
        return const Color(0xFFFFA656);
      case "Training":
        return const Color(0xFF07E092);
      default:
        return Colors.grey; // Default color
    }
  }
}

// ignore: must_be_immutable
class ElementListStopWatchWidget extends StatefulWidget {
  const ElementListStopWatchWidget({
    super.key,
    required this.time,
    required this.colorCategory,
    required this.nameCategory,
    required this.nameActivity,
    required this.onSelected,
    required this.isRunning,
    required this.onToggleRunning,
  });

  final Duration time;
  final Color colorCategory;
  final String nameCategory;
  final String nameActivity;
  final VoidCallback onSelected;
  final bool isRunning;
  final Function(bool) onToggleRunning;

  @override
  State<ElementListStopWatchWidget> createState() =>
      _ElementListStopWatchWidgetState();
}

class _ElementListStopWatchWidgetState
    extends State<ElementListStopWatchWidget> {
  final Stopwatch _stopwatch = Stopwatch();
  late Duration _elapsedTime;
  late String _elapsedTimeString;
  Timer? timer;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();

    _elapsedTime = widget.time;
    _elapsedTimeString = _formatElapsedTime(_elapsedTime);
    _isRunning = widget.isRunning;

    if (_isRunning) {
      _startStopwatch();
    }
  }

  @override
  void didUpdateWidget(covariant ElementListStopWatchWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.time != oldWidget.time) {
      _elapsedTime = widget.time;
      _elapsedTimeString = _formatElapsedTime(_elapsedTime);
    }

    if (widget.isRunning != oldWidget.isRunning) {
      _isRunning = widget.isRunning;
      if (_isRunning) {
        _startStopwatch();
      } else {
        _stopStopwatch();
      }
    }
  }

  @override
  void dispose() {
    _stopwatch.stop();
    _stopwatch.reset();
    timer?.cancel();
    super.dispose();
  }

  String _formatElapsedTime(Duration time) {
    return '${time.inDays > 0 ? "${time.inDays.remainder(365).toString().padLeft(2, '0')}:" : ""}${time.inHours.remainder(24).toString().padLeft(2, '0')}:${time.inMinutes.remainder(60).toString().padLeft(2, '0')}:${(time.inSeconds.remainder(60)).toString().padLeft(2, '0')}';
  }

  void _startStopwatch() {
    _stopwatch.start();
    timer = Timer.periodic(const Duration(milliseconds: 100), (Timer timer) {
      if (_stopwatch.isRunning) {
        setState(() {
          _elapsedTime = widget.time + _stopwatch.elapsed;
          _elapsedTimeString = _formatElapsedTime(_elapsedTime);
        });
      }
    });
    widget.onToggleRunning(true);
  }

  void _stopStopwatch() {
    _stopwatch.stop();
    _stopwatch.reset();
    timer?.cancel();
    widget.onToggleRunning(false);
  }

  void _toggleStopwatch() {
    if (_isRunning) {
      _stopStopwatch();
    } else {
      _startStopwatch();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _isRunning = !_isRunning;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: context.read<ThemeProvider>().isDarkMode
              ? Colors.black
              : Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(10.r))),
      width: 343.w,
      child: Padding(
        padding:
            EdgeInsets.only(left: 15.w, right: 9.w, top: 7.h, bottom: 13.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.nameActivity,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w500,
                    color: context.read<ThemeProvider>().isDarkMode
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
                Text(
                  _elapsedTimeString,
                  style: TextStyle(
                      color: context.read<ThemeProvider>().isDarkMode
                          ? Colors.white
                          : Colors.black,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
            SizedBox(
              height: 14.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 8.w),
                  decoration: BoxDecoration(
                    color: widget.colorCategory.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.all(Radius.circular(20.r)),
                  ),
                  child: Text(
                    widget.nameCategory,
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: widget.colorCategory),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(right: 5.w),
                  child: GestureDetector(
                    onTap: () {
                      widget.onSelected();
                      _toggleStopwatch();
                    },
                    child: Icon(
                      _isRunning ? Icons.pause : Icons.play_arrow_rounded,
                      color: const Color(0xFF246BFD),
                      size: 24.w,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CurrentStopWatchWidget extends StatefulWidget {
  const CurrentStopWatchWidget({
    super.key,
    this.activity,
    required this.onSave,
    required this.isRunning,
    required this.onToggleRunning,
  });

  final ActivityModel? activity;
  final Function(Duration) onSave;
  final bool isRunning;
  final Function(bool) onToggleRunning;

  @override
  State<CurrentStopWatchWidget> createState() => _CurrentStopWatchWidgetState();
}

class _CurrentStopWatchWidgetState extends State<CurrentStopWatchWidget> {
  final Stopwatch _stopwatch = Stopwatch();
  Duration _elapsedTime = Duration.zero;
  String _elapsedTimeString = "00:00:00";
  Timer? timer;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _initializeState();
  }

  @override
  void didUpdateWidget(covariant CurrentStopWatchWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activity != oldWidget.activity ||
        widget.isRunning != oldWidget.isRunning) {
      _initializeState();
    }
  }

  void _initializeState() {
    _stopwatch.reset();
    _stopwatch.stop();
    timer?.cancel();
    _isRunning = widget.isRunning;

    if (widget.activity != null) {
      _elapsedTime = widget.activity!.timer;
    } else {
      _elapsedTime = Duration.zero;
    }
    _elapsedTimeString = _formatElapsedTime(_elapsedTime);

    if (_isRunning) {
      _startStopwatch();
    } else {
      _stopStopwatch();
    }
  }

  @override
  void dispose() {
    _stopwatch.stop();
    timer?.cancel();
    super.dispose();
  }

  void _startStopwatch() {
    _stopwatch.start();
    timer = Timer.periodic(const Duration(milliseconds: 100), (Timer timer) {
      setState(() {
        _elapsedTime =
            (widget.activity?.timer ?? Duration.zero) + _stopwatch.elapsed;
        _elapsedTimeString = _formatElapsedTime(_elapsedTime);
      });
    });
    widget.onToggleRunning(true);
  }

  void _stopStopwatch() {
    _stopwatch.stop();
    timer?.cancel();
    widget.onToggleRunning(false);
  }

  void _toggleStopwatch() {
    if (widget.activity == null) return;

    if (_isRunning) {
      _stopStopwatch();
    } else {
      _startStopwatch();
    }

    setState(() {
      _isRunning = !_isRunning;
    });
  }

  void _resetStopwatch() {
    _stopwatch.reset();
    _stopwatch.stop();
    _stopStopwatch(); // Ensure the timer is stopped
    setState(() {
      _elapsedTime = widget.activity?.timer ?? Duration.zero;
      _elapsedTimeString = _formatElapsedTime(_elapsedTime);
      _isRunning = false;
    });
  }

  String _formatElapsedTime(Duration time) {
    return '${time.inDays > 0 ? "${time.inDays.remainder(365).toString().padLeft(2, '0')}:" : ""}${time.inHours.remainder(24).toString().padLeft(2, '0')}:${time.inMinutes.remainder(60).toString().padLeft(2, '0')}:${(time.inSeconds.remainder(60)).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 343.w,
          child: Text(
            "Current activity",
            style: TextStyle(
                color: context.read<ThemeProvider>().isDarkMode
                    ? Colors.white
                    : Colors.black,
                fontWeight: FontWeight.w500,
                fontSize: 24.sp),
          ),
        ),
        SizedBox(
          height: 15.h,
        ),
        Container(
          decoration: BoxDecoration(
            color: context.read<ThemeProvider>().isDarkMode
                ? Colors.black
                : Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(10.r)),
          ),
          width: 343.w,
          child: Padding(
            padding: EdgeInsets.only(
                left: 15.w, right: 15.w, top: 14.h, bottom: 27.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _elapsedTimeString,
                      style: TextStyle(
                        fontSize: 40.0,
                        color: context.read<ThemeProvider>().isDarkMode
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    SizedBox(
                      height: 9.h,
                    ),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 4.r,
                          backgroundColor: widget.activity != null
                              ? _getCategoryColor(widget.activity!.category)
                              : Colors.grey,
                        ),
                        SizedBox(
                          width: 4.w,
                        ),
                        Text(
                          widget.activity?.name ?? "No activity selected",
                          style: TextStyle(
                            color: context.read<ThemeProvider>().isDarkMode
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
                Container(
                  width: 60.w,
                  height: 60.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.read<ThemeProvider>().isDarkMode
                        ? Color(0xFF181818)
                        : const Color(0xFFE4F4FF),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      _toggleStopwatch();
                    },
                    child: Icon(
                      _isRunning ? Icons.pause : Icons.play_arrow_rounded,
                      color: const Color(0xFF246BFD),
                      size: 24.w,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 6.h,
        ),
        SizedBox(
          width: 343.w,
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  _resetStopwatch();
                },
                child: Text(
                  "Cancel",
                  style: TextStyle(
                      fontSize: 14.sp,
                      color: const Color(0xFFFF0505),
                      fontWeight: FontWeight.w500),
                ),
              ),
              SizedBox(
                width: 20.w,
              ),
              GestureDetector(
                onTap: () {
                  widget.onSave(_elapsedTime);
                },
                child: Text(
                  "Save",
                  style: TextStyle(
                      fontSize: 14.sp,
                      color: const Color(0xFF7551FF),
                      fontWeight: FontWeight.w500),
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case "Work":
        return const Color(0xFFFD5B71);
      case "Sleep":
        return const Color(0xFF9B51E0);
      case "Personal":
        return const Color(0xFF246BFD);
      case "Sport":
        return const Color(0xFFFFA656);
      case "Training":
        return const Color(0xFF07E092);
      default:
        return Colors.grey; // Default color
    }
  }
}
