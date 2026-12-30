package com.filetech.formea

import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class VideoEncoderChannel(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "board/video_encoder")
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    private var writer: FrameVideoWriter? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        worker.execute {
            try {
                when (call.method) {
                    "start" -> {
                        writer?.cancel()
                        writer = null
                        writer = FrameVideoWriter(
                            path = call.argument<String>("path")!!,
                            width = call.argument<Int>("width")!!,
                            height = call.argument<Int>("height")!!,
                            fps = call.argument<Int>("fps")!!,
                            bitRate = call.argument<Int>("bitRate")!!,
                        )
                    }
                    "frame" -> current().append(call.argument<ByteArray>("rgba")!!)
                    "repeat" -> current().repeatLast()
                    "finish" -> {
                        val w = current()
                        writer = null
                        w.finish()
                    }
                    "cancel" -> {
                        writer?.cancel()
                        writer = null
                    }
                    else -> {
                        main.post { result.notImplemented() }
                        return@execute
                    }
                }
                main.post { result.success(null) }
            } catch (e: Exception) {
                writer?.cancel()
                writer = null
                main.post { result.error("encode_failed", e.message ?: e.toString(), null) }
            }
        }
    }

    private fun current(): FrameVideoWriter =
        writer ?: throw IllegalStateException("No video is being written.")
}

class FrameVideoWriter(
    private val path: String,
    private val width: Int,
    private val height: Int,
    private val fps: Int,
    bitRate: Int,
) {
    private val codec: MediaCodec
    private val muxer: MediaMuxer
    private val info = MediaCodec.BufferInfo()
    private var track = -1
    private var muxing = false

    private var frames = 0L

    private val y = ByteArray(width * height)
    private val u = ByteArray((width / 2) * (height / 2))
    private val v = ByteArray((width / 2) * (height / 2))
    private var hasLast = false

    init {
        require(width % 2 == 0 && height % 2 == 0) { "The size must be even." }
        val file = File(path)
        file.parentFile?.mkdirs()
        file.delete()
        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
            setInteger(
                MediaFormat.KEY_COLOR_FORMAT,
                MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible,
            )
            setInteger(MediaFormat.KEY_BIT_RATE, bitRate)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 2)
        }
        codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
        try {
            codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            codec.start()
            muxer = MediaMuxer(path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        } catch (e: Exception) {
            codec.release()
            throw e
        }
    }

    fun append(rgba: ByteArray) {
        require(rgba.size == width * height * 4) {
            "A frame must have ${width * height * 4} bytes, not ${rgba.size}."
        }
        toYuv(rgba)
        hasLast = true
        queueLast()
    }

    fun repeatLast() {
        check(hasLast) { "No frame to repeat." }
        queueLast()
    }

    fun finish() {
        var complete = false
        try {
            val index = dequeueInput()
            codec.queueInputBuffer(index, 0, 0, timeOf(frames), MediaCodec.BUFFER_FLAG_END_OF_STREAM)
            drain(ending = true)
            codec.stop()
            if (muxing) muxer.stop()
            complete = muxing
        } finally {
            codec.release()
            muxer.release()
            if (!complete) File(path).delete()
        }
        check(complete) { "The encoder wrote no frames." }
    }

    fun cancel() {
        try {
            codec.stop()
        } catch (ignored: Exception) {
        }
        codec.release()
        try {
            if (muxing) muxer.stop()
        } catch (ignored: Exception) {
        }
        muxer.release()
        File(path).delete()
    }

    private fun timeOf(n: Long): Long = n * 1_000_000L / fps

    private fun dequeueInput(): Int {
        repeat(1000) {
            val index = codec.dequeueInputBuffer(10_000)
            if (index >= 0) return index
            drain(ending = false)
        }
        throw IllegalStateException("The encoder stopped taking frames.")
    }

    private fun queueLast() {
        val index = dequeueInput()
        val image = codec.getInputImage(index)
            ?: throw IllegalStateException("The encoder gave no input image.")
        val planes = image.planes
        writePlane(planes[0], y, width, height)
        writePlane(planes[1], u, width / 2, height / 2)
        writePlane(planes[2], v, width / 2, height / 2)
        codec.queueInputBuffer(index, 0, width * height * 3 / 2, timeOf(frames), 0)
        frames++
        drain(ending = false)
    }

    private fun writePlane(plane: android.media.Image.Plane, source: ByteArray, w: Int, h: Int) {
        val buffer = plane.buffer
        val rowStride = plane.rowStride
        val pixelStride = plane.pixelStride
        for (row in 0 until h) {
            val start = row * rowStride
            if (pixelStride == 1) {
                buffer.position(start)
                buffer.put(source, row * w, w)
            } else {
                for (col in 0 until w) {
                    buffer.put(start + col * pixelStride, source[row * w + col])
                }
            }
        }
    }

    private fun toYuv(rgba: ByteArray) {
        for (row in 0 until height) {
            for (col in 0 until width) {
                val o = (row * width + col) * 4
                val r = rgba[o].toInt() and 0xFF
                val g = rgba[o + 1].toInt() and 0xFF
                val b = rgba[o + 2].toInt() and 0xFF
                y[row * width + col] = (((66 * r + 129 * g + 25 * b + 128) shr 8) + 16).toByte()
            }
        }
        val cw = width / 2
        for (row in 0 until height / 2) {
            for (col in 0 until cw) {
                var r = 0
                var g = 0
                var b = 0
                for (dy in 0..1) {
                    for (dx in 0..1) {
                        val o = ((row * 2 + dy) * width + col * 2 + dx) * 4
                        r += rgba[o].toInt() and 0xFF
                        g += rgba[o + 1].toInt() and 0xFF
                        b += rgba[o + 2].toInt() and 0xFF
                    }
                }
                r /= 4
                g /= 4
                b /= 4
                u[row * cw + col] = (((-38 * r - 74 * g + 112 * b + 128) shr 8) + 128).toByte()
                v[row * cw + col] = (((112 * r - 94 * g - 18 * b + 128) shr 8) + 128).toByte()
            }
        }
    }

    private fun drain(ending: Boolean) {
        var idle = 0
        while (true) {
            val index = codec.dequeueOutputBuffer(info, if (ending) 10_000 else 0)
            when {
                index == MediaCodec.INFO_TRY_AGAIN_LATER -> {
                    if (!ending) return
                    if (++idle > 1000) throw IllegalStateException("The encoder did not finish.")
                }
                index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    check(!muxing) { "The format changed twice." }
                    track = muxer.addTrack(codec.outputFormat)
                    muxer.start()
                    muxing = true
                }
                index >= 0 -> {
                    val data = codec.getOutputBuffer(index)
                    val config = (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG) != 0
                    if (data != null && info.size > 0 && !config && muxing) {
                        data.position(info.offset)
                        data.limit(info.offset + info.size)
                        muxer.writeSampleData(track, data, info)
                    }
                    codec.releaseOutputBuffer(index, false)
                    if ((info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) return
                }
            }
        }
    }
}
