
package com.example.bookstore.ai

import android.content.Context
import com.example.bookstore.BuildConfig
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.TimeUnit

class GeminiApiClient(private val context: Context) {

    private val client = OkHttpClient.Builder()
        .connectTimeout(30, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)
        .build()

    companion object {

        private val MODEL_CANDIDATES = listOf(
            "gemini-3.5-flash-lite"
        )

        fun getApiKey(): String {
            return "AQ.Ab8RN6LJDbNlFaOhqAPYshJhPaQqEBQALmE_SnNQNJKBp1dsEQ"
        }
    }

    suspend fun generateStructuredJson(
        systemPrompt: String,
        userPrompt: String
    ): Result<String> = withContext(Dispatchers.IO) {

        val apiKey = getApiKey()

        if (apiKey.isBlank()) {
            return@withContext Result.failure(
                IllegalStateException("Gemini API key is not configured.")
            )
        }

        var lastException: Exception? = null

        for (modelName in MODEL_CANDIDATES) {
            try {
                val url =
                    "https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey"

                val jsonBody = JSONObject().apply {

                    put(
                        "system_instruction",
                        JSONObject().apply {
                            put(
                                "parts",
                                JSONArray().put(
                                    JSONObject().put("text", systemPrompt)
                                )
                            )
                        }
                    )

                    put(
                        "contents",
                        JSONArray().put(
                            JSONObject().apply {
                                put("role", "user")
                                put(
                                    "parts",
                                    JSONArray().put(
                                        JSONObject().put("text", userPrompt)
                                    )
                                )
                            }
                        )
                    )

                    put(
                        "generationConfig",
                        JSONObject().apply {
                            put("response_mime_type", "application/json")
                        }
                    )
                }

                val requestBody = jsonBody.toString()
                    .toRequestBody(
                        "application/json; charset=utf-8".toMediaType()
                    )

                val request = Request.Builder()
                    .url(url)
                    .post(requestBody)
                    .build()

                val response = client.newCall(request).execute()
                val responseString = response.body?.string().orEmpty()

                if (response.isSuccessful) {

                    val jsonResponse = JSONObject(responseString)
                    val candidates = jsonResponse.optJSONArray("candidates")

                    if (candidates != null && candidates.length() > 0) {

                        val content = candidates
                            .getJSONObject(0)
                            .optJSONObject("content")

                        val parts = content?.optJSONArray("parts")
                        val text = parts?.optJSONObject(0)?.optString("text")

                        if (!text.isNullOrBlank()) {
                            return@withContext Result.success(text)
                        }
                    }

                    lastException = Exception(
                        "Model $modelName returned an empty response."
                    )

                } else {

                    val errorMsg = try {
                        JSONObject(responseString)
                            .getJSONObject("error")
                            .getString("message")
                    } catch (e: Exception) {
                        "HTTP ${response.code}: ${response.message}"
                    }

                    lastException = Exception("Model $modelName: $errorMsg")
                }

            } catch (e: Exception) {
                lastException = e
            }
        }

        Result.failure(
            lastException ?: Exception(
                "Gemini API request failed. Please check your internet connection and API key."
            )
        )
    }
}
