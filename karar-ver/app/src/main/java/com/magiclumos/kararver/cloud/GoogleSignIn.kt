package com.magiclumos.kararver.cloud

import android.content.Context
import androidx.credentials.CredentialManager
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.NoCredentialException
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import java.security.SecureRandom

sealed interface GoogleSignInResult {
    data class Token(val idToken: String) : GoogleSignInResult
    data object Canceled : GoogleSignInResult
    data object NoAccount : GoogleSignInResult
    data class Failed(val reason: String) : GoogleSignInResult
}

/** Credential Manager ile “Google ile oturum aç”. Yalnızca kullanıcı düğmeye bastığında çağrılır. */
object GoogleSignIn {
    suspend fun requestIdToken(activityContext: Context, webClientId: String): GoogleSignInResult {
        if (webClientId.isBlank()) return GoogleSignInResult.Failed("not_configured")
        val nonce = ByteArray(16).also { SecureRandom().nextBytes(it) }.joinToString("") { "%02x".format(it) }
        val option = GetSignInWithGoogleOption.Builder(webClientId).setNonce(nonce).build()
        val request = GetCredentialRequest.Builder().addCredentialOption(option).build()
        return try {
            val cred = CredentialManager.create(activityContext).getCredential(activityContext, request).credential
            if (cred is CustomCredential && cred.type == GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL) {
                GoogleSignInResult.Token(GoogleIdTokenCredential.createFrom(cred.data).idToken)
            } else {
                GoogleSignInResult.Failed("unexpected_credential")
            }
        } catch (e: GetCredentialCancellationException) {
            GoogleSignInResult.Canceled
        } catch (e: NoCredentialException) {
            GoogleSignInResult.NoAccount
        } catch (e: GetCredentialException) {
            GoogleSignInResult.Failed(e.type)
        }
    }
}
