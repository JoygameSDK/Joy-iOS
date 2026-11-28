@protocol IAPDelegate <NSObject>
@optional
- (void) IAPInitFailed:(NSString *)message andErrorCode:(NSString *)errorCode;
- (void) IAPPurchaseFailed:(NSString *)message andErrorCode:(NSString *)errorCode;
- (void) IAPCompleted:(NSString *)message;
@end
