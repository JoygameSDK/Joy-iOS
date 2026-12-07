#import "JViewController.h"
#import <JoySDK/JoySDK.h>

@interface JViewController ()<NSDKDelegate> {
    int toPageCount;
}


@end

@implementation JViewController

- (IBAction)btnToPage:(id)sender {
    if (!self->toPageCount) {
        self->toPageCount = 0;
    }
    self->toPageCount++;
    switch (self->toPageCount) {
        case 1:
            [JoySDK toPage:PType_FBFanpage andCompleted:^{
                NSLog(@"completed");
            }];
            break;
        case 2:
            [JoySDK toPage:PType_FBGroup andCompleted:^{
                NSLog(@"completed");
            }];
            break;
        case 3:
            [JoySDK toPage:PType_AppPage andCompleted:^{
                NSLog(@"completed");
            }];
            break;
        default:
            self->toPageCount = 1;
            [JoySDK toPage:PType_FBFanpage andCompleted:^{
                NSLog(@"completed");
            }];
            break;
    }
}
- (IBAction)btnToPageReview:(id)sender {
    [JoySDK toPage:PType_Review andCompleted:^{
        NSLog(@"completed");
    }];
}

#pragma Login Delegate
- (void)loginSuccess:(NSString *)userID andUserName:(NSString *)userName andName:name andAccessToken:(NSString *)access_token
{
    _userID         = userID;
    _userName       = userName;
    _access_token   = access_token;
    NSLog(@"loginSuccess = %@", userID);
//    NSLog(@"loginSuccess = %@", userName);
//    NSLog(@"loginSuccess = %@", name);
//    NSLog(@"loginSuccess = %@", access_token);
    dispatch_block_t block = ^{
        if (true) {
            NSLog(@"lblName = %@", self->_lblName);
            self.lblName.text = [NSString stringWithFormat:@"%@", userID];
            [self.viewSignIn setHidden:YES];
            [self.btn_clear setHidden:NO];
            [self.btn_IAP setHidden:NO];
            [self.btnTracking setHidden:NO];
            [self.btn_clear setTitle:@"Switch Account" forState:UIControlStateNormal];
//            [self trackingExample];
        }
    };
    //
    if ([NSThread isMainThread]) {
        block();
    } else {
        dispatch_sync(dispatch_get_main_queue(), block);
    }
}

- (void)loginFail:(NSString *)message
{
    dispatch_block_t block = ^{
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Login Fail" message:message delegate:nil cancelButtonTitle:@"Close" otherButtonTitles:nil, nil];
        [alert show];
    };
    //
    if ([NSThread isMainThread]) {
        block();
    } else {
        dispatch_sync(dispatch_get_main_queue(), block);
    }
}
- (void)viewDidLoad
{
    NSLog(@"load view");
    [super viewDidLoad];
    [[JoySDK instance] setSdkDelegate:self];
    [_btn_clear setHidden:YES];
    [_btn_IAP setHidden:YES];
    [_aiv_loading stopAnimating];
}
- (IBAction) callIAP:(id)sender
{
    NProductObject *productObject = [[NProductObject alloc] init];
    productObject.orderId = [NSString stringWithFormat:@"%i_10095276_2_13_11", (int)[[NSDate date] timeIntervalSince1970]];
    productObject.roleId = @"1234567882";
    productObject.productId = @"package.1";
    productObject.productId = @"com.devappjg.p1";
    productObject.productName = @"package 1";
    productObject.extraInfo = @"extra info";
    productObject.amount = @"25000";
    productObject.serverId = @"S124";
    [[JoySDK instance] payment:productObject andCallback:^(NSString *code, NSString *message) {
        NSLog(@"payment code: %@ andMessage: %@", code, message);
    }];
    
    [[JoySDK instance] trackingEvent:@""];
}

#pragma Click PlayGame
- (IBAction) showLogin:(id)sender
{
    [[JoySDK instance] setNotifyListener:^(NSString *type, NSDictionary *data) {
        if (type != nil && [type isEqual:@"logout"]) {
            //logut success
            self->_lblName.text = @"";
            [self.lblName setHidden:YES];
            [self.viewSignIn setHidden:NO];
            [self.btn_clear setHidden:YES];
            [self.btn_IAP setHidden:YES];
            [self.btn_clear setHidden:YES];
            [self.btnTracking setHidden:YES];
        }
        NSLog(@"[Demo] SDK notify type = %@, data = %@", type, data);
    }];
    [[JoySDK instance] showSignInView];
}

#pragma Logout
- (IBAction) logout:(id)sender
{
    _lblName.text = @"";
    [self.lblName setHidden:YES];
    [self.viewSignIn setHidden:NO];
    [self.btn_clear setHidden:YES];
    [self.btn_IAP setHidden:YES];
    [self.btn_clear setHidden:YES];
    [self.btnTracking setHidden:YES];
    [[JoySDK instance] logout];
}
- (IBAction) deleteAccount:(id)sender
{
    _lblName.text = @"";
    [self.lblName setHidden:YES];
    [self.viewSignIn setHidden:NO];
    [self.btn_clear setHidden:YES];
    [self.btn_IAP setHidden:YES];
    [self.btn_clear setHidden:YES];
    [self.btnTracking setHidden:YES];
    [[JoySDK instance] deleteAccount:^(NSString *code) {
        NSLog(@"delete account code = %@", code);
    }];
}
- (IBAction)btnSendTracking:(id)sender
{
    [self trackingExample];
}
- (void) trackingExample {
    NSString *roleId = @"role_123";
    [[JoySDK instance] createRole:roleId];
    [[JoySDK instance] tutorialCompleted];
    [[JoySDK instance] purchaseCheckout];
    [[JoySDK instance] paid:Paid_FIRST];
    [[JoySDK instance] paid:Paid_WEEK];
    [[JoySDK instance] paid:Paid_MONTH];
    [[JoySDK instance] paid:Paid_BATTLE_PASS];
    
    [[JoySDK instance] levelUp:10];
    [[JoySDK instance] levelUp:20];
    [[JoySDK instance] levelUp:30];
    
    [[JoySDK instance] vipLevelUp:1];
    [[JoySDK instance] vipLevelUp:5];
    [[JoySDK instance] vipLevelUp:10];
    
    [[JoySDK instance] retention:1];
    [[JoySDK instance] retention:2];
    [[JoySDK instance] retention:3];
    
    [[JoySDK instance] joinGuild];
    
    [[JoySDK instance] stageComplete]; //default 1
    [[JoySDK instance] stageComplete:2];
    
    [[JoySDK instance] trackingEvent:[NSString stringWithFormat:@"level_%d", 20]];
    
    [[JoySDK instance] trackingEvent:@"level_20" withValues:@{@"customerId": @"12345"}];
    
    [[JoySDK instance] trackingEvent:@"user_checkinday_1"];
}
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event
{
    [self.view endEditing:YES];
}
@end
