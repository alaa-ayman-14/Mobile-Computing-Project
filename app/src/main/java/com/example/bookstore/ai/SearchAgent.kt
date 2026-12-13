package com.example.bookstore.ai

import android.content.Context
import org.json.JSONObject

data class ExtractedSearchFilters(
    val searchQuery: String = "",
    val category: String = "All",
    val condition: String = "All",
    val priceFilterKey: String = "ALL",
    val sortByKey: String = "CATEGORY_SECTIONS",
    val clarificationNeeded: String = ""
)

class SearchAgent(private val context: Context) {

    private val geminiApiClient = GeminiApiClient(context)

    companion object {
        val SYSTEM_PROMPT = """
            You are an AI Book Search Assistant for an Android BookStore application.
            Your task is to analyze natural language search queries (which may be in Arabic or English) and extract search filter parameters that match the existing app filter options.

            Supported Categories (MUST be one of these exact English strings):
            - "All"
            - "Fiction" (روايات / خيال)
            - "Non-Fiction" (واقعي)
            - "Computer Science" (حاسبات / برمجة)
            - "Engineering" (هندسة)
            - "Business & Economics" (تجارة / اقتصاد)
            - "Science & Math" (علوم / رياضيات)
            - "Literature" (أدب)
            - "History" (تاريخ)
            - "Self-Help" (تنمية بشرية / تطوير ذات)
            - "Other" (أخرى)

            Supported Conditions (MUST be one of these exact English strings):
            - "All"
            - "New" (جديد)
            - "Like New" (كالجديد)
            - "Good" (جيد)
            - "Acceptable" (مقبول)

            Supported Price Filter Keys (MUST be one of these exact keys):
            - "ALL" (For all price ranges or when unspecified / الكل)
            - "UNDER_200" (For under EGP 200 / رخيص / اقل من 200)
            - "BETWEEN_200_AND_400" (For prices between EGP 200 and 400 / بين 200 و 400)
            - "OVER_400" (For prices over EGP 400 / غالي / اكثر من 400)

            Supported Sort Option Keys (MUST be one of these exact keys):
            - "CATEGORY_SECTIONS" (Default view)
            - "PRICE_LOW_TO_HIGH" (من الأرخص للأغلى)
            - "PRICE_HIGH_TO_LOW" (من الأغلى للأرخص)
            - "TITLE_A_TO_Z"
            - "TITLE_Z_TO_A"
            - "AUTHOR_A_TO_Z"
            - "AUTHOR_Z_TO_A"
            - "NEWEST_FIRST" (الأحدث)
            - "OLDEST_FIRST" (الأقدم)

            You MUST return a JSON object with the following exact keys:
            {
              "searchQuery": "<Extracted title or author search keyword or empty string>",
              "category": "<Exact category English string from list or 'All'>",
              "condition": "<Exact condition English string from list or 'All'>",
              "priceFilterKey": "<One of: 'ALL', 'UNDER_200', 'BETWEEN_200_AND_400', 'OVER_400'>",
              "sortByKey": "<One of the supported sort option keys or 'CATEGORY_SECTIONS'>",
              "clarificationNeeded": "<Brief message if query is completely unclear, else empty string>"
            }

            Rules:
            1. The query may be in Arabic or English (e.g. "عايز كتاب برمجة اقل من 200" -> searchQuery: "", category: "Computer Science", priceFilterKey: "UNDER_200").
            2. Do NOT generate or invent book results.
            3. Map terms like 'رخيص', 'budget', 'اقل من 200' to appropriate price filter keys.
            4. Extract relevant search terms into 'searchQuery'.
            5. Return strictly valid JSON.
        """.trimIndent()
    }

    suspend fun extractSearchFilters(userPrompt: String): Result<ExtractedSearchFilters> {
        val rawResult = geminiApiClient.generateStructuredJson(SYSTEM_PROMPT, userPrompt)

        return rawResult.mapCatching { jsonString ->
            parseSearchJson(jsonString)
        }
    }

    private fun parseSearchJson(jsonString: String): ExtractedSearchFilters {
        val cleanJson = jsonString
            .replace(Regex("^```json", RegexOption.IGNORE_CASE), "")
            .replace(Regex("^```"), "")
            .replace(Regex("```$"), "")
            .trim()

        val json = JSONObject(cleanJson)

        return ExtractedSearchFilters(
            searchQuery = json.optString("searchQuery", "").trim(),
            category = json.optString("category", "All").trim(),
            condition = json.optString("condition", "All").trim(),
            priceFilterKey = json.optString("priceFilterKey", "ALL").trim(),
            sortByKey = json.optString("sortByKey", "CATEGORY_SECTIONS").trim(),
            clarificationNeeded = json.optString("clarificationNeeded", "").trim()
        )
    }
}
