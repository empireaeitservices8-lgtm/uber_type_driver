import 'package:uber_type_driver/config/app_config.dart';
import 'package:uber_type_driver/utils/enums.dart';

class UrlHelpers {
  static EnumBuildEnvironment get server => AppConfig.server;

  static String get baseURL {
    switch (server) {
      case EnumBuildEnvironment.live:
        return 'https://xlivgodriver.pythonanywhere.com/';
      case EnumBuildEnvironment.uat:
        return 'https://xlivgodriver.pythonanywhere.com/';
      case EnumBuildEnvironment.dg:
        return 'https://xlivgodriver.pythonanywhere.com/';
    }
  }

  static String get userBaseURL {
    switch (server) {
      case EnumBuildEnvironment.live:
        return 'https://xlivgouser.pythonanywhere.com/';
      case EnumBuildEnvironment.uat:
        return 'https://xlivgouser.pythonanywhere.com/';
      case EnumBuildEnvironment.dg:
        return 'https://xlivgouser.pythonanywhere.com/';
    }
  }

  static String get key {
    switch (server) {
      case EnumBuildEnvironment.live:
        return '';
      case EnumBuildEnvironment.uat:
        return '';
      case EnumBuildEnvironment.dg:
        return '';
    }
  }

  static String get baseUrlApi => '${baseURL}api/';
}
