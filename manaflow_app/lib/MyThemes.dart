import 'package:flutter/material.dart';

import 'Constants.dart';

class MyThemes {
  static final darkTheme = ThemeData(
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButtonTheme:
      const FloatingActionButtonThemeData(backgroundColor: kPrimaryColor),
      iconTheme: const IconThemeData(color: Colors.white),
      primarySwatch: Colors.blue,
      primaryColor: kBlack,
      primaryColorLight: kBlack,
      dialogBackgroundColor: const Color(0xff0d0d0d),
      unselectedWidgetColor: Colors.grey.shade900,
      primaryColorDark: Colors.black,
      tabBarTheme: const TabBarThemeData(
        labelPadding: EdgeInsets.only(left: 20, right: 20),
        labelColor: Colors.indigo,
        unselectedLabelColor: Colors.grey,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: TextStyle(
            color: kGrayColor, fontSize: 16, fontWeight: FontWeight.normal),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xff090909),
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: Colors.transparent)),
      ),
      hintColor: kGrayColor,
      tooltipTheme: TooltipThemeData(
          height: 42,
          decoration: BoxDecoration(
              color: Colors.black, borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
              fontFamily: 'WorkSans',
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.normal)),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.black,
      ),
      scaffoldBackgroundColor: kBgDarkColor,
      indicatorColor: const Color(0xff0E1D36),
      // buttonColor: const Color(0xff3B3B3B),
      dividerColor: const Color(0xff1a1a1a),
      highlightColor: kPrimaryColor.withOpacity(0.2),
      hoverColor: Colors.grey.shade900,
      focusColor: const Color(0xff0B2512),
      disabledColor: Colors.grey,
      textSelectionTheme: const TextSelectionThemeData(
        selectionColor: Colors.white,
      ),
      textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all<Color>(Colors.black),
            foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
          )),

      filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all<Color>(kPrimaryColor),
            foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
          )
      ),
      datePickerTheme: DatePickerThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kDefaultPaddingMinor),
        ),
        dayOverlayColor: const WidgetStatePropertyAll(
            kPrimaryColor
        ),
        backgroundColor: kCardColorDark,
        dividerColor: kPrimaryColor,
        dayBackgroundColor: const WidgetStatePropertyAll(kCardColorDark),
        dayShape: const WidgetStatePropertyAll(
            CircleBorder()
        ),
        dayForegroundColor: const WidgetStatePropertyAll(kWhite),
        dayStyle: const TextStyle(fontWeight: FontWeight.bold,color: kWhite),
        elevation: 2,
        headerBackgroundColor: kCardColorDark,
        headerForegroundColor: kPrimaryColor,
        headerHeadlineStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        headerHelpStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPending),
        inputDecorationTheme:InputDecorationTheme(
          fillColor: kPrimaryColor.withOpacity(0.1),
          filled: true,
          labelStyle: const TextStyle(color: Colors.black),
          contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          enabledBorder: OutlineInputBorder(
              gapPadding: 8,
              borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(4)),
          border: OutlineInputBorder(
              gapPadding: 8,
              borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(4)),
        ),
        rangePickerBackgroundColor: kPrimaryLightColor.withOpacity(0.1),
        rangePickerElevation: 2,
        rangePickerHeaderBackgroundColor: kCardColorDark,
        rangePickerHeaderForegroundColor: kPrimaryColor,
        rangePickerHeaderHeadlineStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        rangePickerHeaderHelpStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        rangePickerShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kDefaultPaddingMinor),
        ),
        rangeSelectionBackgroundColor: kPrimaryColor,
        rangePickerSurfaceTintColor: kPrimaryColor.withOpacity(0.04),
        todayBackgroundColor: const WidgetStatePropertyAll(
            kCardColorDark
        ),
        todayForegroundColor: const WidgetStatePropertyAll(
            kPrimaryColor
        ),
        weekdayStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        yearBackgroundColor: const WidgetStatePropertyAll(
            kCardColorDark
        ),
        yearForegroundColor: const WidgetStatePropertyAll(
            kWhite
        ),
        yearStyle: const TextStyle(fontWeight: FontWeight.bold,color: kWhite),
        cancelButtonStyle: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(
              Colors.transparent
          ),
          foregroundColor: const WidgetStatePropertyAll(kPrimaryColor),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor)),
          foregroundBuilder: (context, states, child) => const Text('Dismiss',style: TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),),
        ),
        confirmButtonStyle: ButtonStyle(
          shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(kDefaultPaddingMinorMinor))
          ),
          backgroundColor: const WidgetStatePropertyAll(
              kPrimaryColor
          ),
          foregroundColor: const WidgetStatePropertyAll(kWhite),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.bold,color: kWhite)),
          foregroundBuilder: (context, states, child) => const Text('Done',style: TextStyle(fontWeight: FontWeight.bold,color: kWhite),),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        fillColor: kPrimaryColor.withOpacity(0.1),
        filled: true,
        labelStyle: const TextStyle(color: Colors.white),
        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        enabledBorder: OutlineInputBorder(
            gapPadding: 8,
            borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(4)),
        border: OutlineInputBorder(
            gapPadding: 8,
            borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(4)),
      ),
      dialogTheme: const DialogThemeData(
          backgroundColor: Color(0xFF151515),
          barrierColor: Colors.transparent,
          contentTextStyle:
          TextStyle(color: Colors.white, fontWeight: FontWeight.normal)),
      popupMenuTheme: PopupMenuThemeData(
          color: Colors.white,
          textStyle: TextStyle(
              backgroundColor: Colors.blue.withOpacity(0.2),
              color: Colors.white,
              fontWeight: FontWeight.normal)),
      dividerTheme: const DividerThemeData(
          space: 0,
          thickness: 0,
          color: Colors.transparent
      ),
      dataTableTheme: DataTableThemeData(
          dividerThickness: 0,
          decoration: BoxDecoration(
            color: kCardColorDark,
            borderRadius: BorderRadius.circular(kDefaultPaddingMinor),
          )
      ),
      cardColor: kCardColorDark,
      canvasColor: Colors.white,
      brightness: Brightness.light,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w400,
          fontSize: 57,
        ),
        displayMedium: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w400,
          fontSize: 45,
        ),
        displaySmall: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w400,
          fontSize: 36,
        ),
        headlineLarge: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w400,
          fontSize: 32,
        ),
        headlineMedium: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w400,
          fontSize: 28,
        ),
        headlineSmall: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w400,
          fontSize: 24,
        ),
        titleLarge: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 22,
        ),
        titleMedium: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 16,
            letterSpacing: 0.15
        ),
        titleSmall: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.1
        ),
        labelLarge: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.1
        ),
        labelMedium: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 12,
            letterSpacing: 0.5
        ),
        labelSmall: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 11,
            letterSpacing: 0.5
        ),
        bodyLarge: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w400,
            fontSize: 16,
            letterSpacing: 0.15
        ),
        bodyMedium: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.25
        ),
        bodySmall: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 12,
            letterSpacing: 0.4
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: Colors.black,
        labelStyle: TextStyle(color: Colors.white),
        padding: EdgeInsets.all(4),
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
        selectedColor: Color(0xFF151515),
        pressElevation: 0,
      ),
      buttonTheme: const ButtonThemeData(
        minWidth: double.infinity,
        disabledColor: kGrayColor,
        padding: EdgeInsets.symmetric(vertical: 16,horizontal: 12),
        buttonColor: Colors.white,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.black,
      ));

  //light theme
  static final lightTheme = ThemeData(
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: kWhite,
        iconTheme: IconThemeData(
          color: Colors.black,
        ),
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButtonTheme:
      const FloatingActionButtonThemeData(backgroundColor: kPrimaryColor),
      iconTheme: const IconThemeData(color: Colors.black),
      primarySwatch: kBadgeColor,
      primaryColor: kWhite,
      primaryColorLight: kWhite,
      dialogBackgroundColor: kBgPrimaryColor,
      primaryColorDark: kPrimaryColor,
      unselectedWidgetColor: kGrayColor,
      tabBarTheme: const TabBarThemeData(
        labelPadding: EdgeInsets.only(left: 20, right: 20),
        labelColor: Colors.indigo,
        unselectedLabelColor: Colors.grey,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: TextStyle(
            fontSize: 16, color: kGrayColor, fontWeight: FontWeight.normal),
      ),
      cardTheme: CardThemeData(
        color: kBgPrimaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: Colors.transparent)),
      ),
      hintColor: Colors.black,
      tooltipTheme: TooltipThemeData(
          height: 42,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
              fontFamily: 'WorkSans',
              fontSize: 12,
              color: Colors.black,
              fontWeight: FontWeight.normal)),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.indigo.shade50,
      ),
      scaffoldBackgroundColor: const Color(0xffF3F3F3),
      indicatorColor: const Color(0xffCBDCF8),
      dividerColor: const Color(0xffd0d7de),
      // hintColor: Colors.grey,
      highlightColor: kPrimaryColor.withOpacity(0.2),
      hoverColor: Colors.transparent,
      focusColor: const Color(0xffA8DAB5),
      disabledColor: Colors.grey,
      textSelectionTheme: const TextSelectionThemeData(
        selectionColor: Colors.black,
      ),
      textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(
              backgroundColor: MaterialStateProperty.all<Color>(kPrimaryColor),
              foregroundColor:
              MaterialStateProperty.all<Color>(kButtonTextColor)
          )
      ),
      datePickerTheme: DatePickerThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kDefaultPaddingMinor),
        ),
        dayOverlayColor: const WidgetStatePropertyAll(
            kPrimaryColor
        ),
        backgroundColor: kWhite,
        dividerColor: kPrimaryColor,
        dayBackgroundColor: const WidgetStatePropertyAll(kWhite),
        dayShape: const WidgetStatePropertyAll(
            CircleBorder()
        ),
        dayForegroundColor: const WidgetStatePropertyAll(kBlack),
        dayStyle: const TextStyle(fontWeight: FontWeight.bold,color: kBlack),
        elevation: 2,
        headerBackgroundColor: kWhite,
        headerForegroundColor: kPrimaryColor,
        headerHeadlineStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        headerHelpStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPending),
        inputDecorationTheme:InputDecorationTheme(
          fillColor: kPrimaryColor.withOpacity(0.1),
          filled: true,
          labelStyle: const TextStyle(color: Colors.black),
          contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          enabledBorder: OutlineInputBorder(
              gapPadding: 8,
              borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(4)),
          border: OutlineInputBorder(
              gapPadding: 8,
              borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(4)),
        ),
        rangePickerBackgroundColor: kPrimaryLightColor.withOpacity(0.1),
        rangePickerElevation: 2,
        rangePickerHeaderBackgroundColor: kWhite,
        rangePickerHeaderForegroundColor: kPrimaryColor,
        rangePickerHeaderHeadlineStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        rangePickerHeaderHelpStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        rangePickerShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kDefaultPaddingMinor),
        ),
        rangeSelectionBackgroundColor: kPrimaryColor,
        rangePickerSurfaceTintColor: kPrimaryColor.withOpacity(0.04),
        todayBackgroundColor: const WidgetStatePropertyAll(
            kWhite
        ),
        todayForegroundColor: const WidgetStatePropertyAll(
            kPrimaryColor
        ),
        weekdayStyle: const TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),
        yearBackgroundColor: const WidgetStatePropertyAll(
            kWhite
        ),
        yearForegroundColor: const WidgetStatePropertyAll(
            kBlack
        ),
        yearStyle: const TextStyle(fontWeight: FontWeight.bold,color: kBlack),
        cancelButtonStyle: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(
              Colors.transparent
          ),
          foregroundColor: const WidgetStatePropertyAll(kPrimaryColor),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor)),
          foregroundBuilder: (context, states, child) => const Text('Dismiss',style: TextStyle(fontWeight: FontWeight.bold,color: kPrimaryColor),),
        ),
        confirmButtonStyle: ButtonStyle(
          shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(kDefaultPaddingMinorMinor))
          ),
          backgroundColor: const WidgetStatePropertyAll(
              kPrimaryColor
          ),
          foregroundColor: const WidgetStatePropertyAll(kWhite),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.bold,color: kWhite)),
          foregroundBuilder: (context, states, child) => const Text('Done',style: TextStyle(fontWeight: FontWeight.bold,color: kWhite),),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        fillColor: kPrimaryColor.withOpacity(0.1),
        filled: true,
        labelStyle: const TextStyle(color: Colors.black),
        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        enabledBorder: OutlineInputBorder(
            gapPadding: 8,
            borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(4)),
        border: OutlineInputBorder(
            gapPadding: 8,
            borderSide: BorderSide(width: 0,color: kPrimaryColor.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(4)),
      ),
      dialogTheme: const DialogThemeData(
          backgroundColor: Colors.white,
          contentTextStyle: TextStyle(
              color: Colors.black, fontWeight: FontWeight.normal)),
      popupMenuTheme: PopupMenuThemeData(
          color: kBgSecondaryColor,
          textStyle: TextStyle(
              backgroundColor: Colors.blue.withOpacity(0.2),
              color: Colors.black,
              fontWeight: FontWeight.normal)),
      dividerTheme: const DividerThemeData(
          space: 0,
          thickness: 0,
          color: Colors.transparent
      ),
      dataTableTheme: DataTableThemeData(
          dividerThickness: 0,
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(kDefaultPaddingMinor),
          )
      ),
      cardColor: kWhite,
      canvasColor: kMenuLightMode,
      brightness: Brightness.dark,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 57,
        ),
        displayMedium: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 45,
        ),
        displaySmall: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 36,
        ),
        headlineLarge: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 32,
        ),
        headlineMedium: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 28,
        ),
        headlineSmall: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 24,
        ),
        titleLarge: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w500,
          fontSize: 22,
        ),
        titleMedium: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 16,
            letterSpacing: 0.15
        ),
        titleSmall: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.1
        ),
        labelLarge: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.1
        ),
        labelMedium: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 12,
            letterSpacing: 0.5
        ),
        labelSmall: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 11,
            letterSpacing: 0.5
        ),
        bodyLarge: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w400,
            fontSize: 16,
            letterSpacing: 0.15
        ),
        bodyMedium: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.25
        ),
        bodySmall: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 12,
            letterSpacing: 0.4
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: Colors.white,
        labelStyle: TextStyle(color: Colors.black),
        padding: EdgeInsets.all(4),
        iconTheme: IconThemeData(
          color: Colors.black,
        ),
        selectedColor: kGrayColor,
        pressElevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.black,
      ));
}

