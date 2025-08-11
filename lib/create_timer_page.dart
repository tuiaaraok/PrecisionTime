import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

// Замените на ваши импорты
import 'package:table_game/hive/hive_boxes.dart';
import 'package:table_game/hive/model/activity_model.dart';
import 'package:table_game/my_text_field.dart';
import 'package:table_game/provider/theme_provider.dart';

class CreateTimerPage extends StatefulWidget {
  const CreateTimerPage({super.key});

  @override
  State<CreateTimerPage> createState() => _CreateTimerPageState();
}

class _CreateTimerPageState extends State<CreateTimerPage> {
  bool isOpenMebuBtn = false;
  String categoryName = "";

  final FocusNode _endTimeNode = FocusNode();
  final FocusNode _startTimeNode = FocusNode();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController startTimeController = TextEditingController();
  final TextEditingController endTimeController = TextEditingController();

  DateTime now = DateTime.now();
  late DateTime windowStart; // now - 7 дней
  late DateTime windowEnd; // now

  // null = neutral (серый), true = valid (синий), false = invalid (красный)
  bool? startTimeValid;
  bool? endTimeValid;

  // Input formatter: "dd/MM HH:mm"
  final MaskTextInputFormatter _timeFormatter = MaskTextInputFormatter(
    mask: '##/## ##:##',
    filter: {'#': RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _calculateWindowBounds();

    // Validate when focus changes
    _startTimeNode.addListener(() {
      if (!_startTimeNode.hasFocus) _validateStartTime();
    });

    _endTimeNode.addListener(() {
      if (!_endTimeNode.hasFocus) _validateEndTime();
    });

    // Live validation while typing (keeps neutral if empty)
    startTimeController.addListener(() {
      final txt = startTimeController.text.trim();
      setState(() {
        startTimeValid =
            txt.isEmpty ? null : _isValidDateTimeWithinLast7Days(txt);
      });
    });

    endTimeController.addListener(() {
      final txt = endTimeController.text.trim();
      setState(() {
        endTimeValid =
            txt.isEmpty ? null : _isValidDateTimeWithinLast7Days(txt);
      });
    });
  }

  @override
  void dispose() {
    _startTimeNode.dispose();
    _endTimeNode.dispose();
    nameController.dispose();
    startTimeController.dispose();
    endTimeController.dispose();
    super.dispose();
  }

  void _calculateWindowBounds() {
    now = DateTime.now();
    windowEnd = now;
    windowStart = now.subtract(const Duration(days: 7));
    // Для календарных дней можно использовать midnight-версию:
    // final todayMidnight = DateTime(now.year, now.month, now.day);
    // windowStart = todayMidnight.subtract(const Duration(days: 7));
  }

  void _validateStartTime() {
    _calculateWindowBounds();
    final text = startTimeController.text.trim();
    if (text.isEmpty) {
      setState(() => startTimeValid = null);
      return;
    }
    setState(() {
      startTimeValid = _isValidDateTimeWithinLast7Days(text);
    });
  }

  void _validateEndTime() {
    _calculateWindowBounds();
    final text = endTimeController.text.trim();
    if (text.isEmpty) {
      setState(() => endTimeValid = null);
      return;
    }
    setState(() {
      endTimeValid = _isValidDateTimeWithinLast7Days(text);
    });
  }

  bool _isValidDateTimeWithinLast7Days(String input) {
    try {
      // Формат "dd/MM HH:mm", добавляем текущий год для корректного парсинга
      final inputWithYear = '$input ${now.year}';
      final parsed = DateFormat('dd/MM HH:mm yyyy').parseStrict(inputWithYear);

      // Сравниваем локальные DateTime:
      // Возвращаем true если windowStart <= parsed <= windowEnd (включительно)
      if (parsed.isBefore(windowStart)) return false;
      if (parsed.isAfter(windowEnd)) return false;
      return true;
    } catch (e) {
      return false;
    }
  }

  Color _timeFieldColor(bool? valid) {
    if (valid == null) return Colors.grey;
    return valid ? const Color(0xFF246BFD) : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    // Если вы используете ScreenUtil, убедитесь, что он инициализирован в верхнем уровне (Main).
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SizedBox(
        width: double.infinity,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    SizedBox(height: 20.h),
                    // Название
                    MyTextField.textFieldForm(
                      335.w,
                      container: context.read<ThemeProvider>().isDarkMode
                          ? Colors.black
                          : Colors.white,
                      textFeild: context.read<ThemeProvider>().isDarkMode
                          ? Colors.white
                          : Colors.black,
                      "Enter the name*",
                      nameController,
                      stroke: nameController.text.isNotEmpty
                          ? const Color(0xFF246BFD)
                          : Colors.red,
                      onChanged: (p0) {
                        setState(() {});
                      },
                    ),
                    SizedBox(height: 20.h),
                    // Start / End time
                    SizedBox(
                      width: 335.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MyTextField.textFieldForm(
                            161.w,
                            "Start time*",
                            container: context.read<ThemeProvider>().isDarkMode
                                ? Colors.black
                                : Colors.white,
                            textFeild: context.read<ThemeProvider>().isDarkMode
                                ? Colors.white
                                : Colors.black,
                            startTimeController,
                            keyboard: TextInputType.datetime,
                            myNode: _startTimeNode,
                            stroke: _timeFieldColor(startTimeValid),
                            onSubmit: (p0) => _validateStartTime(),
                            inputFormat: [_timeFormatter],
                          ),
                          MyTextField.textFieldForm(
                            161.w,
                            "End time*",
                            container: context.read<ThemeProvider>().isDarkMode
                                ? Colors.black
                                : Colors.white,
                            textFeild: context.read<ThemeProvider>().isDarkMode
                                ? Colors.white
                                : Colors.black,
                            endTimeController,
                            myNode: _endTimeNode,
                            keyboard: TextInputType.datetime,
                            stroke: _timeFieldColor(endTimeValid),
                            onSubmit: (p0) => _validateEndTime(),
                            inputFormat: [_timeFormatter],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    MyTextField.dropMenuBtn(
                      335.w,
                      "Category",
                      categoryName,
                      [
                        "Work",
                        "Sleep",
                        "Personal",
                        "Sport",
                        "Training",
                        "Other"
                      ],
                      container: context.read<ThemeProvider>().isDarkMode
                          ? Colors.black
                          : Colors.white,
                      textFeild: context.read<ThemeProvider>().isDarkMode
                          ? Colors.white
                          : Colors.black,
                      isOpenMebuBtn,
                      (t0) {
                        isOpenMebuBtn = t0;
                        setState(() {});
                      },
                      (text) {
                        categoryName = text;
                        setState(() {});
                      },
                    ),
                    SizedBox(height: 8.h),
                    // Информационная строка с текущим окном
                    Text(
                      'Valid interval: ${DateFormat("dd/MM HH:mm").format(windowStart)} — ${DateFormat("dd/MM HH:mm").format(windowEnd)}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: context.read<ThemeProvider>().isDarkMode
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
                // Кнопки Cancel / Save
                SizedBox(
                  width: 263.w,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 116.w,
                          height: 52.h,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.all(Radius.circular(10.r)),
                            border: Border.all(
                              width: 2.w,
                              color: context.read<ThemeProvider>().isDarkMode
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                  color:
                                      context.read<ThemeProvider>().isDarkMode
                                          ? Colors.white
                                          : Colors.black,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          // Проверяем заполненность и валидность
                          if (nameController.text.isNotEmpty &&
                              categoryName.isNotEmpty &&
                              startTimeValid == true &&
                              endTimeValid == true) {
                            try {
                              // Парсим локально с годом
                              final startLocal = DateFormat('dd/MM HH:mm yyyy')
                                  .parseStrict(
                                      '${startTimeController.text} ${now.year}');
                              final endLocal = DateFormat('dd/MM HH:mm yyyy')
                                  .parseStrict(
                                      '${endTimeController.text} ${now.year}');

                              // Проверяем порядок
                              if (endLocal.isBefore(startLocal)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        "End time must be after start time."),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }

                              // Разница в секундах:
                              final diff = endLocal.difference(startLocal);
                              final timerDuration =
                                  Duration(seconds: diff.inSeconds);

                              final activity = ActivityModel(
                                category: categoryName,
                                dateStarted: startLocal.toUtc(),
                                name: nameController.text,
                                timer:
                                    timerDuration, // теперь содержит разницу в секундах
                              );

                              final box = Hive.box<ActivityModel>(
                                  HiveBoxes.activityModel);
                              await box.add(activity);

                              // Debug: печать содержимого
                              for (int i = 0; i < box.length; i++) {
                                final a = box.getAt(i);
                                debugPrint(
                                    'Activity ${i + 1}: ${a?.name}, ${a?.category}, ${a?.dateStarted}, timer=${a?.timer.inSeconds}s');
                              }

                              // ignore: use_build_context_synchronously
                              if (mounted) Navigator.pop(context);
                            } catch (e) {
                              // ignore: use_build_context_synchronously
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Invalid date/time format."),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text("Please enter all fields correctly."),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Container(
                          width: 116.w,
                          height: 52.h,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.all(Radius.circular(10.r)),
                            color: context.read<ThemeProvider>().isDarkMode
                                ? Colors.white
                                : Colors.black,
                          ),
                          child: Center(
                            child: Text(
                              "Save",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: context.read<ThemeProvider>().isDarkMode
                                    ? Colors.black
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
