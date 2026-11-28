# JoySDK iOS Integration Documentation

> This document provides a complete guide to integrating JoySDK into iOS projects using Objective-C.

---

---

##  Prerequisites & Terms of Use

Before integrating JoySDK, ensure the following conditions are met:

- ✅ You are an authorized partner or developer working with JoyGames or a whitelisted app.
- ✅ You have received the necessary credentials and configuration from the JoyGames Operations Team:
  - `FacebookAppID`, `FacebookClientToken`
  - `AppsFlyerDevKey`, `GIDClientID`
  - `GoogleService-Info.plist`
- ✅ Your iOS deployment target is **iOS 11.0 or later**
- ✅ Your app supports `arm64` (required for `JoySDK.xcframework`)
- ✅ You have obtained approval to use in-app purchases and user tracking (ATT)

> Please contact the JoySDK iOS team if you’re unsure about access or compatibility.


## SDK Features

- Account Management
- Apple/Facebook Login
- In-App Purchase (StoreKit)
- Event Tracking via AppsFlyer
- Firebase Push & Crashlytics

---

## Required Files

Files will be provided by the Operations team:

```
JoySDK.xcframework
Assets.bundle
GoogleService-Info.plist
(Additional: FacebookClientToken, FacebookAppID, AppsFlyerDevKey, AppID)
```

---

## 🛠 Installation & Setup

### 1. Add JoySDK Framework

- Drag `JoySDK.xcframework` and `Assets.bundle` into your Xcode project
- FacebookSDK:
  - `FBAEMKit.xcframework`
  - `FBSDKCoreKit_Basics.xcframework`
  - `FBSDKCoreKit.xcframework`
  - `FBSDKLoginKit.xcframework`
- Firebase libraries:
  - `FirebaseAnalytics.xcframework`
  - `FirebaseCore.xcframework`
  - `FirebaseCoreDiagnostics.xcframework`
  - `FirebaseCrashlytics.xcframework`
  - `FirebaseInstallations.xcframework`
  - `FirebaseMessaging.xcframework`
  - `...`
- AppsFlyer:
  - `AppsFlyerLib.xcframework`

#### Required System Frameworks:
- `StoreKit.framework`
- `WebKit.framework`
- `AdSupport.framework`
- `AppTrackingTransparency.framework`
- `AuthenticationServices.framework`
- `Accelerate.framework`
- `SystemConfiguration.framework`
- `Security.framework`
- `CoreTelephony.framework`
- `UserNotifications.framework`
- `AppTrackingTransparency`
- `AuthenticationServices`

### 2. Add Required Permissions

Add to your `Info.plist`:

```xml
<key>FacebookAppID</key>
<string>YOUR_FACEBOOK_APP_ID</string>
<key>FacebookClientToken</key>
<string>YOUR_FACEBOOK_CLIENT_TOKEN</string>
<key>FacebookDisplayName</key>
<string>YourAppName</string>
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>fbYOUR_FACEBOOK_APP_ID</string>
      <string>com.googleusercontent.apps.ggclient_id</string>
    </array>
  </dict>
</array>
<key>ClientID</key>
<string>APP_ClientID</string>
<key>AppsFlyerId</key>
<string>12345</string>
<key>AppsFlyerDevKey</key>
<string>abcxyz</string>
<key>GIDClientID</key>
<string>ggclient_id.apps.googleusercontent.com</string>
<key>GameAutoplay</key>
<false/>
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>fbapi</string>
  <string>fbapi20130214</string>
  <string>fbapi20130410</string>
  <string>fbapi20130702</string>
  <string>fbapi20131010</string>
  <string>fbapi20131219</string>
  <string>fbapi20140410</string>
  <string>fbapi20140116</string>
  <string>fbapi20150313</string>
  <string>fbapi20150629</string>
  <string>fbapi20160328</string>
  <string>fbauth</string>
  <string>fb-messenger-share-api</string>
  <string>fbauth2</string>
  <string>fbshareextension</string>
</array>
<key>UIViewControllerBasedStatusBarAppearance</key>
<false/>
<key>NSMotionUsageDescription</key>
<string>This app needs to be able to access your motion use</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>This identifier will be used to deliver personalized ads to you.</string>
<key>NSUserTrackingUsageDescription</key>
<string>This identifier will be used to deliver personalized ads to you.</string>
```



### Explanation for `NSUserTrackingUsageDescription`

The `NSUserTrackingUsageDescription` key is required by Apple if your app uses the AppTrackingTransparency framework to request permission to track the user.

This message will be displayed in the system prompt shown to users starting from iOS 14.5+.  
We recommend writing this message clearly, such as:

> “This identifier will be used to deliver personalized ads to you.”

---

## Bridging Header

1. Add a Swift file → Xcode will prompt for bridging header → Click Yes
2. You don’t need to write Swift code, just keep the file.

---

## SDK Initialization

### 1. Initialize SDK (Required)

In your `AppDelegate.m`, you must call `initSdk:` before any other SDK method:

```objc
#import <JoySDK/JoySDK.h>

[[JoySDK instance] initSdk:^(NSString *status) {
    NSLog(@"SDK Init Status: %@", status);
}];
```

---

## Delegate Integration

To handle login events from JoySDK, implement the `NSDKDelegate` protocol:

### 2. Conform to Delegate

In your ViewController:

```objc
@interface YourViewController () <NSDKDelegate>
```

### 3. Set the Delegate

Usually in `viewDidLoad`:

```objc
[[JoySDK instance] setSdkDelegate:self];
```

### 4. Implement Delegate Methods

```objc
- (void)loginSuccess:(NSString *)userID
        andUserName:(NSString *)userName
             andName:(NSString *)name
      andAccessToken:(NSString *)access_token {
    // Handle login success
}
```
| Parameter      | Type         | Description                                                                 |
|----------------|--------------|-----------------------------------------------------------------------------|
| `userID`       | `NSString *` | Unique user identifier. Used as the primary account ID for game login.     |
| `userName`     | `NSString *` | Username or nickname of the user. Optional for display.                    |
| `name`         | `NSString *` | Display name of the user. Shown in the game or app UI.                     |
| `access_token` | `NSString *` | Session access token. Used to verify login status via API on your backend. |

```

- (void)loginFail:(NSString *)message {
    // Handle login failure
}
```

> The `accessToken` can be used for backend verification and API access.

---



---

## 🔔 Push Notification & Tracking Permission Integration

To enable Firebase Push Notifications and ensure correct integration with JoySDK, follow the steps below:

### 1. Extend Required Delegates in AppDelegate

```objc
@interface AppDelegate () <FIRMessagingDelegate, UNUserNotificationCenterDelegate>
```

### 2. Register for Remote Notifications

```objc
- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [[JoySDK instance] application:application didRegisterForRemoteNotificationsWithDeviceToken:deviceToken];
}
```

### 3. Handle Firebase Messaging Token

```objc
- (void)messaging:(FIRMessaging *)messaging didReceiveRegistrationToken:(NSString *)fcmToken {
    [[FirebaseManager sharedInstance] messaging:messaging didReceiveRegistrationToken:fcmToken];
}
```

> These steps are required if you're using Firebase-based push notifications or want to track devices via FCM.


### 4. Required AppDelegate Methods

Add the following methods in your `AppDelegate.m` to ensure JoySDK handles tracking and notifications properly:

```objc
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [[JoySDK instance] applicationDelegate:self andApplication:application didFinishLaunchingWithOptions:launchOptions];
    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [[JoySDK instance] applicationDidBecomeActive:application];
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    return [[JoySDK instance] application:app openURL:url options:options];
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [[JoySDK instance] application:application didRegisterForRemoteNotificationsWithDeviceToken:deviceToken];
}
```

> These methods are required for JoySDK to manage user sessions, push tokens, deeplinks, and App Tracking Transparency permission requests.
## 🔐 Authentication Flow


### Receiving SDK notifications — `setNotifyListener:`

Register a block to receive events that the SDK sends to the game (for example, when the player logs out).

```objc
[[NFsdk instance] setNotifyListener:^(NSString *type, NSDictionary *data) {
    if ([type isEqualToString:@"logout"]) {
        NSString *userId = data[@"userId"];
        // Game logout
    }
}];
```

**Block parameters**

| Parameter | Type | Description |
|---|---|---|
| `type` | `NSString *` | Event type; compare it with the `NFsdkNotifyType*` constants |
| `data` | `NSDictionary *` | Extra data for the event |

**Notes**

- Call it once, preferably right after `initSdk:`. The SDK keeps **one** listener only: a later call replaces the previous one; pass `nil` to remove it.

### Show Sign-In UI

```objc
[[JoySDK instance] showSignInView];
```
#### **logout Account Interface**

This action will trigger an account change and requires the game to log the user out of the current session and return to the login screen (outgame state).

```objc
[[JoySDK instance] logout];
// This command logs out of the SDK, sends a callback to the game, and then displays the login form again.
```

### Delete Account

Before displaying the delete account button, please check whether the system is ready to proceed with the account deletion.

```objc
if ([JoySDK instance].isSub) {
    // If isSub returns true, show the delete account button
    [self.deleteAccountButton setHidden:NO];
} else {
    // If isSub returns false, hide the delete account button
    [self.deleteAccountButton setHidden:YES];
}
```
The `isSub` property indicates whether the account is eligible for deletion.

When the user clicks the delete account button, call the deleteAccount method:

```objc
[[JoySDK instance] deleteAccount:^(NSString *code) {
    if ([code isEqualToString:@"success"]) {
      // Account deletion was successful
      // Logging Out After Successful Deletion
      // Update UI to reflect account deletion
    } else {
        // Account deletion failed
    }
}];
```
#### **Phone Number Verification (foneVerify)**

Triggers the mandatory phone number verification flow required by national regulations.

- Verification is **required** by the game but runs **non-blocking** in the background.
- The game continues processing other tasks regardless of the user's current verification status — no need to await the result.
- Once the user successfully completes verification, the SDK automatically fires the `callback`.

> 📌 **When to call:** Invoke immediately after SDK initialization or after a successful login.

```java
[[JoySDK instance] foneVerify:^{
    
}];
```

#### **Maintenance**

Checks server availability before allowing the user to enter the game.

- This call is **blocking**: if the server is under maintenance, the SDK displays a maintenance notice and prevents the user from proceeding.
- `callback` is only triggered when the server is confirmed open, signaling the game to proceed with the enter-game flow.

> 📌 **When to call:** Invoke when the user taps the "Enter Game" button after selecting a server.

```objc
[[JoySDK instance] maintenance:^{
    // Server is open — place your enter-game logic here
    NSLog(@"Game play");
}];
```


**Behavior:**
- **Server is CLOSED** — The SDK displays a popup notifying the user of the current server status, along with a countdown timer until the server reopens. The callback is not invoked.
- **Server is OPEN** — The SDK invokes the callback block, which is where you place your in-game entry logic.

**Where to place this call:**  
Call `maintenance:` after the user has selected a server and proceeds to enter the game. Do not call it earlier in the flow (e.g., at app launch or login).


### 5. Webpage Interface
```objc
// PType_FBFanpage
// PType_FBGroup
// PType_AppPage
// PType_Review
[JoySDK toPage:PType_FBFanpage andCompleted:^{
    NSLog(@"completed");
}];
```
---

## 💳 In-App Purchase (IAP)

### Example

```objc
NProductObject *product = [NProductObject new];
product.productId = @"com.game.coin100";
product.productName = @"100 Coins";
product.amount = @"25000";
product.orderId = @"ORDER123";
product.serverId = @"S1";
product.roleId = @"R123";
product.extraInfo = @"promo=summer";

[[JoySDK instance] payment:productObject andCallback:^(NSString *code, NSString *message) {
    // code == @"1" → Payment successful
    // code == @"0" → Payment failed
    // message → Descriptive status or error message

    // Once in-app purchase is complete (code == @"1"),
    // all item delivery or reward logic is handled via server-to-server callbacks,
    // not directly in the app.

    NSLog(@"payment code: %@ andMessage: %@", code, message);
}];

```

### Product Parameters

| Field        | Description                         |
|--------------|-------------------------------------|
| `productId`  | Apple IAP product ID                |
| `productName`| Display name of product             |
| `orderId`    | Unique order ID from your server    |
| `serverId`   | Server identification (S1, S2...)   |
| `roleId`     | Character/Role ID in-game           |
| `extraInfo`  | Optional tracking/metadata          |

---

## 📊 Event Tracking

### Built-in Tracking Methods

```objc
[[JoySDK instance] createRole:@"role_001"];
[[JoySDK instance] tutorialCompleted];
[[JoySDK instance] purchaseCheckout];
[[JoySDK instance] paid:Paid_FIRST];
[[JoySDK instance] levelUp:10];
[[JoySDK instance] vipLevelUp:2];
[[JoySDK instance] retention:3];
[[JoySDK instance] joinGuild];
[[JoySDK instance] stageComplete];
[[JoySDK instance] stageComplete:5];
```

### Custom Tracking Event

```objc
[[JoySDK instance] trackingEvent:@"event_name"];
[[JoySDK instance] trackingEvent:@"event_with_data" withValues:@{@"character":@"Luffy", @"server":@"S1"}];
```

#### **Paid Type Enum**

```objc
typedef NS_ENUM(NSInteger, G_PaidType) {
    Paid_FIRST,
    Paid_WEEK,
    Paid_MONTH,
    Paid_BATTLE_PASS
};
```
## Webpage
```objc
  //PType_FBFanpage: open Facebook fanpage in web browser
  //PType_FBGroup: open Facebook group
  //PType_AppPage: open the app's store page
  //PType_Review: trigger in-app review window
  
  [JoySDK toPage:PType_AppPage andCompleted:^{
      NSLog(@"completed");
  }];
```

---

## 📞 Verify User from JoyGames System

Verify login access token by calling:

```http
GET https://sdkapi.joygames.vn/internal/users/me
Headers: Authorization: <accessToken>
```

Or:

```http
GET https://sdkapi.joygames.vn/internal/users/me?authorization=<accessToken>
```

---

## ℹ️ Notes

- All config values (FacebookAppID, Tokens, GoogleService-Info.plist) are provided by the Ops team.
- Firebase analytics may delay logs by 1–2 hours.
- IAP product availability on App Store can take 24–48h.

---

## 📂 Sample Project

A complete working sample project is included in `/sample`.

---

## 📬 Contact

For support and SDK updates, contact JoySDK iOS team.
