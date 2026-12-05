package com.repluis.lg_remote

import com.repluis.lg_remote.ir.IrPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    IrPlugin(flutterEngine.dartExecutor.binaryMessenger, applicationContext)
  }
}
