package com.example.bookstore.validation

import org.hamcrest.MatcherAssert.assertThat
import org.hamcrest.Matchers.equalTo
import org.hamcrest.Matchers.`is`
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class BookSearchAndPriceTest {

    private lateinit var validator: BookLogicValidator

    @Before
    fun setUp() {
        validator = BookLogicValidator()
    }

    @After
    fun tearDown() {
        //reset
    }

    @Test
    fun matchesBookFilter_matchingTitleAndCategory_returnsTrue() {
        val result = validator.matchesBookFilter(
            bookTitle = "Clean Code",
            bookAuthor = "Robert C. Martin",
            bookCategory = "Programming",
            searchQuery = "clean",
            selectedCategory = "Programming"
        )
        assertTrue(result)
    }

    @Test
    fun matchesBookFilter_wrongCategory_returnsFalse() {
        val result = validator.matchesBookFilter(
            bookTitle = "Clean Code",
            bookAuthor = "Robert C. Martin",
            bookCategory = "Programming",
            searchQuery = "clean",
            selectedCategory = "Novels"
        )
        assertFalse(result)
    }

    @Test
    fun isValidBookListing_negativePrice_returnsFalse() {
        val result = validator.isValidBookListing("Algorithms", "CLRS", -120.0, "Good")
        assertFalse(result)
    }

    @Test
    fun isValidBookListing_emptyTitle_returnsFalse() {
        val result = validator.isValidBookListing("   ", "CLRS", 250.0, "Good")
        assertFalse(result)
    }

    @Test
    fun isValidBookListing_validDetails_returnsTrue() {
        val result = validator.isValidBookListing("Algorithms", "CLRS", 350.0, "Like New")
        assertTrue(result)
    }

    @Test
    fun egpToPiastres_validPrice_convertsProperly() {
        val piastres = validator.egpToPiastres(249.50)
        assertEquals(24950L, piastres)
        assertThat(piastres, `is`(equalTo(24950L)))
    }

    @Test(expected = IllegalArgumentException::class)
    fun egpToPiastres_negativePrice_throwsException() {
        validator.egpToPiastres(-15.0)
    }
}