package com.app.urbanofix.exceptions;

import java.util.HashMap;
import java.util.Map;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

import com.app.urbanofix.exceptions.fileExceptions.CloudStorageException;
import com.app.urbanofix.exceptions.fileExceptions.InvalidFileException;
import com.fasterxml.jackson.databind.exc.InvalidFormatException;

// Global handler for all exceptions in the application.

@RestControllerAdvice
public class GlobalExceptionHandler  {
    
    // When a requested resource is not found
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<Map<String, Object>> handleResourceNotFound(ResourceNotFoundException ex) {
        return buildResponse(HttpStatus.NOT_FOUND, ex.getMessage());
    }

    // When trying to create a resource that already exists
    @ExceptionHandler(ResourceAlreadyExistsException.class)
    public ResponseEntity<Map<String, Object>> handleResourceAlreadyExists(ResourceAlreadyExistsException ex) {
        return buildResponse(HttpStatus.CONFLICT, ex.getMessage());
    }

    // When geometry data is invalid or cannot be processed
    @ExceptionHandler(InvalidGeometryException.class)
    public ResponseEntity<Map<String, Object>> handleInvalidGeometry(InvalidGeometryException ex) {
        return buildResponse(HttpStatus.BAD_REQUEST, ex.getMessage());
    }

    // When a phone number format is invalid
    @ExceptionHandler(InvalidPhoneFormatException.class)
    public ResponseEntity<Map<String, Object>> handleInvalidPhone(InvalidPhoneFormatException ex) {
        return buildResponse(HttpStatus.BAD_REQUEST, ex.getMessage());
    }

    // When an uploaded file exceeds the maximum allowed size
    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<Map<String, Object>> handleMaxSizeException(MaxUploadSizeExceededException ex) {
        return buildResponse(HttpStatus.PAYLOAD_TOO_LARGE, ex.getMessage());
    }

    // When there are issues with cloud storage operations
    @ExceptionHandler(CloudStorageException.class)
    public ResponseEntity<Map<String, Object>> handleCloudStorageError(CloudStorageException ex) {
        return buildResponse(HttpStatus.INTERNAL_SERVER_ERROR, ex.getMessage());
    }

    // When an uploaded file is invalid (wrong format, too large, etc.)
    @ExceptionHandler(InvalidFileException.class)
    public ResponseEntity<Map<String, Object>> handleInvalidFile (InvalidFileException ex) {
        return buildResponse(HttpStatus.BAD_REQUEST, ex.getMessage());
    }
    

    // When there are issues sending notifications (e.g., email, SMS)
    @ExceptionHandler(NotificationSendException.class)
    public ResponseEntity<Map<String, Object>> handleNotificationException(NotificationSendException ex) {
        return buildResponse(HttpStatus.BAD_GATEWAY, ex.getMessage());
    }

    // When validation on an argument annotated with @Valid fails (for example @NotNull, @Size, etc.)
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, Object>> handleValidationErrors(MethodArgumentNotValidException ex) {
        Map<String, String> errors = new HashMap<>();
        ex.getBindingResult().getFieldErrors().forEach(error -> {
            errors.put(error.getField(), error.getDefaultMessage());
        });

        Map<String, Object> response = new HashMap<>();
        response.put("status", HttpStatus.BAD_REQUEST.value());
        response.put("message", "Validation failed");
        response.put("errors", errors);

        return new ResponseEntity<>(response, HttpStatus.BAD_REQUEST);
    }

    // When the JSON in the request body is malformed or cannot be read
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<Map<String, Object>> handleHttpMessageNotReadable(HttpMessageNotReadableException ex) {
        String message = "Invalid JSON format";
        
        // Provide more specific messages for common JSON issues
        if (ex.getCause() instanceof InvalidFormatException) {
            message = "Invalid data format in JSON request";
        }
        
        return buildResponse(HttpStatus.BAD_REQUEST, message);
    }

    // Handle common JTS geometry errors
    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> handleJTSGeometryErrors(IllegalArgumentException ex) {
        String message = ex.getMessage();
        
        // Customize messages for common geometry issues
        if (message.contains("LinearRing") && message.contains("closed")) {
            message = "Polygon coordinates must form a closed shape (first and last point must be equal)";
        } else if (message.contains("points form a closed linestring")) {
            message = "Polygon must be closed: the first and last coordinates must be identical";
        }
        
        return buildResponse(HttpStatus.BAD_REQUEST, message);
    }

    // When a database constraint is violated (e.g., unique constraint)
    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<Map<String, Object>> handleDataIntegrityViolation(DataIntegrityViolationException ex) {
        return buildResponse(HttpStatus.BAD_REQUEST, "Database constraint violation");
    }

    // Catch-all for any other exceptions
    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, Object>> handleGenericException(Exception ex) {
        return buildResponse(HttpStatus.INTERNAL_SERVER_ERROR, "An unexpected error occurred: " + ex.getMessage());
    }

    // When there is an email mismatch during operations that require email confirmation
    @ExceptionHandler(EmailMismatchException.class)
    public ResponseEntity<Map<String, Object>> handleEmailMismatch(EmailMismatchException ex) {
        return buildResponse(HttpStatus.BAD_REQUEST, ex.getMessage());
    }

    // When there is an ID mismatch during operations that require ID confirmation
    @ExceptionHandler(IdMismatchException.class)
    public ResponseEntity<Map<String, Object>> handleIdMismatch(IdMismatchException ex) {
        return buildResponse(HttpStatus.BAD_REQUEST, ex.getMessage());
    }

    // When trying to use a phone number that is already in use
    @ExceptionHandler(PhoneAlreadyInUseException.class)
    public ResponseEntity<Map<String, Object>> handlePhoneInUse(PhoneAlreadyInUseException ex) {
        return buildResponse(HttpStatus.CONFLICT, ex.getMessage());
    }

    // Helper method to build a consistent response structure
    private ResponseEntity<Map<String, Object>> buildResponse(HttpStatus status, String message) {
        Map<String, Object> body = new HashMap<>();
        body.put("status", status.value());
        body.put("message", message);
        body.put("timestamp", System.currentTimeMillis());
        return new ResponseEntity<>(body, status);
    }
}
