package com.magiclumos.kararver.cloud

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonObject

/** docs/api/API.md ile birebir eşleşen veri aktarım nesneleri. */

@Serializable data class ApiErrorBody(val error: ApiErrorDetail)
@Serializable data class ApiErrorDetail(val code: String, val message: String = "")

@Serializable
data class RemoteConfig(
    val minSupportedVersionCode: Int = 0,
    val latestVersionCode: Int = 0,
    val policyVersion: String = "",
    val flags: Flags = Flags(),
) {
    @Serializable data class Flags(val cloudSync: Boolean = false, val ai: Boolean = false, val billing: Boolean = false)
}

@Serializable data class GoogleSignInRequest(val idToken: String)
@Serializable data class RefreshRequest(val refreshToken: String)

@Serializable
data class SessionDto(
    val accessToken: String,
    val accessTokenExpiresAt: Long,
    val refreshToken: String,
    val refreshTokenExpiresAt: Long,
    val user: UserDto,
)

@Serializable data class UserDto(val id: String, val createdAt: Long)

@Serializable data class ConsentsDto(val cloudSync: Boolean = false, val ai: Boolean = false, val updatedAt: Long = 0)

@Serializable
data class ConsentsUpdate(val cloudSync: Boolean? = null, val ai: Boolean? = null, val policyVersion: String)

@Serializable
data class EntitlementDto(
    val premium: Boolean = false,
    val state: String = "none",
    val productId: String? = null,
    val expiresAt: Long? = null,
    val autoRenewing: Boolean = false,
    val features: List<String> = emptyList(),
)

@Serializable
data class MeDto(val id: String, val createdAt: Long, val consents: ConsentsDto, val entitlement: EntitlementDto)

@Serializable
data class SyncChange(
    val collection: String,
    val id: String,
    val baseVersion: Long,
    val deleted: Boolean,
    val payload: JsonObject?,
)

@Serializable data class PushRequest(val changes: List<SyncChange>)

@Serializable
data class SyncDoc(
    val collection: String,
    val id: String,
    val version: Long,
    val deleted: Boolean,
    val updatedAt: Long,
    val payload: JsonObject? = null,
)

@Serializable
data class PushResult(
    val id: String,
    val status: String,
    val version: Long? = null,
    val updatedAt: Long? = null,
    val server: SyncDoc? = null,
)

@Serializable data class PushResponse(val results: List<PushResult>)
@Serializable data class ChangesResponse(val changes: List<SyncDoc>, val cursor: String? = null, val hasMore: Boolean = false)

@Serializable data class VerifyPurchaseRequest(val productId: String, val purchaseToken: String)

@Serializable
data class AiInput(
    val title: String,
    val options: List<String> = emptyList(),
    val criteria: List<String> = emptyList(),
    val notes: String? = null,
)

@Serializable data class AiRequest(val task: String, val locale: String, val input: AiInput)

@Serializable
data class AiSuggestion(val text: String, val kind: String = "", val forOption: String? = null, val reason: String? = null)

@Serializable
data class AiResponse(
    val status: String,
    val riskCategory: String? = null,
    val suggestions: List<AiSuggestion> = emptyList(),
    val uncertainty: String = "",
    val disclaimer: String = "",
    val model: String = "",
)

@Serializable data class TelemetryEvent(val name: String, val props: Map<String, String> = emptyMap())
@Serializable data class TelemetryBatch(val installId: String, val appVersion: Int, val events: List<TelemetryEvent>)

@Serializable
data class ErrorReport(
    val installId: String,
    val appVersion: Int,
    val osApi: Int,
    val errorType: String,
    val stackHash: String,
    val screen: String? = null,
)
