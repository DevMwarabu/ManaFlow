import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'MyThemes.dart';

class Styles {

  static ThemeData themeData(bool isDarkTheme, BuildContext context) {
    return isDarkTheme?MyThemes.darkTheme:MyThemes.lightTheme;

  }
}