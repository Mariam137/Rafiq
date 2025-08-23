# Pet Community Setup Guide

## Firebase Community Features Implementation

This implementation adds a comprehensive pet community system to your app with the following features:

### 🌟 Features Implemented

1. **Post Creation & Management**
   - Create posts with title, content, and category
   - Upload multiple photos (up to 5 per post)
   - Edit and delete posts
   - Categorize posts (Adoption, Food Recommendations, Lost Animal, Health & Wellness, Training Tips, Other)

2. **Photo Support**
   - Upload photos from gallery or camera
   - Display images in posts and comments
   - Image viewer with zoom functionality
   - Firebase Storage integration

3. **Comments & Replies**
   - Comment on posts
   - Reply to comments (nested replies)
   - Like/unlike comments
   - Photo attachments in comments

4. **Real-time Interactions**
   - Like/unlike posts
   - Real-time comment updates
   - User engagement tracking

5. **User Management**
   - Community user profiles
   - Post and comment counting
   - User activity tracking

### 📁 Files Added/Modified

#### New Models
- `lib/models/community_models.dart` - Data models for posts, comments, and users

#### New Services
- `lib/services/community_service.dart` - Firebase integration service

#### New Widgets
- `lib/widgets/create_post_screen.dart` - Post creation interface
- `lib/widgets/post_detail_screen.dart` - Post viewing and commenting

#### Modified Files
- `lib/screens/community_screen.dart` - Updated to use Firebase
- `pubspec.yaml` - Added Firebase dependencies

### 🔧 Firebase Setup Required

#### 1. Firestore Database
You need to set up the following collections in your Firestore database:

```
/community_posts/{postId}
- id: string
- userId: string
- username: string
- userPhotoUrl: string (optional)
- category: string
- title: string
- content: string
- imageUrls: array of strings
- createdAt: timestamp
- updatedAt: timestamp
- likedBy: array of strings (user IDs)
- commentsCount: number
- metadata: map

/post_comments/{commentId}
- id: string
- postId: string
- userId: string
- username: string
- userPhotoUrl: string (optional)
- content: string
- imageUrls: array of strings
- createdAt: timestamp
- updatedAt: timestamp
- likedBy: array of strings (user IDs)
- parentCommentId: string (optional, for replies)

/community_users/{userId}
- id: string
- username: string
- email: string
- photoUrl: string (optional)
- bio: string (optional)
- petTypes: array of strings
- createdAt: timestamp
- lastActive: timestamp
- postsCount: number
- commentsCount: number
- following: array of strings (user IDs)
- followers: array of strings (user IDs)
```

#### 2. Firestore Security Rules
Add these rules to your Firestore database:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Community posts
    match /community_posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && 
                   request.auth.uid == resource.data.userId;
      allow update: if request.auth != null && 
                   (request.auth.uid == resource.data.userId ||
                    onlyUpdatingLikes());
      allow delete: if request.auth != null && 
                   request.auth.uid == resource.data.userId;
    }
    
    // Post comments
    match /post_comments/{commentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && 
                   request.auth.uid == resource.data.userId;
      allow update: if request.auth != null && 
                   (request.auth.uid == resource.data.userId ||
                    onlyUpdatingLikes());
      allow delete: if request.auth != null && 
                   request.auth.uid == resource.data.userId;
    }
    
    // Community users
    match /community_users/{userId} {
      allow read: if request.auth != null;
      allow create, update: if request.auth != null && 
                           request.auth.uid == userId;
    }
    
    // Helper function to check if only likes are being updated
    function onlyUpdatingLikes() {
      return request.resource.data.diff(resource.data).affectedKeys()
        .hasOnly(['likedBy']);
    }
  }
}
```

#### 3. Firebase Storage Rules
Add these rules for image storage:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /posts/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                  request.auth.uid == userId;
    }
    
    match /comments/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                  request.auth.uid == userId;
    }
  }
}
```

### 🚀 Usage

#### Creating Posts
1. Navigate to the Community screen
2. Tap the "+" floating action button
3. Fill in title, select category, add content
4. Optionally add photos from gallery or camera
5. Tap "Post" to publish

#### Viewing and Interacting
1. Browse posts in the Posts tab
2. Filter by category using the filter chips
3. Tap a post to view details and comments
4. Like posts and comments
5. Add comments and replies

#### Photo Features
- Tap gallery/camera buttons to add images
- Tap images to view in full-screen mode
- Remove images before posting by tapping the X
- Zoom in on images in the viewer

### 🔧 Dependencies Added
```yaml
dependencies:
  cloud_firestore: ^5.4.5
  firebase_storage: ^12.3.5
  image_picker: ^1.0.7  # Already existed
```

### 🎨 UI Features
- Material Design 3 components
- Responsive image galleries
- Pull-to-refresh functionality
- Loading states and error handling
- User avatars and profile pictures
- Category color coding
- Time formatting (e.g., "2h ago")

### 📱 Permissions
Make sure your app has the necessary permissions for:
- Camera access (for taking photos)
- Photo library access (for selecting images)
- Internet access (for Firebase)

### 🔍 Testing
1. Create a test post with photos
2. Like and unlike posts
3. Add comments and replies
4. Test image upload and viewing
5. Verify real-time updates

### 🛠️ Troubleshooting

#### Common Issues:
1. **Permission denied**: Check Firestore security rules
2. **Images not uploading**: Verify Firebase Storage rules
3. **Real-time updates not working**: Ensure Firestore rules allow reads
4. **User not found**: The app creates community users automatically on first use

#### Debug Mode:
- Check console logs for Firebase errors
- Verify user authentication state
- Test with Firebase emulator for development

### 🔄 Future Enhancements
- Search functionality (requires Algolia or similar)
- Push notifications for comments and likes
- User following/followers system
- Post bookmarking
- Advanced filtering and sorting
- Image compression and optimization
- Video support

This implementation provides a solid foundation for a pet community platform with room for future enhancements!
