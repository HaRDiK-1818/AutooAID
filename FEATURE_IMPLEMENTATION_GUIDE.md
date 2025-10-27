# Feature Implementation Guide

## Overview
This document describes the new features added to your AutoAid Flutter app, along with setup instructions.

## Features Implemented

### 1. Register Mechanic Page - Enhanced Location Selection ✓

**What was added:**
- Google Maps location picker dialog
- Auto-detect location button
- Map-based location selection with tap-to-select
- Visual feedback showing latitude/longitude coordinates

**Files Modified:**
- `lib/register_mechanic_screen.dart`

**How it works:**
1. Mechanic can click "Auto-detect Location" to use GPS
2. Mechanic can click "Pick on Map" to open an interactive map
3. On the map, tap anywhere to place a marker
4. Click "Confirm Location" to save the selected location
5. Latitude and longitude are automatically saved to Firebase under the mechanic's document in the `mechanics` collection

**Firebase Structure:**
```
mechanics/{mechanicId}
  - location:
    - latitude: double
    - longitude: double
    - address: string
  - isAvailable: boolean (defaults to true)
```

### 2. Mechanic Dashboard - Availability Toggle ✓

**What was enhanced:**
- Toggle button to control availability status
- Visual indicator showing "Available" or "Unavailable" status
- Real-time updates to Firebase

**Files Modified:**
- `lib/mechanic_dashboard_screen.dart`

**How it works:**
1. Switch toggles between ON (available) and OFF (unavailable)
2. When ON, `isAvailable` field in Firebase is set to `true`
3. When OFF, `isAvailable` field in Firebase is set to `false`
4. Changes are reflected immediately for users searching for services

### 3. User Section - Service Request Flow ✓

**What was implemented:**
1. **Roadside Repair Screen** - Shows available mechanics with distance
2. **Towing Service Screen** - Fetches from Firebase and filters by service type
3. **Home Service Screen** - Fetches from Firebase and filters by service type

**Files Modified:**
- `lib/roadside_repair_screen.dart` (was already implemented)
- `lib/towing_service_screen.dart`
- `lib/home_service_screen.dart`
- `lib/request_service_screen.dart`

**How it works:**
- All screens now filter mechanics where `isAvailable == true`
- Display shows: mechanic name, garage name, rating, and distance from user
- Distance calculation uses Geolocator
- Users can tap "Request Service" to create a service request

### 4. Service Request Creation ✓

**What was added:**
- Service requests are created in the `requests` collection
- Requests include user ID, mechanic ID, location, service type, and status

**Files Modified:**
- `lib/request_service_screen.dart`

**Firebase Structure:**
```
requests/{requestId}
  - userId: string
  - mechanicId: string
  - customerName: string
  - customerEmail: string
  - customerLocation:
    - latitude: double
    - longitude: double
    - address: string
  - mechanicName: string
  - mechanicGarage: string
  - serviceType: string
  - description: string
  - status: string ("pending", "accepted", "rejected")
  - createdAt: timestamp
  - updatedAt: timestamp
```

### 5. Mechanic Dashboard - Requests Section ✓

**What exists:**
- Real-time stream of service requests
- Shows incoming requests filtered by `mechanicId`
- Accept/Reject buttons for pending requests
- Status updates

**Files:**
- `lib/mechanic_dashboard_screen.dart` (was already implemented)

## Permissions Required

### Android (`android/app/src/main/AndroidManifest.xml`)
Add these permissions inside `<manifest>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>

<!-- Add this for API 29+ -->
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
```

Add Google Maps API key in `<application>`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

### iOS (`ios/Runner/Info.plist`)
Add these keys:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby mechanics</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>We need your location to provide service</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>We need your location to provide service</string>
```

## Google Maps API Setup

### Steps to Enable Maps API

1. **Go to Google Cloud Console:**
   - Visit: https://console.cloud.google.com/

2. **Create/Select Project:**
   - Create a new project or select existing one

3. **Enable Required APIs:**
   - Go to "APIs & Services" > "Library"
   - Enable "Maps SDK for Android"
   - Enable "Maps SDK for iOS"

4. **Create API Key:**
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "API Key"
   - Copy the API key

5. **Add API Key to Android:**
   - Edit `android/app/src/main/AndroidManifest.xml`
   - Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual key

6. **Add API Key to iOS:**
   - Edit `ios/Runner/AppDelegate.swift`
   - Add: `GMSServices.provideAPIKey("YOUR_API_KEY")`

7. **Restrict API Key (Recommended):**
   - Go to API Key settings
   - Add application restrictions (Android package name / iOS bundle ID)
   - Add API restrictions (Maps SDK only)

## Testing the Features

### Test Mechanic Registration:
1. Open the app
2. Go to "Register as Mechanic"
3. Fill in the form
4. Click "Auto-detect Location" OR "Pick on Map"
5. Complete registration
6. Verify in Firebase Console that location was saved

### Test Availability Toggle:
1. Login as mechanic
2. Toggle availability switch ON/OFF
3. Check Firebase Console - `isAvailable` should update

### Test Service Requests:
1. Login as user
2. Go to "Roadside Repair", "Towing", or "Home Service"
3. See only available mechanics
4. Tap "Request Service"
5. Fill in details and submit
6. Verify request appears in Firebase `requests` collection

### Test Mechanic Dashboard - Requests:
1. Login as mechanic
2. View "Service Requests" section
3. See incoming requests in real-time
4. Click Accept/Reject
5. Verify status updates in Firebase

## Firebase Collections Structure

### mechanics
```javascript
{
  fullName: string,
  garageName: string,
  email: string,
  contactNumber: string,
  serviceType: string,
  workingHours: string,
  profileImageUrl: string,
  location: {
    latitude: number,
    longitude: number,
    address: string
  },
  rating: number (default 0.0),
  totalRatings: number (default 0),
  isAvailable: boolean (default true),
  createdAt: timestamp,
  userType: "mechanic"
}
```

### requests
```javascript
{
  userId: string,
  mechanicId: string,
  customerName: string,
  customerEmail: string,
  customerLocation: {
    latitude: number,
    longitude: number,
    address: string
  },
  mechanicName: string,
  mechanicGarage: string,
  serviceType: string,
  description: string,
  status: string ("pending", "accepted", "rejected", "completed"),
  createdAt: timestamp,
  updatedAt: timestamp
}
```

## Dependencies Already in pubspec.yaml

The following packages are already included and configured:
- `google_maps_flutter: ^2.9.0`
- `geolocator: ^13.0.1`
- `geocoding: ^3.0.0`
- `cloud_firestore: ^6.0.2`
- `firebase_auth: ^6.1.0`
- `firebase_storage: ^13.0.3`
- `permission_handler: ^11.3.1`

## Next Steps

1. **Add API Keys:**
   - Configure Google Maps API in AndroidManifest.xml and iOS
   
2. **Test on Device:**
   - Run `flutter run` on a physical device (location services need real device)
   
3. **Deploy:**
   - Build APK/IPA for testing
   - Test in production environment

## Notes

- All existing Firebase connections remain unchanged
- No data migration needed - new fields are optional
- Location permissions must be granted by user for features to work
- Map picker requires Google Maps API key to function
- Distance calculations are approximate (in kilometers)

## Troubleshooting

### Location Not Showing:
- Check that permissions are granted in device settings
- Verify location services are enabled
- Check Google Maps API key is correctly configured

### Mechanics Not Showing:
- Check that `isAvailable` field exists and is `true`
- Verify location data is saved correctly
- Check radius limits (10km for roadside, 50km for towing/home)

### Map Not Loading:
- Verify API key is correct
- Check internet connection
- Ensure billing is enabled on Google Cloud project

