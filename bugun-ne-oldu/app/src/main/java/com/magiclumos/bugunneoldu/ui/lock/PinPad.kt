package com.magiclumos.bugunneoldu.ui.lock

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.Backspace
import androidx.compose.material.icons.outlined.Fingerprint
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.magiclumos.bugunneoldu.R

@Composable
fun PinDots(length: Int, max: Int = 6) {
    val description = stringResource(R.string.cd_pin_progress, length)
    Row(horizontalArrangement = Arrangement.spacedBy(14.dp), modifier = Modifier.semantics { contentDescription = description }) {
        repeat(max) { i ->
            Box(
                Modifier
                    .size(14.dp)
                    .then(
                        if (i < length) Modifier.background(MaterialTheme.colorScheme.primary, CircleShape)
                        else Modifier.border(2.dp, MaterialTheme.colorScheme.outline, CircleShape),
                    ),
            )
        }
    }
}

/** Ekran okuyucuyla da kullanılabilen sayısal tuş takımı (her tuş 72 dp). */
@Composable
fun PinPad(
    onDigit: (Char) -> Unit,
    onDelete: () -> Unit,
    enabled: Boolean = true,
    onBiometric: (() -> Unit)? = null,
) {
    val rows = listOf("123", "456", "789")
    Column(verticalArrangement = Arrangement.spacedBy(12.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        rows.forEach { row ->
            Row(horizontalArrangement = Arrangement.spacedBy(20.dp)) {
                row.forEach { c -> Key(c, enabled, onDigit) }
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(20.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(72.dp), contentAlignment = Alignment.Center) {
                if (onBiometric != null) {
                    IconButton(onClick = onBiometric, modifier = Modifier.size(72.dp)) {
                        Icon(Icons.Outlined.Fingerprint, contentDescription = stringResource(R.string.lock_use_biometric), modifier = Modifier.size(32.dp))
                    }
                }
            }
            Key('0', enabled, onDigit)
            IconButton(onClick = onDelete, modifier = Modifier.size(72.dp), enabled = enabled) {
                Icon(Icons.AutoMirrored.Outlined.Backspace, contentDescription = stringResource(R.string.cd_delete_digit))
            }
        }
    }
}

@Composable
private fun Key(c: Char, enabled: Boolean, onDigit: (Char) -> Unit) {
    FilledTonalButton(
        onClick = { onDigit(c) },
        enabled = enabled,
        shape = CircleShape,
        modifier = Modifier.size(72.dp),
    ) {
        Text(c.toString(), fontSize = 24.sp, style = MaterialTheme.typography.titleLarge)
    }
}
