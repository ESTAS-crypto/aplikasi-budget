package com.putarjajan.putar_jajan

import android.app.ActivityManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.util.Base64
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.File
import java.io.ObjectInputStream
import java.util.Locale

open class MainActivity : FlutterActivity() {
    private data class LauncherThemeSpec(
        val themeId: String,
        val shortId: String,
        val componentClass: String,
        val manifestDefaultEnabled: Boolean,
        val iconRes: Int,
        val surfaceColor: Int,
    )

    companion object {
        private const val CHANNEL = "com.putarjajan.putar_jajan/app_icon"
        private const val AUDIO_MANAGER_CHANNEL = "com.putarjajan.putar_jajan/audio_manager"
        private const val APP_UPDATER_CHANNEL = "com.putarjajan.putar_jajan/app_updater"
        private const val THEME_PASAR_MALAM = "pasar_malam"
        private const val THEME_KUCING_MANIS = "kucing_manis"
        private const val THEME_WARUNG_SENJA = "warung_senja"
        private const val THEME_PANTAI_SANTAI = "pantai_santai"
        private const val THEME_ARCADE_RETRO = "arcade_retro"
        private const val THEME_BATIK_SOGAN = "batik_sogan"
        private const val THEME_SAWAH_TEDUH = "sawah_teduh"
        private const val THEME_LANGIT_CANDI = "langit_candi"
        private const val THEME_SAKURA_PINK = "sakura_pink"
        private const val THEME_SAMURAI_KUMO = "samurai_kumo"
        private const val PREF_THEME_KEY = "flutter.pj_theme_id"

        private val LAUNCHER_SPECS = listOf(
            LauncherThemeSpec(
                themeId = THEME_PASAR_MALAM,
                shortId = "pm",
                componentClass = "com.putarjajan.putar_jajan.MainActivity",
                manifestDefaultEnabled = true,
                iconRes = R.mipmap.ic_launcher,
                surfaceColor = 0xFFFFF8E1.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_KUCING_MANIS,
                shortId = "km",
                componentClass = "com.putarjajan.putar_jajan.KucingLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_kucing,
                surfaceColor = 0xFFFFF0F5.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_WARUNG_SENJA,
                shortId = "sn",
                componentClass = "com.putarjajan.putar_jajan.WarungSenjaLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_warung_senja,
                surfaceColor = 0xFFFFE8CF.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_PANTAI_SANTAI,
                shortId = "pt",
                componentClass = "com.putarjajan.putar_jajan.PantaiSantaiLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_pantai_santai,
                surfaceColor = 0xFFE6F6FB.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_ARCADE_RETRO,
                shortId = "ar",
                componentClass = "com.putarjajan.putar_jajan.ArcadeRetroLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_arcade_retro,
                surfaceColor = 0xFFEAF4D3.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_BATIK_SOGAN,
                shortId = "bk",
                componentClass = "com.putarjajan.putar_jajan.BatikSoganLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_batik_sogan,
                surfaceColor = 0xFFF3E3C3.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_SAWAH_TEDUH,
                shortId = "sw",
                componentClass = "com.putarjajan.putar_jajan.SawahTeduhLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_sawah_teduh,
                surfaceColor = 0xFFE9F2DC.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_LANGIT_CANDI,
                shortId = "lc",
                componentClass = "com.putarjajan.putar_jajan.LangitCandiLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_langit_candi,
                surfaceColor = 0xFFE8E3F3.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_SAKURA_PINK,
                shortId = "sk",
                componentClass = "com.putarjajan.putar_jajan.SakuraPinkLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_sakura_pink,
                surfaceColor = 0xFFFFE8F1.toInt(),
            ),
            LauncherThemeSpec(
                themeId = THEME_SAMURAI_KUMO,
                shortId = "sm",
                componentClass = "com.putarjajan.putar_jajan.SamuraiKumoLauncherActivity",
                manifestDefaultEnabled = false,
                iconRes = R.mipmap.ic_launcher_samurai_kumo,
                surfaceColor = 0xFF0D0E11.toInt(),
            ),
        )
    }

    private var pendingLauncherThemeId: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        sanitizeFlutterSharedPreferences()
        syncInitialThemeFromPrefs()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setLauncherTheme" -> {
                        val rawId = call.argument<String>("themeId")
                        val normalized = normalizeThemeId(rawId)
                        pendingLauncherThemeId = normalized
                        runOnUiThread { applyTaskDescription(normalized) }
                        result.success(true)
                    }
                    "getLauncherTheme" -> {
                        result.success(currentActiveLauncherTheme())
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_MANAGER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isMusicActive" -> {
                        try {
                            val audioManager =
                                getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                            result.success(audioManager?.isMusicActive == true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_UPDATER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canInstallPackages" -> {
                        val allowed = try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                packageManager.canRequestPackageInstalls()
                            } else {
                                true
                            }
                        } catch (_: Exception) {
                            false
                        }
                        result.success(allowed)
                    }
                    "openInstallPermissionSettings" -> {
                        val opened = try {
                            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                Intent(
                                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:$packageName")
                                )
                            } else {
                                Intent(Settings.ACTION_SECURITY_SETTINGS)
                            }
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            true
                        } catch (_: Exception) {
                            try {
                                val fallback = Intent(
                                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                    Uri.parse("package:$packageName")
                                )
                                fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(fallback)
                                true
                            } catch (_: Exception) {
                                false
                            }
                        }
                        result.success(opened)
                    }
                    "installApk" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_PATH", "Path APK kosong", null)
                        } else {
                            try {
                                val apkFile = File(path)
                                if (!apkFile.exists() || !apkFile.isFile) {
                                    result.error(
                                        "FILE_NOT_FOUND",
                                        "Berkas APK tidak ditemukan",
                                        null
                                    )
                                } else {
                                    val apkUri = FileProvider.getUriForFile(
                                        this,
                                        "$packageName.fileprovider",
                                        apkFile
                                    )
                                    val installIntent = Intent(Intent.ACTION_VIEW).apply {
                                        setDataAndType(
                                            apkUri,
                                            "application/vnd.android.package-archive"
                                        )
                                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    }
                                    startActivity(installIntent)
                                    result.success(true)
                                }
                            } catch (e: Exception) {
                                result.error("INSTALL_FAILED", e.message, null)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onStop() {
        super.onStop()
        pendingLauncherThemeId?.let { applyLauncherComponent(it) }
    }

    private fun specForTheme(rawId: String?): LauncherThemeSpec {
        val candidate = rawId?.trim()?.lowercase(Locale.US)
        if (!candidate.isNullOrEmpty()) {
            for (spec in LAUNCHER_SPECS) {
                if (spec.themeId == candidate || spec.shortId == candidate) {
                    return spec
                }
            }
        }
        return LAUNCHER_SPECS.first()
    }

    private fun normalizeThemeId(rawId: String?): String = specForTheme(rawId).themeId

    private fun syncInitialThemeFromPrefs() {
        try {
            val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val savedId = normalizeThemeId(prefs.getString(PREF_THEME_KEY, THEME_PASAR_MALAM))
            pendingLauncherThemeId = savedId
            applyTaskDescription(savedId)
        } catch (_: Exception) {}
    }

    private fun applyTaskDescription(themeId: String) {
        try {
            val spec = specForTheme(themeId)
            val label = "Putar Jajan"

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                @Suppress("DEPRECATION")
                setTaskDescription(
                    ActivityManager.TaskDescription(label, spec.iconRes, spec.surfaceColor)
                )
            } else {
                val bitmap = decodeLauncherBitmap(spec.iconRes)
                @Suppress("DEPRECATION")
                setTaskDescription(
                    ActivityManager.TaskDescription(label, bitmap, spec.surfaceColor)
                )
            }
        } catch (_: Exception) {}
    }

    private fun decodeLauncherBitmap(iconRes: Int): Bitmap? {
        BitmapFactory.decodeResource(resources, iconRes)?.let { return it }
        val drawable = resources.getDrawable(iconRes, theme) ?: return null
        val size = 192
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(canvas)
        return bitmap
    }

    private fun currentActiveLauncherTheme(): String {
        return try {
            for (spec in LAUNCHER_SPECS) {
                val component = ComponentName(packageName, spec.componentClass)
                if (isComponentEnabled(component, spec.manifestDefaultEnabled)) {
                    return spec.themeId
                }
            }
            THEME_PASAR_MALAM
        } catch (_: Exception) {
            THEME_PASAR_MALAM
        }
    }

    private fun isComponentEnabled(component: ComponentName, manifestDefaultEnabled: Boolean): Boolean {
        return when (packageManager.getComponentEnabledSetting(component)) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED -> false
            else -> manifestDefaultEnabled
        }
    }

    private fun applyLauncherComponent(themeId: String) {
        try {
            val pm = packageManager
            val targetSpec = specForTheme(themeId)
            val targetComponent = ComponentName(packageName, targetSpec.componentClass)
            if (!isComponentEnabled(targetComponent, targetSpec.manifestDefaultEnabled)) {
                pm.setComponentEnabledSetting(
                    targetComponent,
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                    PackageManager.DONT_KILL_APP
                )
            }
            for (spec in LAUNCHER_SPECS) {
                if (spec.themeId == targetSpec.themeId) continue
                val component = ComponentName(packageName, spec.componentClass)
                if (isComponentEnabled(component, spec.manifestDefaultEnabled)) {
                    pm.setComponentEnabledSetting(
                        component,
                        PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                        PackageManager.DONT_KILL_APP
                    )
                }
            }
        } catch (_: Exception) {}
    }

    private fun sanitizeFlutterSharedPreferences() {
        try {
            val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val allEntries = prefs.all
            val keysToRemove = mutableListOf<String>()

            for ((key, value) in allEntries) {
                if (value is String && value.startsWith("VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIGxpc3Qu")) {
                    try {
                        val base64Str = value.substring("VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIGxpc3Qu".length)
                        val bytes = Base64.decode(base64Str, Base64.DEFAULT)
                        val ois = ObjectInputStream(ByteArrayInputStream(bytes))
                        ois.readObject()
                        ois.close()
                    } catch (e: Exception) {
                        // Key ini mengandung payload corrupt / header baru yang memicu StreamCorruptedException
                        keysToRemove.add(key)
                    }
                }
            }

            if (keysToRemove.isNotEmpty()) {
                val editor = prefs.edit()
                for (key in keysToRemove) {
                    editor.remove(key)
                }
                editor.commit()
            }
        } catch (e: Exception) {
            // Jika file XML rusak sepenuhnya, hapus file agar Android membuat instance baru yang bersih
            try {
                val prefsFile = File(applicationInfo.dataDir, "shared_prefs/FlutterSharedPreferences.xml")
                if (prefsFile.exists()) {
                    prefsFile.delete()
                }
            } catch (_: Exception) {}
        }
    }
}

