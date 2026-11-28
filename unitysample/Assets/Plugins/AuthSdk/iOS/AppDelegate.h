
#import "UnityAppController.h"
#import <UserNotifications/UserNotifications.h>
#import <JoySdk/JoySdk.h>

@interface AppDelegate : UnityAppController<FIRMessagingDelegate, UNUserNotificationCenterDelegate>

@end
