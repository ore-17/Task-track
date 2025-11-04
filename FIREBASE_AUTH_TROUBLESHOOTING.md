# Firebase Authentication Troubleshooting Guide

## Issue: Registration Form Gets Stuck on Loading

If your registration form shows a loading spinner indefinitely, here's how to fix it:

### 1. **Enable Email/Password Authentication in Firebase Console** ⚠️ MOST IMPORTANT

Your Firebase project needs to have Email/Password authentication enabled:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **basichabitcheck**
3. Click on **Authentication** in the left sidebar
4. Click on **Get Started** (if you haven't enabled it yet)
5. Click on the **Sign-in method** tab
6. Look for **Email/Password** in the list
7. If it shows as "Disabled", click on it
8. Enable **Email/Password** (toggle the first switch)
9. Click **Save**

### 2. **Check Browser Console for Errors**

1. Open Chrome DevTools (Press `F12` or `Cmd+Option+I` on Mac)
2. Go to the **Console** tab
3. Try registering again
4. Look for any red error messages
5. Share those errors to debug further

### 3. **Verify Firebase Project Configuration**

Make sure:
- Project ID: `basichabitcheck`
- Auth Domain: `basichabitcheck.firebaseapp.com`
- These match your `firebase_options.dart` file

### 4. **Network Issues**

If you see network errors:
- Check your internet connection
- Make sure Firebase is accessible (not blocked by firewall/proxy)
- Try from a different network

### 5. **Clear Browser Cache**

Sometimes cached data can cause issues:
- Clear browser cache and cookies
- Try in an incognito/private window

### 6. **Check Firestore Rules** (if using database)

Make sure your Firestore Security Rules allow authenticated users:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /habits/{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Quick Test

After enabling Email/Password authentication:
1. Stop your Flutter app (`Ctrl+C` or `Cmd+C`)
2. Run it again: `flutter run -d chrome`
3. Try registering a new account
4. Check the browser console for any errors

## Common Error Messages

- **"email-already-in-use"**: Email is already registered, try signing in instead
- **"weak-password"**: Password must be at least 6 characters
- **"invalid-email"**: Email format is incorrect
- **"operation-not-allowed"**: Email/Password auth is not enabled in Firebase Console ⚠️
- **"network-request-failed"**: Check your internet connection

## Still Having Issues?

1. Open browser console (F12) and check for errors
2. Verify Firebase Authentication is enabled in console
3. Make sure you're using the correct Firebase project
4. Check that `firebase_options.dart` has the correct web configuration

