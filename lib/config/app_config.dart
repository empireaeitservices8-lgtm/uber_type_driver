import 'package:flutter/material.dart';
import 'package:uber_type_driver/utils/enums.dart';

class AppConfig {
  static const appName = "Uber Type Driver";
  static const bundleId = "com.ubertype.driver";
  static const designWidth = 393.0;
  static const designHeight = 852.0;

  static final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
  GlobalKey bottomNavigationKey = GlobalKey();
  static bool isDebugMode = true;

  static EnumBuildEnvironment server = EnumBuildEnvironment.dg;
}
