import 'package:flutter/material.dart';

abstract final class AppSizes {
  static double getScreenHeight({required BuildContext context}) {
    return MediaQuery.of(context).size.height;
  }

  static double getScreenWidth({required BuildContext context}) {
    return MediaQuery.of(context).size.width;
  }

  static const double buttonHeight = 48;
}
