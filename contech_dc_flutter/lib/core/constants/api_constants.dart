import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class ApiConstants {
  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:5055/api';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:5055/api';
      }
    } catch (_) {
      // In web or environments where Platform is unsupported
    }
    return 'http://127.0.0.1:5055/api';
  }

  static const String sessionKey = 'contech_session_token';
  static const String userKey = 'contech_user_profile';
  static const String customBaseUrlKey = 'contech_custom_api_url';

  // Endpoints
  static const String login = '/login';
  static const String logout = '/logout';
  static const String session = '/session';
  static const String health = '/health';

  static const String projects = '/projects';
  static const String locations = '/locations';
  static const String sdTypes = '/sd-types';
  static const String generalDescriptions = '/general-descriptions';
  static const String sheetTitles = '/sheet-titles';
  static const String subjectTitles = '/subject-titles';

  static const String irs = '/irs';
  static const String revs = '/revs';
  static const String shopdrawings = '/shopdrawings';

  static const String dcQueue = '/dc/queue';
  static const String dcArchive = '/archive/dc';
  static const String archive = '/archive';
  static const String unarchive = '/unarchive';
  static const String updateAction = '/update-action';
  static const String updateIrNumber = '/irs/update-ir-number';
  static const String reportsRecords = '/reports/records';
  static const String reportsSummary = '/reports/summary';

  static const String engineerRecords = '/engineer/records/page';
  static const String engineerFilterOptions = '/engineer/filter-options';

  static const String adminUsers = '/users';
  static const String adminSystemInfo = '/admin/system-info';
}
