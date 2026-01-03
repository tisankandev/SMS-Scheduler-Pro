import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

enum SmsStatus { sent, failed }

class SmsService {
  static const platform = MethodChannel('com.example.sms_scheduler_pro/sms');

  Future<bool> requestPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  Future<SmsStatus> sendSms({required String phone, required String message}) async {
    if (!await Permission.sms.isGranted) {
      final status = await Permission.sms.request();
      if (!status.isGranted) return SmsStatus.failed;
    }

    try {
      final String result = await platform.invokeMethod('sendSms', {
        'phone': phone,
        'message': message,
      });
      
      return result == 'sent' ? SmsStatus.sent : SmsStatus.failed;
    } catch (e) {
      return SmsStatus.failed;
    }
  }
}


