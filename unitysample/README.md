# JoySDK Integration for Unity

This document describes the verified iOS integration of **JoySDK** into a **Unity** project.

The package provides the native JoySDK framework, the Unity-to-iOS bridge, application lifecycle integration, callback delivery, and the required Xcode post-build configuration.

> This document is based on the current integration source and reference Xcode project. Project-specific values such as Bundle Identifier, URL schemes, authentication configuration, payment products, and third-party credentials must be supplied separately for each game.

---

## Demo & Reference Screenshots

### Demo Video

[▶ Watch JoySDK Integration Demo](docs/demo.mp4)

[▶ Watch JoySDK Integration Demo](docs/demo_manual.mp4)

> If GitLab does not play the MP4 inline, click the link above to open or download the video.

### Xcode Configuration Screenshots

<table>
  <tr>
    <td align="center">
      <a href="docs/xcode-project/1.png">
        <img src="docs/xcode-project/1.png" width="260"><br>
        <b>Framework Integration</b>
      </a>
    </td>
    <td align="center">
      <a href="docs/xcode-project/2.png">
        <img src="docs/xcode-project/2.png" width="260"><br>
        <b>Other Linker Flags</b>
      </a>
    </td>
    <td align="center">
      <a href="docs/xcode-project/3.png">
        <img src="docs/xcode-project/3.png" width="260"><br>
        <b>Assets.bundle</b>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center">
      <a href="docs/xcode-project/4_1.png">
        <img src="docs/xcode-project/4_1.png" width="260"><br>
        <b>Bridging Header</b>
      </a>
    </td>
    <td align="center">
      <a href="docs/xcode-project/4_2.png">
        <img src="docs/xcode-project/4_2.png" width="260"><br>
        <b>Swift / Obj-C Setup</b>
      </a>
    </td>
    <td align="center">
      <a href="docs/xcode-project/4_3.png">
        <img src="docs/xcode-project/4_3.png" width="260"><br>
        <b>Bridging Header Reference</b>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center">
      <a href="docs/xcode-project/5.png">
        <img src="docs/xcode-project/5.png" width="260"><br>
        <b>JoySDK Package</b>
      </a>
    </td>
  </tr>
</table>

Click a thumbnail to open the full-size image.

---

## 1. Environment

- **Unity:**
- **JoySDK:** Latest package supplied by the JoySDK team
- **Platform:** iOS
- **Native integration:** Objective-C / Objective-C++
- **Unity bridge:** C#
- **Generated output:** Xcode project

---

## 2. Recommended Unity Project Structure

Place the JoySDK integration package under the Unity project as follows:

```text
Assets/
└── Plugins/
    └── AuthSdk/
        └── iOS/
            ├── AppDelegate.h
            ├── AppDelegate.mm
            ├── JoySdkBridge.h
            ├── JoySdkBridge.mm
            │
            ├── Editor/
            │   └── JoySDKPostProcess.cs
            │
            ├── Scripts/
            │   └── JoySDKUnity.cs
            │
            └── jsdk/
                ├── Assets.bundle
                ├── JoySDK.xcframework
                └── thirdparty/
```

The exact content of `thirdparty/` may vary depending on the JoySDK release delivered for the project.

The three main integration files are:

```text
AppDelegate.mm
JoySdkBridge.mm
JoySDKUnity.cs
```

These three files form the core integration path between the iOS application lifecycle, JoySDK native APIs, and the Unity game code.

---

## 3. Core Integration Files

### 3.1 `AppDelegate.mm`

`AppDelegate.mm` connects JoySDK to the iOS application lifecycle.

Main responsibilities:

- extends Unity's `UnityAppController`
- initializes JoySDK during application startup
- registers `JoySdkBridge` as the JoySDK delegate
- forwards URL callbacks to JoySDK
- forwards application active state
- forwards APNs device-token registration
- terminates pending purchase handling when the application exits

The custom controller is registered with:

```objc
IMPL_APP_CONTROLLER_SUBCLASS(AppDelegate)
```

This registration is required for the custom `AppDelegate` to receive the Unity iOS lifecycle callbacks.

JoySDK initialization is performed from:

```objc
- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
```

The current implementation includes:

```objc
[[JoySDK instance] setSdkDelegate:[JoySdkBridge instance]];

[[JoySDK instance] initSdk:^(NSString *status) {
    NSLog(@"load init = %@", status);
}];

[[JoySDK instance] applicationDelegate:self
                        andApplication:application
         didFinishLaunchingWithOptions:launchOptions];
```

A successful startup can be checked in the Xcode console:

```text
joysdk: init sdk
load init = ...
```

`AppDelegate.mm` must be compiled into the **UnityFramework** target.

Verify:

```text
TARGETS
→ UnityFramework
→ Build Phases
→ Compile Sources
→ AppDelegate.mm
```

---

### 3.2 `JoySdkBridge.mm`

`JoySdkBridge.mm` is the native bridge between Unity and JoySDK.

It has two main responsibilities:

1. receive native function calls from Unity C#
2. convert JoySDK callbacks into JSON and send them back to Unity

The bridge exposes C-compatible functions that can be called through `DllImport("__Internal")`.

Examples include:

```text
__JoyBridgeInit
__JoyInitSdk
__JoyShowSignIn
__JoyLogout
__JoyDeleteAccount
__JoyPayment
__JoyMaintenance
__JoyFoneVerify
__JoyIsSub
__JoyToPage
```

It also exposes JoySDK tracking functions.

When JoySDK returns a delegate callback or completion block, `JoySdkBridge.mm` converts the result to JSON and returns it to Unity using:

```objc
UnitySendMessage(...)
```

Example login payload:

```json
{
  "type": "login",
  "code": 1,
  "data": {
    "userid": "...",
    "username": "...",
    "name": "...",
    "accesstoken": "..."
  }
}
```

Example maintenance payload:

```json
{
  "type": "maintenance",
  "code": 1,
  "data": {
    "status": "success"
  }
}
```

The Objective-C completion block does not automatically reach C#.  
`JoySdkBridge.mm` explicitly converts the callback result and sends it back through `UnitySendMessage`.

---

### 3.3 `JoySDKUnity.cs`

`JoySDKUnity.cs` is the Unity-facing wrapper for JoySDK.

It declares the native bridge functions using:

```csharp
[DllImport("__Internal")]
```

and provides Unity methods such as:

```text
InitSdk()
ShowSignIn()
Logout()
DeleteAccount()
IsSub()
JoyPayment(...)
Maintenance()
FoneVerify()
ToPage(...)
```

It also exposes the JoySDK tracking APIs.

Native callback data is received through:

```csharp
public void OnJoySdkMessage(string json)
```

The JSON payload is parsed into `JoyMessage` and then dispatched to subscribed game code through:

```csharp
MessageReceived?.Invoke(message);
```

A game script must explicitly subscribe to the event:

```csharp
private void OnEnable()
{
    joySdk.MessageReceived += HandleJoySdkMessage;
}

private void OnDisable()
{
    joySdk.MessageReceived -= HandleJoySdkMessage;
}
```

Example:

```csharp
private void HandleJoySdkMessage(JoySDKUnity.JoyMessage message)
{
    if (message.type == "login" && message.code == 1)
    {
        Debug.Log("JoySDK login success: " + message.data.userid);
    }
}
```

The callback method name is not important.  
The connection is created by the `+=` event subscription.

---

## 4. Integration Flow

### Native API call flow

```text
Game code
    ↓
JoySDKUnity.cs
    ↓
DllImport("__Internal")
    ↓
JoySdkBridge.mm
    ↓
JoySDK native API
```

### Callback flow

```text
JoySDK delegate / completion callback
    ↓
JoySdkBridge.mm
    ↓
JSON payload
    ↓
UnitySendMessage(...)
    ↓
JoySDKUnity.OnJoySdkMessage(string json)
    ↓
MessageReceived event
    ↓
Game-specific callback handler
```

### iOS lifecycle flow

```text
iOS application startup
    ↓
AppDelegate.mm
    ↓
JoySDK initialization
    ↓
JoySdkBridge registered as JoySDK delegate
    ↓
JoySDK ready for Unity calls
```

---

## 5. Login Flow

The game can open the JoySDK login screen by calling:

```csharp
joySdk.ShowSignIn();
```

Flow:

```text
Game requests login
    ↓
JoySDKUnity.cs
    ↓
JoySdkBridge.mm
    ↓
JoySDK showSignInView
    ↓
User completes login
    ↓
JoySDK login delegate
    ↓
JoySdkBridge.mm
    ↓
Unity callback
```

The native login callback provides:

```objc
- (void)loginSuccess:(NSString *)userID
         andUserName:(NSString *)userName
             andName:(NSString *)name
      andAccessToken:(NSString *)accessToken
```

The bridge returns:

```json
{
  "type": "login",
  "code": 1,
  "data": {
    "userid": "...",
    "username": "...",
    "name": "...",
    "accesstoken": "..."
  }
}
```

The game should use the returned JoySDK account data according to its own authentication/server flow.

---

## 6. Maintenance

Call:

```csharp
joySdk.Maintenance();
```

The native bridge executes JoySDK's maintenance API and waits for its completion callback.

Current callback format:

```json
{
  "type": "maintenance",
  "code": 1,
  "data": {
    "status": "success"
  }
}
```

The game should continue its normal entry flow only after the expected maintenance callback is received.

---

## 7. Phone Verification

`FoneVerify()` maps to JoySDK's native `foneVerify:` API.

Current callback format:

```json
{
  "type": "foneVerify",
  "code": 1,
  "data": {
    "open": true
  }
}
```

By default, JoySDK may trigger phone verification during the first login flow.

Any additional in-game phone-verification entry points should follow the actual operation/business requirements defined for the game.

---

## 8. Logout and Delete Account

Logout callback type:

```text
logout
```

Delete-account callback type:

```text
deleteAccount
```

For the current bridge implementation:

```text
"success" or "1" → code = 1
other values     → code = -1
```

---

## 9. Payment

Unity calls:

```csharp
joySdk.JoyPayment(
    productId,
    orderId,
    productName,
    amount,
    serverId,
    roleId,
    extraInfo
);
```

The native bridge creates an `NProductObject`:

```objc
NProductObject *product = [[NProductObject alloc] init];

product.productId = ...;
product.orderId = ...;
product.productName = ...;
product.amount = ...;
product.serverId = ...;
product.roleId = ...;
product.extraInfo = ...;
```

and calls:

```objc
[[JoySDK instance] payment:product andCallback:...];
```

Current callback format:

```json
{
  "type": "payment",
  "code": 1,
  "data": {
    "status": "...",
    "message": "...",
    "productId": "...",
    "orderId": "..."
  }
}
```

Current success mapping:

```text
"1" or "success" → code = 1
otherwise        → code = -1
```

> The sample `Payment()` method in `JoySDKUnity.cs` contains test/example values. Production code must call `JoyPayment(...)` using real order and player data.

---

## 10. Supported Bridge APIs

The current Unity wrapper exposes:

```text
InitSdk
ShowSignIn
Logout
DeleteAccount
IsSub
Payment / JoyPayment
Maintenance
FoneVerify
SetMaintenance
ToPage
TrackingCreateRole
TrackingTutorialCompleted
TrackingPaid
TrackingLevelUp
TrackingVipLevelUp
TrackingRetention
TrackingJoinGuild
TrackingStageComplete
TrackingEvent
```

The native bridge may contain additional exported functions that are not currently wrapped as public C# methods.

---

## 11. Xcode Post-build Configuration

`JoySDKPostProcess.cs` runs automatically after Unity exports the iOS Xcode project:

```csharp
[PostProcessBuild(100)]
```

Its purpose is to apply required Xcode configuration automatically and reduce manual configuration after each Unity build.

### 11.1 Other Linker Flags

The current configuration adds:

```text
-ObjC
-lc++
-lz
```

to the required Xcode targets.

Reference:

[Open full-size screenshot](docs/xcode-project/2.png)

`-ObjC` is important for Objective-C categories used by some dependencies.

Without it, runtime errors may occur, for example:

```text
+[NSData gul_dataByGzippingData:error:]: unrecognized selector
```

---

### 11.2 `Assets.bundle`

The JoySDK resource bundle must be included in the final application:

```text
Assets.bundle
```

The expected Xcode configuration is:

```text
Unity-iPhone
→ Build Phases
→ Copy Bundle Resources
→ Assets.bundle
```

Reference:

[Open full-size screenshot](docs/xcode-project/3.png)

---

## 12. JoySDK Framework Integration

JoySDK and all required third-party frameworks must be included in the generated Xcode project.

Typical package structure:

```text
jsdk/
├── JoySDK.xcframework
├── Assets.bundle
└── thirdparty/
```

Reference screenshots:

- [Framework integration](docs/xcode-project/1.png)
- [JoySDK package](docs/xcode-project/5.png)

The exact third-party framework list may differ between JoySDK versions.

---

## 13. Swift / Objective-C Bridging Header

The reference Xcode project uses:

```text
Libraries/Plugins/AuthSdk/iOS/Unity-iPhone-Bridging-Header.h
```

as the Objective-C Bridging Header where required by Swift/Objective-C mixed integration.

References:

- [Bridging Header configuration](docs/xcode-project/4_1.png)
- [Swift / Objective-C setup](docs/xcode-project/4_2.png)
- [Bridging Header path](docs/xcode-project/4_3.png)

This setting is only required when the project contains Swift code that must access Objective-C declarations through the bridging header.

---

## 14. JoySDK Application Lifecycle Forwarding

`AppDelegate.mm` forwards the required iOS lifecycle events to JoySDK.

### URL callbacks

```objc
[[JoySDK instance] application:application
                         openURL:url
                         options:options];
```

### Application active state

```objc
[[JoySDK instance] applicationDidBecomeActive:application];
```

### Push notification token

```objc
[[JoySDK instance]
    application:application
    didRegisterForRemoteNotificationsWithDeviceToken:deviceToken];
```

### Application termination

```objc
[[JoySDK instance] terminatePurchase];
```

These callbacks must remain connected for the related SDK features to work correctly.

---

## 15. Debugging

### Xcode Console

Unity logs generated with:

```csharp
Debug.Log(...)
```

are visible in the Xcode console when running the iOS build on a device.

For example:

```csharp
Debug.Log("[JoySDKUnity] " + json);
```

allows the raw callback payload from the native bridge to be inspected.

Native Objective-C logs can be printed with:

```objc
NSLog(@"JoySDK callback: %@", value);
```

A useful callback debug sequence is:

```text
JoySDK native callback
    ↓
JoySdkBridge.mm log
    ↓
UnitySendMessage
    ↓
JoySDKUnity.cs log
    ↓
Game handler log
```

This makes it easier to identify whether an issue occurs in JoySDK, the native bridge, or the Unity-side callback handler.

---

## 16. Project-specific Configuration

The following values are not universal and must be confirmed for each game:

- Bundle Identifier
- JoySDK version
- JoySDK package contents
- authentication configuration
- Google client configuration
- Facebook application configuration
- Apple Sign In configuration
- URL schemes
- push-notification configuration
- `Info.plist` entries
- payment products
- server information
- role/player identifiers
- order-generation flow

Do not reuse application identifiers, login credentials, payment identifiers, or third-party service credentials from another game.

---

## Summary

The integration is divided into three core layers:

```text
AppDelegate.mm
    → iOS lifecycle and JoySDK initialization

JoySdkBridge.mm
    → JoySDK native API bridge and callback conversion

JoySDKUnity.cs
    → Unity-facing API wrapper and callback dispatch
```

Together with the JoySDK package and `JoySDKPostProcess.cs`, these files provide the complete bridge between the game and JoySDK on iOS.
