#import <UIKit/UIKit.h>
#import <StoreKit/StoreKit.h>
@interface JViewController : UIViewController < UIActionSheetDelegate, SKProductsRequestDelegate>
{
}
@property (nonatomic, strong) NSString    *userID;
@property (nonatomic, strong) NSString    *userName;
@property (nonatomic, strong) NSString    *access_token;

@property (retain, nonatomic) IBOutlet UIActivityIndicatorView *aiv_loading;
@property (retain, nonatomic) IBOutlet UIButton *btn_clear;
@property (retain, nonatomic) IBOutlet UIButton *btn_IAP;
@property (retain, nonatomic) IBOutlet UILabel  *lblName;
@property (retain, nonatomic) IBOutlet UITextField  *edtTokenPush;
@property (retain, nonatomic) IBOutlet UIView *viewSignIn;
@property (weak, nonatomic) IBOutlet UIButton *btnTracking;

@end
