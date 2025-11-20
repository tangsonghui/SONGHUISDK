//
//  GTDialPadView.m
//  GTGJ
//
//

#import "GTDialPadView.h"
#import "GTPhoneLabel.h"
#import "GTDialButton.h"
#import "Masonry.h"
#import "CallApi.h"
#import "JXHUD.h"

#define ONE_CODEC_MODE YES
#define CURRENT_ACCOUNT @"1015"
#define PREFER_AUDIO_CODEC @"opus"

#define SmallFont [UIFont systemFontOfSize:11]
#define MiddleFont [UIFont systemFontOfSize:14]
#define LargeFont [UIFont systemFontOfSize:16]
#define WHITECOLOR      [UIColor whiteColor]
#define REDCOLOR        [UIColor redColor]
#define GREENCOLOR      [UIColor greenColor]
#define ScreenWidth [[UIScreen mainScreen]bounds].size.width
#define ScreenHeight [[UIScreen mainScreen]bounds].size.height

#define WEAKSELF __weak typeof(self) weakSelf = self

@interface GTDialPadView ()<CallApiDelegate>
@property (nonatomic, strong) GTPhoneLabel *dailLabel;
@property (nonatomic, strong) GTPhoneLabel *accountLabel;
@property (nonatomic, strong) GTPhoneLabel *codecLabel;
@property (nonatomic, strong) GTPhoneLabel *statusLabel;
@property (nonatomic, strong) CallInfo *callinfo;
@property (nonatomic, strong) ApiConfig *sipConfig;
@property (nonatomic, strong) NSFileHandle *outFile;
@property (nonatomic, strong) RegInfo *regInfo;
@property (nonatomic, strong) NSString *preferAudioCodec;
@property (nonatomic, strong) GTDialButton *callButton;
@property (nonatomic, strong) GTDialButton *hangupButton;
@property (nonatomic, strong) GTDialButton *acceptButton;
@property (nonatomic, strong) GTDialButton *rejectButton;
@property (nonatomic, strong) GTDialButton *registerButton;
@property (nonatomic, strong) GTDialButton *unRegisterButton;
@property (nonatomic, strong) GTDialButton *settingButton;
#if TARGET_OS_IPHONE
@property (nonatomic, strong) GTDialButton *speakerButton;
#endif

@property (nonatomic, copy) NSString *callNumber;
@property (nonatomic, copy) NSString *uid;
@property (nonatomic, strong) UIButton *speakBtn;
@property (nonatomic, strong) UIViewController *pushVC;
@property (nonatomic, assign) BOOL ishungup;
@end

@implementation GTDialPadView
- (instancetype)initWithCoder:(NSCoder *)aDecoder {
    self = [super initWithCoder:aDecoder];
    if (self) {
        [self initAccout];
        [self setupSubView];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self initAccout];
        [self setupSubView];
    }
    return self;
}

- (instancetype)initWithCallNumber:(NSString *)callNumber andUID:(NSString *)uid pushVC:(UIViewController *)pushVC{
    self = [super init];
    if (self) {
        self.callNumber = callNumber;
        self.uid = uid;
        self.pushVC = pushVC;
        [self initAccout];
        [self setupSubView];
//        if(!self.regInfo || SipRegStatus_Offline == _regInfo.regStatus || SipRegStatus_Failed == _regInfo.regStatus){
//            [CallApi startRegister];
//        }
    }
    return self;
}
#pragma mark - private
- (void) initAccout{
//    [CallApi init];
    [CallApi setDelegate:self];
//    _callinfo = nil;
//    _regInfo = nil;
//
//    _sipConfig = [[ApiConfig alloc] init];
//    _sipConfig.userName = self.uid;
////    _sipConfig.password = @"jx@123";
////    _sipConfig.password = @"91223jcm";
////    _sipConfig.password = @"91481pck";
//    _sipConfig.password = @"29333kmc";
//    _sipConfig.displayName = self.uid;
//    _sipConfig.authorizationUserName = self.uid;
//    //_sipConfig.domain = @"223.119.51.211";  // zcg: 测试环境地址
//    //_sipConfig.proxyServer = @"223.119.51.211"; // zcg: 测试环境地址
////    _sipConfig.domain = @"218.213.95.77";  // zcg: 生产环境地址
////    _sipConfig.proxyServer = @"218.213.95.77"; // zcg: 生产环境地址
////        _sipConfig.domain = @"113.204.207.97";  // zcg: 生产环境地址
////        _sipConfig.proxyServer = @"113.204.207.97"; // zcg: 生产环境地址
//    
//    _sipConfig.domain = @"172.16.54.61";  // tsh: 生产环境地址
//    _sipConfig.proxyServer = @"172.16.54.61"; // tsh: 生产环境地址
//
//    _sipConfig.port = 9060; // zcg: TCP
//    //_sipConfig.port = 9061; // zcg: TLS
//    [CallApi setConfig:_sipConfig];
//    NSMutableArray *codec = [[NSMutableArray alloc] init];
//    _preferAudioCodec = PREFER_AUDIO_CODEC;
//    [self setPreferAudioCodecArray:codec];
//    [CallApi setPreferredAudioCodecs: codec];
//
//    //    NSString *strLog = [NSHomeDirectory() stringByAppendingString:@"/Documents/logs"];
//    //    NSFileManager* manager = [NSFileManager defaultManager];
//    //    BOOL isDir = YES;
//    //    BOOL isDirExist = [manager fileExistsAtPath:strLog isDirectory:&isDir];
//    //    if(!isDirExist || !isDir){
//    //        isDirExist = [manager createDirectoryAtPath:strLog withIntermediateDirectories:YES attributes:nil error:nil];
//    //    }
//    //    if(isDirExist){
//    //        NSString *path =[strLog stringByAppendingString:@"/sip.log"];
//    //        _outFile = [NSFileHandle fileHandleForWritingAtPath:path];
//    //    }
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

- (void)setupSubView {
    WEAKSELF;
    self.accountLabel = [[GTPhoneLabel alloc]initWithText:[NSString stringWithFormat:@"Account: %@ offline",_sipConfig.userName] font:[UIFont boldSystemFontOfSize:18]];
    self.accountLabel.frame = CGRectMake(20, 0, ScreenWidth-20, 20);
    self.accountLabel.backgroundColor = WHITECOLOR;
    self.accountLabel.textAlignment = NSTextAlignmentLeft;
//    [self addSubview:self.accountLabel];

    self.codecLabel = [[GTPhoneLabel alloc]initWithText:[NSString stringWithFormat:@"Codec: %@",_preferAudioCodec] font:[UIFont boldSystemFontOfSize:18]];
    self.codecLabel.frame = CGRectMake(20, 20, ScreenWidth-20, 20);
    self.codecLabel.backgroundColor = WHITECOLOR;
    self.codecLabel.textAlignment = NSTextAlignmentLeft;
    [self addSubview:self.codecLabel];
    self.codecLabel.hidden = YES;

    [self.codecLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.accountLabel);
        make.width.equalTo(@(ScreenWidth));
        make.top.equalTo(self.accountLabel.mas_bottom).with.offset(5);
        make.height.equalTo(@20);
    }];

    self.statusLabel = [[GTPhoneLabel alloc]initWithText:[NSString stringWithFormat:@"Status: %@",[self stringFromCallStatus:_callinfo]] font:[UIFont boldSystemFontOfSize:18]];
    self.statusLabel.frame = CGRectMake(20, 40, ScreenWidth-20, 20);
    self.statusLabel.backgroundColor = WHITECOLOR;
    self.statusLabel.textAlignment = NSTextAlignmentLeft;
    [self addSubview:self.statusLabel];

    [self.statusLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.accountLabel);
        make.width.equalTo(@(ScreenWidth));
        make.top.equalTo(self.codecLabel.mas_bottom).with.offset(5);
        make.height.equalTo(@20);
    }];

    GTDialButton *speakerBtn = [[GTDialButton alloc] initWithTitle:@"speak" font:nil withImage:@"checkBoxUnselected" selectImage:@"checkBoxSelected"];
    speakerBtn.reMark = @"speak";
    speakerBtn.block = ^(NSString * reMark){
        [self setSpeak];
    };
    [self addSubview:speakerBtn];

    [speakerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.statusLabel);
        make.width.equalTo(@(70));
        make.top.equalTo(self.statusLabel.mas_bottom).with.offset(5);
        make.height.equalTo(@(40));
    }];
    self.speakBtn = speakerBtn;

    self.dailLabel = [[GTPhoneLabel alloc]initWithText:@"" font:[UIFont boldSystemFontOfSize:35]];
    self.dailLabel.userInteractionEnabled = YES;
    self.dailLabel.frame = CGRectMake(0, 0, ScreenWidth, 80);
    self.dailLabel.backgroundColor = WHITECOLOR;
    [self addSubview:self.dailLabel];

    [self.dailLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(@0);
        make.width.equalTo(@(ScreenWidth));
        make.top.equalTo(self.speakBtn.mas_bottom).with.offset(15);
        make.height.equalTo(@80);

    }];

    GTDialButton * deleteBtn = [[GTDialButton alloc] initWithTitle:@"" font:nil withImage:@"faceDelete" selectImage:nil];
    deleteBtn.reMark = @"delete";
    deleteBtn.block = ^(NSString * reMark){
        [self btnClickBtn:reMark];
    };
    [self.dailLabel addSubview:deleteBtn];

    [deleteBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.dailLabel).with.offset(-20);
        make.width.equalTo(@50);
        make.top.equalTo(self.dailLabel).with.offset(25);
        make.height.equalTo(@40);
    }];



    NSArray * numArr = @[@"1",@"2",@"3",
                         @"4",@"5",@"6",
                         @"7",@"8",@"9",
                         @"*",@"0",@"#"
                         ];
    CGFloat btnWidth = 90;
    CGFloat btnHeight = 40;
    CGFloat verticalSpace = 25;
    CGFloat btnLeft = (ScreenWidth - 3 * btnWidth) / 4.0;

    for (int i = 0; i < numArr.count; i ++) {
        GTDialButton * btn = [[GTDialButton alloc]initWithTitle:numArr[i] font:[UIFont systemFontOfSize:35]];
        //        [btn setBackgroundImage:[UIImage imageNamed:@"btn_num"] forState:UIControlStateNormal];
        [btn setImage:[UIImage imageNamed:[NSString stringWithFormat:@"icon_dial_%@", numArr[i]]] forState:UIControlStateNormal];
        btn.block = ^(NSString * reMark){
            [self btnClickBtn:reMark];
        };
        [self addSubview:btn];

        if (i != 9) {
            [btn setTitleEdgeInsets:UIEdgeInsetsMake(-8, 0, 0, 0)];
        } else{
            [btn setTitleEdgeInsets:UIEdgeInsetsMake(8, 0, 0, 0)];
        }

        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(weakSelf).with.offset(i % 3 * (btnWidth + btnLeft) + btnLeft);
            make.top.equalTo(weakSelf.dailLabel.mas_bottom).with.offset(i / 3 * (btnHeight + verticalSpace));
            make.width.equalTo(@(btnWidth));
            make.height.equalTo(@(btnHeight));
        }];
    }

    GTDialButton *hundupBtn = [[GTDialButton alloc] initWithTitle:@"hangup" font:nil withImage:@"" selectImage:@""];
    [hundupBtn setBackgroundColor:[UIColor grayColor]];
    hundupBtn.reMark = @"hangup";
    hundupBtn.block = ^(NSString * reMark){
        [self btnClickBtn:reMark];
    };
    [self addSubview:hundupBtn];

    CGFloat btnBottomY = (btnHeight*5 + verticalSpace) + 20 + btnHeight;
    CGFloat dailTopMargin = 20;
    CGFloat dailWidth = 80;

    [hundupBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.statusLabel);
        make.width.equalTo(@(ScreenWidth-40));
        make.top.equalTo(self.dailLabel).with.offset(btnBottomY + dailTopMargin +20);
        make.height.equalTo(@(40));
    }];
    self.height = btnBottomY + dailWidth + dailTopMargin + 85 + 40;

    /*
     #pragma incomming_call
     //==============================start incomming call buttons setting
     NSArray * dailArr = @[@"reject", @"accept",@"makecall",@"hangup"];
     NSArray * imageArr = @[@"icon_hangup", @"icon_accept", @"icon_dial",@"icon_hangup"];

     CGFloat dailWidth = 80;
     CGFloat dailLeft = (ScreenWidth - 2 * dailWidth) / 3.0;
     CGFloat callLeft = (ScreenWidth - dailWidth) / 2.0;
     CGFloat btnBottomY = numArr.count / 3 * (btnHeight + verticalSpace) + 20 + btnHeight;
     CGFloat dailTopMargin = 20;
     CGFloat btnTextX = 60;
     CGFloat btnTextY = 35;

     for (int i = 0; i < dailArr.count; i ++) {
     GTDialButton * btn = [[GTDialButton alloc]initWithTitle:dailArr[i] font:LargeFont withImage:imageArr[i] selectImage:nil];
     if(0 == i)
     self.rejectButton = btn;
     else if(1 == i)
     self.acceptButton = btn;
     else if(2 == i)
     self.callButton = btn;
     else if(3 == i)
     self.hangupButton = btn;
     [btn setImage:[UIImage imageNamed:imageArr[i]] forState:UIControlStateNormal];

     btn.block = ^(NSString * reMark){
     [self btnClickBtn:reMark];
     };
     [self addSubview:btn];

     [btn mas_makeConstraints:^(MASConstraintMaker *make) {
     make.left.equalTo(weakSelf).with.offset(i < 2 ? (i * (dailWidth + dailLeft) + dailLeft) : callLeft);
     make.top.equalTo(weakSelf.dailLabel).with.offset(btnBottomY + dailTopMargin);
     make.width.equalTo(@(dailWidth));
     make.height.equalTo(@(dailWidth));
     }];
     }
     //==============================start incomming call buttons setting
     for(int i = 0; i < 3; i++){
     GTDialButton * btn = nil;
     if(0 == i){
     self.registerButton = [[GTDialButton alloc] initWithTitle:@"register" font:LargeFont];
     btn = self.registerButton;
     [btn setBackgroundImage:[self imageWithColor:[UIColor grayColor]] forState:(UIControlStateNormal)];
     }
     else if(1 == i){
     self.unRegisterButton = [[GTDialButton alloc] initWithTitle:@"UnReg" font:LargeFont];
     btn = self.unRegisterButton;
     [btn setBackgroundImage:[self imageWithColor:[UIColor greenColor]] forState:(UIControlStateNormal)];
     }
     else{
     self.settingButton = [[GTDialButton alloc] initWithTitle:@"setting" font:LargeFont];
     btn = self.settingButton;
     [btn setBackgroundImage:[self imageWithColor:[UIColor grayColor]] forState:(UIControlStateNormal)];
     }
     btn.block = ^(NSString * reMark){
     [self btnClickBtn:reMark];
     };

     [self addSubview:btn];
     [btn mas_makeConstraints:^(MASConstraintMaker *make) {
     make.left.equalTo(weakSelf).with.offset(i > 1 ? (ScreenWidth - 10 -btnTextX):10);
     make.top.equalTo(weakSelf.dailLabel).with.offset(btnBottomY + dailTopMargin + (dailWidth-btnTextY)/2.0);
     make.width.equalTo(@(btnTextX));
     make.height.equalTo(@(btnTextY));
     }];
     }
     #if TARGET_OS_IPHONE
     {
     CGFloat btnSpX = 45;
     CGFloat spRight = (callLeft - btnSpX) / 2.0;

     GTDialButton * btn = [[GTDialButton alloc] initWithTitle:@"speaker" font:LargeFont withImage:@"change_voice" selectImage:nil];
     self.speakerButton = btn;
     btn.block = ^(NSString * reMark){
     [self btnClickBtn:reMark];
     };
     [btn setImage:[UIImage imageNamed:@"change_voice"] forState:UIControlStateNormal];
     [btn setImage:[UIImage imageNamed:@"change_voice_sel"] forState:UIControlStateSelected];

     [self addSubview:btn];
     [btn mas_makeConstraints:^(MASConstraintMaker *make) {
     make.right.equalTo(weakSelf).with.offset(-spRight);
     make.top.equalTo(weakSelf.dailLabel).with.offset(btnBottomY + dailTopMargin + (dailWidth-btnSpX)/2.0);
     make.width.equalTo(@(btnSpX));
     make.height.equalTo(@(btnSpX));
     }];
     }
     #endif

     [self settingBtnStatus];
     self.height = btnBottomY + dailWidth + dailTopMargin + 85 + 40;
     */
}

- (UIImage *)imageWithColor:(UIColor *)color {
    CGRect rect = CGRectMake(0.0f, 0.0f, 1.0f, 1.0f);
    UIGraphicsBeginImageContext(rect.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(context, [color CGColor]);
    CGContextFillRect(context, rect);

    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

- (void)setSpeak{
    self.speakBtn.selected = !self.speakBtn.selected;

    NSString *showString;
    BOOL isSuccess = [CallApi enableSpeaker:self.speakBtn.selected];
    if (self.speakBtn.selected) {
        if (isSuccess) {
            showString = @"打开扬声器成功";
        } else {
            showString = @"打开扬声器失败";
        }
    } else {
        if (isSuccess) {
            showString = @"关闭扬声器成功";
        } else {
            showString = @"关闭扬声器失败";
        }
    }
    [[JXHUD sharedHUD] showMessage:showString duration:1.0 inView:self];
}

#pragma main_process
-(void)btnClickBtn:(NSString *)remark{
    NSString * text = self.dailLabel.text;
    if ([remark isEqualToString:@"register"]) {
        if(!self.regInfo || SipRegStatus_Offline == _regInfo.regStatus || SipRegStatus_Failed == _regInfo.regStatus){
//            [CallApi startRegister];
            [CallApi startRegisterWithOrgName:@"cmgzbwfnnm5wea" appName:@"qmtllzx243" sessionId:@"uotk2g30004998"];
        }
    }
    else if ([remark isEqualToString:@"UnReg"]){
        [CallApi terminateCall];
        if(SipRegStatus_Connected == _regInfo.regStatus)
            [CallApi unRegister];
    }
#if TARGET_OS_IPHONE
    else if ([remark isEqualToString:@"speaker"]){
        self.speakerButton.selected = !self.speakerButton.selected;
        [CallApi enableSpeaker:[self.speakerButton isSelected]];
    }
#endif
    else if ([remark isEqualToString:@"setting"]) {
        if(![self isOnline] &&  self.dailLabel.text && self.dailLabel.text.length > 0){
            if(![self.dailLabel.text isEqualToString:_sipConfig.userName]){
                _sipConfig.userName = [NSString stringWithString: self.dailLabel.text];
                _sipConfig.authorizationUserName = _sipConfig.userName;
                _sipConfig.displayName = _sipConfig.userName;
                self.accountLabel.text = @"";
                self.dailLabel.text = @"";
                [CallApi setConfig:_sipConfig];
                self.accountLabel.text = [NSString stringWithFormat:@"Account: %@ offline",_sipConfig.userName];
            }
        }
        else{
            if([self.preferAudioCodec isEqualToString:@"opus"])
            {
#if (defined(USE_PF) || defined(USE_LZY))
                self.preferAudioCodec = @"ilbc";
#else
                self.preferAudioCodec = @"PCMA";
#endif
            }
            else if([self.preferAudioCodec isEqualToString:@"ilbc"])
                self.preferAudioCodec = @"PCMA";
            else
                self.preferAudioCodec = PREFER_AUDIO_CODEC;
            self.codecLabel.text = [NSString stringWithFormat:@"Codec: %@",_preferAudioCodec];
            NSMutableArray *codec = [[NSMutableArray alloc] init];
            [self setPreferAudioCodecArray:codec];
            [CallApi setPreferredAudioCodecs: codec];
        }
    }
    else if ([remark isEqualToString:@"reject"]) {
        [CallApi terminateCall];
    }
    else if ([remark isEqualToString:@"accept"]) {
        [CallApi acceptCall];
    }
    else if ([remark isEqualToString:@"makecall"]) {
        if([self canMakeCall]){
            if([self.sipConfig.userName isEqualToString:self.dailLabel.text]){
                self.statusLabel.text = @"Can not call yourself";
            }
            else
                [self makePhoneCall];
        }
    }
    else if ([remark isEqualToString:@"hangup"]) {
        if (!self.ishungup) {
//            [sJXHUD showMessageWithActivityIndicatorView:@""];
            [CallApi terminateCall];
            self.ishungup = YES;
        }
    }
    else if ([remark isEqualToString:@"delete"]){

        if (text.length != 0) {
            self.dailLabel.text = [text substringToIndex:self.dailLabel.text.length - 1];
        } else{
            self.dailLabel.text = @"";
        }
    }
    else{
        self.dailLabel.text = [text stringByAppendingString:remark];
        if(self.regInfo && SipRegStatus_Connected == _regInfo.regStatus && self.callinfo
           && CallStatus_Connected == self.callinfo.callStatus){
            [CallApi sendDTMF:remark];
        }
    }
}


#pragma mark -
#pragma mark - other method
-(BOOL) canMakeCall{

    if(_callinfo && (CallStatus_Calling == _callinfo.callStatus ||
                     CallStatus_Connected == _callinfo.callStatus ||
                     CallStatus_Ringing == _callinfo.callStatus)) {
        return NO;
    }

    if(_regInfo && SipRegStatus_Connected== _regInfo.regStatus){
        return YES;
    }
    return NO;
}

-(void) showInitStatusButtons{
    self.registerButton.hidden = NO;
    self.unRegisterButton.hidden = YES;
    self.settingButton.hidden = NO;
    self.callButton.hidden = NO;
    self.callButton.enabled = NO;
    self.hangupButton.hidden = YES;
    self.acceptButton.hidden = YES;
    self.rejectButton.hidden = YES;
#if TARGET_OS_IPHONE
    self.speakerButton.hidden = YES;
#endif
}

-(void) showCallStatusButtons{
    self.registerButton.hidden = YES;
    self.unRegisterButton.hidden = NO;
    self.settingButton.hidden = NO;
    self.callButton.hidden = NO;
    self.callButton.enabled = YES;
    self.hangupButton.hidden = YES;
    self.acceptButton.hidden = YES;
    self.rejectButton.hidden = YES;
#if TARGET_OS_IPHONE
    self.speakerButton.hidden = YES;
#endif
}

-(void) settingBtnStatus{
    if(!self.regInfo){
        [self showInitStatusButtons];
        return;
    }
    switch (self.regInfo.regStatus) {
        case SipRegStatus_Offline:
        case SipRegStatus_Failed:
        case SipRegStatus_Connecting:{
            [self showInitStatusButtons];
            break;
        }
        case SipRegStatus_Connected:{
            [self showCallStatusButtons];
            [self settingBtnStatusByCallInfo];
            break;
        }
        case SipRegStatus_Disconnecting:{
            [self showCallStatusButtons];
            self.callButton.enabled = NO;
            break;
        }
        default:
            break;
    }
}

-(void) settingBtnStatusByCallInfo{
    if(!self.callinfo)
        return;
    switch (self.callinfo.callStatus) {
        case CallStatus_Connected:
#if TARGET_OS_IPHONE
            self.speakerButton.hidden = NO;
#endif
        case CallStatus_Ready:
        case CallStatus_Calling:{
            self.registerButton.hidden = YES;
            self.unRegisterButton.hidden = YES;
            self.settingButton.hidden = YES;
            self.callButton.hidden = YES;
            self.callButton.enabled = YES;
            self.hangupButton.hidden = NO;
            self.acceptButton.hidden = YES;
            self.rejectButton.hidden = YES;
            break;
        }
        case CallStatus_Ringing:{
            if(self.callinfo.isOutgoing == YES){
                self.registerButton.hidden = YES;
                self.unRegisterButton.hidden = YES;
                self.settingButton.hidden = YES;
                self.callButton.hidden = YES;
                self.callButton.enabled = YES;
                self.hangupButton.hidden = NO;
                self.acceptButton.hidden = YES;
                self.rejectButton.hidden = YES;
            }
            else{
                self.registerButton.hidden = YES;
                self.unRegisterButton.hidden = YES;
                self.settingButton.hidden = YES;
                self.callButton.hidden = YES;
                self.callButton.enabled = YES;
                self.hangupButton.hidden = YES;
                self.acceptButton.hidden = NO;
                self.rejectButton.hidden = NO;
            }
            break;
        }
        case CallStatus_None:
        case CallStatus_Disconnected:
        case CallStatus_Failed:
        default:
            break;
    }
}

-(BOOL) isOnline{
    return (self.regInfo && self.regInfo.regStatus == SipRegStatus_Connected);
}

- (void)beginVidioChat {
    //    NSLog(@"%@", self.inputStr);
    //    NSAssert(NO, @"拨打视频");
    //    [HYCallApi detectNetwork];
}


- (void)makePhoneCall {
    NSLog(@"%@", self.callNumber);
    if(!self.callNumber || self.callNumber.length <= 0){
        //        [HYCallApi makeCall:@"62002"];
        //[HYCallApi makeCall:@"4006248888"];
    }
    else{
#if TARGET_OS_IPHONE
        [CallApi enableSpeaker:NO];
#endif
        [CallApi makeCall:self.callNumber];
    }
}

- (void)jietongPhoneCall {


        [CallApi acceptCall];

}

-(NSString*) stringFromCallStatus: (CallInfo *) callInfo{
    NSString *status = @"state_None";
    if(!callInfo)
        return status;
    switch (callInfo.callStatus) {
        case CallStatus_Calling:
            status = @"Calling";
            break;
        case CallStatus_Connected:
            status = @"Connected";
            break;
        case CallStatus_Disconnected:
            status = @"Disconnected";
#if TARGET_OS_IPHONE
            [CallApi enableSpeaker:NO];
#endif
            //songhui
            if (!self.ishungup) {
                [sJXHUD showMessageWithActivityIndicatorView:@""];
                [CallApi terminateCall];
                self.ishungup = YES;
            }
            [self popself];
            break;
        case CallStatus_Ringing:
            status = @"Ringing";
            break;
        case CallStatus_Ready:
            status = @"Ready";
            break;
        case CallStatus_Failed:
            status = [NSString stringWithFormat:@"Failed code:%d", callInfo.sipCode];
#if TARGET_OS_IPHONE
            [CallApi enableSpeaker:NO];
#endif
            //songhui
            if (!self.ishungup) {
                [sJXHUD showMessageWithActivityIndicatorView:@""];
                [CallApi terminateCall];
                self.ishungup = YES;
            }
            [self popself];
            break;
        default:
            break;
    }
    return status;
}

- (void)popself {
    [sJXHUD hideHUD];
    [[JXHUD sharedHUD] showMessage:@"通话已挂断成功" duration:0.8 inView:self];
    [CallApi removeDelegate:self];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.9 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.pushVC.navigationController popViewControllerAnimated:YES];
    });

}
#pragma mark -HYCalldalegate
-(void) onCallState:(CallInfo *)callInfo{
    dispatch_async(dispatch_get_main_queue(), ^{
        _callinfo = callInfo;
        NSString* status = [self stringFromCallStatus:callInfo];
        if(callInfo){
            NSLog(@"\n-----------------------------\ncall info\nremote: %@\ndirect: %@\nstatus:%@\nsipcode=%d\n-----------------------------\n"
                  ,callInfo.remote, callInfo.isOutgoing ? @"outcall":@"incall", status, callInfo.sipCode);
        }
        self.statusLabel.text = status;
        [self settingBtnStatus];
        if (callInfo.isOutgoing == NO) {
            NSLog(@"电话来了哦1");
    //        [CallApi acceptCall];
        }
        
        
        //增加返回上一页代码
        if (callInfo.callStatus == CallStatus_Disconnected) {
            if ([self.delegate respondsToSelector:@selector(guaduan)]) {
                [self.delegate guaduan];
            }
        }
    });
    
}

-(void) onRegisterState:(RegInfo *) regInfo{
    _regInfo = regInfo;
    NSLog(@"\n-----------------------------\nreg info\nstate: %d\nsipcode=%d\n-----------------------------\n",
          _regInfo.regStatus, _regInfo.sipCode);
    if(SipRegStatus_Connected == regInfo.regStatus){
        //        [_keyboardView enableRegBtn:YES];
        self.accountLabel.text = [NSString stringWithFormat:@"Account:  %@  online",_sipConfig.userName];
        self.statusLabel.text = @"state_none";

        if([self canMakeCall]){
            if([self.sipConfig.userName isEqualToString:self.callNumber]){
                self.statusLabel.text = @"Can not call yourself";
            }
            else {
//                [self makePhoneCall];
            }
        }
    }
    else{
        //        [_keyboardView enableRegBtn:NO];
        NSString *state = @"";
        if(SipRegStatus_Connecting == regInfo.regStatus)
            state = @"login...";
        else if(SipRegStatus_Disconnecting == regInfo.regStatus)
            state = @"logout...";
        else if(SipRegStatus_Offline == regInfo.regStatus)
            state = @"offline";
        else if(SipRegStatus_Failed == regInfo.regStatus)
            state = @"failed";
        self.accountLabel.text = [NSString stringWithFormat:@"Account:  %@  %@",_sipConfig.userName,state];
        self.statusLabel.text = @"state_none";
    }
    [self settingBtnStatus];
}
@end

