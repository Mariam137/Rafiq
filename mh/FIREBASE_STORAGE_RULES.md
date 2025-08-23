# Firebase Storage Rules Setup

## Current Error
You're getting a StorageException because Firebase Storage rules might be too restrictive or not properly configured.

## Solution 1: Update Firebase Storage Rules

Go to your Firebase Console:
1. Open https://console.firebase.google.com/
2. Select your project: `smac-f1ece`
3. Go to Storage > Rules
4. Replace the current rules with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Allow authenticated users to upload and read files
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
    
    // More specific rules for posts and comments
    match /posts/{userId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /comments/{userId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Solution 2: Enable Firebase Storage (if not enabled)

1. In Firebase Console, go to Storage
2. Click "Get started"
3. Choose your security rules (start in test mode)
4. Select a location for your storage bucket

## Solution 3: For Development (Temporary)

If you want to test without images temporarily, the app will now continue working even if image upload fails. Posts and comments will be created without images.

## Current Configuration
- Project ID: smac-f1ece
- Storage Bucket: smac-f1ece.firebasestorage.app
- Upload paths: 
  - Posts: `posts/{userId}/{year}/{month}/{filename}`
  - Comments: `comments/{userId}/{year}/{month}/{filename}`

## Test the Fix
After updating the rules:
1. Try creating a post with an image
2. Check the console logs for upload progress
3. The app should work even if images fail to upload
