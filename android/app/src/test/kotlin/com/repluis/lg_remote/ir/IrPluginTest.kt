package com.repluis.lg_remote.ir

import android.content.Context
import android.hardware.ConsumerIrManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.mockk.every
import io.mockk.mockk
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class IrPluginTest {

  private lateinit var context: Context
  private lateinit var irManager: ConsumerIrManager
  private lateinit var messenger: BinaryMessenger

  /** Captures the reply sent back to Flutter. */
  private class CapturingResult : MethodChannel.Result {
    var errorCode: String? = null
    var succeeded = false

    override fun success(result: Any?) {
      succeeded = true
    }

    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
      this.errorCode = errorCode
    }

    override fun notImplemented() {}
  }

  @Before
  fun setUp() {
    context = mockk()
    irManager = mockk()
    messenger = mockk(relaxed = true)
    every { context.getSystemService(Context.CONSUMER_IR_SERVICE) } returns irManager
  }

  private fun transmit(pattern: List<Int>): CapturingResult {
    val result = CapturingResult()
    IrPlugin(messenger, context).transmit(
      MethodCall(METHOD_TRANSMIT, mapOf("frequency" to 38000, "pattern" to pattern)),
      result,
    )
    return result
  }

  @Test
  fun `hasIrEmitter is false when the device has no emitter`() {
    every { irManager.hasIrEmitter() } returns false
    assertFalse(IrPlugin(messenger, context).hasIrEmitter())
  }

  @Test
  fun `hasIrEmitter is false when the IR service does not exist`() {
    every { context.getSystemService(Context.CONSUMER_IR_SERVICE) } returns null
    assertFalse(IrPlugin(messenger, context).hasIrEmitter())
  }

  @Test
  fun `hasIrEmitter is true when the device has an emitter`() {
    every { irManager.hasIrEmitter() } returns true
    assertTrue(IrPlugin(messenger, context).hasIrEmitter())
  }

  @Test
  fun `transmit without emitter reports NO_IR_EMITTER`() {
    every { irManager.hasIrEmitter() } returns false
    assertEquals(ERROR_NO_IR_EMITTER, transmit(listOf(9000, 4500, 562)).errorCode)
  }

  @Test
  fun `transmit with an empty pattern reports INVALID_PATTERN`() {
    every { irManager.hasIrEmitter() } returns true
    assertEquals(ERROR_INVALID_PATTERN, transmit(emptyList()).errorCode)
  }

  @Test
  fun `transmit over the Android duration limit reports INVALID_PATTERN`() {
    every { irManager.hasIrEmitter() } returns true
    val tooLong = List(3) { 1_000_000 } // 3 s > 2 s limit
    assertEquals(ERROR_INVALID_PATTERN, transmit(tooLong).errorCode)
  }

  @Test
  fun `transmit with negative durations reports INVALID_PATTERN`() {
    every { irManager.hasIrEmitter() } returns true
    assertEquals(ERROR_INVALID_PATTERN, transmit(listOf(9000, -1)).errorCode)
  }
}
