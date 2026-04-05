package com.app.urbanofix.services.notification.senders;

import org.springframework.stereotype.Service;

import com.app.urbanofix.Models.Notification;
import com.app.urbanofix.Models.Enums.NotificationChannel;
import com.app.urbanofix.services.EmailService;

import jakarta.mail.MessagingException;
import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class EmailNotificationSender implements NotificationSender {
    private final EmailService emailService;

    @Override
    public void send(Notification notification) throws MessagingException {
        emailService.sendNotificationEmail(notification);
    }

    @Override
    public NotificationChannel getChannelType() {
        return NotificationChannel.EMAIL;
    }
}
