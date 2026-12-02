package com.example.customer_booking_app

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/// Android Keystore-backed secure token storage matching iOS `KeychainService`.
class KeychainService(private val context: Context) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL_NAME = "com.serveeasy/keychain"
        private const val KEYSTORE_PROVIDER = "AndroidKeyStore"
        private const val KEY_ALIAS = "serveeasy_jwt_key"
        private const val PREFS_NAME = "serveeasy_secure_prefs"
        private const val PREF_TOKEN_KEY = "jwt_access_token"
        private const val PREF_IV_KEY = "jwt_access_token_iv"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
    }

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "saveToken" -> {
                val token = call.argument<String>("token")
                if (token == null) {
                    result.error("INVALID_ARGUMENTS", "Missing 'token' argument", null)
                    return
                }
                try {
                    saveToken(token)
                    result.success(null)
                } catch (e: Exception) {
                    result.error("KEYCHAIN_ERROR", e.message ?: "Failed to save token", null)
                }
            }
            "readToken" -> {
                try {
                    result.success(readToken())
                } catch (e: Exception) {
                    result.error("KEYCHAIN_ERROR", e.message ?: "Failed to read token", null)
                }
            }
            "deleteToken" -> {
                try {
                    deleteToken()
                    result.success(null)
                } catch (e: Exception) {
                    result.error("KEYCHAIN_ERROR", e.message ?: "Failed to delete token", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun getOrCreateSecretKey(): SecretKey {
        val keyStore = KeyStore.getInstance(KEYSTORE_PROVIDER).apply { load(null) }
        val existing = keyStore.getKey(KEY_ALIAS, null) as? SecretKey
        if (existing != null) return existing

        val keyGenerator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            KEYSTORE_PROVIDER
        )
        val spec = KeyGenParameterSpec.Builder(
            KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .build()
        keyGenerator.init(spec)
        return keyGenerator.generateKey()
    }

    private fun saveToken(token: String) {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateSecretKey())
        val encrypted = cipher.doFinal(token.toByteArray(Charsets.UTF_8))
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putString(PREF_TOKEN_KEY, Base64.encodeToString(encrypted, Base64.NO_WRAP))
            .putString(PREF_IV_KEY, Base64.encodeToString(cipher.iv, Base64.NO_WRAP))
            .apply()
    }

    private fun readToken(): String? {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val encodedToken = prefs.getString(PREF_TOKEN_KEY, null) ?: return null
        val encodedIv = prefs.getString(PREF_IV_KEY, null) ?: return null

        val cipher = Cipher.getInstance(TRANSFORMATION)
        val spec = GCMParameterSpec(128, Base64.decode(encodedIv, Base64.NO_WRAP))
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateSecretKey(), spec)
        val decrypted = cipher.doFinal(Base64.decode(encodedToken, Base64.NO_WRAP))
        return String(decrypted, Charsets.UTF_8)
    }

    private fun deleteToken() {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().remove(PREF_TOKEN_KEY).remove(PREF_IV_KEY).apply()
    }
}
