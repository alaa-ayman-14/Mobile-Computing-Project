package com.example.bookstore.validation

class BookLogicValidator {

    private val validConditions = listOf("New", "Like New", "Good", "Fair")

    // search&filter
    fun matchesBookFilter(
        bookTitle: String,
        bookAuthor: String,
        bookCategory: String,
        searchQuery: String,
        selectedCategory: String?
    ): Boolean {
        val cleanQuery = searchQuery.trim()
        val matchesText = cleanQuery.isEmpty() ||
                bookTitle.contains(cleanQuery, ignoreCase = true) ||
                bookAuthor.contains(cleanQuery, ignoreCase = true)

        val matchesCategory = selectedCategory.isNullOrBlank() ||
                selectedCategory.equals("All", ignoreCase = true) ||
                bookCategory.equals(selectedCategory, ignoreCase = true)

        return matchesText && matchesCategory
    }

    //listing&price
    fun isValidBookListing(
        title: String,
        author: String,
        priceEgp: Double,
        condition: String
    ): Boolean {
        if (title.trim().isEmpty() || author.trim().isEmpty()) return false
        if (priceEgp <= 0.0) return false
        if (!validConditions.contains(condition)) return false
        return true
    }

    //egp to 2ersh
    fun egpToPiastres(priceEgp: Double): Long {
        if (priceEgp < 0.0) {
            throw IllegalArgumentException("Book price cannot be negative")
        }
        return Math.round(priceEgp * 100)
    }

    // login & register
    fun isValidLogin(email: String, password: String): Boolean {
        val cleanEmail = email.trim()
        if (cleanEmail.isEmpty() || password.isEmpty()) return false
        if (!cleanEmail.contains("@") || !cleanEmail.contains(".")) return false
        if (password.length < 4) return false
        return true
    }

    fun isValidRegistration(username: String, password: String, confirmPassword: String): Boolean {
        if (username.trim().isEmpty() || password.isEmpty() || confirmPassword.isEmpty()) {
            return false
        }
        if (password != confirmPassword) {
            return false
        }
        val digitCount = password.count { it.isDigit() }
        return digitCount >= 2
    }
}