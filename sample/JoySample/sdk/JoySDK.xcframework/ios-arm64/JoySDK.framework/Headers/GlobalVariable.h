
typedef NS_ENUM(NSInteger, GAUTH_TYPE) {
    AUTH_EMAIL_LOGIN,
    AUTH_FACEBOOK_LOGIN,
    AUTH_GOOGLE_LOGIN,
    AUTH_APPLE_LOGIN,
    AUTH_PLAYNOW,
    AUTH_REGISTER,
    AUTH_LINK_ACCOUNT,
    AUTH_CLOSE_FORM,
    AUTH_CLOSE_FORM_ACTIVE,
    AUTH_CLOSE_FORM_LINK_ACCOUNT,
    AUTH_REQUEST_PASSWORD,
    AUTH_REQUEST_PASSWORD_VERIFY,
    AUTH_REQUEST_OTP_PASSWORD,
    AUTH_REQUEST_PHONE_OTP,
    AUTH_REQUEST_PHONE_OTP_ACTIVE,
    AUTH_REQUEST_EMAIL_OTP,
    AUTH_REQUEST_EMAIL_OTP_VERIFY,
    AUTH_REQUEST_EMAIL_OTP_RESEND,
    AUTH_GOTO_SWITCH_PAGE,
    AUTH_GOTO_LINK_EMAIL_PAGE,
    AUTH_GOTO_LOGIN_PAGE,
    AUTH_SWITCH_TO_USER,
    AUTH_REMOVE_USER_TOKEN,
    AUTH_GOTO_GAME,
    AUTH_REQUEST_PROFILE,
    AUTH_PRIVACY
};
typedef NS_ENUM(NSInteger, Login_Status) {
    AUTH_LOGGED_IN,
    AUTH_PROFILE,
    AUTH_LOGGED_OUT
};
typedef NS_ENUM(NSInteger, Login_Next_Action) {
    AUTH_TO_VERIFY_PHONE,
    AUTH_TO_WELCOME,
    AUTH_TO_LINK_ACCOUNT,
    AUTH_TO_LOGIN
};
typedef NS_ENUM(NSInteger, G_PAGE) {
    G_PAGE_LOGIN,
    G_PAGE_REGISTER,
    G_PAGE_ACTIVE_YOUR_PHONE,
    G_PAGE_FORGOT,
    G_PAGE_FORGOT_VERIFY,
    G_PAGE_WELCOME,
    G_PAGE_LINK_EMAIL,
    G_PAGE_SWITCH_ACCOUNT,
};
typedef NS_ENUM(NSInteger, G_PType) {
    G_InApp,
    G_Hybric,
    G_Direct
};

#if DEBUG
    #define GDLog(...) NSLog(__VA_ARGS__)
#else
    #define GDLog(...)
#endif
#define GALog(...) NSLog(__VA_ARGS__)

#define IS_IPAD (UI_USER_INTERFACE_IDIOM() != UIUserInterfaceIdiomPhone)
#define IS_IPHONE (!IS_IPAD)

#define screenViewHeight CGRectGetHeight([UIScreen mainScreen].applicationFrame)
#define screenViewWidth  CGRectGetWidth([UIScreen mainScreen].applicationFrame)

#define UIColorFromRGB(rgbValue, alph) [UIColor \
colorWithRed:((float)((rgbValue & 0xFF0000) >> 16))/255.0 \
green:((float)((rgbValue & 0xFF00) >> 8))/255.0 \
blue:((float)(rgbValue & 0xFF))/255.0 alpha:(float)alph]

#define jTrans(key) ([SdkLanguage _t:(key)])
#define JSafeString(str, defaultStr) ((str) && [(str) isKindOfClass:[NSString class]] && [(NSString *)(str) length] > 0 ? (NSString *)(str) : (defaultStr))


