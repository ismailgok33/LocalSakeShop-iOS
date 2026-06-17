package com.localsakeshop.shared.domain

import kotlin.math.abs
import kotlin.math.round

/**
 * A sake shop. The source data has no `id`, so identity is synthesized from name + coordinate —
 * see [synthesizedId]. The Kotlin rendering of the Swift `SakeShop` entity; pure Kotlin with no
 * framework imports, so the dependency rule holds identically in `commonMain`.
 */
data class SakeShop(
    val id: String,
    val name: String,
    val description: String,
    val pictureUrl: String?,
    val rating: Double,
    val address: String,
    val coordinate: Coordinate,
    val googleMapsUrl: String,
    val websiteUrl: String?,
) {
    companion object {
        /**
         * Deterministic, stable identity for a shop with no `id` in the source data. Keeps
         * letters/digits of any script (so CJK names survive — `Char.isLetterOrDigit()` matches the
         * Swift `CharacterSet.alphanumerics`) and appends the coordinate. Mirrors `SakeShop.synthesizedID`.
         */
        fun synthesizedId(name: String, coordinate: Coordinate): String {
            val slug = name.lowercase()
                .map { if (it.isLetterOrDigit()) it else '-' }
                .joinToString("")
                .split('-')
                .filter { it.isNotEmpty() }
                .joinToString("-")
            return "$slug-${fiveDecimals(coordinate.latitude)}-${fiveDecimals(coordinate.longitude)}"
        }

        /** Formats to 5 decimals without platform string APIs, keeping this `commonMain`-pure. */
        private fun fiveDecimals(value: Double): String {
            val scaled = round(value * 100_000.0).toLong()
            val frac = abs(scaled % 100_000).toString().padStart(5, '0')
            return "${scaled / 100_000}.$frac"
        }
    }
}
