#import "JoySdkBridge.h"
#import "UnityInterface.h"

@implementation JoySdkBridge

+ (instancetype)instance {
    static JoySdkBridge *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[JoySdkBridge alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _gameObjectName = @"JoySDKManager";
        _callbackMethodName = @"OnJoySdkMessage";
    }
    return self;
}

#pragma mark - Helpers

static NSString *JoyString(const char *value) {
    if (value == NULL) return @"";
    NSString *result = [NSString stringWithUTF8String:value];
    return result ?: @"";
}

- (void)runOnMain:(dispatch_block_t)block {
    if ([NSThread isMainThread]) {
        block();
    } else {
        dispatch_async(dispatch_get_main_queue(), block);
    }
}

- (NSString *)jsonString:(NSDictionary *)dictionary {
    if (![NSJSONSerialization isValidJSONObject:dictionary]) {
        return @"{\"type\":\"bridge\",\"code\":-1,\"data\":{\"message\":\"Invalid JSON payload\"}}";
    }

    NSError *error = nil;
    NSData *data = [NSJSONSerialization dataWithJSONObject:dictionary options:0 error:&error];
    if (data == nil || error != nil) {
        return @"{\"type\":\"bridge\",\"code\":-1,\"data\":{\"message\":\"JSON serialization failed\"}}";
    }

    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: @"{}";
}

- (void)sendType:(NSString *)type code:(NSInteger)code data:(NSDictionary * _Nullable)data {
    NSMutableDictionary *payload = [NSMutableDictionary dictionary];
    payload[@"type"] = type ?: @"unknown";
    payload[@"code"] = @(code);
    payload[@"data"] = data ?: @{};

    NSString *message = [self jsonString:payload];
    NSLog(@"[JoySdkBridge] Unity callback: %@", message);

    [self runOnMain:^{
        UnitySendMessage(self.gameObjectName.UTF8String,
                         self.callbackMethodName.UTF8String,
                         message.UTF8String);
    }];
}

- (void)configureUnityGameObject:(const char *)gameObjectName
                  callbackMethod:(const char *)callbackMethodName {
    self.gameObjectName = JoyString(gameObjectName);
    self.callbackMethodName = JoyString(callbackMethodName);
}

#pragma mark - NSDKDelegate

- (void)loginSuccess:(NSString *)userID
         andUserName:(NSString *)userName
             andName:(NSString *)name
      andAccessToken:(NSString *)accessToken {
    [self sendType:@"login"
              code:1
              data:@{
                  @"userid": userID ?: @"",
                  @"username": userName ?: @"",
                  @"name": name ?: @"",
                  @"accesstoken": accessToken ?: @""
              }];
}

- (void)loginFail:(NSString *)message {
    [self sendType:@"login"
              code:-1
              data:@{ @"message": message ?: @"" }];
}

#pragma mark - JoySDK actions

- (void)initSdk {
    [[JoySDK instance] setSdkDelegate:self];
    [[JoySDK instance] initSdk:^(NSString *status) {
        [self sendType:@"init"
                  code:1
                  data:@{ @"status": status ?: @"" }];
    }];
}

- (void)quickLogin {
    [self runOnMain:^{ [[JoySDK instance] quickLogin]; }];
}

- (void)showSignIn {
    [self runOnMain:^{ [[JoySDK instance] showSignInView]; }];
}

- (void)logout {
    [[JoySDK instance] logout:^(NSString *code) {
        NSInteger resultCode = [code isEqualToString:@"success"] || [code isEqualToString:@"1"] ? 1 : -1;
        [self sendType:@"logout" code:resultCode data:@{ @"status": code ?: @"" }];
    }];
}

- (void)deleteAccount {
    [[JoySDK instance] deleteAccount:^(NSString *code) {
        NSInteger resultCode = [code isEqualToString:@"success"] || [code isEqualToString:@"1"] ? 1 : -1;
        [self sendType:@"deleteAccount" code:resultCode data:@{ @"status": code ?: @"" }];
    }];
}

- (void)payProductId:(const char *)productId
             orderId:(const char *)orderId
         productName:(const char *)productName
              amount:(const char *)amount
            serverId:(const char *)serverId
              roleId:(const char *)roleId
           extraInfo:(const char *)extraInfo {
    NProductObject *product = [[NProductObject alloc] init];
    product.productId = JoyString(productId);
    product.orderId = JoyString(orderId);
    product.productName = JoyString(productName);
    product.amount = JoyString(amount);
    product.serverId = JoyString(serverId);
    product.roleId = JoyString(roleId);
    product.extraInfo = JoyString(extraInfo);

    [[JoySDK instance] payment:product andCallback:^(NSString *code, NSString *message) {
        NSInteger resultCode = [code isEqualToString:@"1"] || [code isEqualToString:@"success"] ? 1 : -1;
        [self sendType:@"payment"
                  code:resultCode
                  data:@{
                      @"status": code ?: @"",
                      @"message": message ?: @"",
                      @"productId": product.productId ?: @"",
                      @"orderId": product.orderId ?: @""
                  }];
    }];
}

- (void)maintenance {
    [[JoySDK instance] maintenance:^{
        [self sendType:@"maintenance" code:1 data:@{ @"open": @YES }];
    }];
}

- (void)foneVerify {
    [[JoySDK instance] foneVerify:^{
        [self sendType:@"foneVerify" code:1 data:@{ @"open": @YES }];
    }];
}

- (void)openPage:(NSInteger)pageType {
    if (pageType < PType_FBFanpage || pageType > PType_Review) {
        [self sendType:@"toPage" code:-1 data:@{ @"message": @"Invalid PageType" }];
        return;
    }

    [JoySDK toPage:(PageType)pageType andCompleted:^{
        [self sendType:@"toPage" code:1 data:@{ @"pageType": @(pageType) }];
    }];
}

- (void)trackingEvent:(const char *)eventName json:(const char *)json {
    NSString *name = JoyString(eventName);
    NSString *jsonText = JoyString(json);

    if (jsonText.length == 0) {
        [[JoySDK instance] trackingEvent:name];
        return;
    }

    NSData *jsonData = [jsonText dataUsingEncoding:NSUTF8StringEncoding];
    NSError *error = nil;
    id values = jsonData ? [NSJSONSerialization JSONObjectWithData:jsonData options:0 error:&error] : nil;

    if (error != nil || ![values isKindOfClass:[NSDictionary class]]) {
        [self sendType:@"trackingEvent" code:-1 data:@{ @"message": @"jsonContent must be a JSON object" }];
        return;
    }

    [[JoySDK instance] trackingEvent:name withValues:(NSDictionary *)values];
}

@end

extern "C" {

void __JoyBridgeInit(const char *gameObjectName, const char *callbackMethodName) {
    [[JoySdkBridge instance] configureUnityGameObject:gameObjectName callbackMethod:callbackMethodName];
}

void __JoyInitSdk(void) { [[JoySdkBridge instance] initSdk]; }
void __JoyQuickLogin(void) { [[JoySdkBridge instance] quickLogin]; }
void __JoyShowSignIn(void) { [[JoySdkBridge instance] showSignIn]; }
void __JoyLogout(void) { [[JoySdkBridge instance] logout]; }
void __JoyDeleteAccount(void) { [[JoySdkBridge instance] deleteAccount]; }
void __JoyTerminatePurchase(void) { [[JoySDK instance] terminatePurchase]; }
int  __JoyIsSub(void) { return [[JoySDK instance] isSub] ? 1 : 0; }

void __JoyPayment(const char *productId,
              const char *orderId,
              const char *productName,
              const char *amount,
              const char *serverId,
              const char *roleId,
              const char *extraInfo) {
    [[JoySdkBridge instance] payProductId:productId
                                 orderId:orderId
                             productName:productName
                                  amount:amount
                                serverId:serverId
                                  roleId:roleId
                               extraInfo:extraInfo];
}

void __JoyMaintenance()
{
    [[JoySDK instance] maintenance:^{
        [[JoySdkBridge instance] sendType:@"maintenance" code:1 data:@{
            @"status": @"success"
        }];
    }];
}
void __JoyFoneVerify(void) { [[JoySdkBridge instance] foneVerify]; }
void __JoyToPage(int pageType) { [[JoySdkBridge instance] openPage:pageType]; }

void __JoyTrackingCreateRole(const char *roleId) { [[JoySDK instance] createRole:JoyString(roleId)]; }
void __JoyTrackingTutorialCompleted(void) { [[JoySDK instance] tutorialCompleted]; }
// paid tracking enum
// Paid_FIRST = @"buy_first";
// Paid_MONTH = @"buy_monthcard";
// Paid_WEEK  = @"buy_weekcard";
// Paid_BATTLE_PASS = @"buy_fund";
void __JoyTrackingPaid(int paidType) { [[JoySDK instance] paid:(G_PaidType)paidType]; }
void __JoyTrackingLevelUp(int level) { [[JoySDK instance] levelUp:level]; }
void __JoyTrackingVipLevelUp(int level) { [[JoySDK instance] vipLevelUp:level]; }
void __JoyTrackingRetention(int number) { [[JoySDK instance] retention:number]; }
void __JoyTrackingJoinGuild(void) { [[JoySDK instance] joinGuild]; }
void __JoyTrackingStageComplete(void) { [[JoySDK instance] stageComplete]; }
void __JoyTrackingStageCompleteWithNumber(int stageNumber) { [[JoySDK instance] stageComplete:stageNumber]; }

void __JoyTrackingEvent(const char *eventName, const char *jsonContent) {
    [[JoySdkBridge instance] trackingEvent:eventName json:jsonContent];
}

}
