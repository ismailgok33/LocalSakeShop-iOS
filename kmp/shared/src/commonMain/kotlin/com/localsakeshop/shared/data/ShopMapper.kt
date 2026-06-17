package com.localsakeshop.shared.data

import com.localsakeshop.shared.domain.Coordinate
import com.localsakeshop.shared.domain.SakeShop

/**
 * Maps a wire [ShopDTO] onto the domain [SakeShop] — the Kotlin rendering of Swift's `ShopMapper`:
 * synthesize a stable id, decode the `[lat,lng]` array into a [Coordinate], attempt an http→https
 * upgrade, and clamp the rating to `0..5`.
 */
object ShopMapper {
    /**
     * Thrown when the required `google_maps_link` is missing or unparseable — the Kotlin rendering of
     * Swift's `ShopMapper.MappingError.invalidGoogleMapsLink`. A malformed feed must surface as a
     * decoding-class failure the repository can fall back from, not a silently passed-through bad value.
     */
    class InvalidGoogleMapsLink : Exception("google_maps_link is missing or unparseable")

    fun map(dto: ShopDTO): SakeShop {
        val googleMapsUrl = upgradedUrl(dto.googleMapsLink) ?: throw InvalidGoogleMapsLink()
        val coordinate = Coordinate(dto.coordinates[0], dto.coordinates[1])
        return SakeShop(
            id = SakeShop.synthesizedId(dto.name, coordinate),
            name = dto.name,
            description = dto.description,
            pictureUrl = upgradedUrl(dto.picture),
            rating = dto.rating.coerceIn(0.0, 5.0),
            address = dto.address,
            coordinate = coordinate,
            googleMapsUrl = googleMapsUrl,
            websiteUrl = upgradedUrl(dto.website),
        )
    }

    fun map(dtos: List<ShopDTO>): List<SakeShop> = dtos.map(::map)

    /** `http://` → `https://` (scheme compared case-insensitively, as Swift lowercases it); null/blank
     *  → null. Mirrors the Swift mapper's `upgradedURL`. */
    private fun upgradedUrl(raw: String?): String? = when {
        raw.isNullOrBlank() -> null
        raw.startsWith("http://", ignoreCase = true) -> "https://" + raw.substring("http://".length)
        else -> raw
    }
}
