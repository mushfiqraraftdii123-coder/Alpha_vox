#!/data/data/com.termux/files/usr/bin/bash
set -e
D="$HOME/AlphaVox"
mkdir -p "$D"
cd "$D"
mkdir -p "$(dirname 'settings.gradle.kts')"
cat > 'settings.gradle.kts' <<'ALPHAVOX_EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = "AlphaVox"
include(":app")
ALPHAVOX_EOF
mkdir -p "$(dirname 'build.gradle.kts')"
cat > 'build.gradle.kts' <<'ALPHAVOX_EOF'
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
ALPHAVOX_EOF
mkdir -p "$(dirname 'gradle.properties')"
cat > 'gradle.properties' <<'ALPHAVOX_EOF'
org.gradle.jvmargs=-Xmx3g
android.useAndroidX=true
kotlin.code.style=official
ALPHAVOX_EOF
mkdir -p "$(dirname '.gitignore')"
cat > '.gitignore' <<'ALPHAVOX_EOF'
build/
.gradle/
local.properties
*.jks
*.keystore
ALPHAVOX_EOF
mkdir -p "$(dirname '.github/workflows/build.yml')"
cat > '.github/workflows/build.yml' <<'ALPHAVOX_EOF'
name: Build APK
on: [push, workflow_dispatch]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: 17 }
      - uses: gradle/actions/setup-gradle@v4
        with: { gradle-version: 8.9 }
      - run: gradle assembleDebug --no-daemon
      - uses: actions/upload-artifact@v4
        with:
          name: AlphaVox-debug-apk
          path: app/build/outputs/apk/debug/*.apk
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/build.gradle.kts')"
cat > 'app/build.gradle.kts' <<'ALPHAVOX_EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.alphavox.player"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.alphavox.player"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
    buildTypes { release { isMinifyEnabled = false } }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    buildFeatures { compose = true }
    composeOptions { kotlinCompilerExtensionVersion = "1.5.14" }
}
dependencies {
    implementation(platform("androidx.compose:compose-bom:2024.09.03"))
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.activity:activity-compose:1.9.2")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.6")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
    implementation("androidx.media3:media3-exoplayer:1.4.1")
    implementation("androidx.media3:media3-session:1.4.1")
}
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/AndroidManifest.xml')"
cat > 'app/src/main/AndroidManifest.xml' <<'ALPHAVOX_EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <application
        android:label="Alpha Vox"
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:theme="@style/Theme.AlphaVox"
        android:allowBackup="true">
        <activity android:name=".MainActivity" android:exported="true"
            android:launchMode="singleTask">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <service android:name=".PlaybackService" android:exported="true"
            android:foregroundServiceType="mediaPlayback">
            <intent-filter>
                <action android:name="androidx.media3.session.MediaSessionService" />
            </intent-filter>
        </service>
    </application>
</manifest>
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/res/values/themes.xml')"
cat > 'app/src/main/res/values/themes.xml' <<'ALPHAVOX_EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.AlphaVox" parent="android:Theme.Material.NoActionBar">
        <item name="android:windowBackground">#FF0B0B14</item>
        <item name="android:statusBarColor">@android:color/transparent</item>
        <item name="android:navigationBarColor">@android:color/transparent</item>
    </style>
</resources>
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/res/drawable/ic_launcher_background.xml')"
cat > 'app/src/main/res/drawable/ic_launcher_background.xml' <<'ALPHAVOX_EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:pathData="M0,0h108v108h-108z">
        <aapt:attr name="android:fillColor">
            <gradient android:startX="0" android:startY="0" android:endX="108" android:endY="108" android:type="linear">
                <item android:offset="0" android:color="#FF12062E" />
                <item android:offset="0.55" android:color="#FF5B21B6" />
                <item android:offset="1" android:color="#FF06B6D4" />
            </gradient>
        </aapt:attr>
    </path>
</vector>
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/res/drawable/ic_launcher_foreground.xml')"
cat > 'app/src/main/res/drawable/ic_launcher_foreground.xml' <<'ALPHAVOX_EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:pathData="M30,46 L30,62" android:strokeColor="#FFFFFFFF" android:strokeWidth="5.5" android:strokeLineCap="round" />
    <path android:pathData="M38,40 L38,68" android:strokeColor="#FFFFFFFF" android:strokeWidth="5.5" android:strokeLineCap="round" />
    <path android:pathData="M46,34 L46,74" android:strokeColor="#FFFFFFFF" android:strokeWidth="5.5" android:strokeLineCap="round" />
    <path android:pathData="M54,28 L54,80" android:strokeColor="#FF67E8F9" android:strokeWidth="5.5" android:strokeLineCap="round" />
    <path android:pathData="M62,34 L62,74" android:strokeColor="#FFFFFFFF" android:strokeWidth="5.5" android:strokeLineCap="round" />
    <path android:pathData="M70,40 L70,68" android:strokeColor="#FFFFFFFF" android:strokeWidth="5.5" android:strokeLineCap="round" />
    <path android:pathData="M78,46 L78,62" android:strokeColor="#FFFFFFFF" android:strokeWidth="5.5" android:strokeLineCap="round" />
</vector>
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')"
cat > 'app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml' <<'ALPHAVOX_EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml')"
cat > 'app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml' <<'ALPHAVOX_EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/java/com/alphavox/player/Service.kt')"
cat > 'app/src/main/java/com/alphavox/player/Service.kt' <<'ALPHAVOX_EOF'
package com.alphavox.player

import android.media.audiofx.BassBoost
import android.media.audiofx.Equalizer
import android.media.audiofx.LoudnessEnhancer
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.session.MediaSession
import androidx.media3.session.MediaSessionService

object Fx {
    var eq: Equalizer? = null
    var bb: BassBoost? = null
    var le: LoudnessEnhancer? = null
    val levels = mutableMapOf<Int, Short>()
    var bass = 0
    var loud = 0

    fun attach(id: Int) {
        if (id == 0) return
        release()
        try {
            eq = Equalizer(0, id).apply { enabled = true }
            bb = BassBoost(0, id).apply { enabled = true }
            le = LoudnessEnhancer(id).apply { enabled = true }
        } catch (e: Exception) { }
        apply()
    }

    fun apply() {
        try {
            eq?.let { e -> levels.forEach { (b, l) -> if (b < e.numberOfBands) e.setBandLevel(b.toShort(), l) } }
            bb?.setStrength(bass.toShort())
            le?.setTargetGain(loud)
        } catch (e: Exception) { }
    }

    fun release() {
        try { eq?.release(); bb?.release(); le?.release() } catch (e: Exception) { }
        eq = null; bb = null; le = null
    }
}

class PlaybackService : MediaSessionService() {
    private var session: MediaSession? = null

    override fun onCreate() {
        super.onCreate()
        val attrs = AudioAttributes.Builder()
            .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC).setUsage(C.USAGE_MEDIA).build()
        val p = ExoPlayer.Builder(this)
            .setAudioAttributes(attrs, true)
            .setHandleAudioBecomingNoisy(true)
            .build()
        p.addListener(object : Player.Listener {
            override fun onAudioSessionIdChanged(audioSessionId: Int) { Fx.attach(audioSessionId) }
        })
        Fx.attach(p.audioSessionId)
        session = MediaSession.Builder(this, p).build()
    }

    override fun onGetSession(controllerInfo: MediaSession.ControllerInfo): MediaSession? = session

    override fun onDestroy() {
        session?.run { player.release(); release() }
        session = null
        Fx.release()
        super.onDestroy()
    }
}
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/java/com/alphavox/player/Data.kt')"
cat > 'app/src/main/java/com/alphavox/player/Data.kt' <<'ALPHAVOX_EOF'
package com.alphavox.player

import android.content.ContentUris
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadataRetriever
import android.os.Build
import android.provider.MediaStore
import android.util.LruCache
import android.util.Size
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.File

data class Song(
    val id: Long, val title: String, val artist: String, val album: String,
    val albumId: Long, val path: String, val duration: Long, val added: Long
) {
    val uri get() = ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id)
    val folder: String get() = File(path).parentFile?.name ?: "Root"
}

object Library {
    fun scan(ctx: Context): List<Song> {
        val out = mutableListOf<Song>()
        val p = arrayOf(
            MediaStore.Audio.Media._ID, MediaStore.Audio.Media.TITLE, MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM, MediaStore.Audio.Media.ALBUM_ID, MediaStore.Audio.Media.DATA,
            MediaStore.Audio.Media.DURATION, MediaStore.Audio.Media.DATE_ADDED
        )
        val sel = "${MediaStore.Audio.Media.IS_MUSIC} != 0 AND ${MediaStore.Audio.Media.DURATION} > 30000"
        ctx.contentResolver.query(
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, p, sel, null,
            "${MediaStore.Audio.Media.TITLE} COLLATE NOCASE ASC"
        )?.use { c ->
            while (c.moveToNext()) {
                val artist = c.getString(2)?.takeIf { it != "<unknown>" } ?: "unknown"
                out += Song(
                    c.getLong(0), c.getString(1) ?: "Unknown", artist, c.getString(3) ?: "unknown",
                    c.getLong(4), c.getString(5) ?: "", c.getLong(6), c.getLong(7)
                )
            }
        }
        return out
    }
}

object Art {
    private val cache = LruCache<Long, Bitmap>(60)
    suspend fun get(ctx: Context, s: Song): Bitmap? = withContext(Dispatchers.IO) {
        cache.get(s.id)?.let { return@withContext it }
        var bmp: Bitmap? = null
        if (Build.VERSION.SDK_INT >= 29) {
            bmp = try { ctx.contentResolver.loadThumbnail(s.uri, Size(512, 512), null) } catch (e: Exception) { null }
        }
        if (bmp == null) {
            bmp = try {
                val r = MediaMetadataRetriever()
                r.setDataSource(s.path)
                val b = r.embeddedPicture
                r.release()
                b?.let { BitmapFactory.decodeByteArray(it, 0, it.size) }
            } catch (e: Exception) { null }
        }
        bmp?.also { cache.put(s.id, it) }
    }
}

object Lyrics {
    private val re = Regex("\\[(\\d+):(\\d+)(?:[.:](\\d+))?]")
    private fun file(s: Song) = File(s.path.substringBeforeLast('.') + ".lrc")
    fun exists(s: Song) = s.path.isNotEmpty() && file(s).exists()
    fun load(s: Song): List<Pair<Long, String>> {
        val f = file(s)
        if (s.path.isEmpty() || !f.exists()) return emptyList()
        val out = mutableListOf<Pair<Long, String>>()
        try {
            f.readLines().forEach { line ->
                val ms = re.findAll(line).toList()
                val text = re.replace(line, "").trim()
                ms.forEach { m ->
                    val frac = m.groupValues[3]
                    val f3 = if (frac.isEmpty()) 0L else (frac + "00").take(3).toLong()
                    out += (m.groupValues[1].toLong() * 60000 + m.groupValues[2].toLong() * 1000 + f3) to text
                }
            }
        } catch (e: Exception) { }
        return out.sortedBy { it.first }
    }
}

val Walls = listOf(
    listOf(0xFF1B1035, 0xFF3B0A6B), listOf(0xFF021B2B, 0xFF0E7490), listOf(0xFF2B0A1E, 0xFFBE185D),
    listOf(0xFF0B1F12, 0xFF15803D), listOf(0xFF1F1305, 0xFFEA580C), listOf(0xFF050505, 0xFF3F3F46)
)
val WallNames = listOf("Violet Night", "Ocean", "Rose", "Forest", "Ember", "Graphite")
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/java/com/alphavox/player/Vm.kt')"
cat > 'app/src/main/java/com/alphavox/player/Vm.kt' <<'ALPHAVOX_EOF'
package com.alphavox.player

import android.app.Application
import android.content.ComponentName
import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.compose.runtime.*
import androidx.core.content.ContextCompat
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import androidx.media3.common.MediaItem
import androidx.media3.common.MediaMetadata
import androidx.media3.common.Player
import androidx.media3.session.MediaController
import androidx.media3.session.SessionToken
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.time.LocalDate

class PlayerVM(app: Application) : AndroidViewModel(app) {
    private val ctx = app.applicationContext
    val prefs = ctx.getSharedPreferences("alpha", Context.MODE_PRIVATE)
    var allSongs by mutableStateOf<List<Song>>(emptyList()); private set
    var songs by mutableStateOf<List<Song>>(emptyList()); private set
    var loaded by mutableStateOf(false)
    var hidden by mutableStateOf(prefs.getStringSet("hidden", emptySet())!!.toSet())
    var favs by mutableStateOf(prefs.getStringSet("favs", emptySet())!!.toSet())
    val playlists = mutableStateMapOf<String, List<Long>>()
    var current by mutableStateOf<Song?>(null)
    var playing by mutableStateOf(false)
    var shuffle by mutableStateOf(false)
    var repeat by mutableIntStateOf(Player.REPEAT_MODE_OFF)
    var speed by mutableFloatStateOf(1f)
    var sleepEnd by mutableLongStateOf(0L)
    var wallMode by mutableStateOf(prefs.getString("wall", "g:0")!!)
    var dim by mutableFloatStateOf(prefs.getFloat("dim", 0.45f))
    var wallVersion by mutableIntStateOf(0)
    var controller: MediaController? = null
    private var byId = emptyMap<Long, Song>()
    private val handler = Handler(Looper.getMainLooper())
    private var sleepTask: Runnable? = null

    private val listener = object : Player.Listener {
        override fun onIsPlayingChanged(isPlaying: Boolean) { playing = isPlaying }
        override fun onShuffleModeEnabledChanged(e: Boolean) { shuffle = e }
        override fun onRepeatModeChanged(m: Int) { repeat = m }
        override fun onMediaItemTransition(m: MediaItem?, reason: Int) {
            val s = m?.mediaId?.toLongOrNull()?.let { byId[it] }
            current = s
            if (s != null) bump(s)
        }
    }

    init {
        prefs.getStringSet("pls", emptySet())!!.forEach { n ->
            playlists[n] = prefs.getString("pl_$n", "")!!.split(",").mapNotNull { it.toLongOrNull() }
        }
        prefs.getString("fx", "")!!.split(",").forEach {
            val p = it.split(":")
            if (p.size == 2) Fx.levels[p[0].toInt()] = p[1].toShort()
        }
        Fx.bass = prefs.getInt("fx_bass", 0)
        Fx.loud = prefs.getInt("fx_loud", 0)
        val token = SessionToken(ctx, ComponentName(ctx, PlaybackService::class.java))
        val f = MediaController.Builder(ctx, token).buildAsync()
        f.addListener({
            val c = f.get()
            controller = c
            c.addListener(listener)
            playing = c.isPlaying; shuffle = c.shuffleModeEnabled; repeat = c.repeatMode
            current = c.currentMediaItem?.mediaId?.toLongOrNull()?.let { byId[it] }
        }, ContextCompat.getMainExecutor(ctx))
        viewModelScope.launch {
            while (true) {
                delay(1000)
                if (controller?.isPlaying == true) addLong("t_" + LocalDate.now(), 1)
            }
        }
    }

    fun scan() {
        viewModelScope.launch {
            val list = withContext(Dispatchers.IO) { Library.scan(ctx) }
            allSongs = list
            byId = list.associateBy { it.id }
            refreshVisible()
            loaded = true
            current = controller?.currentMediaItem?.mediaId?.toLongOrNull()?.let { byId[it] }
        }
    }

    private fun refreshVisible() { songs = allSongs.filter { it.id.toString() !in hidden } }

    fun toggleHidden(s: Song) {
        val id = s.id.toString()
        hidden = if (id in hidden) hidden - id else hidden + id
        prefs.edit().putStringSet("hidden", hidden).apply()
        refreshVisible()
    }

    fun toggleFav(s: Song) {
        val id = s.id.toString()
        favs = if (id in favs) favs - id else favs + id
        prefs.edit().putStringSet("favs", favs).apply()
    }

    fun favSongs() = songs.filter { it.id.toString() in favs }

    fun item(s: Song) = MediaItem.Builder()
        .setMediaId(s.id.toString()).setUri(s.uri)
        .setMediaMetadata(
            MediaMetadata.Builder().setTitle(s.title).setArtist(s.artist).setAlbumTitle(s.album)
                .setArtworkUri(Uri.parse("content://media/external/audio/albumart/${s.albumId}")).build()
        ).build()

    fun play(list: List<Song>, index: Int) {
        val c = controller ?: return
        if (list.isEmpty()) return
        c.setMediaItems(list.map { item(it) }, index, 0)
        c.prepare(); c.play()
    }

    fun playNext(s: Song) {
        val c = controller ?: return
        if (c.mediaItemCount == 0) play(listOf(s), 0) else c.addMediaItem(c.currentMediaItemIndex + 1, item(s))
    }

    fun enqueue(s: Song) {
        val c = controller ?: return
        if (c.mediaItemCount == 0) play(listOf(s), 0) else c.addMediaItem(item(s))
    }

    fun toggle() { controller?.let { if (it.isPlaying) it.pause() else it.play() } }
    fun next() { controller?.seekToNext() }
    fun prev() { controller?.let { if (it.currentPosition > 3000) it.seekTo(0) else it.seekToPrevious() } }
    fun toggleShuffle() { controller?.let { it.shuffleModeEnabled = !it.shuffleModeEnabled } }
    fun cycleRepeat() {
        controller?.let {
            it.repeatMode = when (it.repeatMode) {
                Player.REPEAT_MODE_OFF -> Player.REPEAT_MODE_ALL
                Player.REPEAT_MODE_ALL -> Player.REPEAT_MODE_ONE
                else -> Player.REPEAT_MODE_OFF
            }
        }
    }
    fun setSpeed(v: Float) { speed = v; controller?.setPlaybackSpeed(v) }

    fun startSleep(min: Int) {
        sleepTask?.let { handler.removeCallbacks(it) }
        if (min <= 0) { sleepEnd = 0; return }
        sleepEnd = System.currentTimeMillis() + min * 60000L
        val t = Runnable { controller?.pause(); sleepEnd = 0 }
        sleepTask = t
        handler.postDelayed(t, min * 60000L)
    }

    fun createPlaylist(name: String) {
        if (name.isBlank() || playlists.containsKey(name)) return
        playlists[name] = emptyList(); savePl(name)
    }
    fun addToPlaylist(name: String, s: Song) {
        val l = playlists[name] ?: emptyList()
        if (s.id !in l) { playlists[name] = l + s.id; savePl(name) }
    }
    fun deletePlaylist(name: String) {
        playlists.remove(name)
        prefs.edit().putStringSet("pls", playlists.keys.toSet()).remove("pl_$name").apply()
    }
    private fun savePl(name: String) {
        prefs.edit().putStringSet("pls", playlists.keys.toSet())
            .putString("pl_$name", (playlists[name] ?: emptyList()).joinToString(",")).apply()
    }
    fun playlistSongs(name: String) = (playlists[name] ?: emptyList()).mapNotNull { byId[it] }

    fun saveFx() {
        Fx.apply()
        prefs.edit().putString("fx", Fx.levels.entries.joinToString(",") { "${it.key}:${it.value}" })
            .putInt("fx_bass", Fx.bass).putInt("fx_loud", Fx.loud).apply()
    }

    fun setGradient(i: Int) { wallMode = "g:$i"; prefs.edit().putString("wall", wallMode).apply() }
    fun saveDim() { prefs.edit().putFloat("dim", dim).apply() }
    fun setWallpaperFromUri(uri: Uri) {
        viewModelScope.launch {
            withContext(Dispatchers.IO) {
                ctx.contentResolver.openInputStream(uri)?.use { i ->
                    File(ctx.filesDir, "wall.img").outputStream().use { o -> i.copyTo(o) }
                }
            }
            wallMode = "file"; wallVersion++
            prefs.edit().putString("wall", wallMode).apply()
        }
    }
    fun wallFile() = File(ctx.filesDir, "wall.img")

    private fun addLong(k: String, d: Long) { prefs.edit().putLong(k, prefs.getLong(k, 0) + d).apply() }
    private fun addInt(k: String) { prefs.edit().putInt(k, prefs.getInt(k, 0) + 1).apply() }
    private fun bump(s: Song) { addInt("pc_${s.id}"); addInt("ar_${s.artist}"); addInt("c_" + LocalDate.now()) }

    fun secondsIn(days: Int): Long =
        (0 until days).sumOf { prefs.getLong("t_" + LocalDate.now().minusDays(it.toLong()), 0L) }
    fun playsIn(days: Int): Int =
        (0 until days).sumOf { prefs.getInt("c_" + LocalDate.now().minusDays(it.toLong()), 0) }
    fun topArtist(): String? = prefs.all.filterKeys { it.startsWith("ar_") }
        .maxByOrNull { (it.value as? Int) ?: 0 }?.key?.removePrefix("ar_")
    fun topSongs(n: Int): List<Song> = prefs.all.filterKeys { it.startsWith("pc_") }.mapNotNull { (k, v) ->
        byId[k.removePrefix("pc_").toLongOrNull()]?.let { it to ((v as? Int) ?: 0) }
    }.sortedByDescending { it.second }.take(n).map { it.first }
}
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/java/com/alphavox/player/Main.kt')"
cat > 'app/src/main/java/com/alphavox/player/Main.kt' <<'ALPHAVOX_EOF'
package com.alphavox.player

import android.Manifest
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.lifecycle.viewmodel.compose.viewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

val Violet = Color(0xFF8B5CF6)
val Cyan = Color(0xFF22D3EE)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            MaterialTheme(colorScheme = darkColorScheme(primary = Violet, secondary = Cyan, surface = Color(0xFF14141F))) {
                val vm: PlayerVM = viewModel()
                Root(vm)
            }
        }
    }
}

@Composable
fun Root(vm: PlayerVM) {
    val ctx = LocalContext.current
    val perm = if (Build.VERSION.SDK_INT >= 33) Manifest.permission.READ_MEDIA_AUDIO
    else Manifest.permission.READ_EXTERNAL_STORAGE
    var granted by remember {
        mutableStateOf(ContextCompat.checkSelfPermission(ctx, perm) == PackageManager.PERMISSION_GRANTED)
    }
    val launcher = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { r ->
        granted = r[perm] == true
        if (granted) vm.scan()
    }
    val ask = {
        launcher.launch(
            if (Build.VERSION.SDK_INT >= 33) arrayOf(perm, Manifest.permission.POST_NOTIFICATIONS) else arrayOf(perm)
        )
    }
    LaunchedEffect(Unit) { if (granted) vm.scan() else ask() }

    var screen by remember { mutableStateOf("home") }
    var showNow by remember { mutableStateOf(false) }
    BackHandler(showNow) { showNow = false }
    BackHandler(!showNow && screen != "home") { screen = if (screen in listOf("eq", "style", "hide", "settings", "records")) "me" else "home" }

    Box(Modifier.fillMaxSize()) {
        WallpaperBg(vm)
        if (!granted) {
            Column(Modifier.fillMaxSize().systemBarsPadding().padding(32.dp),
                verticalArrangement = Arrangement.Center, horizontalAlignment = Alignment.CenterHorizontally) {
                Text("Alpha Vox needs access to your music files to build your library.", color = Color.White)
                Spacer(Modifier.height(16.dp))
                Button({ ask() }) { Text("Allow access") }
            }
        } else when (screen) {
            "home" -> Home(vm, { screen = it }) { showNow = true }
            "me" -> MeScreen(vm, { screen = it }) { screen = "home" }
            "records" -> Records(vm) { screen = "me" }
            "eq" -> EqScreen(vm) { screen = "me" }
            "style" -> StyleScreen(vm) { screen = "me" }
            "hide" -> HideScreen(vm) { screen = "me" }
            "settings" -> SettingsScreen(vm) { screen = "me" }
        }
        if (showNow && vm.current != null) NowPlaying(vm, { screen = "eq"; showNow = false }) { showNow = false }
    }
}

@Composable
fun WallpaperBg(vm: PlayerVM) {
    Box(Modifier.fillMaxSize().background(Color(0xFF0B0B14))) {
        if (vm.wallMode == "file") {
            val bmp by produceState<Bitmap?>(null, vm.wallVersion) {
                value = withContext(Dispatchers.IO) {
                    try {
                        val f = vm.wallFile().path
                        val o = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                        BitmapFactory.decodeFile(f, o)
                        var s = 1
                        while (o.outWidth / s > 1600) s *= 2
                        BitmapFactory.decodeFile(f, BitmapFactory.Options().apply { inSampleSize = s })
                    } catch (e: Exception) { null }
                }
            }
            val b = bmp
            if (b != null) Image(b.asImageBitmap(), null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
        } else {
            val i = vm.wallMode.removePrefix("g:").toIntOrNull() ?: 0
            Box(Modifier.fillMaxSize().background(Brush.verticalGradient(Walls[i % Walls.size].map { Color(it) })))
        }
        Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = vm.dim)))
    }
}
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/java/com/alphavox/player/Ui.kt')"
cat > 'app/src/main/java/com/alphavox/player/Ui.kt' <<'ALPHAVOX_EOF'
package com.alphavox.player

import android.content.Intent
import android.graphics.Bitmap
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun Cover(s: Song?, modifier: Modifier) {
    val ctx = LocalContext.current
    val bmp by produceState<Bitmap?>(null, s?.id) { value = if (s == null) null else Art.get(ctx, s) }
    val b = bmp
    val shape = RoundedCornerShape(10.dp)
    if (b != null) Image(b.asImageBitmap(), null, modifier.clip(shape), contentScale = ContentScale.Crop)
    else Box(modifier.clip(shape).background(Brush.linearGradient(listOf(Violet, Cyan))), contentAlignment = Alignment.Center) {
        Icon(Icons.Default.MusicNote, null, tint = Color.White)
    }
}

@Composable
fun TopBar(title: String, onBack: () -> Unit) {
    Row(Modifier.fillMaxWidth().padding(8.dp), verticalAlignment = Alignment.CenterVertically) {
        IconButton(onBack) { Icon(Icons.Default.ArrowBack, null, tint = Color.White) }
        Text(title, color = Color.White, fontSize = 22.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun Home(vm: PlayerVM, go: (String) -> Unit, openNow: () -> Unit) {
    var tab by remember { mutableIntStateOf(1) }
    var query by remember { mutableStateOf("") }
    var searching by remember { mutableStateOf(false) }
    val tabs = listOf("For you", "Songs", "Playlists", "Albums", "Artists", "Folders")
    Column(Modifier.fillMaxSize().systemBarsPadding()) {
        Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
            Text("Alpha Vox", fontSize = 26.sp, fontWeight = FontWeight.Bold, color = Color.White, modifier = Modifier.weight(1f))
            IconButton({ searching = !searching; query = "" }) { Icon(Icons.Default.Search, null, tint = Color.White) }
            IconButton({ go("me") }) { Icon(Icons.Default.AccountCircle, null, tint = Color.White) }
        }
        if (searching) OutlinedTextField(
            query, { query = it }, singleLine = true,
            placeholder = { Text("Search songs, artists, albums") },
            colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White),
            modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp)
        )
        ScrollableTabRow(tab, containerColor = Color.Transparent, edgePadding = 8.dp, indicator = {}, divider = {}) {
            tabs.forEachIndexed { i, t ->
                Tab(tab == i, { tab = i }) {
                    Text(t, Modifier.padding(12.dp), fontWeight = FontWeight.Bold, fontSize = 17.sp,
                        color = if (tab == i) Color(0xFFFB923C) else Color(0xFFB0B0C0))
                }
            }
        }
        Box(Modifier.weight(1f)) {
            if (query.isNotBlank()) {
                val q = query.trim().lowercase()
                SongList(vm.songs.filter { q in it.title.lowercase() || q in it.artist.lowercase() || q in it.album.lowercase() }, vm)
            } else when (tab) {
                0 -> ForYou(vm)
                1 -> SongList(vm.songs, vm, header = true)
                2 -> PlaylistsTab(vm)
                3 -> Groups(vm.songs.groupBy { it.album }.toList(), vm)
                4 -> Groups(vm.songs.groupBy { it.artist }.toList(), vm)
                else -> Groups(vm.songs.groupBy { it.folder }.toList(), vm)
            }
        }
        MiniPlayer(vm, openNow)
    }
}

@Composable
fun SongList(list: List<Song>, vm: PlayerVM, header: Boolean = false) {
    if (vm.loaded && list.isEmpty()) {
        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { Text("No songs found", color = Color.LightGray) }
        return
    }
    LazyColumn(Modifier.fillMaxSize()) {
        if (header) item {
            Row(Modifier.fillMaxWidth().padding(horizontal = 12.dp), verticalAlignment = Alignment.CenterVertically) {
                IconButton({ vm.play(list, 0) }) { Icon(Icons.Default.PlayCircle, null, tint = Color.White, modifier = Modifier.size(36.dp)) }
                IconButton({ vm.play(list.shuffled(), 0) }) { Icon(Icons.Default.Shuffle, null, tint = Color.White) }
                Spacer(Modifier.weight(1f))
                Text("${list.size} Songs", color = Color(0xFFB0B0C0))
            }
        }
        itemsIndexed(list, key = { _, s -> s.id }) { i, s -> SongRow(s, vm) { vm.play(list, i) } }
        item { Spacer(Modifier.height(16.dp)) }
    }
}

@Composable
fun SongRow(s: Song, vm: PlayerVM, onClick: () -> Unit) {
    val ctx = LocalContext.current
    var menu by remember { mutableStateOf(false) }
    var pick by remember { mutableStateOf(false) }
    val hasLrc = remember(s.id) { Lyrics.exists(s) }
    val active = vm.current?.id == s.id
    Row(Modifier.fillMaxWidth().clickable { onClick() }.padding(horizontal = 16.dp, vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically) {
        Cover(s, Modifier.size(56.dp))
        Spacer(Modifier.width(14.dp))
        Column(Modifier.weight(1f)) {
            Text(s.title, color = if (active) Color(0xFFFB923C) else Color.White, fontSize = 17.sp,
                maxLines = 1, overflow = TextOverflow.Ellipsis)
            Row(verticalAlignment = Alignment.CenterVertically) {
                if (hasLrc) Text("Lyric", color = Color(0xFFFB923C), fontSize = 11.sp,
                    modifier = Modifier.border(1.dp, Color(0xFFFB923C), RoundedCornerShape(4.dp)).padding(horizontal = 4.dp))
                if (hasLrc) Spacer(Modifier.width(6.dp))
                Text(s.artist, color = Color(0xFFB0B0C0), fontSize = 13.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }
        Box {
            IconButton({ menu = true }) { Icon(Icons.Default.MoreVert, null, tint = Color.White) }
            DropdownMenu(menu, { menu = false }) {
                DropdownMenuItem({ Text("Play next") }, { vm.playNext(s); menu = false })
                DropdownMenuItem({ Text("Add to queue") }, { vm.enqueue(s); menu = false })
                DropdownMenuItem({ Text("Add to playlist") }, { pick = true; menu = false })
                DropdownMenuItem({ Text(if (s.id.toString() in vm.favs) "Remove favourite" else "Add favourite") }, { vm.toggleFav(s); menu = false })
                DropdownMenuItem({ Text("Share") }, {
                    menu = false
                    val i = Intent(Intent.ACTION_SEND).apply {
                        type = "audio/*"; putExtra(Intent.EXTRA_STREAM, s.uri); addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    ctx.startActivity(Intent.createChooser(i, "Share"))
                })
                DropdownMenuItem({ Text("Hide") }, { vm.toggleHidden(s); menu = false })
            }
        }
    }
    if (pick) PlaylistPicker(vm, s) { pick = false }
}

@Composable
fun PlaylistPicker(vm: PlayerVM, s: Song, close: () -> Unit) {
    var name by remember { mutableStateOf("") }
    AlertDialog(onDismissRequest = close, confirmButton = { TextButton(close) { Text("Done") } },
        title = { Text("Add to playlist") },
        text = {
            Column {
                vm.playlists.keys.sorted().forEach { n ->
                    TextButton({ vm.addToPlaylist(n, s); close() }) { Text(n) }
                }
                OutlinedTextField(name, { name = it }, label = { Text("New playlist") }, singleLine = true)
                TextButton({ if (name.isNotBlank()) { vm.createPlaylist(name.trim()); vm.addToPlaylist(name.trim(), s); close() } }) { Text("Create and add") }
            }
        })
}

@Composable
fun ForYou(vm: PlayerVM) {
    val top = remember(vm.current, vm.songs) { vm.topSongs(10) }
    val recent = remember(vm.songs) { vm.songs.sortedByDescending { it.added }.take(15) }
    LazyColumn(Modifier.fillMaxSize()) {
        item {
            Button({ vm.play(vm.songs.shuffled().take(30), 0) }, Modifier.padding(16.dp).fillMaxWidth()) {
                Icon(Icons.Default.Shuffle, null); Spacer(Modifier.width(8.dp)); Text("Daily Mix - play 30 random songs")
            }
        }
        if (top.isNotEmpty()) {
            item { Text("Most played", color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(16.dp, 8.dp)) }
            itemsIndexed(top, key = { _, s -> "t" + s.id }) { i, s -> SongRow(s, vm) { vm.play(top, i) } }
        }
        item { Text("Recently added", color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(16.dp, 8.dp)) }
        itemsIndexed(recent, key = { _, s -> "r" + s.id }) { i, s -> SongRow(s, vm) { vm.play(recent, i) } }
    }
}

@Composable
fun PlaylistsTab(vm: PlayerVM) {
    var dlg by remember { mutableStateOf(false) }
    var name by remember { mutableStateOf("") }
    val groups = listOf("Favourites" to vm.favSongs()) + vm.playlists.keys.sorted().map { it to vm.playlistSongs(it) }
    Column {
        TextButton({ dlg = true }, Modifier.padding(horizontal = 8.dp)) { Icon(Icons.Default.Add, null); Text(" New playlist") }
        Box(Modifier.weight(1f)) { Groups(groups, vm) { vm.deletePlaylist(it) } }
    }
    if (dlg) AlertDialog(onDismissRequest = { dlg = false },
        confirmButton = { TextButton({ vm.createPlaylist(name.trim()); name = ""; dlg = false }) { Text("Create") } },
        title = { Text("New playlist") },
        text = { OutlinedTextField(name, { name = it }, singleLine = true, label = { Text("Name") }) })
}

@Composable
fun Groups(groups: List<Pair<String, List<Song>>>, vm: PlayerVM, onDelete: ((String) -> Unit)? = null) {
    var open by remember { mutableStateOf<String?>(null) }
    val g = groups.firstOrNull { it.first == open }
    if (g == null) {
        LazyColumn(Modifier.fillMaxSize()) {
            items(groups, key = { it.first }) { (n, l) ->
                Row(Modifier.fillMaxWidth().clickable { open = n }.padding(16.dp, 8.dp), verticalAlignment = Alignment.CenterVertically) {
                    val c = Color.hsv(((n.hashCode() and 0xFFFF) % 360).toFloat(), 0.55f, 0.85f)
                    Box(Modifier.size(56.dp).clip(CircleShape).background(c.copy(alpha = 0.3f)), contentAlignment = Alignment.Center) {
                        Text(n.firstOrNull()?.uppercase() ?: "?", color = c, fontSize = 24.sp)
                    }
                    Spacer(Modifier.width(14.dp))
                    Column {
                        Text(n, color = Color.White, fontSize = 17.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        Text("${l.size} Songs", color = Color(0xFFB0B0C0), fontSize = 13.sp)
                    }
                }
            }
        }
    } else {
        BackHandler { open = null }
        Column {
            Row(verticalAlignment = Alignment.CenterVertically) {
                IconButton({ open = null }) { Icon(Icons.Default.ArrowBack, null, tint = Color.White) }
                Text(g.first, color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f), maxLines = 1)
                if (onDelete != null && g.first != "Favourites") IconButton({ onDelete(g.first); open = null }) { Icon(Icons.Default.Delete, null, tint = Color.White) }
            }
            Box(Modifier.weight(1f)) { SongList(g.second, vm, header = true) }
        }
    }
}

@Composable
fun MiniPlayer(vm: PlayerVM, openNow: () -> Unit) {
    val s = vm.current ?: return
    Row(Modifier.fillMaxWidth().padding(12.dp, 6.dp).clip(RoundedCornerShape(32.dp))
        .background(Color(0xE6141420)).clickable { openNow() }.padding(8.dp),
        verticalAlignment = Alignment.CenterVertically) {
        Cover(s, Modifier.size(46.dp).clip(CircleShape))
        Spacer(Modifier.width(12.dp))
        Text(s.title, color = Color.White, modifier = Modifier.weight(1f), maxLines = 1, overflow = TextOverflow.Ellipsis)
        IconButton({ vm.toggle() }) {
            Icon(if (vm.playing) Icons.Default.Pause else Icons.Default.PlayArrow, null, tint = Color.White, modifier = Modifier.size(32.dp))
        }
        IconButton({ vm.next() }) { Icon(Icons.Default.SkipNext, null, tint = Color.White) }
    }
}
ALPHAVOX_EOF
mkdir -p "$(dirname 'app/src/main/java/com/alphavox/player/Screens.kt')"
cat > 'app/src/main/java/com/alphavox/player/Screens.kt' <<'ALPHAVOX_EOF'
package com.alphavox.player

import android.content.Intent
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.*
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.media3.common.Player
import kotlinx.coroutines.delay
import kotlin.math.PI
import kotlin.math.sin

const val SUPPORT_EMAIL = "support@example.com"

fun fmtTime(ms: Long): String { val s = ms / 1000; return "%d:%02d".format(s / 60, s % 60) }

@Composable
fun NowPlaying(vm: PlayerVM, openEq: () -> Unit, close: () -> Unit) {
    val s = vm.current ?: return
    val c = vm.controller
    var pos by remember { mutableLongStateOf(0L) }
    var drag by remember { mutableStateOf<Float?>(null) }
    var queue by remember { mutableStateOf(false) }
    var sMenu by remember { mutableStateOf(false) }
    var tMenu by remember { mutableStateOf(false) }
    LaunchedEffect(s.id) {
        while (true) { if (drag == null) pos = vm.controller?.currentPosition ?: 0L; delay(250) }
    }
    val dur = (c?.duration ?: 0L).let { if (it <= 0) s.duration.coerceAtLeast(1) else it }
    val lines = remember(s.id) { Lyrics.load(s) }
    val idx = lines.indexOfLast { it.first <= pos }
    val phase by rememberInfiniteTransition(label = "v").animateFloat(
        0f, (2 * PI).toFloat(), infiniteRepeatable(tween(1800, easing = LinearEasing)), label = "p")

    Box(Modifier.fillMaxSize().background(Color(0xFF07070D))) {
        Cover(s, Modifier.fillMaxSize().blur(50.dp).alpha(0.45f))
        Column(Modifier.fillMaxSize().systemBarsPadding().padding(horizontal = 24.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                IconButton(close) { Icon(Icons.Default.KeyboardArrowDown, null, tint = Color.White, modifier = Modifier.size(32.dp)) }
                Spacer(Modifier.weight(1f))
                IconButton({ vm.toggleFav(s) }) {
                    Icon(if (s.id.toString() in vm.favs) Icons.Default.Favorite else Icons.Default.FavoriteBorder, null, tint = Color(0xFFF472B6))
                }
            }
            Cover(s, Modifier.fillMaxWidth().aspectRatio(1f))
            Spacer(Modifier.height(16.dp))
            Text(s.title, color = Color.White, fontSize = 22.sp, fontWeight = FontWeight.Bold, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(s.artist, color = Color(0xFFB0B0C0), fontSize = 15.sp, maxLines = 1)
            Spacer(Modifier.height(12.dp))
            Column(Modifier.fillMaxWidth().height(90.dp), verticalArrangement = Arrangement.Center) {
                if (lines.isEmpty()) Text("No lyrics found. Put a .lrc file with the same name next to the song.",
                    color = Color(0xFF8A8AA0), fontSize = 13.sp, textAlign = TextAlign.Center, modifier = Modifier.fillMaxWidth())
                else {
                    Text(lines.getOrNull(idx)?.second ?: "", color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold, maxLines = 2)
                    Text(lines.getOrNull(idx + 1)?.second ?: "", color = Color(0xFF8A8AA0), fontSize = 17.sp, maxLines = 1)
                }
            }
            Canvas(Modifier.fillMaxWidth().height(48.dp)) {
                val n = 40; val w = size.width / n
                for (i in 0 until n) {
                    val a = if (vm.playing) (sin(phase + i * 0.55f) * 0.5f + 0.5f) * (0.4f + 0.6f * ((i * 7 % 10) / 10f)) else 0.08f
                    val h = (size.height * a).coerceAtLeast(4f)
                    drawRoundRect(Brush.verticalGradient(listOf(Cyan, Violet)), Offset(i * w + w * 0.2f, (size.height - h) / 2), Size(w * 0.6f, h), CornerRadius(8f))
                }
            }
            Slider(drag ?: (pos.toFloat() / dur).coerceIn(0f, 1f), { drag = it },
                onValueChangeFinished = { drag?.let { vm.controller?.seekTo((it * dur).toLong()) }; drag = null })
            Row(Modifier.fillMaxWidth()) {
                Text(fmtTime(pos), color = Color.LightGray, fontSize = 12.sp); Spacer(Modifier.weight(1f))
                Text(fmtTime(dur), color = Color.LightGray, fontSize = 12.sp)
            }
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                IconButton({ vm.toggleShuffle() }) { Icon(Icons.Default.Shuffle, null, tint = if (vm.shuffle) Cyan else Color.White) }
                IconButton({ vm.prev() }) { Icon(Icons.Default.SkipPrevious, null, tint = Color.White, modifier = Modifier.size(38.dp)) }
                FilledIconButton({ vm.toggle() }, Modifier.size(68.dp)) {
                    Icon(if (vm.playing) Icons.Default.Pause else Icons.Default.PlayArrow, null, modifier = Modifier.size(38.dp))
                }
                IconButton({ vm.next() }) { Icon(Icons.Default.SkipNext, null, tint = Color.White, modifier = Modifier.size(38.dp)) }
                IconButton({ vm.cycleRepeat() }) {
                    Icon(if (vm.repeat == Player.REPEAT_MODE_ONE) Icons.Default.RepeatOne else Icons.Default.Repeat, null,
                        tint = if (vm.repeat == Player.REPEAT_MODE_OFF) Color.White else Cyan)
                }
            }
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                Box {
                    IconButton({ sMenu = true }) { Icon(Icons.Default.Speed, null, tint = if (vm.speed != 1f) Cyan else Color.White) }
                    DropdownMenu(sMenu, { sMenu = false }) {
                        listOf(0.5f, 0.75f, 1f, 1.25f, 1.5f, 2f).forEach { v ->
                            DropdownMenuItem({ Text("${v}x") }, { vm.setSpeed(v); sMenu = false })
                        }
                    }
                }
                Box {
                    IconButton({ tMenu = true }) { Icon(Icons.Default.Timer, null, tint = if (vm.sleepEnd > 0) Cyan else Color.White) }
                    DropdownMenu(tMenu, { tMenu = false }) {
                        listOf(0, 15, 30, 45, 60).forEach { m ->
                            DropdownMenuItem({ Text(if (m == 0) "Sleep timer off" else "Stop after $m min") }, { vm.startSleep(m); tMenu = false })
                        }
                    }
                }
                IconButton(openEq) { Icon(Icons.Default.Tune, null, tint = Color.White) }
                IconButton({ queue = true }) { Icon(Icons.Default.QueueMusic, null, tint = Color.White) }
            }
        }
    }
    if (queue && c != null) AlertDialog(onDismissRequest = { queue = false }, confirmButton = { TextButton({ queue = false }) { Text("Close") } },
        title = { Text("Queue") },
        text = {
            LazyColumn(Modifier.heightIn(max = 400.dp)) {
                itemsIndexed((0 until c.mediaItemCount).map { c.getMediaItemAt(it) }) { i, m ->
                    TextButton({ c.seekTo(i, 0); queue = false }) {
                        Text(m.mediaMetadata.title?.toString() ?: "?", maxLines = 1, overflow = TextOverflow.Ellipsis,
                            color = if (i == c.currentMediaItemIndex) Cyan else Color.White)
                    }
                }
            }
        })
}

@Composable
fun StatCard(label: String, value: String) {
    Column(Modifier.fillMaxWidth().padding(16.dp, 6.dp).clip(RoundedCornerShape(18.dp)).background(Color(0xAA140B2B)).padding(18.dp)) {
        Text(label, color = Color(0xFFB0B0C0), fontSize = 16.sp)
        Text(value, color = Color(0xFFF472B6), fontSize = 28.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun Records(vm: PlayerVM, back: () -> Unit) {
    var p by remember { mutableIntStateOf(3) }
    val names = listOf("Day", "Week", "Month", "Year"); val days = listOf(1, 7, 30, 365)
    val secs = vm.secondsIn(days[p])
    val top = remember(p) { vm.topSongs(10) }
    Column(Modifier.fillMaxSize().systemBarsPadding().verticalScroll(rememberScrollState())) {
        TopBar("Listening Records", back)
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
            names.forEachIndexed { i, n ->
                TextButton({ p = i }) { Text(n, fontSize = 18.sp, fontWeight = FontWeight.Bold, color = if (p == i) Color.White else Color(0xFF8A8AA0)) }
            }
        }
        StatCard("Listening Time", "${secs / 3600}h ${(secs % 3600) / 60}min")
        StatCard("Music Played", vm.playsIn(days[p]).toString())
        StatCard("Most Played Artist (all time)", vm.topArtist() ?: "-")
        Text("Listening Ranking (all time)", color = Color.White, fontSize = 18.sp, modifier = Modifier.padding(16.dp))
        top.forEachIndexed { i, s ->
            Row(Modifier.fillMaxWidth().clickable { vm.play(top, i) }.padding(16.dp, 6.dp), verticalAlignment = Alignment.CenterVertically) {
                Text("${i + 1}", color = Color.White, modifier = Modifier.width(28.dp))
                Cover(s, Modifier.size(48.dp)); Spacer(Modifier.width(12.dp))
                Column { Text(s.title, color = Color.White, maxLines = 1, overflow = TextOverflow.Ellipsis); Text(s.artist, color = Color.Gray, fontSize = 12.sp) }
            }
        }
    }
}

@Composable
fun MeScreen(vm: PlayerVM, go: (String) -> Unit, back: () -> Unit) {
    val ctx = LocalContext.current
    val secs = vm.secondsIn(365)
    @Composable fun Tile(t: String, icon: androidx.compose.ui.graphics.vector.ImageVector, c: Color, on: () -> Unit, m: Modifier) {
        Column(m.clip(RoundedCornerShape(18.dp)).background(c.copy(alpha = 0.35f)).clickable { on() }.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally) {
            Icon(icon, null, tint = Color.White, modifier = Modifier.size(34.dp)); Spacer(Modifier.height(6.dp))
            Text(t, color = Color.White, textAlign = TextAlign.Center)
        }
    }
    @Composable fun Item(t: String, icon: androidx.compose.ui.graphics.vector.ImageVector, on: () -> Unit) {
        Row(Modifier.fillMaxWidth().clickable { on() }.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(icon, null, tint = Color.White); Spacer(Modifier.width(16.dp))
            Text(t, color = Color.White, fontSize = 18.sp, modifier = Modifier.weight(1f))
            Icon(Icons.Default.KeyboardArrowRight, null, tint = Color.Gray)
        }
    }
    Column(Modifier.fillMaxSize().systemBarsPadding().verticalScroll(rememberScrollState())) {
        TopBar("Me", back)
        Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(80.dp).clip(CircleShape).background(Brush.linearGradient(listOf(Violet, Cyan))), contentAlignment = Alignment.Center) {
                Icon(Icons.Default.MusicNote, null, tint = Color.White, modifier = Modifier.size(44.dp))
            }
            Spacer(Modifier.width(16.dp))
            Column {
                Text("Alpha Vox", color = Color.White, fontSize = 26.sp, fontWeight = FontWeight.Bold)
                Text("100% free. No ads. No premium.", color = Color(0xFFB0B0C0))
            }
        }
        Column(Modifier.fillMaxWidth().padding(16.dp, 4.dp).clip(RoundedCornerShape(18.dp)).background(Color(0x66140B2B))
            .clickable { go("records") }.padding(18.dp)) {
            Text("Playing Time", color = Color(0xFFB0B0C0))
            Text("${secs / 3600}h ${(secs % 3600) / 60}min", color = Color(0xFFF472B6), fontSize = 28.sp, fontWeight = FontWeight.Bold)
        }
        Row(Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            Tile("Style Center", Icons.Default.Palette, Violet, { go("style") }, Modifier.weight(1f))
            Tile("Hide & Scan", Icons.Default.VisibilityOff, Color(0xFF16A34A), { go("hide") }, Modifier.weight(1f))
            Tile("Equalizer", Icons.Default.Tune, Color(0xFF2563EB), { go("eq") }, Modifier.weight(1f))
        }
        Item("Settings", Icons.Default.Settings) { go("settings") }
        Item("Help & Feedback", Icons.Default.Email) {
            ctx.startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:$SUPPORT_EMAIL")).putExtra(Intent.EXTRA_SUBJECT, "Alpha Vox feedback"))
        }
        Item("Share Alpha Vox", Icons.Default.Share) {
            val i = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, "Try Alpha Vox - a free music player: https://play.google.com/store/apps/details?id=com.alphavox.player")
            }
            ctx.startActivity(Intent.createChooser(i, "Share"))
        }
        Item("Rescan library", Icons.Default.Build) { vm.scan() }
    }
}

@Composable
fun EqScreen(vm: PlayerVM, back: () -> Unit) {
    val e = Fx.eq
    Column(Modifier.fillMaxSize().systemBarsPadding().verticalScroll(rememberScrollState())) {
        TopBar("Equalizer", back)
        if (e == null) {
            Text("Play a song first, then open the equalizer.", color = Color.White, modifier = Modifier.padding(24.dp))
            return@Column
        }
        val n = e.numberOfBands.toInt()
        val lo = e.bandLevelRange[0].toInt(); val hi = e.bandLevelRange[1].toInt()
        val lv = remember { mutableStateListOf<Float>().apply { for (b in 0 until n) add(e.getBandLevel(b.toShort()).toFloat()) } }
        var bass by remember { mutableFloatStateOf(Fx.bass.toFloat()) }
        var loud by remember { mutableFloatStateOf(Fx.loud.toFloat()) }
        fun applyPreset(f: (Int) -> Float) {
            for (b in 0 until n) { lv[b] = (lo + (hi - lo) * f(b)); Fx.levels[b] = lv[b].toInt().toShort() }
            vm.saveFx()
        }
        Row(Modifier.padding(16.dp, 0.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            AssistChip({ applyPreset { 0.5f } }, { Text("Flat") })
            AssistChip({ applyPreset { if (it < n / 2) 0.8f else 0.5f } }, { Text("Bass") })
            AssistChip({ applyPreset { if (it >= n / 2) 0.8f else 0.5f } }, { Text("Treble") })
            AssistChip({ applyPreset { if (it in 1 until n - 1) 0.75f else 0.45f } }, { Text("Vocal") })
        }
        for (b in 0 until n) {
            val hz = e.getCenterFreq(b.toShort()) / 1000
            Text(if (hz >= 1000) "${hz / 1000} kHz" else "$hz Hz", color = Color.White, modifier = Modifier.padding(16.dp, 8.dp, 16.dp, 0.dp))
            Slider(lv[b], { lv[b] = it; Fx.levels[b] = it.toInt().toShort() }, valueRange = lo.toFloat()..hi.toFloat(),
                onValueChangeFinished = { vm.saveFx() }, modifier = Modifier.padding(horizontal = 16.dp))
        }
        Text("Bass boost", color = Color.White, modifier = Modifier.padding(16.dp, 8.dp, 16.dp, 0.dp))
        Slider(bass, { bass = it; Fx.bass = it.toInt() }, valueRange = 0f..1000f, onValueChangeFinished = { vm.saveFx() }, modifier = Modifier.padding(horizontal = 16.dp))
        Text("Volume booster", color = Color.White, modifier = Modifier.padding(16.dp, 8.dp, 16.dp, 0.dp))
        Slider(loud, { loud = it; Fx.loud = it.toInt() }, valueRange = 0f..1500f, onValueChangeFinished = { vm.saveFx() }, modifier = Modifier.padding(horizontal = 16.dp))
    }
}

@Composable
fun StyleScreen(vm: PlayerVM, back: () -> Unit) {
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { u -> u?.let { vm.setWallpaperFromUri(it) } }
    Column(Modifier.fillMaxSize().systemBarsPadding().verticalScroll(rememberScrollState())) {
        TopBar("Style Center", back)
        Button({ pick.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }, Modifier.padding(16.dp).fillMaxWidth()) {
            Icon(Icons.Default.Image, null); Text("  Choose from gallery")
        }
        Text("Built-in wallpapers", color = Color.White, fontSize = 18.sp, modifier = Modifier.padding(16.dp, 4.dp))
        Walls.chunked(3).forEachIndexed { r, row ->
            Row(Modifier.fillMaxWidth().padding(12.dp, 6.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                row.forEachIndexed { c, g ->
                    val i = r * 3 + c
                    Box(Modifier.weight(1f).aspectRatio(0.6f).clip(RoundedCornerShape(14.dp))
                        .background(Brush.verticalGradient(g.map { Color(it) }))
                        .border(if (vm.wallMode == "g:$i") 3.dp else 0.dp, Cyan, RoundedCornerShape(14.dp))
                        .clickable { vm.setGradient(i) }, contentAlignment = Alignment.BottomCenter) {
                        Text(WallNames[i], color = Color.White, fontSize = 12.sp, modifier = Modifier.padding(8.dp))
                    }
                }
            }
        }
        Text("Darkness", color = Color.White, modifier = Modifier.padding(16.dp, 16.dp, 16.dp, 0.dp))
        Slider(vm.dim, { vm.dim = it }, valueRange = 0f..0.85f, onValueChangeFinished = { vm.saveDim() }, modifier = Modifier.padding(horizontal = 16.dp))
    }
}

@Composable
fun HideScreen(vm: PlayerVM, back: () -> Unit) {
    val hid = vm.allSongs.filter { it.id.toString() in vm.hidden }
    Column(Modifier.fillMaxSize().systemBarsPadding()) {
        TopBar("Hide & Scan", back)
        Button({ vm.scan() }, Modifier.padding(16.dp).fillMaxWidth()) { Text("Scan for new songs") }
        Text("Hidden songs (${hid.size})", color = Color.White, modifier = Modifier.padding(16.dp, 0.dp))
        LazyColumn {
            itemsIndexed(hid) { _, s ->
                Row(Modifier.fillMaxWidth().padding(16.dp, 4.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text(s.title, color = Color.White, modifier = Modifier.weight(1f), maxLines = 1, overflow = TextOverflow.Ellipsis)
                    TextButton({ vm.toggleHidden(s) }) { Text("Unhide") }
                }
            }
        }
    }
}

@Composable
fun SettingsScreen(vm: PlayerVM, back: () -> Unit) {
    Column(Modifier.fillMaxSize().systemBarsPadding()) {
        TopBar("Settings", back)
        Text("Wallpaper darkness", color = Color.White, modifier = Modifier.padding(16.dp, 8.dp, 16.dp, 0.dp))
        Slider(vm.dim, { vm.dim = it }, valueRange = 0f..0.85f, onValueChangeFinished = { vm.saveDim() }, modifier = Modifier.padding(horizontal = 16.dp))
        Text("Alpha Vox 1.0\nA free offline music player. Your listening stats stay on your device.",
            color = Color(0xFFB0B0C0), modifier = Modifier.padding(16.dp))
    }
}
ALPHAVOX_EOF
echo "Project created in $D"
if command -v git >/dev/null; then git init -q 2>/dev/null; git add -A; git commit -qm "Alpha Vox" 2>/dev/null || true; fi
echo "Next: push to a GitHub repo; the Actions workflow builds the APK."
