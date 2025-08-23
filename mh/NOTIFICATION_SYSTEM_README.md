# Notification System for Rafiq

## Overview

This notification system provides comprehensive notification functionality for Rafiq, including daily tips, daily advice, and social interaction notifications (likes, comments, replies).

## Features

### 🔔 Daily Notifications

- **Daily Tips**: Scheduled pet care tips delivered at user-specified times
- **Daily Advice**: Expert pet care advice delivered at user-specified times
- **Customizable Timing**: Users can set their preferred notification times
- **Rich Content**: Tips and advice include images, categories, and detailed content

### 👥 Social Interaction Notifications

- **Like Notifications**: Notify users when someone likes their posts
- **Comment Notifications**: Notify users when someone comments on their posts
- **Reply Notifications**: Notify users when someone replies to their comments
- **Follow Notifications**: Notify users when someone follows them

### ⚙️ Notification Management

- **Notification Settings**: Users can customize which notifications they receive
- **Notification History**: View all past notifications with read/unread status
- **Notification Badges**: Visual indicators showing unread notification count
- **Test Notifications**: Ability to test notification functionality

## Technical Implementation

### Dependencies Added

```yaml
dependencies:
  firebase_messaging: ^15.1.3
  flutter_local_notifications: ^17.2.2
  timezone: ^0.9.4
```

### Core Components

#### 1. Notification Models (`lib/models/notification_models.dart`)

- `NotificationModel`: Main notification data structure
- `DailyTip`: Daily tip/advice content model
- `NotificationSettings`: User notification preferences
- `NotificationType`: Enum for different notification types
- `NotificationStatus`: Enum for notification read status

#### 2. Notification Service (`lib/services/notification_service.dart`)

- Firebase Cloud Messaging integration
- Local notification scheduling
- Notification permission handling
- Daily tip/advice scheduling
- Social interaction notification sending

#### 3. Daily Content Service (`lib/services/daily_content_service.dart`)

- Predefined daily tips and advice content
- Content management and retrieval
- Category-based content organization
- Custom content addition capabilities

#### 4. Community Service Integration

- Enhanced `togglePostLike()` method with notification sending
- Enhanced `addComment()` method with notification sending
- Enhanced `toggleCommentLike()` method with notification sending
- Reply notification handling

### Screens

#### 1. Notifications Screen (`lib/screens/notifications_screen.dart`)

- Display all user notifications
- Mark notifications as read
- Delete notifications
- Navigate to related content

#### 2. Notification Settings Screen (`lib/screens/notification_settings_screen.dart`)

- Toggle notification types on/off
- Set daily tip and advice timing
- Test notification functionality

#### 3. Daily Content Screen (`lib/screens/daily_content_screen.dart`)

- View today's tips and advice
- Browse content by category
- Beautiful card-based UI

### Widgets

#### Notification Badge (`lib/widgets/notification_badge.dart`)

- `NotificationBadge`: Full notification button with badge
- `NotificationBadgeSmall`: Small badge for compact spaces
- `NotificationIconWithBadge`: Customizable icon with badge

## Setup Instructions

### 1. Firebase Configuration

Ensure your Firebase project has Cloud Messaging enabled:

1. Go to Firebase Console
2. Select your project
3. Go to Project Settings > Cloud Messaging
4. Generate and download the `google-services.json` file
5. Place it in `android/app/` directory

### 2. Android Configuration

Add the following to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

### 3. iOS Configuration

Add the following to `ios/Runner/Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```

### 4. Initialize Services

The notification system is automatically initialized in `main.dart`:

```dart
// Initialize notification service
await NotificationService().initialize();

// Initialize daily content service
await DailyContentService().initializeDailyContent();
```

## Usage Examples

### 1. Adding Notification Badge to App Bar

```dart
AppBar(
  title: const Text('Pet Care'),
  actions: [
    NotificationBadge(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotificationsScreen()),
      ),
    ),
  ],
)
```

### 2. Sending Custom Notifications

```dart
await NotificationService().sendLikeNotification(
  postId: 'post123',
  postTitle: 'My Pet Photo',
  likerId: 'user456',
  likerName: 'John Doe',
  likerPhotoUrl: 'https://example.com/photo.jpg',
  postOwnerId: 'user789',
);
```

### 3. Scheduling Daily Notifications

```dart
// Schedule daily tip at 9 AM
await NotificationService().scheduleDailyTip();

// Schedule daily advice at 6 PM
await NotificationService().scheduleDailyAdvice();
```

### 4. Getting User Notification Settings

```dart
final settings = await NotificationService().getNotificationSettings();
if (settings.dailyTipsEnabled) {
  // User has daily tips enabled
}
```

## Database Structure

### Firestore Collections

#### `notifications`

```json
{
  "id": "notification_id",
  "userId": "user_id",
  "title": "New Like",
  "body": "John liked your post",
  "type": "like",
  "status": "unread",
  "createdAt": "timestamp",
  "postId": "post_id",
  "senderId": "sender_id",
  "senderName": "John Doe",
  "senderPhotoUrl": "photo_url"
}
```

#### `notificationSettings`

```json
{
  "userId": "user_id",
  "dailyTipsEnabled": true,
  "dailyAdviceEnabled": true,
  "likeNotificationsEnabled": true,
  "replyNotificationsEnabled": true,
  "commentNotificationsEnabled": true,
  "followNotificationsEnabled": true,
  "dailyTipTime": "9:0",
  "dailyAdviceTime": "18:0"
}
```

#### `dailyTips` / `dailyAdvice`

```json
{
  "id": "tip_id",
  "title": "Hydration is Key",
  "content": "Make sure your pet has access to fresh water...",
  "category": "health",
  "imageUrl": "optional_image_url",
  "date": "timestamp",
  "isActive": true
}
```

## Customization

### Adding New Notification Types

1. Add new type to `NotificationType` enum
2. Update notification settings model
3. Add corresponding notification sending method
4. Update UI to handle new notification type

### Custom Daily Content

```dart
await DailyContentService().addCustomTip(
  title: 'Custom Tip Title',
  content: 'Custom tip content',
  category: 'custom',
  date: DateTime.now(),
  imageUrl: 'optional_image_url',
);
```

### Custom Notification Channels

```dart
// Add new channel in NotificationService
const AndroidNotificationChannel customChannel = AndroidNotificationChannel(
  'custom_channel',
  'Custom Notifications',
  description: 'Custom notification channel',
  importance: Importance.high,
);
```

## Testing

### Test Notifications

1. Go to Notification Settings screen
2. Tap "Test Notifications" button
3. Verify notification appears

### Test Daily Content

1. Navigate to Daily Content screen
2. Check if today's tip and advice are displayed
3. Test category browsing functionality

### Test Social Notifications

1. Like, comment, or reply to a post
2. Check if notifications are sent to post owner
3. Verify notification appears in notifications list

## Troubleshooting

### Common Issues

1. **Notifications not appearing**

   - Check notification permissions
   - Verify Firebase configuration
   - Check device notification settings

2. **Daily notifications not scheduling**

   - Verify timezone initialization
   - Check notification settings
   - Ensure app has background permissions

3. **Social notifications not sending**
   - Verify user authentication
   - Check Firestore rules
   - Ensure notification settings are enabled

### Debug Information

Enable debug logging by checking console output for:

- Notification service initialization
- FCM token generation
- Notification sending attempts
- Error messages

## Future Enhancements

- Push notification support via Firebase Cloud Functions
- Notification analytics and tracking
- Advanced notification scheduling (weekly, monthly)
- Notification templates and customization
- Multi-language support for notifications
- Notification sound customization
- Rich notification content (images, actions)
