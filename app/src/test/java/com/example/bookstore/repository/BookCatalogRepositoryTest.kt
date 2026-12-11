package com.example.bookstore.repository

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.mockito.InjectMocks
import org.mockito.Mock
import org.mockito.Mockito.never
import org.mockito.Mockito.times
import org.mockito.Mockito.verify
import org.mockito.Mockito.`when`
import org.mockito.MockitoAnnotations

class BookCatalogRepositoryTest {

    @Mock
    lateinit var mockDataSource: BookDataSource

    @InjectMocks
    lateinit var repository: BookCatalogRepository

    @Before
    fun setUp() {
        MockitoAnnotations.openMocks(this)
    }

    @Test
    fun addBookListing_validNewBook_insertsAndReturnsTrue() {
        `when`(mockDataSource.existsByTitle("Clean Code")).thenReturn(false)
        `when`(mockDataSource.insertBook("Clean Code", "Robert Martin", 30000L)).thenReturn(true)

        val result = repository.addBookListing("Clean Code", "Robert Martin", 300.0, "Good")

        assertTrue(result)
        verify(mockDataSource, times(1)).existsByTitle("Clean Code")
        verify(mockDataSource, times(1)).insertBook("Clean Code", "Robert Martin", 30000L)
    }

    @Test
    fun addBookListing_duplicateTitle_returnsFalseAndNeverInserts() {
        `when`(mockDataSource.existsByTitle("Clean Code")).thenReturn(true)

        val result = repository.addBookListing("Clean Code", "Robert Martin", 300.0, "Good")

        assertFalse(result)
        verify(mockDataSource, times(1)).existsByTitle("Clean Code")
        verify(mockDataSource, never()).insertBook("Clean Code", "Robert Martin", 30000L)
    }

    @Test
    fun addBookListing_negativePrice_returnsFalseAndNeverTouchesDao() {
        val result = repository.addBookListing("Clean Code", "Robert Martin", -50.0, "Good")

        assertFalse(result)
        verify(mockDataSource, never()).existsByTitle("Clean Code")
        verify(mockDataSource, never()).insertBook("Clean Code", "Robert Martin", -5000L)
    }

    @Test
    fun getCatalogSummary_returnsFormattedCount() {
        `when`(mockDataSource.getBooksCount()).thenReturn(15)

        val summary = repository.getCatalogSummary()

        assertEquals("Total books available: 15", summary)
        verify(mockDataSource, times(1)).getBooksCount()
    }

    @Test
    fun removeBook_existingTitle_deletesAndReturnsTrue() {
        `when`(mockDataSource.existsByTitle("Algorithms")).thenReturn(true)
        `when`(mockDataSource.deleteBookByTitle("Algorithms")).thenReturn(true)

        val result = repository.removeBook("Algorithms")

        assertTrue(result)
        verify(mockDataSource, times(1)).deleteBookByTitle("Algorithms")
    }
}