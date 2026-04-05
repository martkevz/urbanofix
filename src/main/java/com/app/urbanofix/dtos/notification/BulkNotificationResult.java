package com.app.urbanofix.dtos.notification;

import java.util.List;

public record BulkNotificationResult(
    List<NotificationResponseDto> successful,
    List<NotificationFailed> failed
) {}
