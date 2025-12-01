# Android IAP Testing Guide

## Option 1: Mock IAP for Emulator Testing (Recommended for Development)

Since Google Play Billing doesn't work in emulators, we can create a mock mode:

### Enable Mock Mode

In your app, you can detect if running in debug/emulator and show mock purchases.

### How to Test UI Without Real Billing

1. Run the app normally:
   ```bash
   flutter run
   ```

2. The shop will show products (they'll fail to load from Google Play)
3. But you can still test the UI flow

---

## Option 2: Use an Emulator with Google Play (Limited)

Some emulators include Google Play Services:

### Step 1: Create Emulator with Play Store

```bash
# List available system images with Google Play
flutter emulators

# Or via Android Studio:
# Tools → Device Manager → Create Device
# Choose a device with "Play Store" icon (like Pixel 6)
# Select system image with "(Google Play)" suffix
```

### Step 2: Sign into Google Account

1. Open the emulator
2. Open Google Play Store app
3. Sign in with a Google account
4. This account should be added as a License Tester in Play Console

### Step 3: The Catch ⚠️

Even with this setup, you STILL need:
- An app uploaded to Play Console (at least Internal Testing)
- The emulator's Google account as a License Tester
- To install the app FROM Play Store (Internal Testing track)

---

## Option 3: Physical Device (Best for Real Testing)

This is the most reliable method:

### Step 1: Set Up Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Pay one-time $25 developer fee
3. Create your app

### Step 2: Build & Upload

```bash
# Build release AAB
cd ~/development/color_clash_puzzle
flutter build appbundle --release

# Output at: build/app/outputs/bundle/release/app-release.aab
```

Upload to: Play Console → Your App → Testing → Internal Testing → Create Release

### Step 3: Add License Testers

Play Console → Settings → License Testing → Add your Gmail

### Step 4: Create In-App Products

Play Console → Monetize → In-app products → Create:

| Product ID | Name | Price | Type |
|------------|------|-------|------|
| remove_ads | Remove Ads | $0.99 | Non-consumable |
| premium_bundle | Premium Bundle | $4.99 | Non-consumable |
| extra_time | Extra Time | $0.99 | Consumable |
| shuffle_pack | Shuffle Pack | $0.99 | Consumable |
| hint_pack | Hint Pack | $0.99 | Consumable |
| color_bomb | Color Bomb | $1.99 | Consumable |
| freeze_time | Freeze Time | $1.99 | Consumable |
| coins_500 | 500 Coins | $0.99 | Consumable |
| coins_1500 | 1500 Coins | $2.99 | Consumable |
| coins_5000 | 5000 Coins | $7.99 | Consumable |

**Set each product to "Active"**

### Step 5: Wait & Install

- Wait 24-48 hours for products to propagate
- On your phone, open the Internal Testing link (from Play Console)
- Install the app from Play Store
- Purchases will be free test purchases!

---

## Quick Start: Test Without Play Console

For quick UI testing without setting up Play Console:

### Run in Debug Mode

```bash
flutter run -d <your-device-id>

# Find device ID with:
flutter devices
```

The app will run, but IAP will show "Store not available" or empty products. 
You can still navigate the shop UI and test everything else.

### Add a Debug Banner

The shop already handles the case where `isAvailable` is false - 
it will show appropriate messaging to the user.

---

## Testing Checklist

### Emulator (Limited)
- [ ] App launches correctly
- [ ] Shop screen loads
- [ ] UI shows "Store unavailable" gracefully
- [ ] Rest of game works perfectly

### Physical Device with License Testing
- [ ] Products load and show correct prices
- [ ] Tap "Buy" shows Google Play purchase dialog
- [ ] Purchase completes with "Test purchase"
- [ ] Items are granted (power-ups increase, ads removed)
- [ ] Restore purchases works
- [ ] Purchase persists after app restart

---

## Common Android Issues

| Issue | Solution |
|-------|----------|
| "Item not available" | Wait 24hrs after creating products |
| "This version of the app is not configured for billing" | Install from Play Store, not `flutter run` |
| Products list is empty | Check product IDs match exactly |
| "Authentication required" | Sign into Google Play on device |
| BillingClient disconnects | Check internet connection |
