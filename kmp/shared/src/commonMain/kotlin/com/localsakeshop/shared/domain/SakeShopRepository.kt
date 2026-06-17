package com.localsakeshop.shared.domain

/**
 * Source of sake shops. Implemented in the data layer; the domain only knows this interface — the
 * Kotlin rendering of Swift's `SakeShopRepository` protocol. `suspend` mirrors Swift's `async throws`.
 */
interface SakeShopRepository {
    suspend fun shops(): List<SakeShop>
}
