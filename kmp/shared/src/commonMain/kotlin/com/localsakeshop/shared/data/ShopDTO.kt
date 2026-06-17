package com.localsakeshop.shared.data

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/**
 * Wire DTO mirroring the shop JSON. `coordinates` is a `[lat, lng]` array (not an object) and there is
 * no `id` — both are handled in [ShopMapper]. The Kotlin rendering of Swift's `ShopDTO`, using
 * kotlinx.serialization where Swift uses `Decodable`.
 */
@Serializable
data class ShopDTO(
    val name: String,
    val description: String,
    val picture: String? = null,
    val rating: Double,
    val address: String,
    val coordinates: List<Double>,
    @SerialName("google_maps_link") val googleMapsLink: String,
    val website: String? = null,
)
