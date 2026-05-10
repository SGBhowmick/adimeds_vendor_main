package com.adhimedsvendor.application

import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    private fun createNotificationChannel() {
        // Channels are only required for Android O (API 26) and above
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            
            // 1. Get resources from strings.xml
            // Ensure these string IDs exist in your res/values/strings.xml
            val channelId = getString(R.string.notification_channel_id)
            val channelName = getString(R.string.notification_channel_name)
            val channelDesc = getString(R.string.notification_channel_desc)

            // 2. Define the sound URI
            // IMPORTANT: The file 'vendor_notifi.mp3' must be in 'res/raw/' folder.
            // Do NOT include the file extension in the URI string.
            val soundUri = Uri.parse("android.resource://${packageName}/raw/vendor_notifi")

            // 3. Create Audio Attributes
            val audioAttributes = AudioAttributes.Builder()
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .build()

            // 4. Create the Channel
            // IMPORTANCE_HIGH ensures the sound plays and heads-up notification shows
            val channel = NotificationChannel(channelId, channelName, NotificationManager.IMPORTANCE_HIGH)
            
            channel.description = channelDesc
            channel.setSound(soundUri, audioAttributes)
            channel.enableVibration(true)

            // 5. Register the channel
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }
}