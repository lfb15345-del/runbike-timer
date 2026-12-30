package com.runbike.runbike_app

import android.content.Intent
import android.os.Build
import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Google Play 経由の紹介リンク（utm_source=bigshifu 等）を取得する
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "runbike/referral")
            .setMethodCallHandler { call, result ->
                if (call.method != "getInstallReferrer") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    val client = InstallReferrerClient.newBuilder(this).build()
                    var replied = false
                    fun finish(value: String?) {
                        if (!replied) {
                            replied = true
                            try { client.endConnection() } catch (_: Exception) {}
                            runOnUiThread { result.success(value) }
                        }
                    }
                    client.startConnection(object : InstallReferrerStateListener {
                        override fun onInstallReferrerSetupFinished(responseCode: Int) {
                            if (responseCode == InstallReferrerClient.InstallReferrerResponse.OK) {
                                try {
                                    finish(client.installReferrer?.installReferrer)
                                } catch (_: Exception) {
                                    finish(null)
                                }
                            } else {
                                finish(null)
                            }
                        }
                        override fun onInstallReferrerServiceDisconnected() {
                            finish(null)
                        }
                    })
                } catch (_: Exception) {
                    result.success(null)
                }
            }

        // アプリ本体（Dart側の BackgroundKeeper）からの「動かし続けて／もういいよ」を受け取る
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "runbike/background")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        try {
                            val intent = Intent(this, TimerKeepAliveService::class.java)
                            // 通知に出す文字（アプリ側で各言語に翻訳済み）
                            intent.putExtra(TimerKeepAliveService.EXTRA_TITLE, call.argument<String>("title"))
                            intent.putExtra(TimerKeepAliveService.EXTRA_TEXT, call.argument<String>("text"))
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startForegroundService(intent)
                            } else {
                                startService(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    "stop" -> {
                        try {
                            val intent = Intent(this, TimerKeepAliveService::class.java)
                            intent.action = TimerKeepAliveService.ACTION_STOP
                            startService(intent)
                        } catch (e: Exception) {
                            // すでに止まっている場合などは何もしない
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
