#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "NSDKDelegate.h"
#import "NProductObject.h"
#import "FirebaseManager.h"





typedef NS_ENUM(NSInteger, G_PaidType) {
    Paid_FIRST,
    Paid_WEEK,
    Paid_MONTH,
    Paid_BATTLE_PASS
};

typedef NS_ENUM(NSInteger, PageType) {
    PType_FBFanpage,
    PType_FBGroup,
    PType_AppPage,
    PType_Review
};


@interface JoySDK : NSObject

+ (JoySDK *) instance;
+ (void) toPage:(PageType )type andCompleted:(void (^)(void))completed;
- (void) setNotifyListener:(void (^)(NSString *, NSDictionary *))listener;
- (void) requestGameEvent:(void (^)(NSString *type, NSDictionary *data, void (^reply)(NSDictionary *result)))listener;
- (void) replyNotify:(NSString *)requestId data:(NSDictionary *)data;
- (void) setSdkDelegate:(id<NSDKDelegate>) cSdkDelegate;
- (void) initSdk:(void(^)(NSString *))callback;
- (void) quickLogin;
- (void) showSignInView;
- (void) logout;
- (void) logout:(void (^)(NSString *))callback;
- (void) deleteAccount:(void (^)(NSString *))callback;
- (void) payment:(NProductObject *)productObject andCallback:(void (^)(NSString *, NSString *))callback;
- (void) terminatePurchase;
#pragma App Delegate config
- (void)applicationDidBecomeActive:(UIApplication *)application;
- (BOOL)application:(UIApplication *)app
            openURL:(NSURL *)url
            options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options;
- (BOOL)applicationDelegate:(id)appDelegate andApplication:(UIApplication *)application
didFinishLaunchingWithOptions:(NSDictionary *)launchOptions;
- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken;
#pragma tracking

- (void) createRole:(NSString *)roleId;
- (void) tutorialCompleted;
- (void) purchaseCheckout;
- (void) paid:(G_PaidType)type;
- (void) levelUp:(int) number;
- (void) vipLevelUp:(int) number;
- (void) retention:(int) number;
- (void) joinGuild;
- (void) stageComplete;
- (void) stageComplete:(int) stageNumber;
- (bool) isSub;
- (void) trackingEvent:(NSString *)eventName;
- (void) trackingEvent:(NSString *)eventName withValues:(NSDictionary*)values;
- (void) maintenance:(void(^)(void) )openCallback;
- (void) foneVerify:(void (^)(void))openCallback;
- (void) setMaintenace:(bool) isMaintenace;
#pragma user center
- (void) setRoleInfo:(NSString *)roleId roleName:(NSString *)roleName serverId:(NSString *)serverId
          serverName:(NSString *)serverName level:(NSInteger)level;
@end
