package dev.vladsemeniuk.whocleans

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Plays one short sound many times a second, each time at its own volume: the wheel clicks.
 * It mixes with the music of the user.
 */
class TickSound(private val context: Context, messenger: BinaryMessenger) {
    private var pool: SoundPool? = null
    private var sound = 0

    init {
        MethodChannel(messenger, "dev.vladsemeniuk.whocleans/tick")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "open" -> open(call.arguments as String)
                    "tick" -> {
                        val volume = (call.arguments as Double).toFloat()
                        // Silent until the sound is loaded.
                        pool?.play(sound, volume, volume, 1, 0, 1f)
                    }
                    "close" -> close()
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
    }

    private fun open(asset: String) {
        close()
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        pool =
            SoundPool
                .Builder()
                // A click does not cut off the one before.
                .setMaxStreams(4)
                .setAudioAttributes(
                    AudioAttributes
                        .Builder()
                        .setUsage(AudioAttributes.USAGE_GAME)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                ).build()
                .also { pool -> sound = context.assets.openFd(key).use { pool.load(it, 1) } }
    }

    private fun close() {
        pool?.release()
        pool = null
    }
}
