package com.hassan.forkcast

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool

/** Plays the app's short sounds over whatever music is on, and not at all when the phone is on silent or vibrate. */
class SoundPlayer(private val context: Context) {
    private val audio = context.getSystemService(AudioManager::class.java)
    private val pool = SoundPool.Builder()
        .setMaxStreams(6)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()
    private val ids = mutableMapOf<String, Int>()
    private val loaded = mutableSetOf<Int>()

    /** Asked for before they finished loading. */
    private val waiting = mutableMapOf<Int, Float>()

    init {
        pool.setOnLoadCompleteListener { _, id, status ->
            if (status == 0) {
                loaded += id
                waiting.remove(id)?.let { pool.play(id, it, it, 1, 0, 1f) }
            }
        }
    }

    fun play(name: String, volume: Double) {
        if (audio.ringerMode != AudioManager.RINGER_MODE_NORMAL) return
        val v = volume.coerceIn(0.0, 1.0).toFloat()
        val id = ids.getOrPut(name) {
            runCatching { context.assets.openFd("$name.wav").use { pool.load(it, 1) } }.getOrDefault(0)
        }
        if (id in loaded) pool.play(id, v, v, 1, 0, 1f) else if (id != 0) waiting[id] = v
    }

    fun release() = pool.release()
}
