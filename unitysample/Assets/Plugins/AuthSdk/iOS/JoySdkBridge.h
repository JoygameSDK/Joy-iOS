#import <Foundation/Foundation.h>
#import <JoySDK/JoySDK.h>

NS_ASSUME_NONNULL_BEGIN

@interface JoySdkBridge : NSObject <NSDKDelegate>

+ (instancetype)instance;

@property(nonatomic, copy) NSString *gameObjectName;
@property(nonatomic, copy) NSString *callbackMethodName;

- (void)configureUnityGameObject:(const char *)gameObjectName
                  callbackMethod:(const char *)callbackMethodName;

@end

NS_ASSUME_NONNULL_END
