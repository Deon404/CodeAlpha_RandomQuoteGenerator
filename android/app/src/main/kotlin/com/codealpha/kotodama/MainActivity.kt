package com.codealpha.kotodama

import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pool: SoundPool? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val pool = SoundPool.Builder()
            .setMaxStreams(6)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .build()
        this.pool = pool
        val loader = FlutterInjector.instance().flutterLoader()
        // Same names as the AppSound enum in lib/core/app_sound.dart.
        val sounds = listOf("tap", "hit", "swish", "slash").associateWith { name ->
            assets.openFd(loader.getLookupKeyForAsset("assets/sounds/$name.wav"))
                .use { pool.load(it, 1) }
        }
        val audio = getSystemService(AUDIO_SERVICE) as AudioManager
        // The buttons change the media volume, even while nothing plays.
        volumeControlStream = AudioManager.STREAM_MUSIC

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kotodama/sound")
            .setMethodCallHandler { call, result ->
                val id = sounds[call.argument<String>("name")]
                if (call.method != "play" || id == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                // Stays quiet when the phone is on silent or vibrate.
                if (audio.ringerMode == AudioManager.RINGER_MODE_NORMAL) {
                    val rate = call.argument<Double>("rate") ?: 1.0
                    pool.play(id, 1f, 1f, 1, 0, rate.toFloat())
                }
                result.success(null)
            }
    }

    override fun onPause() {
        pool?.autoPause()
        super.onPause()
    }

    override fun onDestroy() {
        pool?.release()
        pool = null
        super.onDestroy()
    }
}
