
#import "AppDelegate.h"
#import "JoySdkBridge.h"

extern bool _unityAppReady;

@implementation AppDelegate

#if UNITY_SUPPORT_ROTATION
//overwrite to lock orientation when call SDK
- (UIInterfaceOrientationMask)application:(UIApplication*)application supportedInterfaceOrientationsForWindow:(UIWindow*)window
{
    /*
    // No rootViewController is set because we are switching from one view controller to another, all orientations should be enabled
    if ([window rootViewController] == nil)
        return UIInterfaceOrientationMaskAll;

    // During splash screen show phase no forced orientations should be allowed.
    // This will prevent unwanted rotation while splash screen is on and application is not yet ready to present (Ex. Fogbugz cases: 1190428, 1269547).
    if (!_unityAppReady)
        return [_rootController supportedInterfaceOrientations];

    // Some presentation controllers (e.g. UIImagePickerController) require portrait orientation and will throw exception if it is not supported.
    // At the same time enabling all orientations by returning UIInterfaceOrientationMaskAll might cause unwanted orientation change
    // (e.g. when using UIActivityViewController to "share to" another application, iOS will use supportedInterfaceOrientations to possibly reorient).
    // So to avoid exception we are returning combination of constraints for root view controller and orientation requested by iOS.
    // _forceInterfaceOrientationMask is updated in willChangeStatusBarOrientation, which is called if some presentation controller insists on orientation change.
    return [[window rootViewController] supportedInterfaceOrientations] | _forceInterfaceOrientationMask;
    */
    return (1 << UIInterfaceOrientationLandscapeRight) | (1 << UIInterfaceOrientationLandscapeLeft);
}
#endif

- (BOOL)application:(UIApplication *)application
            openURL:(NSURL *)url
            options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    BOOL handled = [[JoySDK instance] application:application openURL:url options:options];
    if (handled) return YES;
    return [super application:application openURL:url options:options];
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [super application:application didFinishLaunchingWithOptions:launchOptions];
    
    NSLog(@"joysdk: init sdk");
    [[JoySDK instance] setSdkDelegate:[JoySdkBridge instance]];
    [[JoySDK instance] initSdk:^(NSString *status) {
        NSLog(@"load init = %@", status);
    }];
    [[JoySDK instance] applicationDelegate:self
                                andApplication:application
                 didFinishLaunchingWithOptions:launchOptions];
    
    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [super applicationDidBecomeActive:application];
        [[JoySDK instance] applicationDidBecomeActive:application];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [super applicationWillTerminate:application];
    [[JoySDK instance] terminatePurchase];
}

- (void)messaging:(FIRMessaging *) messaging didReceiveRegistrationToken:(NSString *)fcmToken {
    NSLog(@"START refresh_token");
    [[FirebaseManager sharedInstance] messaging:messaging didReceiveRegistrationToken:fcmToken];
}

#if UNITY_USES_REMOTE_NOTIFICATIONS

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [super application:application didRegisterForRemoteNotificationsWithDeviceToken:deviceToken];
    
    NSLog(@"APNs device token retrieved: %@", deviceToken);
    NSString *deviceTokenString = [[[[deviceToken description]
    stringByReplacingOccurrencesOfString: @"<" withString: @""]
    stringByReplacingOccurrencesOfString: @">" withString: @""]
    stringByReplacingOccurrencesOfString: @" " withString: @""];
    [[JoySDK instance] application:application didRegisterForRemoteNotificationsWithDeviceToken:deviceToken];
}

- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *) userInfo {
    
    NSLog(@"APNs full message. %@", userInfo);
    [super application:application didReceiveRemoteNotification:userInfo];
}

#if !PLATFORM_TVOS
- (void)application:(UIApplication *)application
        didReceiveRemoteNotification:(NSDictionary *) userInfo
        fetchCompletionHandler:(void (^)(UIBackgroundFetchResult)) completionHandler {
    
    NSLog(@"APNs receive_message %@", userInfo);

    [super application:application didReceiveRemoteNotification:userInfo
            fetchCompletionHandler:completionHandler];
}

#endif

- (void)application:(UIApplication*) application didFailToRegisterForRemoteNotificationsWithError:(NSError*)error
{
    NSLog(@"APNs Unable to register for remote notifications: %@", error);
    [super application:application didFailToRegisterForRemoteNotificationsWithError:error];
}

#endif

// [START ios_10_message_handling]
// Receive displayed notifications for iOS 10 devices.
// Handle incoming notification messages while app is in the foreground.
- (void)userNotificationCenter:(UNUserNotificationCenter *) center
        willPresentNotification:(UNNotification *) notification
        withCompletionHandler:(void (^)(UNNotificationPresentationOptions)) completionHandler API_AVAILABLE(ios(10.0)){
    NSDictionary *userInfo = notification.request.content.userInfo;
    // Print full message.
    [[FirebaseManager sharedInstance] showInAppMessage:userInfo];
    // Change this to your preferred presentation option
    completionHandler(UNNotificationPresentationOptionBadge);
}

// Handle notification messages after display notification is tapped by the user.
- (void)userNotificationCenter:(UNUserNotificationCenter *) center
        didReceiveNotificationResponse:(UNNotificationResponse *) response
        withCompletionHandler:(void(^)(void)) completionHandler {
    NSDictionary *userInfo = response.notification.request.content.userInfo;
    [[FirebaseManager sharedInstance] showInAppMessage:userInfo];
    completionHandler();
}
// [END ios_10_message_handling]

//hanlde touch notification action
- (void)application:(UIApplication *)application handleActionWithIdentifier:(NSString *)identifier forLocalNotification:(UILocalNotification *)notification completionHandler:(void (^)())completionHandler
{
    NSLog(@"application handleActionWithIdentifier:%@", identifier);
    [self notifyUnityOfAction:identifier inNotification:notification completionHandler:completionHandler];
}

//notify Unity Of Action
- (void)notifyUnityOfAction:(NSString*)identifier inNotification:(UILocalNotification*)notification completionHandler:(void (^)())completionHandler
{
    if (_unityAppReady)
    {
        NSArray *parts = [identifier componentsSeparatedByString:@":"];
        if (parts.count == 3) {
            NSString *gameObject = parts[0];
            NSString *handlerMethod = parts[1];
            NSString *action = parts[2];
            UnitySendMessage(strdup([gameObject UTF8String]), strdup([handlerMethod UTF8String]), strdup([action UTF8String]));
            //UnityBatchPlayerLoop();
        }

        if (completionHandler != nil)
            completionHandler();
    }
    else
    {
        NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
        NSOperationQueue *mainQueue = [NSOperationQueue mainQueue];
        
        id __block token = [center addObserverForName:@"UnityReady" object:nil queue:mainQueue usingBlock:^(NSNotification *note) {
            _unityAppReady = true;
            [center removeObserver:token];
            [self notifyUnityOfAction:identifier inNotification:notification completionHandler:completionHandler];
        }];
    }
}

@end

//override Main AppDelegate in classes/main.mm
IMPL_APP_CONTROLLER_SUBCLASS(AppDelegate)
