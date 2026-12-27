package com.magiclumos.phantrail.platform;

import android.content.Context;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioTrack;
import android.media.SoundPool;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import com.magiclumos.phantrail.core.MusicEngine;
import com.magiclumos.phantrail.core.Synth;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;

/**
 * Ses efektleri (SoundPool) ve uyarlanabilir müzik ({@link MusicEngine} → AudioTrack).
 * Efektler ilk açılışta arka planda sentezlenip önbellek klasörüne WAV olarak yazılır.
 */
public final class SoundSystem {
    private static final String TAG = "SoundSystem";
    private static final int AUDIO_VERSION = 2;

    private final Context ctx;
    private final Handler main = new Handler(Looper.getMainLooper());
    private SoundPool pool;
    private final int[] ids = new int[Synth.SFX_COUNT];
    private volatile boolean sfxReady;
    private Thread musicThread;
    private final Object musicLock = new Object();
    private volatile int wantedSong = MusicEngine.MENU;
    private volatile int intensity;
    private volatile boolean musicOn;
    public boolean soundEnabled = true;
    private boolean musicEnabled = true;
    private boolean resumed = true;
    private volatile boolean released;

    public SoundSystem(Context ctx) {
        this.ctx = ctx.getApplicationContext();
        AudioAttributes attrs = new AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build();
        pool = new SoundPool.Builder().setMaxStreams(6).setAudioAttributes(attrs).build();
        Thread t = new Thread(this::prepare, "ses-hazirla");
        t.setPriority(Thread.MIN_PRIORITY);
        t.start();
        updateMusic();
    }

    private void prepare() {
        try {
            File dir = new File(ctx.getCacheDir(), "ses_v" + AUDIO_VERSION);
            if (!dir.exists() && !dir.mkdirs()) Log.w(TAG, "Ses klasörü oluşturulamadı");
            final File[] files = new File[Synth.SFX_COUNT];
            for (int i = 0; i < Synth.SFX_COUNT; i++) {
                files[i] = new File(dir, "sfx_" + i + ".wav");
                if (!files[i].exists() || files[i].length() < 100) write(files[i], Synth.wav(Synth.sfx(i), Synth.SFX_RATE));
            }
            main.post(() -> {
                if (released) return;
                for (int i = 0; i < Synth.SFX_COUNT; i++) ids[i] = pool.load(files[i].getAbsolutePath(), 1);
                sfxReady = true;
            });
        } catch (IOException | RuntimeException e) {
            Log.e(TAG, "Sesler hazırlanamadı", e);
        }
    }

    private static void write(File f, byte[] data) throws IOException {
        File tmp = new File(f.getPath() + ".tmp");
        try (FileOutputStream out = new FileOutputStream(tmp)) {
            out.write(data);
        }
        if (!tmp.renameTo(f)) throw new IOException("Yeniden adlandırılamadı: " + f);
    }

    public void play(int id) {
        play(id, 1f, 1f);
    }

    public void play(int id, float volume, float rate) {
        if (!soundEnabled || !sfxReady || released) return;
        pool.play(ids[id], volume, volume, 1, 0, rate);
    }

    public void setMusicEnabled(boolean on) {
        musicEnabled = on;
        updateMusic();
    }

    public void onResume() {
        resumed = true;
        updateMusic();
    }

    public void onPause() {
        resumed = false;
        updateMusic();
    }

    /** Çalınacak şarkı ve yoğunluk (0..5, gölge sayısı); her karede çağrılabilir. */
    public void setMusic(int song, int intensity) {
        this.intensity = intensity;
        wantedSong = song;
    }

    private void updateMusic() {
        boolean on = musicEnabled && resumed && !released;
        synchronized (musicLock) {
            musicOn = on;
            musicLock.notifyAll();
        }
        if (on && musicThread == null) {
            musicThread = new Thread(this::musicLoop, "muzik");
            musicThread.start();
        }
    }

    private static final long STALL_MS = 3000;

    private static AudioTrack openTrack() {
        int min = AudioTrack.getMinBufferSize(MusicEngine.RATE, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT);
        AudioTrack t = new AudioTrack.Builder()
                .setAudioAttributes(new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_GAME)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                .setAudioFormat(new AudioFormat.Builder().setSampleRate(MusicEngine.RATE)
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
                .setBufferSizeInBytes(Math.max(min, 8192))
                .setTransferMode(AudioTrack.MODE_STREAM).build();
        t.setVolume(0.6f);
        return t;
    }

    /**
     * Müzik iş parçacığı: katmanları karıştırıp AudioTrack'e yazar; kapalıyken uyur.
     * Ses aygıtı hata verir veya takılırsa (kulaklık/bluetooth değişimi, ses sunucusu yeniden başlaması)
     * çıkış yeniden açılır; müzik oyun kapanana dek ölmez.
     */
    private void musicLoop() {
        android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO);
        final MusicEngine engine = new MusicEngine();
        final short[][][] cache = new short[MusicEngine.SONG_COUNT][][];
        final int[] loading = {-1};   // yalnız cache kilidi altında
        final short[] buf = new short[1024];
        int off = buf.length;         // tampondan yazılan kısım (dolu = yeni parça üret)
        int playing = -1;
        long lastProgress = 0;
        AudioTrack track = null;
        try {
            while (!released) {
                boolean paused = false;
                synchronized (musicLock) {
                    if (!musicOn && !released) {
                        if (track != null) track.pause();
                        while (!musicOn && !released) musicLock.wait();
                        paused = true;
                    }
                }
                if (released) break;
                long now = android.os.SystemClock.elapsedRealtime();
                if (paused) lastProgress = now;
                int want = wantedSong;
                if (want != playing) {
                    short[][] ready;
                    synchronized (cache) { ready = cache[want]; }
                    if (ready != null) {
                        engine.setSong(ready);
                        playing = want;
                        Log.i(TAG, "sarki=" + want);
                    } else {
                        compose(cache, loading, want);
                    }
                } else {
                    compose(cache, loading, MusicEngine.HUNT); // av müziği gecikmesin: boşta önceden hazırlanır
                }
                try {
                    if (track == null) {
                        track = openTrack();
                        track.play();
                        lastProgress = now;
                    } else if (track.getPlayState() != AudioTrack.PLAYSTATE_PLAYING) {
                        track.play();
                    }
                    if (off >= buf.length) {
                        engine.setIntensity(intensity);
                        engine.render(buf, buf.length);
                        off = 0;
                    }
                    int n = track.write(buf, off, buf.length - off, AudioTrack.WRITE_NON_BLOCKING);
                    if (n < 0) throw new IllegalStateException("yazma hatası " + n);
                    if (n > 0) {
                        off += n;
                        lastProgress = now;
                    } else if (now - lastProgress > STALL_MS) {
                        throw new IllegalStateException("ses çıkışı takıldı");
                    } else {
                        Thread.sleep(8);
                    }
                } catch (RuntimeException e) {
                    Log.w(TAG, "Ses çıkışı yeniden açılıyor: " + e);
                    if (track != null) { track.release(); track = null; }
                    Thread.sleep(700);
                }
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } finally {
            if (track != null) track.release();
        }
    }

    /** Şarkıyı ayrı iş parçacığında besteler (~yarım sn): çalan müzik kesilmez. Aynı anda tek beste. */
    private void compose(short[][][] cache, int[] loading, int song) {
        synchronized (cache) {
            if (cache[song] != null || loading[0] >= 0) return;
            loading[0] = song;
        }
        Thread t = new Thread(() -> {
            short[][] st;
            try {
                st = MusicEngine.stems(song);
            } catch (RuntimeException | OutOfMemoryError e) {
                Log.e(TAG, "Şarkı üretilemedi: " + song, e);
                st = new short[MusicEngine.LAYERS][MusicEngine.RATE]; // sessiz: sonsuz yeniden deneme olmasın
            }
            synchronized (cache) {
                evict(cache, song, wantedSong); // menü ve av hep kalır; harita şarkılarından en çok üçü tutulur
                cache[song] = st;
                loading[0] = -1;
            }
        }, "beste");
        t.setPriority(Thread.MIN_PRIORITY);
        t.start();
    }

    private static void evict(short[][][] cache, int keepA, int keepB) {
        int map = 0;
        for (int i = MusicEngine.NEON; i <= MusicEngine.ABYSS; i++) if (cache[i] != null) map++;
        for (int i = MusicEngine.NEON; i <= MusicEngine.ABYSS && map >= 3; i++) {
            if (cache[i] != null && i != keepA && i != keepB) { cache[i] = null; map--; }
        }
    }

    public void release() {
        released = true;
        synchronized (musicLock) { musicLock.notifyAll(); }
        if (pool != null) { pool.release(); pool = null; }
    }
}
