package com.localsakeshop.shared.domain

/**
 * Use case: fetch the list of sake shops. `operator fun invoke` mirrors Swift's `callAsFunction`, so a
 * Compose screen calls `getSakeShops()` exactly as SwiftUI's `ShopListViewModel` does. A seam for future
 * sorting/filtering, kept thin for now.
 */
class GetSakeShops(private val repository: SakeShopRepository) {
    suspend operator fun invoke(): List<SakeShop> = repository.shops()
}
