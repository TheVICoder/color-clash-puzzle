# In-App Purchase Setup Guide

## Overview

This game uses the `in_app_purchase` Flutter package which wraps StoreKit (iOS) and Google Play Billing (Android).

---

## 🍎 iOS Setup

### Local Testing (Simulator - No Apple Account Needed)

1. **Open Xcode**:
   ```bash
   cd ios && open Runner.xcworkspace
   ```

2. **Configure StoreKit Testing**:
   - Go to **Product → Scheme → Edit Scheme**
   - Select **Run** on the left
   - Go to **Options** tab
   - Under **StoreKit Configuration**, select `Configuration.storekit`
   - Click **Close**

3. **Run in Simulator**:
   ```bash
   flutter run
   ```
   
   Purchases will work with fake transactions - no real money involved!

### App Store Connect (Production)

1. **Create App in App Store Connect**:
   - Go to [App Store Connect](https://appstoreconnect.apple.com)
   - Apps → Add New App
   - Enter your app details

2. **Create In-App Purchases**:
   - In your app, go to **Features → In-App Purchases**
   - Click **+** to add each product
   
   | Product ID | Type | Reference Name |
   |------------|------|----------------|
   | `remove_ads` | Non-Consumable | Remove Ads |
   | `premium_bundle` | Non-Consumable | Premium Bundle |
   | `extra_time` | Consumable | Extra Time Pack |
   | `shuffle_pack` | Consumable | Shuffle Pack |
   | `hint_pack` | Consumable | Hint Pack |
   | `color_bomb` | Consumable | Color Bomb Pack |
   | `freeze_time` | Consumable | Freeze Time Pack |
   | `coins_500` | Consumable | 500 Coins |
   | `coins_1500` | Consumable | 1500 Coins |
   | `coins_5000` | Consumable | 5000 Coins |

3. **Sandbox Testing**:
   - Go to **Users and Access → Sandbox Testers**
   - Create sandbox tester accounts
   - On device: Sign out of App Store, sign in with sandbox account
   - Purchases use sandbox (no real charges)

4. **TestFlight**:
   - Upload build via Xcode or `flutter build ipa`
   - Add testers in App Store Connect
   - IAP works in TestFlight with sandbox

---

## 🤖 Android Setup

### Local Testing (Emulator)

Unfortunately, Google Play Billing doesn't work in emulators without workarounds. Options:

1. **Use a Physical Device** with test account (recommended)
2. **Mock the IAP Service** for UI testing

### Google Play Console (Production)

1. **Create App in Google Play Console**:
   - Go to [Google Play Console](https://play.google.com/console)
   - Create a new app

2. **Create In-App Products**:
   - Go to **Monetize → Products → In-app products**
   - Click **Create product** for each:
   
   | Product ID | Type |
   |------------|------|
   | `remove_ads` | Non-consumable (managed) |
   | `premium_bundle` | Non-consumable (managed) |
   | `extra_time` | Consumable |
   | `shuffle_pack` | Consumable |
   | `hint_pack` | Consumable |
   | `color_bomb` | Consumable |
   | `freeze_time` | Consumable |
   | `coins_500` | Consumable |
   | `coins_1500` | Consumable |
   | `coins_5000` | Consumable |

3. **License Testing**:
   - Go to **Settings → License testing**
   - Add Gmail accounts as license testers
   - These accounts can make "test purchases" (no charges)

4. **Upload APK/AAB First**:
   - ⚠️ **Important**: You must upload at least one APK/AAB before IAP works
   - Upload to Internal Testing track:
     ```bash
     flutter build appbundle
     ```
   - Upload the `build/app/outputs/bundle/release/app-release.aab`

5. **Testing Flow**:
   - Add yourself as Internal Tester
   - Install from Play Store (Internal Testing)
   - Purchases show as "Test Purchase" - no real charges

---

## 🧪 Testing Checklist

### Before App Store Submission

- [ ] Test all consumable purchases (verify quantity increases)
- [ ] Test all non-consumable purchases (verify unlock works)
- [ ] Test "Restore Purchases" button
- [ ] Test purchase when offline (should fail gracefully)
- [ ] Test purchase cancellation
- [ ] Test duplicate purchase of non-consumable (should restore)

### Common Issues

| Issue | Solution |
|-------|----------|
| Products not loading | Check Product IDs match exactly |
| "Item not available" | Ensure products are "Active" in console |
| Android: "Service Unavailable" | Upload APK first, wait 24hrs |
| iOS: Products empty | Configure StoreKit file in scheme |

---

## 📱 Code Flow

```
User taps "Buy" 
    ↓
IAPService.buyProduct(product)
    ↓
Platform shows native purchase dialog
    ↓
User confirms purchase
    ↓
purchaseStream emits PurchaseDetails
    ↓
_handlePurchase() verifies and delivers
    ↓
_deliverProduct() grants items/removes ads
    ↓
completePurchase() acknowledges transaction
```

---

## 🔐 Security Notes

For production apps, consider:

1. **Server-side verification**: Validate receipts on your backend
2. **Secure storage**: Store purchase state securely
3. **Obfuscation**: Enable code obfuscation in release builds

The current implementation stores purchases locally, which is fine for most games but can be bypassed by determined users.

---

## 📚 Resources

- [Flutter in_app_purchase docs](https://pub.dev/packages/in_app_purchase)
- [Apple StoreKit docs](https://developer.apple.com/storekit/)
- [Google Play Billing docs](https://developer.android.com/google/play/billing)
- [Codemagic IAP testing guide](https://blog.codemagic.io/flutter-in-app-purchases/)
