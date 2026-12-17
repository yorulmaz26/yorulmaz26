package com.magiclumos.kararver.ai

import com.magiclumos.kararver.cloud.AccountRepository
import com.magiclumos.kararver.cloud.AiInput
import com.magiclumos.kararver.cloud.AiRequest
import com.magiclumos.kararver.cloud.AiResponse
import com.magiclumos.kararver.cloud.ApiClient
import com.magiclumos.kararver.cloud.ApiException
import com.magiclumos.kararver.cloud.CloudState
import com.magiclumos.kararver.cloud.Features

enum class AiTask(val wire: String) { OPTIONS("options"), PROS_CONS("pros_cons"), CRITERIA("criteria"), SUMMARY("summary") }

/** AI kullanılamıyorsa nedeni (arayüz bunu açıkça gösterir; AI kapalıyken uygulama aynen çalışır). */
enum class AiBlock { NOT_CONFIGURED, DISABLED_REMOTELY, SIGN_IN, PREMIUM, CONSENT }

/**
 * AI yardımcısı: yalnızca kullanıcı bir düğmeye basıp gönderilecek metni önizledikten ve onayladıktan sonra
 * çağrılır. API anahtarı uygulamada YOKTUR; istek kendi backend'imize gider.
 */
class AiRepository(private val api: ApiClient?) {
    fun blockReason(state: CloudState, now: Long): AiBlock? = when {
        api == null -> AiBlock.NOT_CONFIGURED
        state.config?.flags?.ai == false -> AiBlock.DISABLED_REMOTELY
        !state.signedIn -> AiBlock.SIGN_IN
        !AccountRepository.hasFeature(state, Features.AI_ASSIST, now) -> AiBlock.PREMIUM
        !state.aiConsent -> AiBlock.CONSENT
        else -> null
    }

    /** Sunucuya gidecek alanların tam listesi; önizleme ekranında birebir gösterilir. */
    fun buildRequest(task: AiTask, locale: String, title: String, options: List<String>, criteria: List<String>, notes: String?) =
        AiRequest(
            task.wire, locale,
            AiInput(title.trim().take(200), options.map { it.trim() }.filter { it.isNotEmpty() }.take(20),
                criteria.map { it.trim() }.filter { it.isNotEmpty() }.take(20), notes?.trim()?.take(1000)?.ifEmpty { null }),
        )

    suspend fun send(request: AiRequest): Result<AiResponse> {
        val a = api ?: return Result.failure(ApiException("not_configured", 0))
        return runCatching { a.post("/v1/ai/assist", request, AiRequest.serializer(), AiResponse.serializer()) }
    }
}
