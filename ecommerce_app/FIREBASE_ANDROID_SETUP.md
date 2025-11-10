# Firebase and Android Setup Instructions

## Step-by-Step Setup Guide

### PART A: Firebase Console Setup

#### 1. Enable Authentication
- Go to Firebase Console: https://console.firebase.google.com
- Select your project: `my-ecommerce-app-123`
- Navigate to: **Build > Authentication**
- Click **"Get started"** (if not already enabled)
- Go to **"Sign-in method"** tab
- Enable **"Email/Password"** provider
- Click **"Save"**

#### 2. Create Firestore Database
- Navigate to: **Build > Firestore Database**
- Click **"Create database"**
- Select **"Start in test mode"** (for development)
- Choose a location (e.g., `nam5` or `us-central1`)
- Click **"Enable"**

#### 3. Set Firestore Security Rules
- In Firestore Database, go to **"Rules"** tab
- Replace the existing rules with:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Helper function to check if user is admin
    function isAdmin() {
      return request.auth != null && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    match /userCarts/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    match /orders/{orderId} {
      allow create: if request.auth != null &&
                    request.resource.data.userId == request.auth.uid;
      allow read: if request.auth != null &&
                  (resource.data.userId == request.auth.uid || isAdmin());
      allow update, delete: if request.auth != null && isAdmin();
    }

    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    match /products/{document=**} {
      allow read: if true;
      allow write: if request.auth != null && isAdmin();
    }

    match /notifications/{notificationId} {
      allow read: if request.auth != null && 
                  (resource.data.userId == request.auth.uid || isAdmin());
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
                   (resource.data.userId == request.auth.uid || isAdmin());
    }

    match /chats/{chatId} {
      allow read, write: if request.auth != null;
      match /messages/{messageId} {
        allow read, write: if request.auth != null;
      }
    }
  }
}
```

- Click **"Publish"**

#### 4. Create Required Firestore Indexes

**Index 1: Orders Collection (for Order History)**
- Navigate to: **Firestore Database > Indexes**
- Click **"Create Index"**
- Collection ID: `orders`
- Fields:
  - Field 1: `userId` (Ascending)
  - Field 2: `createdAt` (Descending)
- Click **"Create"**
- Wait 2-5 minutes for status to change from "Building" to "Enabled"

**Index 2: Notifications Collection (for Notifications Screen)**
- Click **"Create Index"** again
- Collection ID: `notifications`
- Fields:
  - Field 1: `userId` (Ascending)
  - Field 2: `createdAt` (Descending)
- Click **"Create"**
- Wait 2-5 minutes

**Index 2b: Notifications Collection (for Notification Icon Badge)**
- Click **"Create Index"** again
- Collection ID: `notifications`
- Fields:
  - Field 1: `userId` (Ascending)
  - Field 2: `isRead` (Ascending)
  - Field 3: `createdAt` (Descending)
- Click **"Create"**
- Wait 2-5 minutes

**Index 3: Chats Collection (for Chat System)**
- Click **"Create Index"** again
- Collection ID: `chats`
- Fields:
  - Field 1: `lastMessageAt` (Descending)
- Click **"Create"**
- Wait 2-5 minutes

**Index 4: Messages Subcollection (for Chat Messages)**
- Click **"Create Index"** again
- Collection ID: `messages` (under `chats/{chatId}/messages`)
- Fields:
  - Field 1: `createdAt` (Ascending)
- Click **"Create"**
- Wait 2-5 minutes

**Note:** You can also create these indexes by running the app and clicking the error links in the console when they appear.

#### 5. Set Up Admin Role (Manual Step)
- After signing up with your email, go to: **Firestore Database > Data**
- Navigate to: `users` collection
- Find your user document (using your User ID from Authentication)
- Click on the document
- Find the `role` field
- Change the value from `"user"` to `"admin"`
- Click **"Update"**

### PART B: Android Setup

#### 1. Internet Permission (Already Added)
- The `AndroidManifest.xml` file already has the internet permission:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```
- This is required for the app to fetch data from Firebase

#### 2. Install Dependencies
- Open terminal in Android Studio
- Run: `flutter pub get`
- This will install all packages from `pubspec.yaml`

#### 3. Generate Splash Screen
- Run: `dart run flutter_native_splash:create`
- This will generate the splash screen assets

#### 4. Build and Run
- Connect your Android device or start an emulator
- Run: `flutter run`
- Or click the "Run" button in Android Studio

### PART C: Database Structure Verification

After running the app, verify these collections exist in Firestore:

1. **users** collection
   - Document ID: User UID
   - Fields: `email`, `role`, `createdAt`

2. **products** collection
   - Document ID: Auto-generated
   - Fields: `name`, `description`, `price`, `imageUrl`, `createdAt`

3. **userCarts** collection
   - Document ID: User UID
   - Fields: `cartItems` (array)

4. **orders** collection
   - Document ID: Auto-generated
   - Fields: `userId`, `items`, `subtotal`, `vat`, `totalPrice`, `itemCount`, `status`, `createdAt`

5. **notifications** collection
   - Document ID: Auto-generated
   - Fields: `userId`, `title`, `body`, `orderId`, `isRead`, `createdAt`

6. **chats** collection
   - Document ID: User UID
   - Fields: `userEmail`, `lastMessage`, `lastMessageAt`, `unreadByUserCount`, `unreadByAdminCount`
   - Subcollection: `messages`
     - Fields: `text`, `senderId`, `senderEmail`, `createdAt`

### PART D: Common Issues and Solutions

#### Issue 1: "Query Requires an Index" Error
- **Solution:** Click the error link in the console, or manually create the index in Firebase Console (see Part A, Step 4)

#### Issue 2: "Permission Denied" Error
- **Solution:** Check that Firestore Security Rules are published correctly (see Part A, Step 3)

#### Issue 3: App Stuck on Splash Screen
- **Solution:** This was fixed in Module 12.5. Ensure `main.dart` uses `ChangeNotifierProvider.value` and `initializeAuthListener()` is called before `runApp()`

#### Issue 4: Cannot Fetch Data (Grey Boxes)
- **Solution:** Ensure internet permission is in `AndroidManifest.xml` (already added)

#### Issue 5: Admin Panel Not Showing
- **Solution:** Manually change your user's `role` field to `"admin"` in Firestore (see Part A, Step 5)

### PART E: Testing Checklist

1. ✅ Sign up with a new account
2. ✅ Check Firestore `users` collection has new document
3. ✅ Log in with the new account
4. ✅ Add products as admin (change role to "admin" first)
5. ✅ View products on home screen
6. ✅ Add items to cart
7. ✅ View cart with VAT breakdown
8. ✅ Place an order
9. ✅ View order history
10. ✅ Admin: Update order status
11. ✅ User: Receive notification when order status changes
12. ✅ User: Send message to admin via chat
13. ✅ Admin: View and reply to user messages

### PART F: Building Release APK

To create a release APK for distribution:

1. Run: `flutter clean`
2. Run: `flutter build apk --release`
3. Find the APK at: `build/app/outputs/flutter-apk/app-release.apk`
4. Install on Android device (enable "Install from unknown sources" if needed)

---

## Important Notes

- **Never commit `firebase_options.dart`** if it contains sensitive keys (it's usually auto-generated)
- **Test mode** in Firestore is for development only. For production, update security rules
- **Admin role** must be set manually in Firestore for security
- All **indexes** must be created before the app can query certain collections
- The **internet permission** is critical for Android devices

---

## Database Cleanup (If Needed)

If you need to start fresh or remove test data:

1. Go to Firestore Database > Data
2. Delete collections one by one:
   - `products` (if you want to remove all products)
   - `orders` (if you want to remove all orders)
   - `userCarts` (if you want to clear all carts)
   - `notifications` (if you want to remove all notifications)
   - `chats` (if you want to remove all chat data)
3. **DO NOT DELETE** the `users` collection (unless you want to remove all user accounts)

---

**Last Updated:** Based on Modules 1-20

---

## Appendix: Set JDK 17 for Android Studio/Gradle (Windows)

Follow these steps to ensure Gradle uses Java 17 and avoid “source/target value 8 is obsolete” warnings.

1) Install JDK 17 (if you don’t have it)
- Download Temurin 17 or Oracle/Microsoft JDK 17.
- Install to a path like `C:\Program Files\Eclipse Adoptium\jdk-17`.

2) Point Android Studio to JDK 17
- Android Studio → File → Settings → Build, Execution, Deployment → Build Tools → Gradle.
- Gradle JDK: choose “Embedded JDK 17” (if shown) or click Add JDK and select your JDK 17 folder.
- Apply → OK.

3) Set JAVA_HOME (system-wide)
- Run PowerShell as Administrator with your actual JDK path:

```powershell
setx -m JAVA_HOME "C:\Program Files\Eclipse Adoptium\jdk-17"
setx -m PATH "$env:JAVA_HOME\bin;$env:PATH"
```

- Close and reopen terminals/IDE.

4) Optional fallback (forces Gradle to use JDK 17)
- Add this line to `android/gradle.properties` if something still overrides it:

```
org.gradle.java.home=C:\\Program Files\\Eclipse Adoptium\\jdk-17
```

5) Verify
- In the project terminal:

```powershell
java -version
.\android\gradlew -v
flutter doctor -v
```

- Each should report Java/JVM 17. Then rebuild:

```powershell
flutter clean
flutter pub get
flutter build apk --release
```

