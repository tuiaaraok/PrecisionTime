import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:provider/provider.dart';
import 'package:table_game/provider/theme_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              SizedBox(
                width: 360.w,
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(
                        Icons.arrow_back,
                        size: 25.w,
                        color: context.read<ThemeProvider>().isDarkMode
                            ? Colors.white
                            : Colors.black,
                      ),
                    )),
              ),
              Column(
                children: [
                  Text(
                    "Settings",
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w600,
                      color: context.read<ThemeProvider>().isDarkMode
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                  Container(
                    width: 360.w,
                    height: 60.55.h,
                    decoration: BoxDecoration(
                        color: context.read<ThemeProvider>().isDarkMode
                            ? Colors.black
                            : Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(10.r))),
                    child: Center(
                      child: SizedBox(
                        width: 319.w,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Dark Mood",
                              style: TextStyle(
                                  color:
                                      context.read<ThemeProvider>().isDarkMode
                                          ? Colors.white
                                          : Colors.black,
                                  fontSize: 17.61.sp,
                                  fontWeight: FontWeight.w500),
                            ),
                            SizedBox(
                                width: 38.53.w,
                                height: 22.02.h,
                                child: Switch(
                                    value: context
                                        .read<ThemeProvider>()
                                        .isDarkMode,
                                    onChanged: (value) {
                                      context.read<ThemeProvider>().toggleTheme(
                                          !context
                                              .read<ThemeProvider>()
                                              .isDarkMode);
                                      setState(() {});
                                    },
                                    inactiveThumbColor:
                                        context.read<ThemeProvider>().isDarkMode
                                            ? Colors.black
                                            : Colors.white,
                                    activeTrackColor: Color(0xFF4CD964)))
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 65.h,
              ),
              Column(
                children: [
                  Text(
                    "Help center",
                    style:
                        TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                  GestureDetector(
                      onTap: () async {
                        String? encodeQueryParameters(
                          Map<String, String> params,
                        ) {
                          return params.entries
                              .map(
                                (MapEntry<String, String> e) =>
                                    '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
                              )
                              .join('&');
                        }

                        // ···
                        final Uri emailLaunchUri = Uri(
                          scheme: 'mailto',
                          path: 'munidivaraluce32973@gmail.com',
                          query: encodeQueryParameters(<String, String>{
                            '': '',
                          }),
                        );
                        try {
                          if (await canLaunchUrl(emailLaunchUri)) {
                            await launchUrl(emailLaunchUri);
                          } else {
                            throw Exception(
                              "Could not launch $emailLaunchUri",
                            );
                          }
                        } catch (e) {
                          log(
                            'Error launching email client: $e',
                          ); // Log the error
                        }
                      },
                      child: helpContentBtn("Contact Us")),
                  GestureDetector(
                      onTap: () async {
                        final Uri url = Uri.parse(
                          'https://docs.google.com/document/d/1CwCAflqveS7o2HkVToViZqlTR7pLzK6hTey32dDKBFw/mobilebasic',
                        );
                        if (!await launchUrl(url)) {
                          throw Exception('Could not launch $url');
                        }
                      },
                      child: helpContentBtn("Privacy Policy")),
                  GestureDetector(
                      onTap: () async {
                        await InAppReview.instance.openStoreListing(
                          appStoreId: '6749517847',
                        );
                      },
                      child: helpContentBtn(
                        "Rate Us",
                      ))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget helpContentBtn(String desctiption) {
    return Padding(
      padding: EdgeInsets.only(bottom: 13.h),
      child: Container(
        width: 360.w,
        height: 60.55.h,
        decoration: BoxDecoration(
            color: context.read<ThemeProvider>().isDarkMode
                ? Colors.black
                : Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(10.r))),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                desctiption,
                style: TextStyle(
                    fontSize: 17.61.sp,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF246BFD)),
              ),
              Icon(Icons.arrow_forward_ios,
                  size: 22.w, color: Color(0xFF246BFD))
            ],
          ),
        ),
      ),
    );
  }
}
