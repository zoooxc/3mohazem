// ignore_for_file: empty_catches

import 'package:device_info_plus/device_info_plus.dart';
import 'package:android_id/android_id.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class DeviceIdManager {
  static final DeviceIdManager _instance = DeviceIdManager._internal();
  factory DeviceIdManager() => _instance;
  DeviceIdManager._internal();

  // مفتاح ثابت للتشفير
  static const String _appSalt = 'manasa_zeyad_ultimate_2024_stable';
  static const String _savedIdKey = 'ultimate_device_id';
  static const String _emergencyIdKey = 'emergency_device_id';

  /// الحصول على معرف الجهاز المحسن والثابت
  Future<String?> getDeviceId() async {
    try {
      // محاولة قراءة المعرف المحفوظ مسبقاً
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? savedId = prefs.getString(_savedIdKey);

      if (savedId != null && savedId.isNotEmpty) {
        return savedId;
      }

      String deviceId = '';

      if (Platform.isAndroid) {
        deviceId = await _getAndroidDeviceId();
      } else if (Platform.isIOS) {
        deviceId = await _getIOSDeviceId();
      } else {
        deviceId = await _getGenericDeviceId();
      }

      // تشفير المعرف مع salt خاص بالتطبيق
      String hashedId = _hashDeviceId(deviceId);

      // حفظ المعرف للاستخدام المستقبلي
      await prefs.setString(_savedIdKey, hashedId);

      return hashedId;
    } catch (e) {
      return await _generateEmergencyId();
    }
  }

  /// الحصول على معرف الجهاز للأندرويد
  Future<String> _getAndroidDeviceId() async {
    try {
      // استخدام Android ID الحقيقي (ثابت ولا يتغير)
      const AndroidId androidIdPlugin = AndroidId();
      String? androidId = await androidIdPlugin.getId();

      if (androidId != null && androidId.isNotEmpty && androidId != 'unknown') {
        return androidId;
      } else {
        // في حالة عدم توفر Android ID، استخدم معرف احتياطي
        String backupId = await _getAndroidBackupId();
        return backupId;
      }
    } catch (e) {
      return await _getAndroidBackupId();
    }
  }

  /// الحصول على معرف الجهاز للـ iOS
  Future<String> _getIOSDeviceId() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;

      String? idfv = iosInfo.identifierForVendor;
      if (idfv != null && idfv.isNotEmpty) {
        return idfv;
      } else {
        // في حالة عدم توفر identifierForVendor، استخدم معرف احتياطي
        String backupId = await _getIOSBackupId();
        return backupId;
      }
    } catch (e) {
      return await _getIOSBackupId();
    }
  }

  /// معرف احتياطي للأندرويد
  Future<String> _getAndroidBackupId() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

      // استخدام معلومات ثابتة للجهاز
      String stableId =
          '${androidInfo.brand}_'
          '${androidInfo.model}_'
          '${androidInfo.manufacturer}_'
          '${androidInfo.product}_'
          '${androidInfo.hardware}_'
          '${androidInfo.fingerprint}_'
          '${androidInfo.bootloader}_'
          '${androidInfo.device}_'
          '${androidInfo.board}';

      return stableId;
    } catch (e) {
      return 'android_backup_${Platform.operatingSystemVersion}';
    }
  }

  /// معرف احتياطي للـ iOS
  Future<String> _getIOSBackupId() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;

      // استخدام معلومات ثابتة للجهاز
      String stableId =
          '${iosInfo.model}_'
          '${iosInfo.systemName}_'
          '${iosInfo.systemVersion}_'
          '${iosInfo.localizedModel}_'
          '${iosInfo.utsname.machine}_'
          '${iosInfo.utsname.release}';

      return stableId;
    } catch (e) {
      return 'ios_backup_${Platform.operatingSystemVersion}';
    }
  }

  /// معرف عام للمنصات الأخرى
  Future<String> _getGenericDeviceId() async {
    try {
      String platform = Platform.operatingSystem;
      String osVersion = Platform.operatingSystemVersion;
      return '${platform}_${osVersion}_generic';
    } catch (e) {
      return 'generic_device_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  /// تشفير معرف الجهاز
  String _hashDeviceId(String deviceId) {
    String combined = '${deviceId}_$_appSalt';
    var bytes = utf8.encode(combined);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// معرف طوارئ في حالة الفشل التام
  Future<String> _generateEmergencyId() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? emergencyId = prefs.getString(_emergencyIdKey);

      if (emergencyId != null && emergencyId.isNotEmpty) {
        return emergencyId;
      }

      // إنشاء معرف طوارئ ثابت
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String platform = Platform.operatingSystem;
      String osVersion = Platform.operatingSystemVersion;
      String combined =
          '${platform}_${osVersion}_manasa_zeyad_emergency_$timestamp';

      var bytes = utf8.encode(combined);
      var digest = sha256.convert(bytes);
      String hashedId = digest.toString().substring(0, 32);

      await prefs.setString(_emergencyIdKey, hashedId);
      return hashedId;
    } catch (e) {
      return 'ultimate_fallback_manasa_zeyad_2024';
    }
  }

  /// دالة اختبار ثبات المعرف
  Future<bool> testDeviceIdStability() async {
    try {
      String? id1 = await getDeviceId();
      String? id2 = await getDeviceId();

      bool isStable = id1 == id2;

      return isStable;
    } catch (e) {
      return false;
    }
  }

  /// دالة إعادة تعيين المعرف (للاختبار فقط)
  Future<void> resetDeviceId() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_savedIdKey);
      await prefs.remove(_emergencyIdKey);
    } catch (e) {}
  }

  /// الحصول على معلومات الجهاز التفصيلية
  Future<Map<String, dynamic>> getDeviceInfo() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      Map<String, dynamic> info = {};

      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        info = {
          'platform': 'Android',
          'model': androidInfo.model,
          'brand': androidInfo.brand,
          'manufacturer': androidInfo.manufacturer,
          'androidId': androidInfo.id,
          'sdkInt': androidInfo.version.sdkInt,
          'release': androidInfo.version.release,
          'isPhysicalDevice': androidInfo.isPhysicalDevice,
        };
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        info = {
          'platform': 'iOS',
          'model': iosInfo.model,
          'systemName': iosInfo.systemName,
          'systemVersion': iosInfo.systemVersion,
          'identifierForVendor': iosInfo.identifierForVendor,
          'localizedModel': iosInfo.localizedModel,
          'isPhysicalDevice': iosInfo.isPhysicalDevice,
        };
      }

      info['deviceId'] = await getDeviceId();
      return info;
    } catch (e) {
      return {
        'platform': Platform.operatingSystem,
        'error': e.toString(),
        'deviceId': await getDeviceId(),
      };
    }
  }

  /// طباعة معلومات الجهاز للتطوير
  Future<void> printDeviceInfo() async {
    Map<String, dynamic> info = await getDeviceInfo();
    info.forEach((key, value) {});
  }
}
