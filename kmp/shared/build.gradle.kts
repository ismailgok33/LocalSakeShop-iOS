// :shared — Kotlin Multiplatform module rendered from tech_specs/modules/sake-domain.md and
// tech_specs/02-data-contract.md. The pure-domain layer is compile-verified with `kotlinc` alone
// (see ../README.md); the full module (JVM + iOS targets, kotlinx.serialization) builds with Gradle.
plugins {
    kotlin("multiplatform") version "2.4.0"
    kotlin("plugin.serialization") version "2.4.0"
}

kotlin {
    jvm()
    iosArm64()
    iosSimulatorArm64()

    sourceSets {
        commonMain.dependencies {
            implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
        }
    }
}
