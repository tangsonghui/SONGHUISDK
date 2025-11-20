//
//  JXCallViewController.m
//  VoipDemo
//
//  Created by tangsonghui on 2018/2/8.
//  Copyright © 2018年 suntek. All rights reserved.
//

#import "JXCallViewController.h"
//#import "ViewController.h"
#import "JXHUD.h"
#import "JXRegisterManager.h"
#import "CallApi.h"
#import "NMVideoView.h"
#import "SHViewController.h"

#define kJXCallNun  @"callNunTextField"
#define kJXCacheduid @"uidTextField"

#define ONE_CODEC_MODE YES
#define CURRENT_ACCOUNT @"1015"
#define PREFER_AUDIO_CODEC @"opus"
#define PREFER_VIDEO_CODEC @"VP8"

@interface JXCallViewController ()<JXRegisterManagerDelegate,CallApiDelegate,UIAlertViewDelegate>
@property(nonatomic, strong) UITextField *callNunTextField;
@property(nonatomic, strong) UITextField *uidTextField;
@property(nonatomic, strong) UITextField *sessionIdTextField;
@property(nonatomic, strong) UIButton *callBtn;
@property(nonatomic, strong) UIButton *zhuceBtn;
@property(nonatomic, assign) BOOL laidiancount;
@property(nonatomic, strong) UIButton *videoCallBtn;

//音频通话属性
@property (nonatomic, strong) CallInfo *callinfo;
@property (nonatomic, strong) ApiConfig *sipConfig;
@property (nonatomic, strong) NSFileHandle *outFile;
@property (nonatomic, strong) RegInfo *regInfo;
@property (nonatomic, strong) NSString *preferAudioCodec;
@property (nonatomic, strong) NSString *preferVideoCodec;

@property(nonatomic, strong) UIView *video;

@property(nonatomic, assign) BOOL isVideo;


@end

@implementation JXCallViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self initViews];
    //注册音频通话
//    [self initAccoutAndRegister];
    self.navigationController.navigationBar.hidden = YES;
    // Do any additional setup after loading the view from its nib.
}


//注册音视频
- (void)initAccoutAndRegister {
    [CallApi init];
    [CallApi setDelegate:self];
    _callinfo = nil;
    _regInfo = nil;
    
    _sipConfig = [[ApiConfig alloc] init];
    
//    NSString *callNumber = @"997291589850008";
//    NSString *uid = @"997291573650007";
//    NSString *password = @"29333kmc";
    
//    NSString *uid = @"997323480920016";
//    NSString *password = @"15494uad";
//    NSString *host = @"14.23.86.58:9060";
//    NSString *host = @"172.16.54.61:9060";
    
    NSString *uid = @"edk4zhnicxdtbw_qmtllzx861_86d30a45050338c506e3367a99728546";
    NSString *password = @"9e421f0c-98cc-4c0d-9204-132f8127d784";
    NSString *host = @"183.66.200.217:9010";
    
//    NSString *uid = @"cmgzbwfnnm5wea_qmtllzx243_e5a879802f99f8327a888af1b95142e9";
//    NSString *password = @"420cec73-78d9-414d-ab8c-f9ed7cff62e8";
//    NSString *host = @"183.66.200.217:9010";
    
//    NSString *uid = @"997162602300904";
//    NSString *password = @"28151fiu";
//    NSString *host = @"113.204.207.97:9060";
    
    
    _sipConfig.userName = uid;
    _sipConfig.password = password;
    
    _sipConfig.displayName = uid;
    _sipConfig.authorizationUserName = uid;
    
    
    if ([host containsString:@":"]) {
        NSRange searchStringRange = [host rangeOfString:@":"];
        NSString *domain = [host substringToIndex:searchStringRange.location];
        NSString *port = [host substringFromIndex:searchStringRange.location + 1];
        _sipConfig.domain = domain;  // tsh: jiaxin生产环境地址
        _sipConfig.proxyServer = domain; // tsh: jiaxin生产环境地址
        _sipConfig.port = [port intValue]; // zcg: TCP
    } else {
        _sipConfig.domain = @"47.107.43.124";  // tsh: jiaxin生产环境地址
        _sipConfig.proxyServer = @"47.107.43.124"; // tsh: jiaxin生产环境地址
        _sipConfig.port = 9060; // zcg: TCP */
    }
    //edk4zhnicxdtbw#qmtllzx861#10002
    _sipConfig.orgName = @"edk4zhnicxdtbw";
    _sipConfig.appName = @"qmtllzx861";
    _sipConfig.sessionId = @"e5m5ba30021706";
    [CallApi setConfig:_sipConfig];
    NSMutableArray *codec = [[NSMutableArray alloc] init];
    _preferAudioCodec = PREFER_AUDIO_CODEC;
    [self setPreferAudioCodecArray:codec];
    [CallApi setPreferredAudioCodecs: codec];
    
    NSMutableArray *videoCodec = [[NSMutableArray alloc] init];
    _preferVideoCodec = PREFER_VIDEO_CODEC;
    [self setPreferVideoCodecArray:videoCodec];
    [CallApi setPreferredVideoCodecs: videoCodec];
    
    if(!self.regInfo || SipRegStatus_Offline == _regInfo.regStatus || SipRegStatus_Failed == _regInfo.regStatus){
        [CallApi startRegister];
    }
}

- (void) setPreferAudioCodecArray:(NSMutableArray*) codecs {
    [codecs removeAllObjects];
    [codecs addObject:_preferAudioCodec];
    if(ONE_CODEC_MODE){
        return;
    }
    if([_preferAudioCodec isEqualToString:@"opus"]) {
        [codecs addObject:@"ilbc"];
        [codecs addObject:@"PCMA"];
    }
    else if([_preferAudioCodec isEqualToString:@"ilbc"]){
        if([PREFER_AUDIO_CODEC isEqualToString:@"opus"])
            [codecs addObject:@"opus"];
        [codecs addObject:@"PCMA"];
    }
    else{
        if([PREFER_AUDIO_CODEC isEqualToString:@"opus"]){
            [codecs addObject:@"opus"];
            [codecs addObject:@"ilbc"];
        }
        else if([PREFER_AUDIO_CODEC isEqualToString:@"ilbc"])
            [codecs addObject:@"ilbc"];
    }
}

- (void) setPreferVideoCodecArray:(NSMutableArray*) codecs {
    [codecs removeAllObjects];
    [codecs addObject:_preferVideoCodec];
//    if(ONE_CODEC_MODE){
//        return;
//    }
    if([_preferVideoCodec isEqualToString:@"VP8"]) {
        [codecs addObject:@"VP8"];
        [codecs addObject:@"H264"];
    }
    
}

- (void)initViews {
    _callNunTextField =
    [[UITextField alloc] init];
    _callNunTextField.placeholder = @"请输入被叫坐席的jid";
    _callNunTextField.keyboardType = UIKeyboardTypeNumberPad;
    _callNunTextField.returnKeyType = UIReturnKeyNext;
    [self.view addSubview:_callNunTextField];

//    NSString *cachedCid = [[NSUserDefaults standardUserDefaults] objectForKey:kJXCallNun];
//    _callNunTextField.text = cachedCid;

    _uidTextField =
    [[UITextField alloc] init];
    _uidTextField.placeholder = @"请输入当前访客的jid";
    _uidTextField.returnKeyType = UIReturnKeyNext;
    _uidTextField.keyboardType = UIKeyboardTypeNumberPad;
    [self.view addSubview:_uidTextField];
    
    _sessionIdTextField =
    [[UITextField alloc] init];
    _sessionIdTextField.placeholder = @"请输入会话id";
    _sessionIdTextField.returnKeyType = UIReturnKeyNext;
    _sessionIdTextField.keyboardType = UIKeyboardTypeNumberPad;
    [self.view addSubview:_sessionIdTextField];
    NSString *cachedSessionid = [[NSUserDefaults standardUserDefaults] objectForKey:@"cachedSessionid"];
    _sessionIdTextField.text = @"e5m5ba30021706";

//    NSString *cachedAppKey = [[NSUserDefaults standardUserDefaults] objectForKey:kJXCacheduid];
//    _uidTextField.text = cachedAppKey;
    
//    _callNunTextField.text = @"18696099887";
//    _uidTextField.text = @"996024688684974";
    
    _callNunTextField.text = @"edk4zhnicxdtbw_mcs_6ea1d83ac20268728aa6f16bf4f55893";
//    _callNunTextField.text = @"997162602160689";
    _uidTextField.text = @"edk4zhnicxdtbw_qmtllzx861_86d30a45050338c506e3367a99728546";
//    @"997162602300904";
//    _uidTextField.text = @"997162602300904";
    

    _callBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _callBtn.layer.masksToBounds = YES;
    _callBtn.layer.cornerRadius = 4.0;
    _callBtn.backgroundColor = [UIColor colorWithRed:211/255.0 green:215/255.0 blue:214/255.0 alpha:1.0];//JXColorWithRGB(255, 134, 107);
    _callBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [_callBtn setTitle:@"语音通话" forState:UIControlStateNormal];
    [_callBtn setBackgroundImage:[UIImage imageNamed:@"button_click"] forState:UIControlStateHighlighted];
    [_callBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [_callBtn addTarget:self
                  action:@selector(makeCall)
        forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_callBtn];
    
    _zhuceBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _zhuceBtn.layer.masksToBounds = YES;
    _zhuceBtn.layer.cornerRadius = 4.0;
    _zhuceBtn.backgroundColor = [UIColor colorWithRed:211/255.0 green:215/255.0 blue:214/255.0 alpha:1.0];//JXColorWithRGB(255, 134, 107);
    _zhuceBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [_zhuceBtn setTitle:@"注册" forState:UIControlStateNormal];
    [_zhuceBtn setBackgroundImage:[UIImage imageNamed:@"button_click"] forState:UIControlStateHighlighted];
    [_zhuceBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [_zhuceBtn addTarget:self
                  action:@selector(zhuce)
        forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_zhuceBtn];

    UITapGestureRecognizer *tapGestureRecognizer =
    [[UITapGestureRecognizer alloc] initWithTarget:self
                                            action:@selector(resignFirstInputResponder)];
    [self.view addGestureRecognizer:tapGestureRecognizer];
    
    _videoCallBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _videoCallBtn.layer.masksToBounds = YES;
    _videoCallBtn.layer.cornerRadius = 4.0;
    _videoCallBtn.backgroundColor = [UIColor colorWithRed:211/255.0 green:215/255.0 blue:214/255.0 alpha:1.0];//JXColorWithRGB(255, 134, 107);
    _videoCallBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [_videoCallBtn setTitle:@"视频通话" forState:UIControlStateNormal];
    [_videoCallBtn setBackgroundImage:[UIImage imageNamed:@"button_click"] forState:UIControlStateHighlighted];
    [_videoCallBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [_videoCallBtn addTarget:self
                  action:@selector(makeVideoCall)
        forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_videoCallBtn];
    
    NMVideoView *video = [[NMVideoView alloc] initWithIncoming:@""];
    video.backgroundColor = [UIColor yellowColor];
    video.frame = self.view.bounds;
    [self.view addSubview:video];
    video.hidden = YES;
    self.video = video;
   

}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];
    CGFloat width = [[UIScreen mainScreen] bounds].size.width;
    _callNunTextField.frame = CGRectMake(0,40,width,50);
    _uidTextField.frame = CGRectMake(0,100,width,50);
    _sessionIdTextField.frame = CGRectMake(0,160,width,50);
    _callBtn.frame = CGRectMake(0, 220, width, 50);
    _videoCallBtn.frame = CGRectMake(0, 220+80, width, 50);
    _zhuceBtn.frame = CGRectMake(0, 220+80+80, width, 50);
    }

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear: animated];
//    [self initAccoutAndRegister];
    [CallApi init];
    [CallApi setDelegate:self];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)makeCall {
    [self resignFirstInputResponder];
    if (self.callNunTextField.text.length <= 0) {
        [[JXHUD sharedHUD] showMessage:@"请输入被叫语音号码" duration:1.0 inView:self.view];
        return;
    } else if (self.uidTextField.text.length <= 0) {
        [[JXHUD sharedHUD] showMessage:@"请输入主叫手机号码" duration:1.0 inView:self.view];
        return;
    }

    //这里增加个判断，如果能取到缓存的uid，说明之前注册成功过就直接呼叫
    NSString *cachedUid = [[NSUserDefaults standardUserDefaults] objectForKey:self.uidTextField.text];
//    if (cachedUid) {
    SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:self.callNunTextField.text andUID:self.uidTextField.text];
        [self.navigationController pushViewController:callVC animated:NO];
        return;
//    }
    //没有注册成功才注册
    JXRegisterManager *registerManager = [JXRegisterManager sharedInstance];
    registerManager.delegate = self;
    [registerManager registerWithUID:self.uidTextField.text];


    
}

- (void)zhuce {
    [self initAccoutAndRegister];
}

- (void)makeVideoCall {
    [self resignFirstInputResponder];
    if (self.callNunTextField.text.length <= 0) {
        [[JXHUD sharedHUD] showMessage:@"请输入被叫语音号码" duration:1.0 inView:self.view];
        return;
    } else if (self.uidTextField.text.length <= 0) {
        [[JXHUD sharedHUD] showMessage:@"请输入主叫手机号码" duration:1.0 inView:self.view];
        return;
    }


    [self makeVideoPhoneCall];
    self.video.hidden = NO;
    [self.view bringSubviewToFront:self.video];

    
}

- (void)resignFirstInputResponder {
    [_callNunTextField resignFirstResponder];
    [_uidTextField resignFirstResponder];
    [_sessionIdTextField resignFirstResponder];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/
#pragma mark- JXRegisterManagerDelegate
- (void)didRegisterResponse:(NSDictionary *)response {
    NSInteger statusCode = [response[@"code"] integerValue];
    if (statusCode == 200 || statusCode == 409) {//当注册成功或者这个号码在别的手机上注册过
        [[NSUserDefaults standardUserDefaults] setValue:self.callNunTextField.text forKey:kJXCallNun];
        [[NSUserDefaults standardUserDefaults] setValue:self.uidTextField.text forKey:self.uidTextField.text];
        [[NSUserDefaults standardUserDefaults] setValue:self.uidTextField.text forKey:kJXCacheduid];

        SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:self.callNunTextField.text andUID:self.uidTextField.text];
        [self.navigationController pushViewController:callVC animated:NO];
    } else {
        [[JXHUD sharedHUD] showMessage:@"注册失败" duration:1 inView:self.view];
    }
}


#pragma mark - CallApiDelegate
/* 通知呼叫状态事件信息 */
- (void)onCallState:(CallInfo *)callInfo {
    dispatch_async(dispatch_get_main_queue(), ^{
        if(callInfo.callStatus == CallStatus_Disconnected || callInfo.callStatus == CallStatus_Failed){
            self.video.hidden = YES;
            
        }
    });
   

    
}

/* 通知注册状态事件信息 */
- (void)onRegisterState:(RegInfo *)regInfo {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSUserDefaults standardUserDefaults] setObject:_sessionIdTextField.text
                                                  forKey:@"cachedSessionid"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
        _regInfo = regInfo;
        if(SipRegStatus_Connecting == regInfo.regStatus)
        [sJXHUD showMessage:@"注册中" duration:1];
        else if(SipRegStatus_Disconnecting == regInfo.regStatus)
        [sJXHUD showMessage:@"退出注册中" duration:1];
        else if(SipRegStatus_Offline == regInfo.regStatus)
        [sJXHUD showMessage:@"离线" duration:1];
        else if(SipRegStatus_Failed == regInfo.regStatus)
        [sJXHUD showMessage:@"注册失败" duration:1];
        else if(SipRegStatus_Connected == regInfo.regStatus)
        [sJXHUD showMessage:@"注册成功" duration:1];
        
    });
  
}

/* 呼叫接通后，通知当前通话的网络状态 */
- (void)onCallStatString:(NSString*)callStat {
    
}
//来电了
- (void)onCallComing:(BOOL)isVideo callInfo:(CallInfo *)callInfo {
    self.isVideo = isVideo;
    NSString *ys;
    if (isVideo) {
        ys = @"视频通话";
    } else {
        ys = @"语音通话";
    }
    
//    UIAlertView *alertView =
//    [[UIAlertView alloc] initWithTitle:callInfo.remote
//                               message:ys
//                                      delegate:self
//                             cancelButtonTitle:@"挂断"
//                             otherButtonTitles:@"接通", nil];
//
//    [alertView show];
    
    // 创建 UIAlertController
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:callInfo.remote
                                                                                 message:ys
                                                                          preferredStyle:UIAlertControllerStyleAlert];
        
        // 创建取消按钮动作
        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"挂断"
                                                               style:UIAlertActionStyleCancel
                                                             handler:^(UIAlertAction * _Nonnull action) {
            // 处理挂断按钮点击事件
            NSLog(@"用户点击了挂断按钮");
            //挂断
            [CallApi terminateCall];
        }];
        
        // 创建接通按钮动作
        UIAlertAction *answerAction = [UIAlertAction actionWithTitle:@"接通"
                                                               style:UIAlertActionStyleDefault
                                                             handler:^(UIAlertAction * _Nonnull action) {
            // 处理接通按钮点击事件
            NSLog(@"用户点击了接通按钮");
            //接通
            if (self.isVideo) {
                //视频通话接通
    //            JXVideoViewController *videoVC = [[JXVideoViewController alloc] initWithCallNumber:@"" fangxiang:YES];
    //            [self.navigationController pushViewController:videoVC animated:YES];
    //            JXVideoView *video = [[JXVideoView alloc] initWithIncoming:@""];
    //            video.backgroundColor = [UIColor yellowColor];
    //            video.frame = self.view.bounds;
    //            [self.view addSubview:video];
    //            [self.view bringSubviewToFront:video];
                [self jietongPhoneCall];
                self.video.hidden = NO;
                [self.view bringSubviewToFront:self.video];
                
            } else {
                //语音通话接通
                SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:@"" fangxiang:YES];
                [self.navigationController pushViewController:callVC animated:NO];
            }
        }];
        
        // 将动作添加到 UIAlertController
        [alertController addAction:cancelAction];
        [alertController addAction:answerAction];
        
        // 显示 UIAlertController
        [self presentViewController:alertController animated:YES completion:nil];
}
#pragma mark - UIAlertViewDelegate

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        //接通
        if (self.isVideo) {
            //视频通话接通
//            JXVideoViewController *videoVC = [[JXVideoViewController alloc] initWithCallNumber:@"" fangxiang:YES];
//            [self.navigationController pushViewController:videoVC animated:YES];
//            JXVideoView *video = [[JXVideoView alloc] initWithIncoming:@""];
//            video.backgroundColor = [UIColor yellowColor];
//            video.frame = self.view.bounds;
//            [self.view addSubview:video];
//            [self.view bringSubviewToFront:video];
            [self jietongPhoneCall];
            self.video.hidden = NO;
            [self.view bringSubviewToFront:self.video];
            
        } else {
            //语音通话接通
            SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:@"" fangxiang:YES];
            [self.navigationController pushViewController:callVC animated:NO];
        }
    } else {
        //挂断
        [CallApi terminateCall];
    }
}


- (void)end {
    [CallApi terminateCall];
}

- (void)jietongPhoneCall {
    if (self.isVideo) {
        [CallApi acceptVideoCall];
    } else {
        [CallApi acceptCall];
    }
}

- (void)makePhoneCall {
    NSString *callNumber = self.callNunTextField.text;
    NSLog(@"%@", callNumber);
    if(!callNumber || callNumber.length <= 0){
        //        [HYCallApi makeCall:@"62002"];
        //[HYCallApi makeCall:@"4006248888"];
    }
    else{
#if TARGET_OS_IPHONE
        [CallApi enableSpeaker:NO];
#endif
        [CallApi makeCall:callNumber];
    }
}

- (void)makeVideoPhoneCall {
    NSString *callNumber = self.callNunTextField.text;
    NSLog(@"%@", callNumber);
    if(!callNumber || callNumber.length <= 0){
        //        [HYCallApi makeCall:@"62002"];
        //[HYCallApi makeCall:@"4006248888"];
    }
    else{
#if TARGET_OS_IPHONE
        [CallApi enableSpeaker:NO];
#endif
        [CallApi makeVideoCall:callNumber];
    }
}
@end
