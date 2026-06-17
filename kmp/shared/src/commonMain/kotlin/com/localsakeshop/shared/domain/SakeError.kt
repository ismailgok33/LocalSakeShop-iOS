package com.localsakeshop.shared.domain

/**
 * Domain error taxonomy — the Kotlin rendering of the Swift `SakeError` enum as a `sealed class`, so
 * the presentation layer can exhaustively map it to a user-facing message.
 */
sealed class SakeError : Exception() {
    data object Offline : SakeError()
    data object Decoding : SakeError()
    data class Server(val status: Int) : SakeError()
    data object Unknown : SakeError()
}
