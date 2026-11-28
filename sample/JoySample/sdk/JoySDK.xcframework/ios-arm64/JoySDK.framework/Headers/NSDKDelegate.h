#import "AuthUser.h"

#pragma NSDKDelegate
@protocol NSDKDelegate <NSObject>
@required
- (void) loginSuccess:(NSString *)userID andUserName:(NSString *)userName andName:(NSString *)name andAccessToken:(NSString *)access_token;
- (void) loginSuccess:(NSString *)userID andUserName:(NSString *)userName andName:(NSString *)name andAccessToken:(NSString *)access_token;
- (void) loginFail:(NSString *) message;
@end

#pragma NSDKDelegate
@protocol NScreenDelegate <NSObject>
@required
- (void) screenLoginSuccess;
- (void) screenLoginFail:(NSString *) message;
- (void) screenAuthUser:(ScreenData *)screenData andCallback:(void (^)(int , AuthUser *, NSString *))callback;
@end
