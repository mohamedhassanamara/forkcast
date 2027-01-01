package com.hassan.forkcast

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.graphics.Point
import android.media.ExifInterface
import android.os.Handler
import android.os.Looper
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import java.util.concurrent.Executors
import kotlin.math.hypot

/**
 * Reads the words on a photographed label with ML Kit's bundled model, on the
 * phone and without internet. It knows Latin letters only: on Android the
 * Arabic look finds nothing, and a bilingual label is read from its French or
 * English side.
 */
class LabelText {
    private val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    /** Each word as `[text, left x, left y, right x, right y, height]`, in pixels from the top left. */
    fun read(photo: ByteArray, arabic: Boolean, done: (List<List<Any>>) -> Unit, failed: (Exception) -> Unit) {
        if (arabic) return done(emptyList())
        worker.execute {
            val image = try {
                upright(photo)
            } catch (e: Exception) {
                main.post { failed(e) }
                return@execute
            }
            recognizer.process(InputImage.fromBitmap(image, 0))
                .addOnSuccessListener { done(words(it)) }
                .addOnFailureListener { failed(it) }
        }
    }

    fun close() {
        worker.shutdown()
        recognizer.close()
    }

    private fun upright(photo: ByteArray): Bitmap {
        val image = requireNotNull(BitmapFactory.decodeByteArray(photo, 0, photo.size)) { "not a picture" }
        val turn = when (ExifInterface(photo.inputStream()).getAttributeInt(ExifInterface.TAG_ORIENTATION, 0)) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> return image
        }
        return Bitmap.createBitmap(image, 0, 0, image.width, image.height, Matrix().apply { postRotate(turn) }, true)
    }

    private fun words(text: Text): List<List<Any>> =
        text.textBlocks.flatMap { it.lines }.flatMap { it.elements }.mapNotNull { word ->
            // Clockwise from the top left of the word as it is read.
            val (a, b, c, d) = word.cornerPoints ?: return@mapNotNull null
            fun middle(p: Point, q: Point) = (p.x + q.x) / 2.0 to (p.y + q.y) / 2.0
            val (left, right) = middle(a, d) to middle(b, c)
            listOf(word.text, left.first, left.second, right.first, right.second, hypot((a.x - d.x).toDouble(), (a.y - d.y).toDouble()))
        }
}
