#import <Foundation/Foundation.h>
#import "GlobalVariable.h"

@interface AuthUser : NSObject

@property (nonatomic,assign) GAUTH_TYPE network;
@property (nonatomic,strong) NSString *userId;
@property (nonatomic,strong) NSString *username;
@property (nonatomic,strong) NSString *email;
@property (nonatomic,strong) NSString *name;
@property (nonatomic,strong) NSString *password;
@property (nonatomic,strong) NSString *phoneNumber;
@property (nonatomic,strong) NSString *birthday;
@property (nonatomic,strong) NSString *lastLoginMsg;
@property (nonatomic,strong) NSString *socialAuthToken;
@property (nonatomic,strong) NSString *deviceId;
@property (nonatomic,strong) NSString *clientId;
@property (nonatomic,strong) NSString *secretKey;
@property (nonatomic,strong) NSString *otp;
@property (nonatomic,assign) int status;
@property (nonatomic,assign) int smsStatus;
@property (nonatomic,assign) bool isGuest;
@property (nonatomic,assign) bool isEmailVerified;
@property (nonatomic,assign) bool isPhoneVerified;
@property (nonatomic,assign) bool isMissingInfo;
@property (nonatomic,strong) NSString *accessToken;
@property (nonatomic,strong) NSString *registerToken;
@property (nonatomic,strong) id rawData;
@property (nonatomic,assign) Login_Status isLoggedIn;

- (NSString *) getName;
- (void) setNetworkFormString: (NSString *) networkString;
@end

@interface ScreenData : NSObject

@property (nonatomic,assign) GAUTH_TYPE action;
@property (nonatomic,strong) NSString *userid;
@property (nonatomic,strong) NSString *username;
@property (nonatomic,strong) NSString *password;
@property (nonatomic,strong) NSString *email;
@property (nonatomic,strong) NSString *repassword;
@property (nonatomic,strong) NSString *newpassword;
@property (nonatomic,strong) NSString *birthday;
@property (nonatomic,strong) NSString *phoneNumber;
@property (nonatomic,strong) NSString *registerToken;
@property (nonatomic,assign) bool policy;
@property (nonatomic,strong) NSString *otp;
@property (nonatomic,strong) NSString *email_otp;
@property (nonatomic,strong) NSString *fallbackKey;

@end
