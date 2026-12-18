package io.github.farpat.family_games

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.plugin.common.EventChannel

/// Tells "down" when the screen turns to the floor and "up" when it turns to
/// the ceiling. The phone must come back upright before the next tilt.
class Tilt(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors = context.getSystemService(SensorManager::class.java)
    private var sink: EventChannel.EventSink? = null
    private var upright = false

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        upright = false
        val sensor = sensors.getDefaultSensor(Sensor.TYPE_GRAVITY)
            ?: sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
            ?: return
        sensors.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME)
    }

    override fun onCancel(arguments: Any?) {
        sensors.unregisterListener(this)
        sink = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        // Along the line out of the screen: about 0 when the phone stands
        // on the forehead, -9.8 when the screen faces the floor.
        val z = event.values[2]
        when {
            z > -UPRIGHT && z < UPRIGHT -> upright = true
            !upright -> Unit
            z < -TILTED -> tell("down")
            z > TILTED -> tell("up")
        }
    }

    private fun tell(direction: String) {
        upright = false
        sink?.success(direction)
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) = Unit

    private companion object {
        const val UPRIGHT = 4f
        const val TILTED = 7.5f
    }
}
