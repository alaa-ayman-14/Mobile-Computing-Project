package com.example.bookstore.repository

import com.example.bookstore.validation.BookLogicValidator

interface BookDataSource {
    fun existsByTitle(title: String): Boolean
    fun insertBook(title: String, author: String, priceInPiastres: Long): Boolean
    fun getBooksCount(): Int
    fun deleteBookByTitle(title: String): Boolean
}

interface FavoritesDataSource {
    fun isFavorite(userId: String, bookId: Int): Boolean
    fun addFavorite(userId: String, bookId: Int): Boolean
    fun removeFavorite(userId: String, bookId: Int): Boolean
    fun getFavoritesCount(userId: String): Int
}

class BookCatalogRepository(
    private val dataSource: BookDataSource
) {
    private val validator = BookLogicValidator()

    fun addBookListing(
        title: String,
        author: String,
        priceEgp: Double,
        condition: String
    ): Boolean {
        if (!validator.isValidBookListing(title, author, priceEgp, condition)) {
            return false
        }
        val cleanTitle = title.trim()
        if (dataSource.existsByTitle(cleanTitle)) {
            return false
        }
        val piastres = validator.egpToPiastres(priceEgp)
        return dataSource.insertBook(cleanTitle, author.trim(), piastres)
    }

    fun getCatalogSummary(): String {
        val count = dataSource.getBooksCount()
        return "Total books available: $count"
    }

    fun removeBook(title: String): Boolean {
        val cleanTitle = title.trim()
        if (cleanTitle.isEmpty() || !dataSource.existsByTitle(cleanTitle)) {
            return false
        }
        return dataSource.deleteBookByTitle(cleanTitle)
    }
}

class FavoritesRepository(
    private val favoritesDataSource: FavoritesDataSource
) {
    fun toggleFavorite(userId: String, bookId: Int): Boolean {
        val cleanUser = userId.trim()
        if (cleanUser.isEmpty() || bookId <= 0) {
            return false
        }
        return if (favoritesDataSource.isFavorite(cleanUser, bookId)) {
            favoritesDataSource.removeFavorite(cleanUser, bookId)
            false
        } else {
            favoritesDataSource.addFavorite(cleanUser, bookId)
            true
        }
    }

    fun getUserFavoritesSummary(userId: String): String {
        val cleanUser = userId.trim()
        if (cleanUser.isEmpty()) {
            return "No user logged in"
        }
        val count = favoritesDataSource.getFavoritesCount(cleanUser)
        return "Saved books: $count"
    }
}