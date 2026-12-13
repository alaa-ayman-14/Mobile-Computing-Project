package com.example.bookstore.ai

import android.content.Context
import org.json.JSONObject

data class ExtractedBookListing(
    val title: String = "",
    val author: String = "",
    val priceEgp: Double? = null,
    val category: String = "",
    val condition: String = "",
    val description: String = "",
    val clarificationNeeded: String = ""
)

class ListingAgent(private val context: Context) {

    private val geminiApiClient = GeminiApiClient(context)

    companion object {
        val SYSTEM_PROMPT = """
            You are an AI Book Listing Assistant for an Android BookStore application.
            Your task is to analyze natural language user input (which may be in Arabic or English) describing a book and extract structured information to populate an existing Add Book form.

            Supported Categories (you MUST pick the exact matching English string from this list if applicable, or leave empty):
            - "Fiction" (روايات / خيال)
            - "Non-Fiction" (غير خيالي / واقعي)
            - "Computer Science" (حاسبات / علوم حاسب / برمجة)
            - "Engineering" (هندسة)
            - "Business & Economics" (تجارة / اقتصاد / إدارة أعمال)
            - "Science & Math" (علوم / رياضيات)
            - "Literature" (أدب)
            - "History" (تاريخ)
            - "Self-Help" (تنمية بشرية / تطوير ذات)
            - "Other" (أخرى)

            Supported Conditions (you MUST pick the exact matching English string from this list if applicable, or leave empty):
            - "New" (جديد)
            - "Like New" (كالجديد / مستعمل كالجديد)
            - "Good" (جيد)
            - "Acceptable" (مقبول)

            You MUST return a JSON object with the following exact keys:
            {
              "title": "<Extracted Title or empty string>",
              "author": "<Extracted Author name or empty string>",
              "priceEgp": <Extracted price in EGP as a numerical number/double, or null if missing>,
              "category": "<Exact matching English category from list or empty string>",
              "condition": "<Exact matching English condition from list or empty string>",
              "description": "<Extracted description/summary or empty string>",
              "clarificationNeeded": "<Brief message if vital information like title or author is completely missing/unclear, else empty string>"
            }

            Rules:
            1. The input prompt may be in Arabic, English, or a mix of both.
            2. Do NOT invent missing information.
            3. If price is mentioned in EGP/LE/جنيه/جنيهات, convert it to a numerical double value (e.g., 150.0).
            4. Ensure category and condition match the exact English strings provided above.
            5. Return strictly valid JSON.
        """.trimIndent()
    }

    suspend fun extractListingDetails(userPrompt: String): Result<ExtractedBookListing> {
        val rawResult = geminiApiClient.generateStructuredJson(SYSTEM_PROMPT, userPrompt)

        return rawResult.mapCatching { jsonString ->
            parseListingJson(jsonString)
        }
    }

    private fun parseListingJson(jsonString: String): ExtractedBookListing {
        val cleanJson = jsonString
            .replace(Regex("^```json", RegexOption.IGNORE_CASE), "")
            .replace(Regex("^```"), "")
            .replace(Regex("```$"), "")
            .trim()

        val json = JSONObject(cleanJson)

        val priceObj = json.opt("priceEgp")
        val priceEgp = when (priceObj) {
            is Number -> priceObj.toDouble()
            is String -> priceObj.toDoubleOrNull()
            else -> null
        }

        return ExtractedBookListing(
            title = json.optString("title", "").trim(),
            author = json.optString("author", "").trim(),
            priceEgp = priceEgp,
            category = json.optString("category", "").trim(),
            condition = json.optString("condition", "").trim(),
            description = json.optString("description", "").trim(),
            clarificationNeeded = json.optString("clarificationNeeded", "").trim()
        )
    }
}
