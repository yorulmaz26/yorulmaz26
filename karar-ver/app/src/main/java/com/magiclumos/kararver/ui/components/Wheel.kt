package com.magiclumos.kararver.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.sp
import com.magiclumos.kararver.domain.WheelMath
import com.magiclumos.kararver.ui.theme.WheelColors

/**
 * Karar çarkı. [rotation] derece cinsinden saat yönünde dönüş; gösterge üstte sabittir.
 * Sonuç bu bileşende belirlenmez, yalnızca çizilir.
 */
@Composable
fun DecisionWheel(
    labels: List<String>,
    rotation: Float,
    modifier: Modifier = Modifier,
    palette: List<Pair<Color, Color>> = WheelColors,
) {
    val measurer = rememberTextMeasurer()
    val outline = MaterialTheme.colorScheme.outline
    val pointer = MaterialTheme.colorScheme.onSurface
    val hub = MaterialTheme.colorScheme.surface
    Box(modifier.fillMaxWidth().aspectRatio(1f)) {
        Canvas(Modifier.fillMaxWidth().aspectRatio(1f)) {
            val count = labels.size.coerceAtLeast(1)
            val radius = size.minDimension / 2f * 0.92f
            val center = Offset(size.width / 2f, size.height / 2f)
            val sweep = WheelMath.sweep(count)
            val fontSize = when {
                count <= 4 -> 16.sp
                count <= 8 -> 14.sp
                count <= 16 -> 12.sp
                else -> 10.sp
            }
            rotate(rotation, center) {
                for (i in 0 until count) {
                    // Dilim i, üstten (−90°) başlayarak saat yönünde çizilir.
                    val start = -90f + i * sweep
                    val (bg, fg) = palette[paletteIndex(i, count, palette.size)]
                    drawArc(
                        color = bg, startAngle = start, sweepAngle = sweep, useCenter = true,
                        topLeft = Offset(center.x - radius, center.y - radius), size = Size(radius * 2, radius * 2),
                    )
                    if (labels.isNotEmpty()) {
                        val layout = measurer.measure(
                            text = labels[i],
                            style = TextStyle(color = fg, fontSize = fontSize, fontWeight = FontWeight.SemiBold),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            constraints = Constraints(maxWidth = (radius * 0.68f).toInt().coerceAtLeast(1)),
                        )
                        // Metin, dilimin ortası boyunca merkezden dışa doğru yazılır.
                        val mid = start + sweep / 2f
                        // Sol yarıdaki dilimlerde metin ters görünmesin diye 180° çevrilir.
                        val screenAngle = WheelMath.mod360(mid + rotation)
                        val flip = screenAngle > 90f && screenAngle < 270f
                        rotate(if (flip) mid + 180f else mid, center) {
                            val x = if (flip) center.x - radius * 0.26f - layout.size.width else center.x + radius * 0.26f
                            translate(x, center.y - layout.size.height / 2f) {
                                drawText(layout)
                            }
                        }
                    }
                }
                drawCircle(outline, radius, center, style = Stroke(width = 2f))
            }
            drawCircle(hub, radius * 0.11f, center)
            drawCircle(outline, radius * 0.11f, center, style = Stroke(width = 2f))
            val p = Path().apply {
                moveTo(center.x - radius * 0.07f, 0f)
                lineTo(center.x + radius * 0.07f, 0f)
                lineTo(center.x, radius * 0.16f)
                close()
            }
            drawPath(p, pointer)
        }
    }
}

/** Komşu dilimlerin (ilk ve son dahil) aynı renkte olmamasını sağlar. */
internal fun paletteIndex(i: Int, count: Int, paletteSize: Int): Int {
    val idx = i % paletteSize
    return if (i == count - 1 && count > 1 && idx == 0) (idx + 1) % paletteSize else idx
}
