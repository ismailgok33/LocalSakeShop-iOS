package com.localsakeshop.shared.domain

/**
 * A geographic coordinate, decoded from the wire's `[latitude, longitude]` array (see ShopMapper).
 * Pure Kotlin — the Kotlin rendering of the Swift `Coordinate` value object.
 */
data class Coordinate(val latitude: Double, val longitude: Double)
