package com.localsakeshop.shared.data

import com.localsakeshop.shared.domain.Coordinate
import com.localsakeshop.shared.domain.SakeShop

/**
 * Maps a wire [ShopDTO] onto the domain [SakeShop] — the Kotlin rendering of Swift's `ShopMapper`:
 * synthesize a stable id, decode the `[lat,lng]` array into a [Coordinate], attempt an http→https
 * upgrade, and clamp the rating to `0..5`.
 */
object ShopMapper {
    fun map(dto: ShopDTO): SakeShop {
        val coordinate = Coordinate(dto.coordinates[0], dto.coordinates[1])
        return SakeShop(
            id = SakeShop.synthesizedId(dto.name, coordinate),
            name = dto.name,
            description = dto.description,
            pictureUrl = upgradedUrl(dto.picture),
            rating = dto.rating.coerceIn(0.0, 5.0),
            address = dto.address,
            coordinate = coordinate,
            googleMapsUrl = upgradedUrl(dto.googleMapsLink) ?: dto.googleMapsLink,
            websiteUrl = upgradedUrl(dto.website),
        )
    }

    fun map(dtos: List<ShopDTO>): List<SakeShop> = dtos.map(::map)

    /** `http://` → `https://`; null/blank → null. Mirrors the Swift mapper's `upgradedURL`. */
    private fun upgradedUrl(raw: String?): String? = when {
        raw.isNullOrBlank() -> null
        raw.startsWith("http://") -> "https://" + raw.removePrefix("http://")
        else -> raw
    }
}
