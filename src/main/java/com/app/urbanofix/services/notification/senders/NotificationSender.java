package com.app.urbanofix.services.notification.senders;

import com.app.urbanofix.Models.Notification;
import com.app.urbanofix.Models.Enums.NotificationChannel;

public interface NotificationSender {
    void send(Notification notification) throws Exception;
    NotificationChannel getChannelType();
}
