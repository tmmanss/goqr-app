import 'dart:ui';
import 'package:flutter/cupertino.dart';

class AppColors {
  const AppColors();

  static const Color primaryColor = const Color(0xFFD01118);
  static const Color secondaryColor = const Color(0xFF000000);
  static const Color white = const Color(0xFFFFFFFF);
  static const Color black = const Color(0xFF000000);
  static const Color grayOne = const Color(0xFFEEEEEE);
  static const Color grayTwo = const Color(0xFFDDDDDD);
  static const Color grayThree = const Color(0xFFB1B1B1);
  static const Color flatRed = const Color(0xFFF96133);
  static const Color flatOrange = const Color(0xFFFF9233);
  static const Color flatPurple = const Color(0xFF8E3DD1);
  static const Color flatDeepPurple = const Color(0xFF462066);
}

class Dimensions{
  
  static const double kAppBarHeight = 128.0;
  static const double kRecipePageMaxWidth = 350.0;
}

class AppTextTheme {
  const AppTextTheme();

  static TextStyle regularText = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w500,
      fontSize: 14,
      color: AppColors.white);

  static TextStyle regularTextBlack = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w300,
      fontSize: 13,
      height: 1,
      color: AppColors.black);

  static TextStyle regularTextPurple = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w400,
      fontSize: 16,
      color: AppColors.flatDeepPurple);

  static TextStyle regularTextWhite = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w400,
      fontSize: 16,
      color: AppColors.white);

  static TextStyle regularTextBlackDesc = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w400,
      fontSize: 14,
      color: AppColors.black);
    

  static TextStyle bigTitleLight = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w300,
      fontSize: 26,
      color: AppColors.black);

  static TextStyle bigTitleSemiBold = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w500,
      fontSize: 26,
      color: AppColors.black);

  static TextStyle titleSemiBoldBlack = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w600,
      fontSize: 20,
      color: AppColors.black);

  static TextStyle titleRegularGray = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w500,
      fontSize: 20,
      color: AppColors.grayThree);

  static TextStyle titleRegularBlack = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w500,
      fontSize: 17,
      color: AppColors.black);

  static TextStyle titleRegularOrange = TextStyle(
      fontFamily: "pop",
      fontWeight: FontWeight.w500,
      fontSize: 20,
      color: AppColors.flatOrange);
}
