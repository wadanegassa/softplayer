package com.wadanegassa.softplayer

import android.app.PictureInPictureParams
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.util.Rational
import android.webkit.MimeTypeMap
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : AudioServiceActivity() {
    private val methodChannelName = "com.wadanegassa.softplayer/open_media"
    private val eventChannelName = "com.wadanegassa.softplayer/open_media_events"
    private val pipChannelName = "com.wadanegassa.softplayer/pip"

    private var initialMedia: Map<String, Any?>? = null
    private var pendingMedia: Map<String, Any?>? = null
    private var eventSink: EventChannel.EventSink? = null
    private var enterPipOnLeave = false
    private var pipAspectWidth = 16
    private var pipAspectHeight = 9

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialMedia" -> {
                        result.success(initialMedia)
                        initialMedia = null
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, pipChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setEnterPipOnLeave" -> {
                        val args = call.arguments as? Map<*, *>
                        enterPipOnLeave = args?.get("enabled") as? Boolean ?: false
                        (args?.get("width") as? Number)?.toInt()?.let { pipAspectWidth = it }
                        (args?.get("height") as? Number)?.toInt()?.let { pipAspectHeight = it }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            try {
                                setPictureInPictureParams(buildPipParams(enterPipOnLeave))
                            } catch (_: Exception) {
                            }
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    pendingMedia?.let {
                        events?.success(it)
                        pendingMedia = null
                    }
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent, isInitial = true)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent, isInitial = false)
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        // Android 12+ uses setAutoEnterEnabled — avoid double enterPictureInPictureMode.
        if (!enterPipOnLeave) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        if (isInPictureInPictureMode) return
        try {
            enterPictureInPictureMode(buildPipParams(autoEnter = false))
        } catch (_: Exception) {
        }
    }

    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        }
    }

    private fun buildPipParams(autoEnter: Boolean): PictureInPictureParams {
        // Android requires PiP aspect ratio roughly between ~0.42 and ~2.39.
        var w = pipAspectWidth.coerceAtLeast(1)
        var h = pipAspectHeight.coerceAtLeast(1)
        val ratio = w.toDouble() / h.toDouble()
        if (ratio > 2.39) {
            w = 239
            h = 100
        } else if (ratio < 0.42) {
            w = 42
            h = 100
        }
        val builder = PictureInPictureParams.Builder()
            .setAspectRatio(Rational(w, h))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setAutoEnterEnabled(autoEnter)
        }
        return builder.build()
    }

    private fun handleIntent(intent: Intent?, isInitial: Boolean) {
        if (intent == null) return
        if (intent.action != Intent.ACTION_VIEW) return
        val uri = intent.data ?: return

        val media = resolveMedia(uri, intent.type) ?: return
        if (isInitial) {
            initialMedia = media
        } else if (eventSink != null) {
            eventSink?.success(media)
        } else {
            pendingMedia = media
        }
    }

    private fun resolveMedia(uri: Uri, mimeHint: String?): Map<String, Any?>? {
        val path = when (uri.scheme) {
            "file" -> uri.path
            "content" -> copyContentToCache(uri)
            else -> null
        } ?: return null

        val mimeType = mimeHint
            ?: contentResolver.getType(uri)
            ?: guessMimeType(path)
        val isVideo = mimeType?.startsWith("video/") == true ||
            isVideoExtension(path)
        val title = getDisplayName(uri) ?: File(path).nameWithoutExtension.ifEmpty { File(path).name }

        return mapOf(
            "path" to path,
            "title" to title,
            "mimeType" to mimeType,
            "isVideo" to isVideo,
        )
    }

    private fun copyContentToCache(uri: Uri): String? {
        return try {
            val displayName = getDisplayName(uri) ?: "opened_media"
            val safeName = displayName.replace(Regex("[\\\\/:*?\"<>|]"), "_")
            val cacheDir = File(cacheDir, "opened_media").apply { mkdirs() }
            // Unique per URI so two different files with the same name don't collide.
            val uniquePrefix = uri.toString().hashCode().toUInt().toString(16)
            val outFile = File(cacheDir, "${uniquePrefix}_$safeName")

            contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(outFile).use { output ->
                    input.copyTo(output)
                }
            } ?: return null

            outFile.absolutePath
        } catch (_: Exception) {
            null
        }
    }

    private fun getDisplayName(uri: Uri): String? {
        if (uri.scheme == "file") {
            return uri.lastPathSegment
        }
        if (uri.scheme != "content") return uri.lastPathSegment

        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (index >= 0) cursor.getString(index) else null
                    } else {
                        null
                    }
                } ?: uri.lastPathSegment
        } catch (_: Exception) {
            uri.lastPathSegment
        }
    }

    private fun guessMimeType(path: String): String? {
        val ext = MimeTypeMap.getFileExtensionFromUrl(path)
            ?: path.substringAfterLast('.', missingDelimiterValue = "")
        if (ext.isEmpty()) return null
        return MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext.lowercase())
    }

    private fun isVideoExtension(path: String): Boolean {
        val ext = path.substringAfterLast('.', missingDelimiterValue = "").lowercase()
        return ext in setOf(
            "3g2", "3gp", "avi", "flv", "m2ts", "m4v", "mkv", "mov", "mp4",
            "mpeg", "mpg", "mts", "ogv", "ts", "webm", "wmv",
        )
    }
}
