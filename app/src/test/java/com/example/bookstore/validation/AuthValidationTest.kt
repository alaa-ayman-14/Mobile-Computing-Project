package com.example.bookstore.validation

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class AuthValidationTest {

    private lateinit var validator: BookLogicValidator

    @Before
    fun setUp() {
        validator = BookLogicValidator()
    }

    @Test
    fun isValidLogin_emptyFields_returnsFalse() {
        assertFalse(validator.isValidLogin("", "pass12"))
        assertFalse(validator.isValidLogin("alaa@fcis.edu.eg", ""))
    }

    @Test
    fun isValidLogin_invalidEmailFormat_returnsFalse() {
        assertFalse(validator.isValidLogin("alaafcis.edu.eg", "pass12"))
    }

    @Test
    fun isValidLogin_validCredentials_returnsTrue() {
        assertTrue(validator.isValidLogin("alaa@fcis.edu.eg", "pass12"))
    }

    @Test
    fun isValidRegistration_passwordMismatch_returnsFalse() {
        assertFalse(validator.isValidRegistration("Alaa", "ab12", "ab34"))
    }

    @Test
    fun isValidRegistration_lessThanTwoDigits_returnsFalse() {
        assertFalse(validator.isValidRegistration("Alaa", "abc1", "abc1"))
    }

    @Test
    fun isValidRegistration_validInput_returnsTrue() {
        assertTrue(validator.isValidRegistration("Alaa", "ab12", "ab12"))
    }
}