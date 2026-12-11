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

class FavoritesRepositoryTest {

    @Mock
    lateinit var mockFavoritesDataSource: FavoritesDataSource

    @InjectMocks
    lateinit var favoritesRepository: FavoritesRepository

    @Before
    fun setUp() {
        MockitoAnnotations.openMocks(this)
    }

    @Test
    fun toggleFavorite_notYetFavorite_addsAndReturnsTrue() {
        `when`(mockFavoritesDataSource.isFavorite("user_1", 101)).thenReturn(false)
        `when`(mockFavoritesDataSource.addFavorite("user_1", 101)).thenReturn(true)

        val isNowFavorite = favoritesRepository.toggleFavorite("user_1", 101)

        assertTrue(isNowFavorite)
        verify(mockFavoritesDataSource, times(1)).addFavorite("user_1", 101)
        verify(mockFavoritesDataSource, never()).removeFavorite("user_1", 101)
    }

    @Test
    fun toggleFavorite_alreadyFavorite_removesAndReturnsFalse() {
        `when`(mockFavoritesDataSource.isFavorite("user_1", 101)).thenReturn(true)
        `when`(mockFavoritesDataSource.removeFavorite("user_1", 101)).thenReturn(true)

        val isNowFavorite = favoritesRepository.toggleFavorite("user_1", 101)

        assertFalse(isNowFavorite)
        verify(mockFavoritesDataSource, times(1)).removeFavorite("user_1", 101)
        verify(mockFavoritesDataSource, never()).addFavorite("user_1", 101)
    }

    @Test
    fun toggleFavorite_invalidUserOrBookId_returnsFalseAndNeverTouchesDao() {
        assertFalse(favoritesRepository.toggleFavorite("", 101))
        assertFalse(favoritesRepository.toggleFavorite("user_1", -5))

        verify(mockFavoritesDataSource, never()).isFavorite("", 101)
        verify(mockFavoritesDataSource, never()).isFavorite("user_1", -5)
    }

    @Test
    fun getUserFavoritesSummary_validUser_returnsCountText() {
        `when`(mockFavoritesDataSource.getFavoritesCount("user_1")).thenReturn(4)

        val summary = favoritesRepository.getUserFavoritesSummary("user_1")

        assertEquals("Saved books: 4", summary)
        verify(mockFavoritesDataSource, times(1)).getFavoritesCount("user_1")
    }
}