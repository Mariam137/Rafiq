# Community Feature Setup Guide

## Firebase Configuration

The community feature requires proper Firebase setup with Firestore and Storage.

### Required Firebase Services

1. **Authentication** - Already configured
2. **Firestore Database** - For storing posts and comments
3. **Storage** - For storing images

### Firestore Security Rules

Add these rules to your Firestore Database:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Community users can read/write their own data
    match /community_users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null; // Allow others to read basic profile info
    }
    
    // Community posts
    match /community_posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == resource.data.userId;
      allow update: if request.auth != null && 
        (request.auth.uid == resource.data.userId || 
         // Allow others to update likes
         request.writeFields.hasOnly(['likedBy']));
      allow delete: if request.auth != null && request.auth.uid == resource.data.userId;
    }
    
    // Post comments
    match /post_comments/{commentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == resource.data.userId;
      allow update: if request.auth != null && 
        (request.auth.uid == resource.data.userId || 
         // Allow others to update likes
         request.writeFields.hasOnly(['likedBy']));
      allow delete: if request.auth != null && request.auth.uid == resource.data.userId;
    }
  }
}
```

### Storage Security Rules

Add these rules to your Firebase Storage:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /posts/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /comments/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Features Implemented

### 1. Create Posts
- Users can create posts with title, content, and category
- Support for multiple image uploads (up to 5 images)
- Automatic user profile creation

### 2. View Posts
- Browse posts by category
- Real-time loading from Firebase
- Image viewer with zoom functionality

### 3. Comments and Replies
- Add comments to posts
- Reply to comments (nested comments)
- Like comments

### 4. Post Categories
- Adoption
- Food Recommendations
- Lost Animal
- Health & Wellness
- Training Tips
- Other

### 5. Image Support
- Multiple image uploads per post
- Image compression and storage in Firebase Storage
- Image viewer with swipe navigation

## Usage

1. **Creating a Post**: Tap the '+' button on the community screen
2. **Viewing Post Details**: Tap on any post to see comments and details
3. **Adding Comments**: Use the comment input at the bottom of post details
4. **Adding Images**: Use the gallery or camera buttons when creating posts

## Error Handling

The system automatically handles:
- User profile creation if it doesn't exist
- Network connectivity issues
- Image upload failures
- Authentication state changes

## Performance Considerations

- Posts are loaded in batches of 20
- Images are compressed before upload
- Pagination support for large datasets
- Real-time updates for new content
