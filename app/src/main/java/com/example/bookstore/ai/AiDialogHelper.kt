package com.example.bookstore.ai

import android.content.Context
import android.view.LayoutInflater
import android.view.View
import android.widget.ProgressBar
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import com.example.bookstore.R
import com.google.android.material.button.MaterialButton
import com.google.android.material.textfield.TextInputEditText
import com.google.android.material.textfield.TextInputLayout
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

object AiDialogHelper {

    fun showAiPromptDialog(
        context: Context,
        coroutineScope: CoroutineScope,
        title: String,
        hint: String,
        sampleText: String,
        onProcessPrompt: suspend (prompt: String) -> Result<Unit>
    ) {
        val apiKey = GeminiApiClient.getApiKey()
        if (apiKey.isBlank() || apiKey == "YOUR_GEMINI_API_KEY_HERE") {
            Toast.makeText(
                context,
                "Please paste your Gemini API Key in GeminiApiClient.kt inside GEMINI_API_KEY.",
                Toast.LENGTH_LONG
            ).show()
            return
        }

        val dialogView = LayoutInflater.from(context).inflate(R.layout.dialog_ai_prompt, null)
        val tvDialogTitle = dialogView.findViewById<TextView>(R.id.tvAiDialogTitle)
        val tilPrompt = dialogView.findViewById<TextInputLayout>(R.id.tilAiPrompt)
        val etPrompt = dialogView.findViewById<TextInputEditText>(R.id.etAiPrompt)
        val tvSample = dialogView.findViewById<TextView>(R.id.tvAiSampleText)
        val progressBar = dialogView.findViewById<ProgressBar>(R.id.pbAiLoading)
        val tvError = dialogView.findViewById<TextView>(R.id.tvAiError)
        val btnSubmit = dialogView.findViewById<MaterialButton>(R.id.btnAiSubmit)

        tvDialogTitle.text = title
        tilPrompt.hint = hint
        tvSample.text = sampleText

        val dialog = AlertDialog.Builder(context)
            .setView(dialogView)
            .create()

        btnSubmit.setOnClickListener {
            val userPrompt = etPrompt.text?.toString()?.trim().orEmpty()
            if (userPrompt.isBlank()) {
                tilPrompt.error = "Please enter a description"
                return@setOnClickListener
            }

            tilPrompt.error = null
            tvError.visibility = View.GONE
            progressBar.visibility = View.VISIBLE
            btnSubmit.isEnabled = false
            etPrompt.isEnabled = false

            coroutineScope.launch {
                val result = onProcessPrompt(userPrompt)

                progressBar.visibility = View.GONE
                btnSubmit.isEnabled = true
                etPrompt.isEnabled = true

                result.onSuccess {
                    dialog.dismiss()
                }.onFailure { exception ->
                    tvError.text = exception.message ?: "An error occurred during processing."
                    tvError.visibility = View.VISIBLE
                }
            }
        }

        dialog.show()
    }
}
