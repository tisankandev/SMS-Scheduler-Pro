package com.example.sms_scheduler_pro

import android.os.Build
import android.telephony.SmsManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.sms_scheduler_pro/sms"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "sendSms") {
                val phone = call.argument<String>("phone")
                val message = call.argument<String>("message")
                
                if (phone != null && message != null) {
                    try {
                        sendSms(phone, message)
                        result.success("sent")
                    } catch (e: Exception) {
                        result.error("SEND_FAILED", e.message, null)
                    }
                } else {
                    result.error("INVALID_ARGUMENT", "Phone or message is null", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun sendSms(phone: String, message: String) {
        val smsManager = getSmsManager()
        val parts = smsManager.divideMessage(message)
        smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
    }

    private fun getSmsManager(): SmsManager {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return getSystemService(SmsManager::class.java)
        } else {
            @Suppress("DEPRECATION")
            return SmsManager.getDefault()
        }
    }
}
