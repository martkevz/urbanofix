package com.app.urbanofix.dtos.notification;

public record NotificationFailed(
    String userId,
    String error
) {}