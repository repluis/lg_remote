package com.repluis.lg_remote.ir

import android.content.Context
import android.hardware.ConsumerIrManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

const val CHANNEL = "lg_remote/ir"

const val METHOD_HAS_IR_EMITTER = "hasIrEmitter"
const val METHOD_GET_CARRIER_FREQUENCIES = "getCarrierFrequencies"
const val METHOD_TRANSMIT = "transmit"

const val ERROR_NO_IR_EMITTER = "NO_IR_EMITTER"
const val ERROR_INVALID_PATTERN = "INVALID_PATTERN"
const val ERROR_TRANSMIT_FAILED = "TRANSMIT_FAILED"

/// Maximum total duration of a transmit pattern, in microseconds (Android limit).
const val MAX_PATTERN_DURATION_US = 2_000_000

/// Bridge between the `lg_remote/ir` MethodChannel and Android's `ConsumerIrManager`.
///
/// Contains no LG-specific logic: it only exposes the IR hardware to Flutter.
class IrPlugin(private val messenger: BinaryMessenger, private val context: Context)
    : MethodCallHandler {

  private val channel = MethodChannel(messenger, CHANNEL)
  private val consumerIrManager: ConsumerIrManager? =
    context.getSystemService(Context.CONSUMER_IR_SERVICE) as? ConsumerIrManager
  private val executor: ExecutorService = Executors.newSingleThreadExecutor()
  private val mainHandler = Handler(Looper.getMainLooper())

  init {
    channel.setMethodCallHandler(this)
  }

  fun dispose() {
    channel.setMethodCallHandler(null)
    executor.shutdown()
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    when (call.method) {
      METHOD_HAS_IR_EMITTER -> {
        result.success(hasIrEmitter())
      }
      METHOD_GET_CARRIER_FREQUENCIES -> {
        result.success(getCarrierFrequencies())
      }
      METHOD_TRANSMIT -> {
        transmit(call, result)
      }
      else -> {
        result.notImplemented()
      }
    }
  }

  /** Whether the device has an IR emitter. */
  fun hasIrEmitter(): Boolean = consumerIrManager?.hasIrEmitter() == true

  /** Carrier frequencies supported by the IR emitter. */
  fun getCarrierFrequencies(): List<Map<String, Int>> {
    return consumerIrManager?.carrierFrequencies?.map { freq ->
      mapOf("min" to freq.minFrequency, "max" to freq.maxFrequency)
    } ?: emptyList()
  }

  /** Transmits an IR pattern on a background thread, replying on the main thread. */
  fun transmit(call: MethodCall, result: Result) {
    val manager = consumerIrManager
    if (manager == null || !manager.hasIrEmitter()) {
      result.error(ERROR_NO_IR_EMITTER, "This device has no IR emitter", null)
      return
    }

    val args = call.arguments as? Map<*, *> ?: run {
      result.error(ERROR_INVALID_PATTERN, "Missing arguments", null)
      return
    }

    val frequency = args["frequency"] as? Int
    val pattern = args["pattern"] as? List<*> ?: run {
      result.error(ERROR_INVALID_PATTERN, "Missing pattern", null)
      return
    }

    if (frequency == null || frequency <= 0) {
      result.error(ERROR_INVALID_PATTERN, "Invalid frequency", null)
      return
    }

    if (pattern.isEmpty()) {
      result.error(ERROR_INVALID_PATTERN, "Pattern is empty", null)
      return
    }

    var totalDurationUs = 0L
    for (item in pattern) {
      val value = item as? Int ?: run {
        result.error(ERROR_INVALID_PATTERN, "Pattern contains non-int value", null)
        return
      }
      if (value < 0) {
        result.error(ERROR_INVALID_PATTERN, "Pattern contains negative value", null)
        return
      }
      totalDurationUs += value
    }

    if (totalDurationUs > MAX_PATTERN_DURATION_US) {
      result.error(ERROR_INVALID_PATTERN, "Pattern too long ($totalDurationUs µs)", null)
      return
    }

    val intPattern = pattern.map { it as Int }.toIntArray()

    executor.execute {
      try {
        manager.transmit(frequency, intPattern)
        mainHandler.post { result.success(null) }
      } catch (e: Exception) {
        mainHandler.post {
          result.error(ERROR_TRANSMIT_FAILED, e.message, null)
        }
      }
    }
  }
}
