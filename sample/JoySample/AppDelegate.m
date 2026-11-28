#import "AppDelegate.h"
#import <UserNotifications/UserNotifications.h>
#import "JViewController.h"
#import <JoySDK/JoySDK.h>
#import <JoySDK/FirebaseManager.h>

@interface AppDelegate ()<FIRMessagingDelegate, UNUserNotificationCenterDelegate>

@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    _window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    
    JViewController *mc = [[JViewController alloc]initWithNibName:@"JViewController" bundle:nil];
    _navigationcontroller = [[UINavigationController alloc]initWithRootViewController:mc];
    _navigationcontroller.navigationBarHidden = YES;
    _window.rootViewController = _navigationcontroller;
    [_window makeKeyAndVisible];
    [UIApplication.sharedApplication registerForRemoteNotifications];
    [[JoySDK instance] initSdk:^(NSString *status) {
        NSLog(@"load init = %@", status);
    }];
    [[JoySDK instance] applicationDelegate:self andApplication:application didFinishLaunchingWithOptions:launchOptions];
    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    NSLog(@"applicationDidBecomeActive");
    application.applicationIconBadgeNumber = 0;
    [[JoySDK instance] applicationDidBecomeActive:application];
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    NSLog(@"APNs device token retrieved: %@", deviceToken);
    [[JoySDK instance] application:application didRegisterForRemoteNotificationsWithDeviceToken:deviceToken];
}
- (void)messaging:(FIRMessaging *)messaging didReceiveRegistrationToken:(NSString *)fcmToken {
    [[FirebaseManager sharedInstance] messaging:messaging didReceiveRegistrationToken:fcmToken];
}
@end
