import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:table_game/create_stopwatch_page.dart';
import 'package:table_game/create_timer_page.dart';
import 'package:table_game/current_activity_page.dart';
import 'package:table_game/provider/theme_provider.dart';
import 'package:table_game/statistic_activity_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  CurrentMenuState currentMenuState = CurrentMenuState.home;

  void onItemTapped(CurrentMenuState state) {
    if (state == CurrentMenuState.stopwatch) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const CreateStopwatchPage(),
        ),
      );
    } else if (state == CurrentMenuState.timer) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const CreateTimerPage(),
        ),
      );
    } else {
      setState(() {
        currentMenuState = state;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Container(
        width: double.infinity,
        height: 116.h,
        alignment: Alignment.topCenter,
        decoration: BoxDecoration(
            color: context.read<ThemeProvider>().isDarkMode
                ? Colors.black
                : Colors.white,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r))),
        child: Padding(
          padding: EdgeInsets.only(top: 17.h),
          child: SizedBox(
            width: 317.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GestureDetector(
                  onTap: () => onItemTapped(CurrentMenuState.home),
                  child: SvgPicture.asset(
                    currentMenuState == CurrentMenuState.home
                        ? "assets/icons/active_home.svg"
                        : "assets/icons/defaut_home.svg",
                    width: 30.93.w,
                    height: 30.93.h,
                    // ignore: deprecated_member_use
                    color: context.read<ThemeProvider>().isDarkMode
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () => onItemTapped(
                    currentMenuState == CurrentMenuState.home
                        ? CurrentMenuState.stopwatch
                        : CurrentMenuState.timer,
                  ),
                  child: Container(
                    width: 47.28.w,
                    height: 47.28.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.read<ThemeProvider>().isDarkMode
                          ? Colors.white
                          : Colors.black,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.add,
                        size: 25.79.w,
                        color: context.read<ThemeProvider>().isDarkMode
                            ? Colors.black
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => onItemTapped(CurrentMenuState.statistic),
                  child: SvgPicture.asset(
                    currentMenuState == CurrentMenuState.statistic
                        ? "assets/icons/active_statistic.svg"
                        : "assets/icons/defaut_statistic.svg",
                    width: 30.93.w,
                    height: 30.93.h,
                    // ignore: deprecated_member_use
                    color: context.read<ThemeProvider>().isDarkMode
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: AuthViewInherited(
          data: this, child: menuPageControl(currentMenuState, context)),
    );
  }
}

menuPageControl(CurrentMenuState state, BuildContext context) {
  switch (state) {
    case CurrentMenuState.home:
      return CurrentActivityPage();
    case CurrentMenuState.statistic:
      return StatisticPage();
    default:
      return Container(); // Handle any other states (stopwatch, timer) appropriately.
  }
}

enum CurrentMenuState { home, statistic, stopwatch, timer }

class AuthViewInherited extends InheritedWidget {
  const AuthViewInherited({
    super.key,
    required super.child,
    // ignore: library_private_types_in_public_api
    required this.data,
  });

  // ignore: library_private_types_in_public_api
  final _MenuPageState data;

  // ignore: library_private_types_in_public_api
  static _MenuPageState of(BuildContext context) {
    final result =
        context.dependOnInheritedWidgetOfExactType<AuthViewInherited>();
    if (result == null) {
      throw Exception("Could not find AuthViewInherited");
    }

    return result.data;
  }

  @override
  bool updateShouldNotify(covariant AuthViewInherited oldWidget) {
    return oldWidget.data.currentMenuState != data.currentMenuState;
  }
}
