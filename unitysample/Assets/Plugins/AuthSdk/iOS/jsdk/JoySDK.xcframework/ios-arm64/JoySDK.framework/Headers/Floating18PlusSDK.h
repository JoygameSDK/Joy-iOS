#import <Foundation/Foundation.h>

@class Floating18PlusConfig;

NS_ASSUME_NONNULL_BEGIN

@interface Floating18PlusSDK : NSObject
+ (void)initializeSDK;
+ (void)initializeSDKWithConfig:(nullable Floating18PlusConfig *)config;
+ (void)configure:(Floating18PlusConfig *)config;
+ (void)show;
+ (void)toCollapse;
+ (void)hide;
+ (void)destroy;
+ (void) triggerRedPoint:(bool )trigger;
@end

NS_ASSUME_NONNULL_END
