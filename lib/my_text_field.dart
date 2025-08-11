import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

class MyTextField {
  static Widget dropMenuBtn(
    double wight,
    String description,
    String current,
    List<String> list,
    bool isOpenMenuCurrency,
    void Function(bool) openMenuChanger,
    void Function(String) changerCurrent, {
    Color? container,
    Color? textFeild,
  }) {
    return Container(
      width: wight,
      height: 50.h,
      decoration: BoxDecoration(
          color: container,
          borderRadius: BorderRadius.all(Radius.circular(10.r)),
          border: Border.all(
              width: 1.w,
              color: current == "" ? Colors.red : Color(0xFF246BFD))),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                description,
                style: TextStyle(
                    color: current == "" ? Colors.red : Color(0xFF246BFD),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400),
              ),
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton2(
                onMenuStateChange: (isOpen) {
                  openMenuChanger(isOpen);
                },
                alignment: Alignment.center,
                customButton: SizedBox(
                  width: wight,
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                            padding: EdgeInsets.only(right: 20.w),
                            child: Text(
                              current,
                              style: TextStyle(
                                  color: textFeild,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp),
                            )),
                      ),
                      SizedBox(
                        height: 24.h,
                        child: Icon(
                          isOpenMenuCurrency
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: current == "" ? Colors.red : Color(0xFF246BFD),
                          size: 24.w,
                        ),
                      ),
                    ],
                  ),
                ),
                items: list
                    .expand((item) => [
                          DropdownMenuItem<String>(
                              value: item,
                              child: Container(
                                width: wight,
                                height: 50.h,
                                color: current == item
                                    ? const Color(0xFFEFF6FF)
                                    : Colors.white,
                                child: Center(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      color: current == item
                                          ? Colors.black
                                          : const Color(0xFF06110A)
                                              .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                              )),
                        ])
                    .toList(),
                onChanged: (value) {
                  changerCurrent(value.toString());
                },
                dropdownStyleData: DropdownStyleData(
                  width: wight,
                  maxHeight: 300.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.white,
                  ),
                  offset: Offset(-10.w, -10.h),
                ),
                menuItemStyleData: MenuItemStyleData(
                    customHeights: List.filled(list.length, 50.h),
                    padding:
                        EdgeInsets.only(top: 5.h, left: 10.w, right: 10.w)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget infoBtn(
      String description, double width, double height, double textSize) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
          color: const Color(0xFFFFD465),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.black, width: 2.h),
          boxShadow: [BoxShadow(offset: Offset(0, 4.h), color: Colors.black)]),
      child: Center(
          child: Text(
        description,
        style: GoogleFonts.montserrat(
          textStyle: TextStyle(
              fontSize: textSize,
              fontWeight: FontWeight.w600,
              color: Colors.black),
        ),
      )),
    );
  }

  static Widget textFieldForm(
      double width, String description, TextEditingController myController,
      {Color? title,
      Color? container,
      Color? stroke,
      Color? textFeild,
      FocusNode? myNode,
      TextInputType? keyboard,
      List<TextInputFormatter>? inputFormat,
      Function(String)? onSubmit,
      Function(String)? onChanged}) {
    return Container(
      width: width,
      decoration: BoxDecoration(
          color: container,
          borderRadius: BorderRadius.all(Radius.circular(10.r)),
          border: Border.all(width: 1.w, color: stroke ?? Color(0xFF246BFD))),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              description,
              style: TextStyle(
                  color: stroke ?? Color(0xFF246BFD),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400),
            ),
            TextField(
              inputFormatters: inputFormat,
              controller: myController,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              focusNode: myNode,
              keyboardType: keyboard,
              cursorColor: textFeild,
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                  color: textFeild),
            ),
          ],
        ),
      ),
    );
  }

  static Widget search(TextEditingController controller) {
    return Container(
      height: 56.h,
      width: 354.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20.r)),
        boxShadow: [BoxShadow(offset: Offset(0, 2.h), color: Colors.black)],
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2.w),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'Search',
                    hintStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 21.sp)),
                keyboardType: TextInputType.text,
                cursorColor: Colors.black,
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 21.sp),
                onChanged: (text) {
                  // Additional functionality can be added here
                },
              ),
            ),
            SvgPicture.asset("assets/icons/search.svg")
          ],
        ),
      ),
    );
  }

  static Widget ratingCategory(String description, double widthContainer,
      Map<String, List<int>> currentState, void Function(int) onTapRating) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: SizedBox(
        width: widthContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              description,
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18.sp),
            ),
            SizedBox(
              height: 8.h,
            ),
            Row(
                children: [0, 1, 2, 3, 4].map((index) {
              return GestureDetector(
                onTap: () {
                  onTapRating(index);
                },
                child: currentState[description]?.contains(index) ?? false
                    ? SvgPicture.asset(
                        fit: BoxFit.contain,
                        "assets/icons/places_star.svg",
                        width: 24.w,
                        height: 24.h,
                      )
                    : SvgPicture.asset(
                        fit: BoxFit.contain,
                        "assets/icons/add_star.svg",
                        width: 24.w,
                        height: 24.h,
                      ),
              );
            }).toList()),
          ],
        ),
      ),
    );
  }

  static Widget textFieldViewCategory(
      String description,
      double widthContainer,
      String currentState,
      bool isOpenMenuCategory,
      VoidCallback onToggle,
      List<String> categoryMenu,
      void Function(String) onTapMenuElem) {
    return Column(
      children: [
        SizedBox(
          width: widthContainer,
          child: Text(
            description,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
          ),
        ),
        GestureDetector(
          onTap: () {
            onToggle();
          },
          child: Container(
            height: isOpenMenuCategory
                ? categoryMenu.isEmpty
                    ? 40.h
                    : null
                : 40.h,
            width: widthContainer,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(15.r)),
              color: Colors.white,
              border: Border.all(color: Colors.black, width: 2.w),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: isOpenMenuCategory
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                                onTap: onToggle,
                                child: SvgPicture.asset(
                                  "assets/icons/open_drop_menu_icon.svg",
                                )),
                          ),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: categoryMenu.map((toElement) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 8.h),
                                  child: GestureDetector(
                                    onTap: () {
                                      onTapMenuElem(toElement);
                                    },
                                    child: Text(
                                      toElement,
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16.sp),
                                    ),
                                  ),
                                );
                              }).toList()),
                        ],
                      ),
                    )
                  : Row(
                      children: [
                        Text(currentState,
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                                fontSize: 16.sp)),
                        const Spacer(),
                        GestureDetector(
                            onTap: onToggle,
                            child: SvgPicture.asset(
                                "assets/icons/drop_menu_icon.svg")),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget descriptionTextFieldForm(
      String description,
      double widthContainer,
      TextEditingController myController,
      Color title,
      Color container,
      Color stroke,
      FocusNode focus) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(top: 20.h),
          child: SizedBox(
            width: widthContainer,
            child: Text(
              description,
              style: TextStyle(
                  fontSize: 15.sp, color: title, fontWeight: FontWeight.w400),
            ),
          ),
        ),
        Container(
          height: 108.h,
          width: widthContainer,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10.r)),
              color: container,
              border: Border.all(color: stroke, width: 2.w)),
          child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: TextField(
                maxLines: null,
                focusNode: focus,
                controller: myController,
                decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: '',
                    hintStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        fontSize: 16.sp)),
                keyboardType: TextInputType.multiline,
                cursorColor: title,
                style: TextStyle(
                    color: title, fontWeight: FontWeight.bold, fontSize: 16.sp),
                onChanged: (text) {},
              )),
        ),
      ],
    );
  }
}
