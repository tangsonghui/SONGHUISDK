//
//  JXLoginViewController.m
//

#import "JXLoginViewController.h"
#import "AppDelegate.h"

#import "JXLandTextField.h"
#import "JXMCSUserManager.h"
#import "QRCodeReaderViewController.h"

#define kBorderColor JXPureAlphaColor(204.0, 1.0)
#define kOpenLoginBtnTag 2000
#define kBackGroundColor JXPureAlphaColor(249, 1.0)

#define kTableHeaderDefaultColor JXPureAlphaColor(246.0)
#define kUnActiveBorderColor JXPureAlphaColor(204.0, 1.0)
#define kActiveBorderColor JXColorWithRGB(104.0, 192.0, 46.0)

#define kCustomSpaceX 10
#define kNavBarHeight 64
#define kCustomHeight 44

#define kJXCachedAppKey @"kJXCachedAppKey"
#define kJXCachedCid @"kJXCachedCid"

@interface JXLoginViewController()
@property(nonatomic, strong) JXLandTextField *hostField;
@property(nonatomic, strong) JXLandTextField *agentField;
@property(nonatomic, strong) JXLandTextField *cidTextField;
@property(nonatomic, strong) JXLandTextField *appKeyTextField;
@property(nonatomic, strong) UIButton *loginBtn;
@property(nonatomic, strong) UIButton *scanBtn;
@property(nonatomic, strong) UISwitch *mySwitch;
@property(nonatomic, strong) UILabel *switchLabel;
@property(nonatomic, assign) BOOL isUseOldSDK;

@end

@implementation JXLoginViewController

#pragma mark -
#pragma mark - controller life circle

- (void)loadView {
    [super loadView];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = kBackGroundColor;
    [self setTitle:@"登录"];
//    [self setTitl
    _hostField =
    [[JXLandTextField alloc] initWithFrame:CGRectZero HeadType:JXTextFieldHeadTypeText];
    _hostField.placeholder = @"请输入域名,默认无需输入";
    _hostField.textField.returnKeyType = UIReturnKeyNext;
    [self.view addSubview:_hostField];
    NSString *cachedHost = [[NSUserDefaults standardUserDefaults] objectForKey:kJXCachedHost];
    _hostField.text = cachedHost;

    _agentField =
    [[JXLandTextField alloc] initWithFrame:CGRectZero HeadType:JXTextFieldHeadTypeText];
    _agentField.placeholder = @"请输入专属客服邮箱";
    _agentField.textField.returnKeyType = UIReturnKeyNext;
    [self.view addSubview:_agentField];
    NSString *cachedAgent = [[NSUserDefaults standardUserDefaults] objectForKey:kJXCachedAgent];
    _agentField.text = cachedAgent;
    _agentField.hidden = YES;
    
    _cidTextField =
            [[JXLandTextField alloc] initWithFrame:CGRectZero HeadType:JXTextFieldHeadTypeText];
    _cidTextField.placeholder = @"账号";
    _cidTextField.textField.returnKeyType = UIReturnKeyNext;
    [self.view addSubview:_cidTextField];

    NSString *cachedCid = [[NSUserDefaults standardUserDefaults] objectForKey:kJXCachedCid];
    _cidTextField.text = cachedCid;

    _appKeyTextField =
            [[JXLandTextField alloc] initWithFrame:CGRectZero HeadType:JXTextFieldHeadTypeText];
    _appKeyTextField.placeholder = @"密码";
    _appKeyTextField.textField.returnKeyType = UIReturnKeyNext;
//    _appKeyTextField.textField.secureTextEntry = YES;
    [self.view addSubview:_appKeyTextField];

    NSString *cachedAppKey = [[NSUserDefaults standardUserDefaults] objectForKey:kJXCachedAppKey];
    _appKeyTextField.text = cachedAppKey;

    _loginBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _loginBtn.layer.masksToBounds = YES;
    _loginBtn.layer.cornerRadius = 4.0;
    _loginBtn.backgroundColor = JXColorWithRGB(255, 134, 107);
    _loginBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [_loginBtn setTitle:@"登录" forState:UIControlStateNormal];
    [_loginBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [_loginBtn addTarget:self
                      action:@selector(loginUser)
            forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_loginBtn];

    UITapGestureRecognizer *tapGestureRecognizer =
            [[UITapGestureRecognizer alloc] initWithTarget:self
                                                    action:@selector(resignFirstInputResponder)];
    [self.view addGestureRecognizer:tapGestureRecognizer];

    _scanBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _scanBtn.layer.masksToBounds = YES;
    _scanBtn.layer.cornerRadius = 4.0;
    _scanBtn.backgroundColor = JXColorWithRGB(255, 134, 107);
    _scanBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [_scanBtn setTitle:@"扫描二维码" forState:UIControlStateNormal];
    [_scanBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [_scanBtn addTarget:self
                      action:@selector(showQRVC)
            forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_scanBtn];
    _scanBtn.hidden = YES;

    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    // app版本
    NSString *appV = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
    NSString *appVersion = [NSString stringWithFormat:@"v%@", appV];
    // app build版本
    // NSString *app_build = [infoDictionary objectForKey:@"CFBundleVersion"];
    CGFloat safeAreaBottom = 0;
       if (@available(iOS 11.0, *)) {
           UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
           if (window.safeAreaInsets.bottom > 0.0) {
               safeAreaBottom = 34;
           }
       } else {
           // Fallback on earlier versions
       }
    UILabel *versionLabel = [[UILabel alloc]
            initWithFrame:CGRectMake((selfViewWidth - 120) / 2,
                                     (selfViewHeight - sNavBarHeight - 60 - safeAreaBottom), 120, 30)];
    versionLabel.textAlignment = NSTextAlignmentCenter;
    versionLabel.textColor = [UIColor grayColor];
    versionLabel.text = appVersion;
    [self.view addSubview:versionLabel];
    
    // 创建 UISwitch 按钮
        UISwitch *mySwitch = [[UISwitch alloc] init];
        // 设置 UISwitch 的位置和大小
        // 设置 UISwitch 的初始状态（这里设置为关闭状态）
    BOOL mySwitchStatus = [[[NSUserDefaults standardUserDefaults] objectForKey:@"mySwitch"] boolValue];
        mySwitch.on = mySwitchStatus;
    if (mySwitch.on) {
        _isUseOldSDK = YES;
    } else {
        _isUseOldSDK = NO;
    }
        // 添加值改变事件的处理方法
        [mySwitch addTarget:self action:@selector(switchValueChanged:) forControlEvents:UIControlEventValueChanged];
        // 将 UISwitch 添加到视图上
        [self.view addSubview:mySwitch];
    self.mySwitch = mySwitch;
    
    // 创建 UILabel 作为开关的文字描述
    UILabel *switchLabel = [[UILabel alloc] init];
    switchLabel.text = @"是否切到老系统，默认为否";
    switchLabel.font = [UIFont systemFontOfSize:14];
    [self.view addSubview:switchLabel];
    self.switchLabel = switchLabel;
}

- (void)switchValueChanged:(UISwitch *)sender {
    if (sender.on) {
        NSLog(@"开关打开了");
        _isUseOldSDK = YES;
    } else {
        NSLog(@"开关关闭了");
        _isUseOldSDK = NO;
    }
}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];
    _hostField.frame = CGRectMake(kCustomSpaceX, kNavBarHeight + 40,
                                   self.view.jx_width - 2 * kCustomSpaceX, kCustomHeight);
    _agentField.frame = CGRectMake(kCustomSpaceX, _hostField.jx_bottom + 15,
                                     self.view.jx_width - 2 * kCustomSpaceX, kCustomHeight);
    _cidTextField.frame = CGRectMake(kCustomSpaceX, _agentField.jx_bottom + 15,
                                        self.view.jx_width - 2 * kCustomSpaceX, kCustomHeight);
    _appKeyTextField.frame = CGRectMake(kCustomSpaceX, _cidTextField.jx_bottom + 15,
                                        self.view.jx_width - 2 * kCustomSpaceX, kCustomHeight);
    _loginBtn.frame =
            CGRectMake(kCustomSpaceX, _appKeyTextField.jx_bottom + 30, _appKeyTextField.jx_width, 42);
    _scanBtn.frame = CGRectMake(kCustomSpaceX, _loginBtn.jx_bottom + 15, _appKeyTextField.jx_width, 42);
    
    _mySwitch.frame = CGRectMake(kCustomSpaceX, _loginBtn.jx_bottom + 15, 0, 0);
    _switchLabel.frame = CGRectMake(kCustomSpaceX, _mySwitch.jx_bottom + 5, 200, 20);
    CGFloat width = 64;
    CGFloat space = 20;
    for (UIView *subview in [self.view subviews]) {
        if (subview.tag >= kOpenLoginBtnTag) {
            NSInteger index = subview.tag - kOpenLoginBtnTag;
            subview.frame = CGRectMake(kCustomSpaceX + index * (space + width),
                                       _loginBtn.jx_bottom + 30, width, width);
            subview.layer.cornerRadius = width / 2;
        }
    }
}

- (void)resignFirstInputResponder {
    [_appKeyTextField resignFirstInputResponder];
    [_cidTextField resignFirstInputResponder];
    [_agentField resignFirstInputResponder];
    [_hostField resignFirstInputResponder];
}

#pragma mark -
#pragma mark -  Private method

- (BOOL)loginMessageIsLegal {
    if (_appKeyTextField.textField.text.length <= 0) {
        [sJXHUD showMessage:@"请输入APPKEY" duration:0.8];
        return NO;
    }
    [[NSUserDefaults standardUserDefaults] setObject:_hostField.textField.text
                                              forKey:kJXCachedHost];
    [[NSUserDefaults standardUserDefaults] setObject:_agentField.textField.text
                                              forKey:kJXCachedAgent];
    [[NSUserDefaults standardUserDefaults] setObject:_appKeyTextField.textField.text
                                              forKey:kJXCachedAppKey];
    [[NSUserDefaults standardUserDefaults] setObject:_cidTextField.textField.text
                                              forKey:kJXCachedCid];
    [[NSUserDefaults standardUserDefaults] setObject:@(_mySwitch.on)
                                              forKey:@"mySwitch"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

- (void)showQRVC {
    static QRCodeReaderViewController *reader = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        reader = [QRCodeReaderViewController new];
        reader.modalPresentationStyle = UIModalPresentationPageSheet;
    });
    WEAKSELF;
    [reader setCompletionWithBlock:^(NSString *resultAsString) {
        [reader dismissViewControllerAnimated:YES completion:nil];
        if (resultAsString.length == 0) {
            return;
        }
        NSData *decodedData = [[NSData alloc]
                initWithBase64EncodedString:resultAsString
                                    options:NSDataBase64DecodingIgnoreUnknownCharacters];
        NSString *decodedString =
                [[NSString alloc] initWithData:decodedData encoding:NSUTF8StringEncoding];
        NSDictionary *resultDic = [decodedString objectFromJsonString];
        NSString *appKey = [resultDic objectForKey:@"appKey"];
        if (appKey) {
            _appKeyTextField.text = appKey;
            [weakSelf loginUser];
        }
    }];
reader.modalPresentationStyle = 0;
    [self presentViewController:reader animated:YES completion:NULL];
}

#pragma mark -
#pragma mark - UI response method

- (void)loginUser {
    [self resignFirstInputResponder];
    if (![self loginMessageIsLegal]) {
        return;
    }
    //开关，其实就是个参数，假如我定义这个参数为isUseOldSDK,默认为NO；

    NSString *appkey;
    NSString *JX_HOST;
    NSString *JX_TYPE;
    if (_isUseOldSDK) {
        appkey = @"cmgzbwfnnm5wea#qmtllzx243#10004";
        JX_HOST = @"https://kfrest.changan.com.cn";
        JX_TYPE = @"qmtchangan";
        [[NSUserDefaults standardUserDefaults] setObject:JX_HOST
                                                  forKey:@"JX_CACHEHOST"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [[NSUserDefaults standardUserDefaults] setObject:JX_TYPE
                                                  forKey:@"JX_CACHETYPE"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
    } else {
        appkey = _appKeyTextField.text;
        JX_HOST = @"https://zhjhzxrest-uat.changan.com.cn";
        JX_TYPE = @"zhchangan";
        [[NSUserDefaults standardUserDefaults] setObject:JX_HOST
                                                  forKey:@"JX_CACHEHOST"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [[NSUserDefaults standardUserDefaults] setObject:JX_TYPE
                                                  forKey:@"JX_CACHETYPE"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    
    
    // set your own app key here
    NSDictionary *config =
            @{
              @"cid" : _cidTextField.text,
              @"crm": @{
                    @"name": @"采蘑菇",
                    @"province": @"广东省",
                    @"city": @"广州市",
                    @"remark": @"帅哥4一个",
                    @"mobile": _cidTextField.text
              }
               };
    
    
    [sClient initializeSDKWithAppKey:appkey
                    andLaunchOptions:nil
                           andConfig:config];
//    [sJXHUD showMessageWithActivityIndicatorView:@"正在登录..."];
    [[SLHudView sharedHUD] showHUD];
    [[JXMCSUserManager sharedInstance] loginWithCallback:^(BOOL success, id responseObject) {
        if (success) {
            [sJXHUD hideHUD];
            [[SLHudView sharedHUD] hideHUD];
            [self dismissViewControllerAnimated:YES completion:nil];
        } else {
            JXError *error = responseObject;
            [sJXHUD showMessage:[error getLocalDescription] duration:1.f];
        }
    }];
}


@end
