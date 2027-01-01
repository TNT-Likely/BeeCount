package com.tntlikely.beecount

import android.content.Context
import android.content.SharedPreferences
import android.database.ContentObserver
import android.database.Cursor
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.util.Log

/**
 * 截图监听器
 * 监听 MediaStore 的 Screenshots 目录变化,检测新截图
 */
class ScreenshotObserver(
    private val context: Context,
    private val onScreenshotDetected: (String) -> Unit
) : ContentObserver(Handler(Looper.getMainLooper())) {

    companion object {
        private const val TAG = "ScreenshotObserver"

        // 截图关键词
        private val SCREENSHOT_KEYWORDS = listOf(
            "screenshot",
            "截屏",
            "截图",
            "screen_shot",
            "screen shot"
        )

        // 只处理最近30秒内的截图（防止处理历史图片）
        private const val MAX_SCREENSHOT_AGE_SECONDS = 30L

        // SharedPreferences相关
        private const val PREFS_NAME = "screenshot_monitor_prefs"
        private const val KEY_PROCESSED_PATHS = "processed_paths"
        private const val MAX_STORED_PATHS = 200 // 最多存储200条记录
    }

    private val prefs: SharedPreferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    private var lastCheckTime = System.currentTimeMillis()
    private val processedPaths = mutableSetOf<String>()

    // 防抖：记录最近处理的时间
    private var lastProcessTime = 0L
    private val minProcessInterval = 500L // 最小处理间隔500ms

    // 被防抖挡下的通知延迟补查，避免 .pending- 临时文件转正后的真实事件被丢弃。
    // 窗口内可能有多个不同 URI（如连续截图、缩略图通知），全部缓存，统一补查。
    private val deferredHandler = Handler(Looper.getMainLooper())
    private val pendingDeferredUris = LinkedHashSet<Uri>()
    private var pendingFallbackCheck = false
    private var deferredRunnable: Runnable? = null
    private var released = false

    init {
        // 从SharedPreferences加载已处理的路径
        loadProcessedPaths()
        LoggerPlugin.info(TAG, "ScreenshotObserver初始化完成，已加载${processedPaths.size}条历史记录")
    }

    override fun onChange(selfChange: Boolean, uri: Uri?) {
        super.onChange(selfChange, uri)
        if (released) return

        val startTime = System.currentTimeMillis()
        try {
            // 防抖：避免短时间内重复触发
            if (startTime - lastProcessTime < minProcessInterval) {
                val interval = startTime - lastProcessTime
                Log.d(TAG, "⏭️ 防抖跳过：距离上次处理仅 ${interval}ms")
                LoggerPlugin.debug(TAG, "防抖跳过：距离上次处理仅 ${interval}ms")
                // 不直接丢弃：缓存该通知，延迟到防抖窗口结束后统一补查。
                // 典型场景：.pending- 临时文件事件先到（被 isScreenshot 过滤），
                // 转正后的真实事件落在 500ms 窗口内，直接 return 会让截图永久丢失。
                enqueueDeferredCheck(uri, minProcessInterval - interval + 50)
                return
            }
            lastProcessTime = startTime

            // 该通知即将被正常处理，从待补查集合中移除它（其他 URI 仍按计划补查）
            if (uri != null) {
                pendingDeferredUris.remove(uri)
            } else {
                pendingFallbackCheck = false
            }

            Log.d(TAG, "⏱️ [性能] onChange触发: uri=$uri, 时间=${startTime}")
            LoggerPlugin.info(TAG, "ContentObserver检测到媒体库变化: uri=$uri")

            // 直接处理变化的URI，避免查询所有图片
            if (uri != null) {
                checkImageUri(uri)
            } else {
                // 兜底方案：如果没有URI，使用旧的查询方式
                checkForNewScreenshot()
            }

            val elapsed = System.currentTimeMillis() - startTime
            Log.d(TAG, "⏱️ [性能] onChange处理完成, 耗时=${elapsed}ms")
            LoggerPlugin.debug(TAG, "ContentObserver处理完成, 耗时=${elapsed}ms")
        } catch (e: Exception) {
            Log.e(TAG, "处理媒体库变化失败", e)
            LoggerPlugin.error(TAG, "处理媒体库变化失败: ${e.message}")
        }
    }

    /**
     * 延迟补查：把防抖窗口内被跳过的通知缓存起来，窗口结束后统一补查一次。
     * 避免 .pending- 临时文件事件占掉窗口后，把转正后的真实事件吞掉。
     * 窗口内可能收到多个不同 URI（连续截图、缩略图通知等），全部缓存不覆盖。
     */
    private fun enqueueDeferredCheck(uri: Uri?, delayMs: Long) {
        if (released) return
        if (uri != null) {
            pendingDeferredUris.add(uri)
        } else {
            pendingFallbackCheck = true
        }
        // 后续通知只追加到同一批，避免持续的媒体通知把首张截图推迟到过期。
        if (deferredRunnable != null) return
        val runnable = Runnable {
            deferredRunnable = null
            flushDeferredChecks()
        }
        deferredRunnable = runnable
        deferredHandler.postDelayed(runnable, delayMs.coerceAtLeast(50L))
    }

    /**
     * 执行所有待补查的通知。不因窗口内已有其他处理而丢弃：
     * 正常 onChange 只会把被它处理的那一个 URI 移出集合，其余仍在这里补查。
     */
    private fun flushDeferredChecks() {
        if (released || (pendingDeferredUris.isEmpty() && !pendingFallbackCheck)) return
        val uris = pendingDeferredUris.toList()
        val fallback = pendingFallbackCheck
        pendingDeferredUris.clear()
        pendingFallbackCheck = false
        lastProcessTime = System.currentTimeMillis()
        try {
            for (u in uris) {
                checkImageUri(u)
            }
            if (fallback) {
                checkForNewScreenshot()
            }
        } catch (e: Exception) {
            Log.e(TAG, "延迟补查失败", e)
            LoggerPlugin.error(TAG, "延迟补查失败: ${e.message}")
        }
    }

    /**
     * 停止监听时调用：取消待执行的延迟补查并清空待查集合，
     * 避免观察器注销（关闭开关 / 重启监听 / Activity 销毁）后仍访问媒体库与回调。
     */
    fun release() {
        released = true
        deferredRunnable?.let { deferredHandler.removeCallbacks(it) }
        deferredRunnable = null
        pendingDeferredUris.clear()
        pendingFallbackCheck = false
    }

    /**
     * 直接检查特定URI的图片（新优化方法）
     */
    private fun checkImageUri(uri: Uri) {
        val queryStartTime = System.currentTimeMillis()
        try {
            val projection = arrayOf(
                MediaStore.Images.Media._ID,
                MediaStore.Images.Media.DATA,
                MediaStore.Images.Media.DATE_ADDED,
                MediaStore.Images.Media.DISPLAY_NAME
            )

            Log.d(TAG, "⏱️ [性能] 开始查询单个URI: $uri")
            val cursor: Cursor? = context.contentResolver.query(
                uri,
                projection,
                null,
                null,
                null
            )
            val queryElapsed = System.currentTimeMillis() - queryStartTime
            Log.d(TAG, "⏱️ [性能] URI查询完成, 耗时=${queryElapsed}ms")

            val processStartTime = System.currentTimeMillis()
            cursor?.use {
                if (it.moveToFirst()) {
                    val dataIndex = it.getColumnIndex(MediaStore.Images.Media.DATA)
                    val nameIndex = it.getColumnIndex(MediaStore.Images.Media.DISPLAY_NAME)
                    val dateIndex = it.getColumnIndex(MediaStore.Images.Media.DATE_ADDED)

                    if (dataIndex >= 0 && nameIndex >= 0 && dateIndex >= 0) {
                        val imagePath = it.getString(dataIndex) ?: return
                        val imageName = it.getString(nameIndex) ?: ""
                        val dateAdded = it.getLong(dateIndex)

                        // 检查图片年龄（防止处理历史图片）
                        val currentTimeSeconds = System.currentTimeMillis() / 1000
                        val imageAge = currentTimeSeconds - dateAdded
                        if (imageAge > MAX_SCREENSHOT_AGE_SECONDS) {
                            Log.d(TAG, "⏭️ 跳过旧图片: $imageName (年龄=${imageAge}秒)")
                            LoggerPlugin.debug(TAG, "跳过旧图片: $imageName (年龄=${imageAge}秒，超过${MAX_SCREENSHOT_AGE_SECONDS}秒阈值)")
                            return
                        }

                        // 检查是否是截图
                        if (isScreenshot(imagePath, imageName) && !processedPaths.contains(imagePath)) {
                            Log.d(TAG, "✅ 检测到新截图: $imagePath")
                            Log.d(TAG, "文件名: $imageName, 年龄=${imageAge}秒")
                            LoggerPlugin.info(TAG, "检测到新截图: $imageName")

                            processedPaths.add(imagePath)
                            saveProcessedPaths() // 持久化保存

                            val callbackStartTime = System.currentTimeMillis()
                            onScreenshotDetected(imagePath)
                            val callbackElapsed = System.currentTimeMillis() - callbackStartTime
                            Log.d(TAG, "⏱️ [性能] 回调执行完成, 耗时=${callbackElapsed}ms")
                            LoggerPlugin.debug(TAG, "截图回调执行完成, 耗时=${callbackElapsed}ms")

                            // 限制缓存大小
                            if (processedPaths.size > MAX_STORED_PATHS) {
                                val toRemove = processedPaths.take(50)
                                processedPaths.removeAll(toRemove.toSet())
                                saveProcessedPaths() // 保存修剪后的列表
                                LoggerPlugin.info(TAG, "已处理路径缓存已修剪，当前数量: ${processedPaths.size}")
                            }
                        }
                    }
                }
                val processElapsed = System.currentTimeMillis() - processStartTime
                Log.d(TAG, "⏱️ [性能] 处理完成, 耗时=${processElapsed}ms")
            }
        } catch (e: Exception) {
            Log.e(TAG, "检查URI失败: $uri", e)
        }
    }

    /**
     * 检查是否有新截图（兜底方案）
     */
    private fun checkForNewScreenshot() {
        val currentTime = System.currentTimeMillis()
        val queryStartTime = System.currentTimeMillis()

        try {
            val uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
            } else {
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI
            }

            val projection = arrayOf(
                MediaStore.Images.Media._ID,
                MediaStore.Images.Media.DATA,
                MediaStore.Images.Media.DATE_ADDED,
                MediaStore.Images.Media.DISPLAY_NAME
            )

            // 查询最近添加的图片，但会通过时间检查过滤掉旧图片
            val currentTimeSeconds = System.currentTimeMillis() / 1000
            val selection = "${MediaStore.Images.Media.DATE_ADDED} > ?"
            val selectionArgs = arrayOf((currentTimeSeconds - MAX_SCREENSHOT_AGE_SECONDS).toString())
            val sortOrder = "${MediaStore.Images.Media.DATE_ADDED} DESC"

            Log.d(TAG, "⏱️ [性能] 开始查询MediaStore（兜底）")
            val cursor: Cursor? = context.contentResolver.query(
                uri,
                projection,
                selection,
                selectionArgs,
                sortOrder
            )
            val queryElapsed = System.currentTimeMillis() - queryStartTime
            Log.d(TAG, "⏱️ [性能] MediaStore查询完成, 耗时=${queryElapsed}ms")

            val processStartTime = System.currentTimeMillis()
            cursor?.use {
                var foundCount = 0
                while (it.moveToNext()) {
                    foundCount++
                    val dataIndex = it.getColumnIndex(MediaStore.Images.Media.DATA)
                    val nameIndex = it.getColumnIndex(MediaStore.Images.Media.DISPLAY_NAME)
                    val dateIndex = it.getColumnIndex(MediaStore.Images.Media.DATE_ADDED)

                    if (dataIndex >= 0 && nameIndex >= 0 && dateIndex >= 0) {
                        val imagePath = it.getString(dataIndex) ?: continue
                        val imageName = it.getString(nameIndex) ?: ""
                        val dateAdded = it.getLong(dateIndex)

                        // 检查图片年龄（防止处理历史图片）
                        val imageAge = currentTimeSeconds - dateAdded
                        if (imageAge > MAX_SCREENSHOT_AGE_SECONDS) {
                            Log.d(TAG, "⏭️ 跳过旧图片(兜底): $imageName (年龄=${imageAge}秒)")
                            LoggerPlugin.debug(TAG, "跳过旧图片(兜底): $imageName (年龄=${imageAge}秒，超过${MAX_SCREENSHOT_AGE_SECONDS}秒阈值)")
                            continue
                        }

                        // 检查是否是截图
                        if (isScreenshot(imagePath, imageName) && !processedPaths.contains(imagePath)) {
                            Log.d(TAG, "✅ 检测到新截图: $imagePath")
                            Log.d(TAG, "文件名: $imageName, 年龄=${imageAge}秒")
                            LoggerPlugin.info(TAG, "检测到新截图(兜底): $imageName")

                            processedPaths.add(imagePath)
                            saveProcessedPaths() // 持久化保存

                            val callbackStartTime = System.currentTimeMillis()
                            onScreenshotDetected(imagePath)
                            val callbackElapsed = System.currentTimeMillis() - callbackStartTime
                            Log.d(TAG, "⏱️ [性能] 回调执行完成, 耗时=${callbackElapsed}ms")
                            LoggerPlugin.debug(TAG, "截图回调执行完成(兜底), 耗时=${callbackElapsed}ms")

                            // 限制缓存大小
                            if (processedPaths.size > MAX_STORED_PATHS) {
                                val toRemove = processedPaths.take(50)
                                processedPaths.removeAll(toRemove.toSet())
                                saveProcessedPaths() // 保存修剪后的列表
                                LoggerPlugin.info(TAG, "已处理路径缓存已修剪(兜底)，当前数量: ${processedPaths.size}")
                            }
                        }
                    }
                }
                val processElapsed = System.currentTimeMillis() - processStartTime
                Log.d(TAG, "⏱️ [性能] 处理${foundCount}条记录, 耗时=${processElapsed}ms")
            }

            lastCheckTime = currentTime
        } catch (e: Exception) {
            Log.e(TAG, "检查新截图失败", e)
        }
    }

    /**
     * 判断是否是截图
     */
    private fun isScreenshot(path: String, name: String): Boolean {
        val lowerPath = path.lowercase()
        val lowerName = name.lowercase()

        // 过滤掉临时文件 (.pending- 前缀是小米系统写入中的临时文件)
        if (lowerName.startsWith(".pending-") || lowerPath.contains("/.pending-")) {
            Log.d(TAG, "⏭️ 跳过临时文件: $name")
            LoggerPlugin.debug(TAG, "跳过临时文件: $name")
            return false
        }

        return SCREENSHOT_KEYWORDS.any { keyword ->
            lowerPath.contains(keyword) || lowerName.contains(keyword)
        }
    }

    /**
     * 从SharedPreferences加载已处理的路径
     */
    private fun loadProcessedPaths() {
        try {
            val pathsString = prefs.getString(KEY_PROCESSED_PATHS, null)
            if (pathsString != null) {
                val paths = pathsString.split("|").filter { it.isNotEmpty() }
                processedPaths.addAll(paths)
                LoggerPlugin.info(TAG, "从SharedPreferences加载了 ${paths.size} 条已处理路径")
            }
        } catch (e: Exception) {
            Log.e(TAG, "加载已处理路径失败", e)
            LoggerPlugin.error(TAG, "加载已处理路径失败: ${e.message}")
        }
    }

    /**
     * 保存已处理的路径到SharedPreferences
     */
    private fun saveProcessedPaths() {
        try {
            // 只保存最近的 MAX_STORED_PATHS 条记录
            val pathsList = processedPaths.toList()
            val pathsToSave = if (pathsList.size > MAX_STORED_PATHS) {
                pathsList.takeLast(MAX_STORED_PATHS)
            } else {
                pathsList
            }

            val pathsString = pathsToSave.joinToString("|")
            prefs.edit().putString(KEY_PROCESSED_PATHS, pathsString).apply()
            LoggerPlugin.debug(TAG, "已保存 ${pathsToSave.size} 条已处理路径到SharedPreferences")
        } catch (e: Exception) {
            Log.e(TAG, "保存已处理路径失败", e)
            LoggerPlugin.error(TAG, "保存已处理路径失败: ${e.message}")
        }
    }

    /**
     * 清理已处理的路径缓存
     */
    fun clear() {
        processedPaths.clear()
        prefs.edit().remove(KEY_PROCESSED_PATHS).apply()
        LoggerPlugin.info(TAG, "已清空所有已处理路径缓存")
    }
}
