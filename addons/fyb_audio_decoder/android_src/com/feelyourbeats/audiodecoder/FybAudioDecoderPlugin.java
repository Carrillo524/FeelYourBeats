package com.feelyourbeats.audiodecoder;

import android.content.Context;
import android.content.Intent;
import android.database.Cursor;
import android.media.AudioFormat;
import android.media.MediaCodec;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.os.Build;
import android.provider.OpenableColumns;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;

/**
 * Godot Android Plugin v2 for FeelYourBeats (FyB).
 * Decodes Android-supported audio formats (M4A/AAC, OPUS, FLAC, MP4 audio) to
 * 16-bit PCM WAV using Android's built-in MediaExtractor + MediaCodec APIs.
 */
public class FybAudioDecoderPlugin extends GodotPlugin {

    private static final String PLUGIN_NAME = "FybAudioDecoder";
    private static final long DECODE_TIMEOUT_US = 10_000L;
    private static final int MAX_IDLE_ITERATIONS = 500;       // ~5s stall guard on corrupt streams
    private static final long MAX_DECODE_WALL_MS = 45_000L;   // 45s hard wall-clock timeout
    private static final int MAX_DURATION_SEC = 1200;         // 20-minute safety cap
    private static final int WAV_HEADER_SIZE = 44;
    private static final int PCM_ENCODING_24BIT_PACKED = 21;  // AudioFormat.ENCODING_PCM_24BIT_PACKED (API 31+)
    private static final int PCM_ENCODING_32BIT = 22;         // AudioFormat.ENCODING_PCM_32BIT (API 31+)

    private volatile boolean cancelRequested = false;

    public FybAudioDecoderPlugin(Godot godot) {
        super(godot);
    }

    @UsedByGodot
    public void requestCancel() {
        cancelRequested = true;
    }

    @Override
    public String getPluginName() {
        return PLUGIN_NAME;
    }

    @UsedByGodot
    public boolean isSupported() {
        return true;
    }

    @UsedByGodot
    public String getSupportedExtensions() {
        return "m4a,aac,mp4,opus,oga,flac";
    }

    @UsedByGodot
    public boolean takePersistableReadPermission(String uriString) {
        if (uriString == null || !uriString.startsWith("content://")) {
            return false;
        }
        Context ctx = getContext();
        if (ctx == null) {
            return false;
        }
        try {
            Uri uri = Uri.parse(uriString);
            ctx.getContentResolver().takePersistableUriPermission(
                    uri,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION
            );
            return true;
        } catch (Exception ignored) {
            return false;
        }
    }

    @UsedByGodot
    public String extractMetadataTitle(String sourcePathOrUri) {
        if (sourcePathOrUri == null || sourcePathOrUri.trim().isEmpty()) {
            return "";
        }
        Context ctx = getContext();
        String title = "";
        MediaMetadataRetriever retriever = new MediaMetadataRetriever();
        try {
            if (sourcePathOrUri.startsWith("content://")) {
                if (ctx != null) {
                    retriever.setDataSource(ctx, Uri.parse(sourcePathOrUri));
                }
            } else {
                retriever.setDataSource(sourcePathOrUri);
            }
            String meta = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_TITLE);
            if (meta != null) {
                title = meta.trim();
            }
        } catch (Exception ignored) {
            title = "";
        } finally {
            try {
                retriever.release();
            } catch (Exception ignored) {
            }
        }
        if (!title.isEmpty()) {
            return title;
        }
        if (ctx != null && sourcePathOrUri.startsWith("content://")) {
            return queryContentDisplayNameWithoutExt(ctx, Uri.parse(sourcePathOrUri));
        }
        return "";
    }

    private static String queryContentDisplayNameWithoutExt(Context ctx, Uri uri) {
        try (Cursor cursor = ctx.getContentResolver().query(
                uri,
                new String[]{OpenableColumns.DISPLAY_NAME},
                null,
                null,
                null
        )) {
            if (cursor != null && cursor.moveToFirst()) {
                int idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME);
                if (idx >= 0) {
                    String rawName = cursor.getString(idx);
                    if (rawName != null) {
                        String trimmed = rawName.trim();
                        int dot = trimmed.lastIndexOf('.');
                        if (dot > 0 && dot < trimmed.length() - 1) {
                            String ext = trimmed.substring(dot + 1).toLowerCase();
                            if (ext.equals("mp3") || ext.equals("ogg") || ext.equals("oga")
                                    || ext.equals("wav") || ext.equals("m4a") || ext.equals("aac")
                                    || ext.equals("mp4") || ext.equals("opus") || ext.equals("flac")
                                    || ext.equals("webm")) {
                                trimmed = trimmed.substring(0, dot).trim();
                            }
                        }
                        return trimmed;
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return "";
    }

    /**
     * Synchronously decodes an audio file or content:// URI into a 16-bit LE PCM WAV file.
     * Safe to invoke from Godot's WorkerThreadPool.
     *
     * @return "OK" on success, or "ERROR: <reason>" on failure.
     */
    @UsedByGodot
    public String decodeToWavFile(String sourcePathOrUri, String destWavPath) {
        if (sourcePathOrUri == null || sourcePathOrUri.trim().isEmpty()) {
            return "ERROR: Empty source path";
        }
        if (destWavPath == null || destWavPath.trim().isEmpty()) {
            return "ERROR: Empty destination path";
        }

        Context ctx = getContext();
        MediaExtractor extractor = null;
        MediaCodec codec = null;
        File destFile = new File(destWavPath);
        File tmpFile = new File(destWavPath + ".tmp");
        BufferedOutputStream outStream = null;
        cancelRequested = false;
        long decodeStartMs = System.currentTimeMillis();

        try {
            File parentDir = destFile.getParentFile();
            if (parentDir != null && !parentDir.exists() && !parentDir.mkdirs()) {
                return "ERROR: Failed to create cache directory";
            }

            extractor = new MediaExtractor();
            if (sourcePathOrUri.startsWith("content://")) {
                if (ctx == null) {
                    return "ERROR: Missing Android context for content URI";
                }
                extractor.setDataSource(ctx, Uri.parse(sourcePathOrUri), null);
            } else {
                extractor.setDataSource(sourcePathOrUri);
            }

            int audioTrackIndex = -1;
            MediaFormat inputFormat = null;
            String mime = null;
            int trackCount = extractor.getTrackCount();
            for (int i = 0; i < trackCount; i++) {
                MediaFormat fmt = extractor.getTrackFormat(i);
                String trackMime = fmt.getString(MediaFormat.KEY_MIME);
                if (trackMime != null && trackMime.startsWith("audio/")) {
                    audioTrackIndex = i;
                    inputFormat = fmt;
                    mime = trackMime;
                    break;
                }
            }

            if (audioTrackIndex < 0 || inputFormat == null || mime == null) {
                return "ERROR: No audio track found";
            }

            extractor.selectTrack(audioTrackIndex);

            int sampleRate = inputFormat.containsKey(MediaFormat.KEY_SAMPLE_RATE)
                    ? inputFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                    : 44100;
            int channelCount = inputFormat.containsKey(MediaFormat.KEY_CHANNEL_COUNT)
                    ? inputFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                    : 2;
            int pcmEncoding = AudioFormat.ENCODING_PCM_16BIT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N
                    && inputFormat.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
                pcmEncoding = inputFormat.getInteger(MediaFormat.KEY_PCM_ENCODING);
            }

            codec = MediaCodec.createDecoderByType(mime);
            codec.configure(inputFormat, null, null, 0);
            codec.start();

            outStream = new BufferedOutputStream(new FileOutputStream(tmpFile), 65536);
            outStream.write(new byte[WAV_HEADER_SIZE]);

            MediaCodec.BufferInfo info = new MediaCodec.BufferInfo();
            boolean sawInputEOS = false;
            boolean sawOutputEOS = false;
            long totalOutputDataBytes = 0L;
            int outChannels = Math.max(1, Math.min(2, channelCount));
            long maxOutputBytes = (long) sampleRate * outChannels * 2L * MAX_DURATION_SEC;

            byte[] scratchIn = new byte[65536];
            byte[] scratchOut = new byte[65536];
            int consecutiveNoProgress = 0;

            while (!sawOutputEOS) {
                if (cancelRequested) {
                    safeDelete(tmpFile);
                    return "ERROR: Decode cancelled";
                }
                if ((System.currentTimeMillis() - decodeStartMs) > MAX_DECODE_WALL_MS) {
                    safeDelete(tmpFile);
                    return "ERROR: Decoder timed out on corrupt or oversized audio";
                }
                boolean madeProgress = false;

                if (!sawInputEOS) {
                    int inputBufIdx = codec.dequeueInputBuffer(DECODE_TIMEOUT_US);
                    if (inputBufIdx >= 0) {
                        ByteBuffer inputBuf = codec.getInputBuffer(inputBufIdx);
                        if (inputBuf != null) {
                            inputBuf.clear();
                            int sampleSize = extractor.readSampleData(inputBuf, 0);
                            if (sampleSize < 0) {
                                codec.queueInputBuffer(
                                        inputBufIdx,
                                        0,
                                        0,
                                        0L,
                                        MediaCodec.BUFFER_FLAG_END_OF_STREAM
                                );
                                sawInputEOS = true;
                                madeProgress = true;
                            } else {
                                long ptsUs = extractor.getSampleTime();
                                codec.queueInputBuffer(inputBufIdx, 0, sampleSize, ptsUs, 0);
                                extractor.advance();
                                madeProgress = true;
                            }
                        }
                    }
                }

                int outputBufIdx = codec.dequeueOutputBuffer(info, DECODE_TIMEOUT_US);
                if (outputBufIdx >= 0) {
                    madeProgress = true;
                    ByteBuffer outputBuf = codec.getOutputBuffer(outputBufIdx);
                    if (outputBuf != null && info.size > 0) {
                        outputBuf.position(info.offset);
                        outputBuf.limit(info.offset + info.size);
                        if (scratchIn.length < info.size) {
                            scratchIn = new byte[info.size];
                        }
                        outputBuf.get(scratchIn, 0, info.size);

                        int convertedBytes = convertPcmTo16BitStereoOrMono(
                                scratchIn,
                                info.size,
                                channelCount,
                                outChannels,
                                pcmEncoding,
                                scratchOut
                        );
                        if (convertedBytes == Integer.MIN_VALUE) {
                            codec.releaseOutputBuffer(outputBufIdx, false);
                            safeDelete(tmpFile);
                            return "ERROR: Unsupported PCM encoding (" + pcmEncoding + ")";
                        }
                        if (convertedBytes < 0) {
                            int needed = -convertedBytes;
                            scratchOut = new byte[needed];
                            convertedBytes = convertPcmTo16BitStereoOrMono(
                                    scratchIn,
                                    info.size,
                                    channelCount,
                                    outChannels,
                                    pcmEncoding,
                                    scratchOut
                            );
                        }

                        if (convertedBytes > 0) {
                            long remaining = maxOutputBytes - totalOutputDataBytes;
                            if (remaining <= 0L) {
                                codec.releaseOutputBuffer(outputBufIdx, false);
                                break;
                            }
                            int toWrite = (int) Math.min((long) convertedBytes, remaining);
                            // Keep frame-aligned
                            int frameBytes = outChannels * 2;
                            toWrite -= (toWrite % frameBytes);
                            if (toWrite > 0) {
                                outStream.write(scratchOut, 0, toWrite);
                                totalOutputDataBytes += toWrite;
                            }
                        }
                    }
                    codec.releaseOutputBuffer(outputBufIdx, false);
                    if ((info.flags & MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                        sawOutputEOS = true;
                    }
                } else if (outputBufIdx == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    madeProgress = true;
                    MediaFormat outFmt = codec.getOutputFormat();
                    if (outFmt.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
                        sampleRate = Math.max(8000, outFmt.getInteger(MediaFormat.KEY_SAMPLE_RATE));
                    }
                    if (outFmt.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
                        channelCount = Math.max(1, outFmt.getInteger(MediaFormat.KEY_CHANNEL_COUNT));
                        outChannels = Math.max(1, Math.min(2, channelCount));
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N
                            && outFmt.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
                        pcmEncoding = outFmt.getInteger(MediaFormat.KEY_PCM_ENCODING);
                    }
                    maxOutputBytes = (long) sampleRate * outChannels * 2L * MAX_DURATION_SEC;
                }

                if (madeProgress) {
                    consecutiveNoProgress = 0;
                } else {
                    consecutiveNoProgress++;
                    if (consecutiveNoProgress >= MAX_IDLE_ITERATIONS) {
                        safeDelete(tmpFile);
                        return "ERROR: Decoder stalled on corrupt or truncated audio";
                    }
                }
            }

            outStream.flush();
            outStream.close();
            outStream = null;

            if (totalOutputDataBytes <= 0L) {
                safeDelete(tmpFile);
                return "ERROR: Decoder produced empty audio";
            }

            writeWavHeader(tmpFile, sampleRate, outChannels, totalOutputDataBytes);

            if (destFile.exists() && !destFile.delete()) {
                safeDelete(tmpFile);
                return "ERROR: Could not replace existing cache file";
            }
            if (!tmpFile.renameTo(destFile)) {
                safeDelete(tmpFile);
                return "ERROR: Failed to finalize decoded WAV file";
            }

            return "OK";
        } catch (Exception e) {
            safeDelete(tmpFile);
            String msg = e.getMessage();
            return "ERROR: " + (msg != null && !msg.isEmpty() ? msg : e.getClass().getSimpleName());
        } finally {
            if (outStream != null) {
                try {
                    outStream.close();
                } catch (IOException ignored) {
                }
            }
            if (codec != null) {
                try {
                    codec.stop();
                } catch (Exception ignored) {
                }
                try {
                    codec.release();
                } catch (Exception ignored) {
                }
            }
            if (extractor != null) {
                try {
                    extractor.release();
                } catch (Exception ignored) {
                }
            }
        }
    }

    /**
     * Converts decoded PCM bytes (16-bit, 32-bit float, or 8-bit; arbitrary channel count)
     * into 16-bit signed little-endian PCM with 1 or 2 channels.
     * Returns negative required buffer length if dst is too small.
     */
    private static int convertPcmTo16BitStereoOrMono(
            byte[] src,
            int srcLen,
            int inChannels,
            int outChannels,
            int pcmEncoding,
            byte[] dst
    ) {
        if (inChannels <= 0 || outChannels <= 0 || srcLen <= 0) {
            return 0;
        }

        // Fast path: already 16-bit PCM with matching mono/stereo channel count
        if (pcmEncoding == AudioFormat.ENCODING_PCM_16BIT && inChannels == outChannels) {
            if (dst.length < srcLen) {
                return -srcLen;
            }
            System.arraycopy(src, 0, dst, 0, srcLen);
            return srcLen;
        }

        int bytesPerSampleIn;
        if (pcmEncoding == AudioFormat.ENCODING_PCM_FLOAT || pcmEncoding == PCM_ENCODING_32BIT) {
            bytesPerSampleIn = 4;
        } else if (pcmEncoding == PCM_ENCODING_24BIT_PACKED) {
            bytesPerSampleIn = 3;
        } else if (pcmEncoding == AudioFormat.ENCODING_PCM_8BIT) {
            bytesPerSampleIn = 1;
        } else if (pcmEncoding == AudioFormat.ENCODING_PCM_16BIT) {
            bytesPerSampleIn = 2;
        } else {
            return Integer.MIN_VALUE;
        }

        int inFrameBytes = bytesPerSampleIn * inChannels;
        int frameCount = srcLen / inFrameBytes;
        int outLen = frameCount * outChannels * 2;
        if (dst.length < outLen) {
            return -outLen;
        }

        ByteBuffer srcBuf = ByteBuffer.wrap(src, 0, srcLen).order(ByteOrder.LITTLE_ENDIAN);
        int outPos = 0;

        for (int f = 0; f < frameCount; f++) {
            int frameBase = f * inFrameBytes;
            if (outChannels == 1) {
                float sum = 0.0f;
                for (int c = 0; c < inChannels; c++) {
                    sum += readNormalizedSample(srcBuf, frameBase + (c * bytesPerSampleIn), pcmEncoding);
                }
                short s = floatToPcm16(sum / (float) inChannels);
                dst[outPos++] = (byte) (s & 0xFF);
                dst[outPos++] = (byte) ((s >> 8) & 0xFF);
            } else {
                float left;
                float right;
                if (inChannels == 1) {
                    float mono = readNormalizedSample(srcBuf, frameBase, pcmEncoding);
                    left = mono;
                    right = mono;
                } else if (inChannels == 2) {
                    left = readNormalizedSample(srcBuf, frameBase, pcmEncoding);
                    right = readNormalizedSample(srcBuf, frameBase + bytesPerSampleIn, pcmEncoding);
                } else {
                    // Multi-channel downmix (e.g. 5.1): fold even channels left, odd channels right
                    float lSum = 0.0f;
                    float rSum = 0.0f;
                    int lCnt = 0;
                    int rCnt = 0;
                    for (int c = 0; c < inChannels; c++) {
                        float v = readNormalizedSample(srcBuf, frameBase + (c * bytesPerSampleIn), pcmEncoding);
                        if ((c & 1) == 0) {
                            lSum += v;
                            lCnt++;
                        } else {
                            rSum += v;
                            rCnt++;
                        }
                    }
                    left = lCnt > 0 ? lSum / (float) lCnt : 0.0f;
                    right = rCnt > 0 ? rSum / (float) rCnt : left;
                }
                short sl = floatToPcm16(left);
                short sr = floatToPcm16(right);
                dst[outPos++] = (byte) (sl & 0xFF);
                dst[outPos++] = (byte) ((sl >> 8) & 0xFF);
                dst[outPos++] = (byte) (sr & 0xFF);
                dst[outPos++] = (byte) ((sr >> 8) & 0xFF);
            }
        }
        return outPos;
    }

    private static float readNormalizedSample(ByteBuffer buf, int offset, int pcmEncoding) {
        if (pcmEncoding == AudioFormat.ENCODING_PCM_FLOAT) {
            return buf.getFloat(offset);
        } else if (pcmEncoding == PCM_ENCODING_32BIT) {
            return (float) ((double) buf.getInt(offset) / 2147483648.0);
        } else if (pcmEncoding == PCM_ENCODING_24BIT_PACKED) {
            int b0 = buf.get(offset) & 0xFF;
            int b1 = buf.get(offset + 1) & 0xFF;
            int b2 = buf.get(offset + 2); // sign-extended MSB
            int sample24 = (b2 << 16) | (b1 << 8) | b0;
            return (float) sample24 / 8388608.0f;
        } else if (pcmEncoding == AudioFormat.ENCODING_PCM_8BIT) {
            int unsignedByte = buf.get(offset) & 0xFF;
            return ((float) unsignedByte - 128.0f) / 128.0f;
        }
        short s = buf.getShort(offset);
        return (float) s / 32768.0f;
    }

    private static short floatToPcm16(float sample) {
        float clamped = Math.max(-1.0f, Math.min(1.0f, sample));
        int scaled = Math.round(clamped * 32767.0f);
        if (scaled > 32767) {
            scaled = 32767;
        } else if (scaled < -32768) {
            scaled = -32768;
        }
        return (short) scaled;
    }

    private static void writeWavHeader(File wavFile, int sampleRate, int channels, long dataBytes)
            throws IOException {
        int byteRate = sampleRate * channels * 2;
        short blockAlign = (short) (channels * 2);
        long clampedData = Math.min(dataBytes, 0x7FFFFFFFL - 36L);
        int chunkSize = (int) (36L + clampedData);
        int subchunk2Size = (int) clampedData;

        ByteBuffer header = ByteBuffer.allocate(WAV_HEADER_SIZE).order(ByteOrder.LITTLE_ENDIAN);
        header.put((byte) 'R').put((byte) 'I').put((byte) 'F').put((byte) 'F');
        header.putInt(chunkSize);
        header.put((byte) 'W').put((byte) 'A').put((byte) 'V').put((byte) 'E');
        header.put((byte) 'f').put((byte) 'm').put((byte) 't').put((byte) ' ');
        header.putInt(16);              // Subchunk1Size (PCM)
        header.putShort((short) 1);     // AudioFormat (1 = PCM)
        header.putShort((short) channels);
        header.putInt(sampleRate);
        header.putInt(byteRate);
        header.putShort(blockAlign);
        header.putShort((short) 16);    // BitsPerSample
        header.put((byte) 'd').put((byte) 'a').put((byte) 't').put((byte) 'a');
        header.putInt(subchunk2Size);

        try (RandomAccessFile raf = new RandomAccessFile(wavFile, "rw")) {
            raf.seek(0L);
            raf.write(header.array());
        }
    }

    private static void safeDelete(File file) {
        if (file != null && file.exists()) {
            //noinspection ResultOfMethodCallIgnored
            file.delete();
        }
    }
}
