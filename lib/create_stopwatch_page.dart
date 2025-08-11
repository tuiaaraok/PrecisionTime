import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:table_game/hive/hive_boxes.dart';
import 'package:table_game/hive/model/activity_model.dart';
import 'package:table_game/my_text_field.dart';
import 'package:table_game/provider/theme_provider.dart';

class CreateStopwatchPage extends StatefulWidget {
  const CreateStopwatchPage({super.key});

  @override
  State<CreateStopwatchPage> createState() => _CreateStopwatchPageState();
}

class _CreateStopwatchPageState extends State<CreateStopwatchPage> {
  bool isOpenMebuBtn = false;
  TextEditingController nameController = TextEditingController();
  String categoryName = "";
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    nameController.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
          child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                SizedBox(
                  height: 60.h,
                ),
                MyTextField.textFieldForm(
                  335.w,
                  "Enter the name*",
                  nameController,
                  container: context.read<ThemeProvider>().isDarkMode
                      ? Colors.black
                      : Colors.white,
                  textFeild: context.read<ThemeProvider>().isDarkMode
                      ? Colors.white
                      : Colors.black,
                  stroke: nameController.text.isNotEmpty
                      ? Color(0xFF246BFD)
                      : Colors.red,
                  onChanged: (p0) {
                    setState(() {});
                  },
                  onSubmit: (p0) {},
                ),
                SizedBox(
                  height: 20.h,
                ),
                MyTextField.dropMenuBtn(
                    335.w,
                    "Category",
                    categoryName,
                    container: context.read<ThemeProvider>().isDarkMode
                        ? Colors.black
                        : Colors.white,
                    textFeild: context.read<ThemeProvider>().isDarkMode
                        ? Colors.white
                        : Colors.black,
                    ["Work", "Sleep", "Personal", "Sport", "Training", "Other"],
                    isOpenMebuBtn, (t0) {
                  isOpenMebuBtn = t0;

                  setState(() {});
                }, (text) {
                  categoryName = text;
                  setState(() {});
                }),
              ],
            ),
            SizedBox(
              width: 263.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 116.w,
                      height: 52.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(10.r)),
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
                              color: context.read<ThemeProvider>().isDarkMode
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
                      if (nameController.text.isNotEmpty &&
                          categoryName.isNotEmpty) {
                        // Save the activity to Hive
                        final activity = ActivityModel(
                          category: categoryName,
                          dateStarted: DateTime.now(),
                          name: nameController.text,
                          timer: Duration.zero, // Initial timer duration
                        );

                        // Open the Hive box
                        final box = Hive.box<ActivityModel>(HiveBoxes
                            .activityModel); // Replace 'activities' if needed

                        // Add the activity to the box
                        await box.add(activity); // Await the add operation

                        if (mounted) {
                          // Check if widget is still in the tree
                          // ignore: use_build_context_synchronously
                          Navigator.pop(context);
                        }
                      } else {
                        // Show an error message or prevent saving
                        if (mounted) {
                          // Check if widget is still in the tree
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  "Please enter a name and select a category."),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: Container(
                      width: 116.w,
                      height: 52.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(10.r)),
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
      )),
    );
  }
}
