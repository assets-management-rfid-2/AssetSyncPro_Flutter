package dev.ftbp.assetsyncpro

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.ubx.usdk.USDKManager
import com.ubx.usdk.rfid.RfidManager
import com.ubx.usdk.rfid.aidl.IRfidCallback
import android.util.Log
import android.os.RemoteException

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.rfid/usdk"
    private var rfidManager: RfidManager? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "initRfid" -> initRfid(result)
                    "startReading" -> startReading(result)
                    "stopReading" -> stopReading(result)
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                Log.e("RFID", "Unhandled exception in method channel: ${e.message}")
                e.printStackTrace()
                sendStatusUpdate("Unhandled exception: ${e.message}")
                result.error("UNHANDLED_EXCEPTION", "An unexpected error occurred", e.message)
            }
        }
    }

    private fun initRfid(result: MethodChannel.Result) {
        try {
            if (!isSupportedDevice()) {
                result.error("UNSUPPORTED_DEVICE", "This device does not support the USDK RFID features", null)
                return
            }

            sendStatusUpdate("Initializing USDK...")
            Log.d("RFID", "Initializing USDK...")

            val initListener = object : USDKManager.InitListener {
                override fun onStatus(status: USDKManager.STATUS) {
                    handleInitStatus(status, result)
                }
            }

            USDKManager.getInstance().init(applicationContext, initListener)
        } catch (e: Exception) {
            Log.e("RFID", "Error initializing RFID: ${e.message}")
            e.printStackTrace()
            sendStatusUpdate("Error initializing RFID: ${e.message}")
            result.error("INIT_ERROR", "Error initializing RFID", e.message)
        }
    }

    private fun handleInitStatus(status: USDKManager.STATUS, result: MethodChannel.Result) {
        if (status == USDKManager.STATUS.SUCCESS) {
            sendStatusUpdate("USDK initialized successfully")
            Log.d("RFID", "USDK initialized successfully")
            try {
                rfidManager = USDKManager.getInstance().rfidManager
                if (rfidManager != null) {
                    sendStatusUpdate("RFID Manager obtained")
                    Log.d("RFID", "RFID Manager obtained")
                    result.success(true)
                } else {
                    sendStatusUpdate("Failed to obtain RFID Manager")
                    Log.e("RFID", "Failed to obtain RFID Manager")
                    result.error("RFID_MANAGER_FAILED", "Failed to obtain RFID Manager", null)
                }
            } catch (e: Exception) {
                Log.e("RFID", "Exception while getting RFID Manager: ${e.message}")
                e.printStackTrace()
                sendStatusUpdate("Exception while getting RFID Manager: ${e.message}")
                result.error("RFID_MANAGER_EXCEPTION", "Exception while getting RFID Manager", e.message)
            }
        } else {
            sendStatusUpdate("USDK initialization failed")
            Log.e("RFID", "USDK initialization failed")
            result.error("INIT_FAILED", "Failed to initialize RFID", null)
        }
    }

    private fun startReading(result: MethodChannel.Result) {
        rfidManager?.let { manager ->
            try {
                sendStatusUpdate("Starting RFID reading...")
                manager.registerCallback(object : IRfidCallback {
                    @Throws(RemoteException::class)
                    override fun onInventoryTag(epc: String?, tid: String?, rssi: String?) {
                        activity?.runOnUiThread {
                            flutterEngine?.dartExecutor?.binaryMessenger?.let { binaryMessenger ->
                                MethodChannel(binaryMessenger, CHANNEL)
                                    .invokeMethod("onTagRead", mapOf("epc" to epc, "rssi" to rssi))
                            }
                        }
                    }

                    @Throws(RemoteException::class)
                    override fun onInventoryTagEnd() {
                        sendStatusUpdate("Inventory tag end")
                    }
                })
                manager.startInventory(0)
                sendStatusUpdate("RFID reading started")
                result.success(true)
            } catch (e: Exception) {
                sendStatusUpdate("Error starting RFID reading: ${e.message}")
                Log.e("RFID", "Error starting RFID reading: ${e.message}")
                result.error("READ_ERROR", "Error starting RFID reading: ${e.message}", null)
            }
        } ?: run {
            sendStatusUpdate("RFID Manager is not initialized")
            result.error("RFID_NOT_INITIALIZED", "RFID Manager is not initialized", null)
        }
    }

    private fun stopReading(result: MethodChannel.Result) {
        rfidManager?.let { manager ->
            try {
                sendStatusUpdate("Stopping RFID reading...")
                manager.stopInventory()
                sendStatusUpdate("RFID reading stopped")
                result.success(true)
            } catch (e: Exception) {
                sendStatusUpdate("Error stopping RFID reading: ${e.message}")
                Log.e("RFID", "Error stopping RFID reading: ${e.message}")
                result.error("STOP_ERROR", "Error stopping RFID reading: ${e.message}", null)
            }
        } ?: run {
            sendStatusUpdate("RFID Manager is not initialized")
            result.error("RFID_NOT_INITIALIZED", "RFID Manager is not initialized", null)
        }
    }

    private fun sendStatusUpdate(message: String) {
        Log.d("RFID", "Status update: $message")
        activity?.runOnUiThread {
            flutterEngine?.dartExecutor?.binaryMessenger?.let { binaryMessenger ->
                MethodChannel(binaryMessenger, CHANNEL)
                    .invokeMethod("statusUpdate", message)
            }
        }
    }

    private fun isSupportedDevice(): Boolean {
        return try {
            Class.forName("android.device.DeviceManager")
            true
        } catch (e: ClassNotFoundException) {
            false
        }
    }
}