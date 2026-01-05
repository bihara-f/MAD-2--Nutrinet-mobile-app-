# Firebase Authentication Setup Checklist

## ⚠️ The "Unknown" Error Usually Means:

Firebase Authentication is **NOT ENABLED** in your Firebase Console!

---

## ✅ Step-by-Step Setup Guide

### **Step 1: Go to Firebase Console**
1. Open https://console.firebase.google.com/
2. Select your project: **`nutrient-mad`**

### **Step 2: Enable Email/Password Authentication**
1. Go to **Authentication** (left sidebar) → **Sign-in Method**
2. Look for **Email/Password** provider
3. Click on it and toggle **ENABLE** (should be green/blue)
4. Make sure **Email/Password** checkbox is checked ✓
5. Click **Save**

### **Step 3: Enable Realtime Database**
1. Go to **Realtime Database** (left sidebar)
2. Click **Create Database**
3. Choose **Test mode** (for development)
4. Select location: **United States** or closest to you
5. Click **Create**

### **Step 4: Set Database Rules (Allow Write)**
1. Click on **Rules** tab
2. Replace everything with:
```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```
3. Click **Publish**

---

## 🧪 Testing Sign Up

### **Test Account Credentials:**
```
Email: testuser@example.com
Password: password123
```

**Important:**
- ✅ Use a REAL email format (must contain @)
- ✅ Password must be 6+ characters
- ✅ Avoid special characters in password

---

## 🔍 If Still Getting Error:

When you try to sign up, watch the **Android Studio Console** for messages like:
```
🔐 Auth SignUp: Starting with email=testuser@example.com
🔐 Auth SignUp: Calling Firebase createUserWithEmailAndPassword...
🔐 Auth SignUp: FirebaseAuthException - Code: operation-not-allowed
```

**Common Errors & Solutions:**

| Error | Fix |
|-------|-----|
| `operation-not-allowed` | Email/Password auth NOT enabled in Firebase Console |
| `invalid-email` | Email format is wrong (must have @) |
| `weak-password` | Password less than 6 characters |
| `email-already-in-use` | Account already exists, try Login instead |
| `network-request-failed` | Emulator has no internet, check connection |

---

## 📱 Emulator Internet Check

Open terminal and run:
```bash
flutter run -d emulator-5554
# Then open another terminal and run:
adb -s emulator-5554 shell ping 8.8.8.8
```

If ping fails, restart the emulator with internet access.

---

## ✨ After Successful Sign Up:

1. ✅ You'll see: **"Account created successfully!"**
2. ✅ App automatically navigates to **Home Page**
3. ✅ User data saved in Firebase RTDB under `/users/{uid}`
4. ✅ Session persists (reopen app = still logged in)

---

## 🆘 Still Not Working?

1. **Check Firebase Console is correct project** (`nutrient-mad`)
2. **Verify Email/Password is ENABLED** (blue toggle)
3. **Check Realtime Database exists** and Rules are public
4. **Restart emulator**: `flutter emulators --launch emulator-5554`
5. **Clean build**: `flutter clean && flutter pub get && flutter run -d emulator-5554`
6. **Check Android console logs** for detailed error messages

---

## 📊 What Happens Behind the Scenes:

```
1. User enters email + password
   ↓
2. Click "Create Account" button
   ↓
3. Validation checks (email format, password length)
   ↓
4. Firebase.createUserWithEmailAndPassword(email, password)
   ↓
5. If success → Create user record in Realtime Database
   ↓
6. AuthGate detects user logged in
   ↓
7. Automatically navigate to Home Page ✅
```

---

**Last Updated:** January 6, 2026
