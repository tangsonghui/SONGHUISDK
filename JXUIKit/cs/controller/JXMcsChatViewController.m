//
//  JXMcsChatViewController.m
//

#import "JXMcsChatViewController.h"
#import "JXMsgBoxViewController.h"

#import "JXAppConfig+Extends.h"
#import "JXChatViewController+MessageSend.h"
#import "JXChatViewController+Toolbar.h"
#import "JXWebViewController.h"
#import "UINavigationController+JXCategory.h"

#import "JXCommandView.h"
#import "JXEvalMessageCell.h"
#import "JXTipView.h"
#import "NSTimer+Category.h"
#import "JXAssociationView.h"

#import "JXBadgeButton.h"
#import "JXMCSUserManager.h"

#import "JXRefresh.h"
#import "JXSelectOrderVC.h"
#import "JXCoverView.h"
#import "JXQuestion.h"
#import "CallApi.h"
#import "JXVideoCallView.h"
#import "JXSendGoodView.h"
#import "JXQuickEntranceView.h"
#import "JXEvaluationView.h"
#import "JXRobotEvaluationView.h"
#import "UIImageView+WebCache.h"
#import "JXAudioCallView.h"
#import "JXSmallAudioCallView.h"
#import "RTCEAGLVideoView.h"
#import "JXAppConfig.h"
#import "JXLocalPushManager.h"
#import "CustomAlertView.h" //张超0419
#import "VideoAndVoiceCustomView.h"
//#import "NMVideoView.h"
#import "SHViewController.h"
#import "JXMoreOrdersView.h"
#import "JXMorePreSalesMallOrdersView.h"
#import "JXMessageCell.h"
//#import "JXItemDetailViewController.h"



#import <YPNavigationBarTransition/YPNavigationBarTransition.h>



#define transAgentTypeTag 100
#define resendMessageTag 101
#define transRobotTag 102
#define submitReviewTag 103
#define endSessionTag 104
#define satisfiedTag 105
#define unsatisfiedTag 106
#define unsatisfiedReasonTag 107
#define transLeavemessageTag 108
#define traJXALogMsginoutTypeTag 109
#define laidianTypeTag 110

#define ONE_CODEC_MODE YES
#define CURRENT_ACCOUNT @"1015"
#define PREFER_AUDIO_CODEC @"opus"
#define PREFER_VIDEO_CODEC @"VP8"


@interface JXMcsChatViewController ()<UIAlertViewDelegate, JXCommandViewDelegate,
                                      JXChatViewControllerDelegate, UINavigationBarDelegate,
JXAssociationViewDelegate,JXSelectOrderVCDelegate,CallApiDelegate,JXSendGoodViewDelegate,JXQuickEntranceViewDelegate,JXEvaluationViewDelegate,JXRobotEvaluationViewDelegate,UIGestureRecognizerDelegate,JXRestartViewDelegate,CustomAlertViewDelegate,VideoAndVoiceCustomViewDelegate,JXVideoCallViewDelegate,JXMoreOrdersViewDelegate,JXMorePreSalesMallOrdersViewDelegate,JXAudioCallViewDelegate,YPNavigationBarConfigureStyle>//JXVideoCallViewdelegate,JXAudioCallViewDelegate

@property(nonatomic, strong) UIButton *changeCSBtn;
@property(nonatomic, strong) JXBadgeButton *msgBoxBtn;
//@property(nonatomic, strong) JXTipView *tipView;
//@property(nonatomic, strong) JXTipView *subTipView;
@property(nonatomic, strong) UIImageView *onlineImage;
@property(nonatomic, strong) JXCommandView *commandView;    /// 用于选择满意度评价及快捷提问
@property(nonatomic, strong) UILabel *showAgentForeSeeLabel;

//@property(nonatomic, assign) BOOL showTipView;
//@property(nonatomic, assign) BOOL showSubTipeView;
@property(nonatomic, assign) BOOL isRobot;         /// 判断当前是否为机器人服务状态
@property(nonatomic, assign) BOOL hasRobot;        /// 判断是否有机器人变量
@property(nonatomic, assign) BOOL hasEvaluated;    /// 是否已经评价过变量
@property(nonatomic, assign) BOOL hasAgentTips;   /// 是否已下发欢迎语

//@property(nonatomic, strong) JXWorkgroup *workgroup;
@property(nonatomic, strong) JXMessage *evaluationRequest;
@property(nonatomic, strong) JXMessage *resendMessage;
@property(nonatomic, strong) NSTimer *timer;    /// 用于定时发送预知消息
@property(nonatomic, strong) NSTimer *robotTimer;
//@property(nonatomic, strong) NSTimer *videoAndAudioTimer;
@property(nonatomic, strong) NSTimer *agentForeeTimer;
@property(nonatomic, copy) NSString *lastForeseeText;
@property(nonatomic, copy) NSString *serviceNickname;
@property(nonatomic, copy) dispatch_block_t submitReviewBlock;
@property(nonatomic, copy) NSString *agentJID;
@property(nonatomic, strong) NSArray *workgroupList;
@property(nonatomic, strong) NSDictionary *IMInfo;
@property(nonatomic, assign) BOOL hasExclusiveAgent;
@property(nonatomic, assign) BOOL isNomalChat;
@property(nonatomic, strong) JXMessage *satisfieldMessage;
@property(nonatomic, strong) JXMessage *unsatisfieldMessage;
@property(nonatomic, strong) JXAssociationView *robotAssociationView;
@property(nonatomic, strong) NSMutableArray *robotAssociationQuestions;
@property(nonatomic, strong) NSMutableArray *sensitiveWords;
@property(nonatomic, strong) NSArray *robotNotSatisfyReasons;

@property(nonatomic, strong) JXCoverView *coverView;
@property(nonatomic, assign) NSInteger secondsCountDown;

//是否是香港宽频
@property(nonatomic, assign) BOOL isHKBN;
@property(nonatomic, copy) NSString *pageTitle;
@property(nonatomic, copy) NSString *pageUrl;


@property(nonatomic, copy) NSString *channelLeaveMessage;

@property(nonatomic, strong) UIImage *currentAgentIcon;

@property(nonatomic, assign) BOOL isRestartSession;

@property(nonatomic, assign) BOOL isOtherDeviceLogin;





//音频通话属性
@property (nonatomic, strong) CallInfo *callinfo;
@property (nonatomic, strong) ApiConfig *sipConfig;
@property (nonatomic, strong) NSFileHandle *outFile;
@property (nonatomic, strong) RegInfo *regInfo;
@property (nonatomic, strong) NSString *preferAudioCodec;
@property (nonatomic, strong) NSString *preferVideoCodec;

@property(nonatomic, strong) JXVideoCallView *video; //视频通话视图
@property(nonatomic, strong) RTCEAGLVideoView *localVideoView; //本地视频视图


@property(nonatomic, strong) JXAudioCallView *audioCallView; //语音通话视图
@property(nonatomic, strong) JXSmallAudioCallView *smallAudioCallView; //小屏语音通话视图


@property(nonatomic, assign) BOOL isVideo;//是否视频通话
@property(nonatomic, assign) BOOL isTouchLeaveMessage;
@property(nonatomic, assign) BOOL isTouchCancelWait;
@property(nonatomic, assign) BOOL isVistorHundup;//是否访客挂机

@property(nonatomic, strong)UIAlertView *alertView;
@property(nonatomic, strong)VideoAndVoiceCustomView *vaAlertView;

//@property(nonatomic, strong) JXVideoCallView *video;

@property(nonatomic, assign) BOOL isVideoLaidian;


@property(nonatomic, assign) BOOL isChatTimeout;



@end

@implementation JXMcsChatViewController

- (instancetype)initWithWorkgroup:(JXWorkgroup *)workgroup agentJID:(NSString *)agentJID workgroups:(NSArray *)workgroups {
    self.workgroupList = workgroups;
    if (!workgroups) {
        _isNomalChat = YES;
    }
    JXConversation *conversation =
            [sClient.chatManager conversationForChatter:workgroup.serviceID andType:JXChatTypeCS];
    if (self = [super initWithConversation:conversation]) {
        self.hidesBottomBarWhenPushed = YES;
        self.workgroup = workgroup;
        _agentJID = agentJID;
        _hasExclusiveAgent = YES;
        // 根据开发者者配置决定是否显示语音按钮和表情按钮
        self.allowVoiceChat = [JXAppConfig sharedInstance].userSendAudioFlag;
        self.allowEmojiChat = [JXAppConfig sharedInstance].userEmoticonFlag;
        self.isHKBN = [JXAppConfig sharedInstance].thirdPartyFlag == 26 ? YES : NO;
        self.pageTitle = @"";
        self.pageUrl = @"";
        _isRobot = YES;
    }
    return self;
}

- (instancetype)initWithWorkgroup:(JXWorkgroup *)workgroup pageTitle:(NSString *)pageTitle andPageUrl:(NSString *)pageUrl {
    JXConversation *conversation =
    [sClient.chatManager conversationForChatter:workgroup.serviceID andType:JXChatTypeCS];
    if (self = [super initWithConversation:conversation]) {
        self.hidesBottomBarWhenPushed = YES;
        self.workgroup = workgroup;
        // 根据开发者者配置决定是否显示语音按钮和表情按钮
        self.allowVoiceChat = [JXAppConfig sharedInstance].userSendAudioFlag;
        self.allowEmojiChat = [JXAppConfig sharedInstance].userEmoticonFlag;
        self.isHKBN = [JXAppConfig sharedInstance].thirdPartyFlag == 26 ? YES : NO;
        self.pageUrl = pageUrl;
        self.pageTitle = pageTitle;
        self.title = workgroup.displayName;
        _isRobot = YES;
    }
    return self;
}

/*
 "imroutes": [
 {
 "alternative": {
 "agentJID": "cm5vdddja2vtoq#mcs_3dceddddec3e651160156f7478460824",
 "workgroupJID": "cm5vdddja2vtoq#xgs077_service"
 },
 "main": {
 "workgroupJID": "cm5vdddja2vtoq#xgs077_exclusive-workgroup"
 }
 },
 {
 "alternative": {
 "agentJID": "cm5vdddja2vtoq#mcs_ee9a0b354bfab5bebfc7f1d6fd7aac39",
 "workgroupJID": "cm5vdddja2vtoq#xgs077_xgs"
 },
 "main": {
 "agentJID": "cm5vdddja2vtoq#mcs_3dceddddec3e651160156f7478460824",
 "workgroupJID": "cm5vdddja2vtoq#xgs077_service"
 }
 },
 {
 "alternative": {
 "agentJID": "cm5vdddja2vtoq#mcs_e6fb9a9a27663ad73b6793a9095c7b81",
 "workgroupJID": "cm5vdddja2vtoq#xgs077_liujia"
 },
 "main": {
 "agentJID": "cm5vdddja2vtoq#mcs_ee9a0b354bfab5bebfc7f1d6fd7aac39",
 "workgroupJID": "cm5vdddja2vtoq#xgs077_xgs"
 }
 }
 ],
 "code": 200,
 "message": "get im route succcess",
 "timestamp": 1521451701800
 }*/

- (instancetype)initWithIMInfo:(NSDictionary *)IMInfo workgroups:(NSArray *)workgroups {
    NSArray *imroutes = IMInfo[@"imroutes"];
    self.IMInfo = IMInfo;
    self.workgroupList = workgroups;
    for (NSDictionary *workgroupDic in imroutes) {
        NSDictionary *main = workgroupDic[@"main"];
        NSDictionary *alternative = workgroupDic[@"alternative"];
        if ([main[@"workgroupJID"] containsString:@"exclusive"]) {
            NSString *workgroupJID = alternative[@"workgroupJID"];
            NSString *agentJID = alternative[@"agentJID"];
            NSRange range = [workgroupJID rangeOfString:@"_"];
            NSString *workGroupName = [workgroupJID substringFromIndex:(range.location + 1)];

            for (JXWorkgroup *workgroup in workgroups) {
                if ([workGroupName isEqualToString:workgroup.serviceID]) {
                    self.workgroup = workgroup;
                    _agentJID = agentJID;
                }
            }
        }
    }

    JXConversation *conversation =
    [sClient.chatManager conversationForChatter:self.workgroup.serviceID andType:JXChatTypeCS];
    if (self = [super initWithConversation:conversation]) {
        self.hidesBottomBarWhenPushed = YES;
        // 根据开发者者配置决定是否显示语音按钮和表情按钮
        self.allowVoiceChat = [JXAppConfig sharedInstance].userSendAudioFlag;
        self.allowEmojiChat = [JXAppConfig sharedInstance].userEmoticonFlag;
        _isRobot = YES;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupRightItem];
    [self setupLeftItem];
    self.title = self.workgroup.displayName;
    WEAKSELF;
    [self.navigationController setPopItemAction:^(UINavigationController *navC) {
        if (navC.topViewController == weakSelf) {
            return ;
        }
//        if ([JXMCSUserManager sharedInstance].originNavImage) {
//            [navC.navigationBar setBackgroundImage:[JXMCSUserManager sharedInstance].originNavImage
//                                     forBarMetrics:UIBarMetricsDefault];
//        }
//        [navC.navigationBar setBackgroundImage:JXChatImage(@"bg02") forBarMetrics:UIBarMetricsDefault];
//        [navC.navigationBar setTitleTextAttributes:[JXMCSUserManager sharedInstance].originNavAttributes];
    }];
    self.changeCSBtn.userInteractionEnabled = NO;
    self.delegate = self;
    
//    self.tableView.backgroundColor = JXColorWithRGB(240, 240, 240);
    self.tableView.backgroundColor = [UIColor clearColor];

    // 设置tableview下拉刷新
    [self setupTableViewRefreshHeader];
    
    [[JXMCSUserManager sharedInstance] addObserver:self
                                        forKeyPath:@"unreadMessageCount"
                                           options:NSKeyValueObservingOptionNew
                                           context:nil];
    
  
    [JXIMClient appkey];
    self.workgroup.servicerobotNickname = [[NSUserDefaults standardUserDefaults] objectForKey:@"robotnickname"];
    JXALogMsg(@"self.workgroup.servicerobotNickname=%@",self.workgroup.servicerobotNickname);

    
  
    
    // 加载数据并请求客服
    [self loadAndRequire];

    [self.view addSubview:self.robotAssociationView];
    [self.view bringSubviewToFront:self.robotAssociationView];

    self.robotAssociationQuestions = [NSMutableArray array];

    self.sensitiveWords = (NSMutableArray *)[[JXMCSUserManager sharedInstance] sensitiveWords];
//    if (!self.sensitiveWords.count) {
//        self.sensitiveWords = @[@"傻逼",@"滚蛋"];
//    }
    self.robotNotSatisfyReasons = [[JXMCSUserManager sharedInstance] robotNotSatisfyReasons];


//    [self sendRichmessageWithImageUrl:@"http://img.zcool.cn/community/0117e2571b8b246ac72538120dd8a4.jpg@1280w_1l_2o_100sh.jpg" title:@"风景图片" content:@"风景优美" url:@""];
    
    
    self.channelLeaveMessage = [JXMCSUserManager sharedInstance].channelLeaveMessage ? [JXMCSUserManager sharedInstance].channelLeaveMessage : JXUIString(@"no agent online tips");
    
    
    if (![JXMCSUserManager sharedInstance].isHaveQuickEntrance) {
        JXALogMsg(@"3333isHaveQuickEntrance=0");
    }
    
    //快捷入口
    if ([JXMCSUserManager sharedInstance].isHaveQuickEntrance) {
        JXALogMsg(@"快捷入口1");
        dispatch_async(dispatch_get_main_queue(), ^{
            CGRect frame = self.tableView.frame;
            frame.size.height -= (50+10-7-3);
            self.tableView.frame = frame;
            [self.tableView autoresizingMask];
            
            JXQuickEntranceView *quickEntranceView = [[JXQuickEntranceView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 50+10-7-3)];
            quickEntranceView.delegate = self;
            quickEntranceView.optionItems = [NSMutableArray arrayWithArray:[JXMCSUserManager sharedInstance].quickEntranceItems];
            [quickEntranceView loadContentView];
            [self.view addSubview:quickEntranceView];
            [self.view bringSubviewToFront:quickEntranceView];
            self.quickEntranceView = quickEntranceView;
            if ([JXMCSUserManager sharedInstance].config.goodsInfo) {
//                if (self.goodView) {
//                    CGRect frame = self.goodView.frame;
//                    frame.origin.y = frame.origin.y - self.quickEntranceView.frame.size.height;
//                    self.goodView.frame = frame;
//                    JXALogMsg(@"goodView.y2=%lf",self.goodView.frame.origin.y);
//                    [self.view bringSubviewToFront:self.goodView];
//                }
                
                if (self.goodView) {
                                   CGRect frame = self.goodView.frame;
               //                    frame.origin.y = frame.origin.y - self.quickEntranceView.frame.size.height;原代码
                                   
                                   frame.origin.y = self.quickEntranceView.frame.origin.y - frame.size.height - 14;//张超修改 （再次进入界面，最终y的赋值）
                                   self.goodView.frame = frame;
                                   JXALogMsg(@"goodView.y2=%lf",self.goodView.frame.origin.y);
                                   [self.view bringSubviewToFront:self.goodView];
                               }

            }
            return;
        });
    }
    
    
    if ([JXMCSUserManager sharedInstance].config.goodsInfo) {
        NSString *type;
        NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
      if (cachedType.length) {
          type = cachedType;
      } else {
          type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
      }
        if ([type isEqualToString:@"zhchangan"]) {
            id<JXGoodsInfoModel> model = [JXMCSUserManager sharedInstance].config.goodsInfo;
            JXALogMsg(@"JXSendGoodView");
            JXSendGoodView *goodView = [[JXSendGoodView alloc] initWithFrame:CGRectMake(20, self.tableView.bounds.size.height - 100 -64 -20 -self.quickEntranceView.frame.size.height -14, self.view.bounds.size.width - 40, 90)];
            JXALogMsg(@"goodView.y0=%lf",goodView.frame.origin.y);
            goodView.layer.cornerRadius = 8;
            goodView.layer.masksToBounds = YES;
            goodView.titleLabel.text = model.title;
            [goodView.imageView sd_setImageWithURL:[NSURL URLWithString:model.picture] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
            //        goodView.priceLabel.text = model.title;
            goodView.priceLabel.text = [NSString stringWithFormat:@"¥%@",model.price];
            goodView.delegate = self;
            [self.view addSubview:goodView];
            [self.view bringSubviewToFront:goodView];
            JXALogMsg(@"有商品");
            self.goodView = goodView;
        }

    }

   
//    self.restartView = [[JXRestartView alloc] initWithFrame:CGRectMake(0, self.view.bounds.size.height - 64 - 80 -40, self.view.bounds.size.width, 80+40)];
//    [self.view addSubview:self.restartView];
////    self.restartView.backgroundColor = [UIColor redColor];
//    self.restartView.delegate = self;
//    self.restartView.hidden = YES;
    
    
//    JXVideoCallView *video = [[JXVideoCallView alloc] initWithName:@""];
//    video.delegate = self;
//    video.backgroundColor = [UIColor yellowColor];
//    video.frame = self.view.bounds;
//    [self.view addSubview:video];
//    video.hidden = YES;
//    self.video = video;
    
    
    // 监听应用即将进入后台的通知 张超0423
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(appWillResignActive)
                                                     name:UIApplicationWillResignActiveNotification
                                                   object:nil];
    
    // 初始化位置管理器
    self.locationManager = [[CLLocationManager alloc] init];
    self.locationManager.delegate = self;
    
}
-(void)appWillResignActive {
    [self.messageToolbar resignFirstResponder]; //张超0423
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
//    [sClient.mcsManager getCurrentCountVoip];
    [self.messageToolbar resignFirstResponder]; //张超0422
    
    //0519
    if (self.workgroup.status == JXMCSUserStatusInService || self.workgroup.status == JXMCSUserStatusInRecall) {
        if ((SipRegStatus_Offline == [JXMCSUserManager sharedInstance].regStatus))  {
            JXALogMsg(@"页面出现的时候注册");
            [self initAccoutAndRegister];
                [self initVideoCallView];
        }
      
    }
   //####
    
    

    
    JXALogMsg(@"重新进入聊天页面");

    
//    if (@available(iOS 13.0, *)) {
//        UINavigationBarAppearance *navba =  [[UINavigationBarAppearance alloc ] init];
//        [navba setBackgroundImage:JXChatImage(@"bg01")];
//        navba.shadowColor = [UIColor clearColor];
//    self.navigationController.navigationBar.scrollEdgeAppearance = navba;
//        [self.navigationController.navigationBar setShadowImage:[UIImage new]];
//
//
//    } else {
//         //Fallback on earlier versions
//    }
    
//      //张超0422
//        UINavigationBar *navBar = self.navigationController.navigationBar;
//        // 基础设置
//        [navBar setBackgroundImage:JXChatImage(@"bg01") forBarMetrics:UIBarMetricsDefault];
//        navBar.shadowImage = [UIImage new];  // 移除底部阴影线
//        navBar.translucent = NO;            // 根据图片需要调整透明度
//        
//        // iOS 15+ 特殊处理
//        if (@available(iOS 15.0, *)) {
//            UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
//            [appearance configureWithOpaqueBackground];
//            [appearance setBackgroundImage:JXChatImage(@"bg01")];
//            appearance.shadowColor = [UIColor clearColor]; // 移除阴影
//            
//            navBar.standardAppearance = appearance;
//            navBar.scrollEdgeAppearance = appearance;
//        }
    
    [CallApi init];
    [CallApi setDelegate:self];
    
    
    
    if (_isOtherDeviceLogin) {
        // 在需要显示的地方   张超0419
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        UIView *blackView = [[UIView alloc] initWithFrame:window.bounds];
        blackView.backgroundColor = [UIColor blackColor];
        blackView.alpha = 0.5;
        [window addSubview:blackView];
        [window bringSubviewToFront:blackView];
        [JXMCSUserManager sharedInstance].dataSource = nil;
        
                    CustomAlertView *alert = [[CustomAlertView alloc] initWithSensitiveWord:@"您已在其他设备登录！" frame:CGRectMake(20,self.view.frame.origin.y, self.view.frame.size.width-20*2, 178)];
                    alert.delegate = self;
        alert.tag = 10001;
        alert.blackView = blackView;
                    alert.translatesAutoresizingMaskIntoConstraints = NO;
        [self.messageToolbar resignFirstResponder];
    
//                        [self.view addSubview:alert];
        [window addSubview:alert];
        [window bringSubviewToFront:alert];
                    
                    // 3. 添加约束：居中 + 固定大小
                        [NSLayoutConstraint activateConstraints:@[
                            // 水平居中
                            [alert.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
                            // 垂直居中
                            [alert.centerYAnchor constraintEqualToAnchor:window.centerYAnchor],
                            // 固定宽度
                            [alert.widthAnchor constraintEqualToConstant:self.view.frame.size.width-20*2],
                            // 固定高度
                            [alert.heightAnchor constraintEqualToConstant:178]
                        ]];
    }
    if (!self.isTouchImageOrVideo) {
        [self.tableView scrollToBottomWithAnimation:YES];
    }
    self.isTouchImageOrVideo = NO;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self hideHUD];
    [sJXHUD hideHUD];
    [[SLHudView sharedHUD] hideHUD];
    JXALogMsg(@"关闭转圈2");
    
    //0519
    if (self.workgroup.status == JXMCSUserStatusInService || self.workgroup.status == JXMCSUserStatusInRecall) {
        if (SipRegStatus_Connected == [JXMCSUserManager sharedInstance].regStatus) {
            JXALogMsg(@"页面取消注册");
            [CallApi unRegister];
        }
    }
   
    
    

   
}

- (void)dealloc {
    @try {
        if (SipRegStatus_Connected == [JXMCSUserManager sharedInstance].regStatus) {
            JXALogMsg(@"取消注册");
            [CallApi unRegister];
//            if (self.videoAndAudioTimer) {
//                // 销毁定时器
//                [self.videoAndAudioTimer invalidate];
//                self.videoAndAudioTimer = nil;
//            }
        }
        [[JXMCSUserManager sharedInstance] removeObserver:self forKeyPath:@"unreadMessageCount"];
    } @catch (NSException *exception) {
        JXALogMsg(@"%@", exception.reason);
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self]; //张超0424（键盘收回用到了通知，在这里注销）
    
    _isOtherDeviceLogin = NO;
}

//- (void)setupDefaultLeftButtonItem {
//    [super setupDefaultLeftButtonItem];
//    if (SipRegStatus_Connected == [JXMCSUserManager sharedInstance].regStatus) {
//        JXALogMsg(@"取消注册");
//        [CallApi unRegister];
//    }
//}

- (void)viewDidPop {
    [super viewDidPop];
    [sJXHUD hideHUD];
    [[SLHudView sharedHUD] hideHUD];
    JXALogMsg(@"关闭转圈3");
    [self hideHUD];
    if (_timer) {
        // 发送消息编辑结束消息
        [self sendForeseeMessage:nil];
        // 销毁定时器
        [self.timer invalidate];
        self.timer = nil;
    }
    if (_robotTimer) {
        // 发送消息编辑结束消息
        [self sendRobotAssociationQuestion:@""];
        // 销毁定时器
        [self.robotTimer invalidate];
        self.robotTimer = nil;
    }

    if (_agentForeeTimer) {
        // 坐席正在输入取消 并销毁定时器
        [self cancelForeeMessage];
    }

//    if (self.videoAndAudioTimer) {
//        // 销毁定时器
//        [self.videoAndAudioTimer invalidate];
//        self.videoAndAudioTimer = nil;
//    }
    
    if (self.isLeaveMessage) {
        self.isCloseLeaveMessage = YES;
        [self sendCloseLeaveMessage:nil];
        self.isLeaveMessage = NO;
        [sClient.mcsManager deleteCurrentWorkgroup];
        self.isCloseLeaveMessage = NO;
  
    }
    
    [self closeModalView];
    [self hideKeyBoard];
    
    if (self.goodView) {
        [self.goodView removeFromSuperview];
        self.goodView = nil;
    }
    
    if (self.quickEntranceView) {
        [self.quickEntranceView removeFromSuperview];
        self.quickEntranceView = nil;
    }
    
    if (self.workgroup.status == JXMCSUserStatusWaiting) {
        [self cancelWait];
    }
    
}

#pragma mark - UI 定义区

#pragma mark 设置navigationBar相关方法

// 返回标题栏title
- (NSAttributedString *)titleStringWith:(NSString *)title andImage:(UIImage *)image {
    if (!image) {
        return [[NSMutableAttributedString alloc] initWithString:title];
    }
    NSString *text = [NSString stringWithFormat:@"  %@", title];
    NSMutableAttributedString *ret = [[NSMutableAttributedString alloc] initWithString:text];

    NSTextAttachment *textAttachment = [[NSTextAttachment alloc] init];
    textAttachment.bounds = CGRectMake(0, 0, image.size.width, image.size.height);
    textAttachment.image = image;

    NSAttributedString *imageStr =
            [NSAttributedString attributedStringWithAttachment:textAttachment];
    [ret replaceCharactersInRange:NSMakeRange(0, 1) withAttributedString:imageStr];
    return ret;
}

/**
 *  设置标题栏
 *
 *  @param isInService 客服是否在线
 *  @param title  标题文本
 */
- (void)setupTitleViewWithOnlineStatus:(BOOL)isInService andTitle:(NSString *)title {
    if (isInService) {
        self.subTipView.hidden = YES;
        self.tipView.hidden = YES;
    }
    UILabel *label = (UILabel *)self.navigationItem.titleView;
    if (!label) {
        label = [[UILabel alloc] init];
        label.backgroundColor = [UIColor clearColor];
        label.font = [UIFont boldSystemFontOfSize:18];
        label.textColor = [UIColor hexColor:@"#202020"];
        label.textAlignment = NSTextAlignmentCenter;
        self.navigationItem.titleView = label;
    }
    if (!title) return;
    if (isInService) {
        label.attributedText = [self titleStringWith:title andImage:JXChatImage(@"online")];
    } else {
        label.attributedText = [self titleStringWith:title andImage:nil];
    }
    [label sizeToFit];
}

// 请求人工按钮
- (void)setupRightItem {
    // 转人工按钮
    _changeCSBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [_changeCSBtn addTarget:self
                      action:@selector(transferCustomerService)
            forControlEvents:UIControlEventTouchUpInside];
    [_changeCSBtn setImage:[JXMCSUserManager sharedInstance].config.requestCSItemImage
                  forState:UIControlStateNormal];
//    [_changeCSBtn setTitle:@"转人工" forState:UIControlStateNormal];
//            _changeCSBtn.titleLabel.font = [UIFont systemFontOfSize:15];
//    [_changeCSBtn setTitleColor:JXColorWithRGB(81, 81, 81) forState:UIControlStateNormal];

    // 消息箱按钮
    _msgBoxBtn = [JXBadgeButton buttonWithType:UIButtonTypeCustom];
    [_msgBoxBtn addTarget:self
                      action:@selector(openMsgBox)
            forControlEvents:UIControlEventTouchUpInside];
//    [_msgBoxBtn setImage:[JXMCSUserManager sharedInstance].config.msgBoxItemImage
//                forState:UIControlStateNormal];
    
//        [_msgBoxBtn setTitle:@"留言箱" forState:UIControlStateNormal];
//                _changeCSBtn.titleLabel.font = [UIFont systemFontOfSize:15];
//    [_msgBoxBtn setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    
    [_msgBoxBtn setImage:JXChatImage(@"leaveword") forState:UIControlStateNormal];
    _msgBoxBtn.badgeValue = [NSString
            stringWithFormat:@"%zd",  [[JXMCSUserManager sharedInstance] getTheunreadMessageCount]];
    
   
    
    _msgBoxBtn.jx_size = CGSizeMake(22, 22);
    _changeCSBtn.jx_size = _msgBoxBtn.jx_size;
//    _changeCSBtn.jx_size = CGSizeMake(50, 28);
    
   

    UIBarButtonItem *msgBoxItem = [[UIBarButtonItem alloc] initWithCustomView:_msgBoxBtn];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:_changeCSBtn];
    if ([JXMCSUserManager sharedInstance].config.showMsgBoxItem && ![JXMCSUserManager sharedInstance].isInputLeavemessage) {
        UIBarButtonItem *fixitem =
                        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace
                                                                      target:nil
                                                                      action:nil];
                fixitem.width = 12;
       [self.navigationItem setRightBarButtonItems:@[fixitem,msgBoxItem]];
    } else {
//        self.navigationItem.rightBarButtonItem = rightItem;
    }
}

- (void)setupLeftItem {
    // 坐席预知消息提示
    _showAgentForeSeeLabel = [[UILabel alloc] init];
    _showAgentForeSeeLabel.jx_size = CGSizeMake(20, 64);
    _showAgentForeSeeLabel.font = [UIFont systemFontOfSize:18];
//        _showAgentForeSeeLabel.textColor = [UIColor blueColor];
//        _showAgentForeSeeLabel.text = @"正在输入...";
    UIBarButtonItem *agentForeItem = [[UIBarButtonItem alloc] initWithCustomView:_showAgentForeSeeLabel];
    NSArray *leftItems = self.navigationItem.leftBarButtonItems;
    NSMutableArray *items = [NSMutableArray array];
    for (UIBarButtonItem *item in leftItems) {
        [items addObject:item];
    }
    [items addObject:agentForeItem];
    self.navigationItem.leftBarButtonItems = items;

}

/**
 设置右上角按钮样式
 */
- (void)setupChangeCSBtnWithInService:(BOOL)isInService andIsHidden:(BOOL)hidden {
    if (!_changeCSBtn) return;
    _changeCSBtn.hidden = hidden;

    if (isInService) {
        // 人工客服服务状态设置为退出聊天按钮
        [_changeCSBtn setImage:[JXMCSUserManager sharedInstance].config.terminalCSItemImage forState:UIControlStateNormal];
        _changeCSBtn.jx_size = CGSizeMake(28, 28);
        [_changeCSBtn addTarget:self
                          action:@selector(terminateSession)
                forControlEvents:UIControlEventTouchUpInside];
    } else {
        // 非人工客服状态设置请求人工客服服务按钮
        [_changeCSBtn addTarget:self
                          action:@selector(transferCustomerService)
                forControlEvents:UIControlEventTouchUpInside];
        [_changeCSBtn setImage:[JXMCSUserManager sharedInstance].config.requestCSItemImage forState:UIControlStateNormal];
//[_changeCSBtn setTitle:@"转人工" forState:UIControlStateNormal];
//        _changeCSBtn.titleLabel.font = [UIFont systemFontOfSize:15];
//        [_changeCSBtn setTitleColor:JXColorWithRGB(81, 81, 81) forState:UIControlStateNormal];
    }
}

#pragma mark toolBar相关方法
//设置ChatToolbar中moreView的类型
- (void)setupToolbarItemsWithStatus:(JXMCSUserStatus)status {
        self.messageToolbar.moreView = nil;
        [self.messageToolbar endEditing:YES];

        // 隐藏messageToolbar语音按钮和表情按钮
    //    self.messageToolbar.isHiddenRecordBtn = YES;
        self.messageToolbar.isHiddenEmojiBtn = YES;


        WEAKSELF;
        
        if (status == JXMCSUserStatusInService  || status == JXMCSUserStatusInRecall) {
            JXALogMsg(@"JXMCSUserStatusWaitingCDC");
            self.messageToolbar.isHiddenRecordBtn = ![JXAppConfig sharedInstance].userSendAudioFlag;
            self.messageToolbar.isHiddenEmojiBtn = NO;
            self.messageToolbar.hidden = self.isHKBN ? YES : NO;
            
          
            JXALogMsg(@"设置了其他");
            JXALogMsg(@"%zd",status);
            

            if ([JXAppConfig sharedInstance].userSendPictureFlag) {
                JXALogMsg(@"TIANJIA");
                // 添加相册item
                [self toolBarAddPhotoItemWithTitle:JXUIString(@"album")
                                            andImage:JXChatImage(@"more_image")];
                
                // 添加拍照item
                [self toolbarAddCameraItemWithTitle:JXUIString(@"photo")
                                             andImage:JXChatImage(@"more_photo")];
                }
           

           

            // 添加小视频item
            if ([JXAppConfig sharedInstance].userSendVideoFlag) {
                [self toolbarAddVideoItemWithTitle:JXUIString(@"video")
                andImage:JXChatImage(@"eye")];
            }

            NSString *type;
            NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
          if (cachedType.length) {
              type = cachedType;
          } else {
              type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
          }
            if ([type isEqualToString:@"zhchangan"]) {
                if ([JXMCSUserManager sharedInstance].userSendAudioFlag) {
                    [self toolbarAddAudioCallItemWithTitle:@"语音通话" andImage:JXChatImage(@"telephone")];
                }
                
                if ([JXMCSUserManager sharedInstance].userSendVideoFlag) {
                    [self toolbarAddVideoCallItemWithTitle:@"视频通话" andImage:JXChatImage(@"video")];
                }
            }
            
            //添加地图
            if ([JXAppConfig sharedInstance].userSendLocateFlag) {
            [self toolbarAddLocationItemWithTitle:@"发送位置" andImage:JXChatImage(@"MoreIcon_Location")];
            }
            
           
            //注册音频通话,音频或者视频其中有一个有权限就注册 app需要放开限制，只要进入人工就要注册和初始化，只有语音通话和视频通话按钮要权限控制 0513
//            if ([JXMCSUserManager sharedInstance].userSendAudioFlag || [JXMCSUserManager sharedInstance].userSendVideoFlag) {
//                [self initAccoutAndRegister];
//                if ([JXMCSUserManager sharedInstance].userSendVideoFlag) {
//                    [self initVideoCallView];
//                }
//            }
           
            if (self.workgroup.status == JXMCSUserStatusInService || self.workgroup.status == JXMCSUserStatusInRecall) {
                if ((SipRegStatus_Offline == [JXMCSUserManager sharedInstance].regStatus))  {
                    JXALogMsg(@"进入会话的时候注册");
                    [self initAccoutAndRegister];
                    [self initVideoCallView];
                }
            }
            if (![type isEqualToString:@"zhchangan"]) {
                // 添加快捷提问item，如果快捷提问数为空，则不显示改item
                if ([[JXMCSUserManager sharedInstance] commonQuestions].count) {
                    [self toolbarAddCustomItemWithTitle:JXUIString(@"common questions")
                                                 andImage:JXChatImage(@"more_question")
                                                andAction:^(NSInteger index) {
            //                                        [weakSelf showCommandView:NO];
                                                    [weakSelf showCommonQuestions];
                                                }];
                }
                JXALogMsg(@"JXMCSUserStatusWaitingCDC2");
                
                // 判断是否开启访客主动满意度
                if ([JXAppConfig sharedInstance].visitorSatisfyFlag) {
                    SHLog(@"JXMCSUserStatusWaitingCDC3");
                    [self toolbarAddCustomItemWithTitle:@"服务评价"
                                                 andImage:JXChatImage(@"more_comment")
                                                andAction:^(NSInteger index) {
//                                                    [weakSelf showCommandView:YES];
                        [weakSelf showEvaluationView];//20250424
                                                }];
                }
            } else {
                // 判断是否开启访客主动满意度
                if ([JXAppConfig sharedInstance].visitorSatisfyFlag) {
                    SHLog(@"JXMCSUserStatusWaitingCDC3");
                    [self toolbarAddCustomItemWithTitle:@"服务评价"
                                                 andImage:JXChatImage(@"more_comment")
                                                andAction:^(NSInteger index) {
        //                                            [weakSelf showCommandView:YES];
                        [weakSelf showEvaluationView];
                                                }];
                }
            }
          

        }
        //JXMCSUserStatusAgentOffline
            if ((status == JXMCSUserStatusAgentOffline || status == JXMCSUserStatusInRobot || status == JXMCSUserStatusNone ||JXMCSUserStatusWaiting) && (status != JXMCSUserStatusInService || status != JXMCSUserStatusInRecall)) {
  
                JXALogMsg(@"设置了留言");
                JXALogMsg(@"status=%zd",status);
                if (status == JXMCSUserStatusInService) {
                    SHLog(@"删除留言");
                   
                    [self toolbarDeleteCustomItemWithTitle:@"留言"
                                                 andImage:JXChatImage(@"message_lsg")
                                                andAction:^(NSInteger index) {
                                                    [weakSelf leaveMessageOnline];
                                                }];
                } else {
                    JXALogMsg(@"添加留言");
                    NSString *type;
                           NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
                         if (cachedType.length) {
                             type = cachedType;
                         } else {
                             type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
                         }
                    if ([type isEqualToString:@"zhchangan"]) {
                        [self toolbarAddCustomItemWithTitle:@"留言"
                                                   andImage:JXChatImage(@"message_lsg")
                                                  andAction:^(NSInteger index) {
                            [weakSelf leaveMessageOnline];
                        }];
                    }
                }
        }
}




//注册音视频
- (void)initAccoutAndRegister {
    NSString *type;
    NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
  if (cachedType.length) {
      type = cachedType;
  } else {
      type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
  }
    
    if (![type isEqualToString:@"zhchangan"]) {//不是智慧交互系统，不注册
        return;
    }    
    
    [CallApi init];
    [CallApi setDelegate:self];
    _callinfo = nil;
    _regInfo = nil;
    _sipConfig = [[ApiConfig alloc] init];
    //智慧交互uat环境
    NSString *uid = sClient.mcsManager.ccClientNumber;
    NSString *password = sClient.mcsManager.ccClientPWD;
    JXALogMsg(@"账号=%@ 密码=%@",uid,password);
//    NSString *host = @"183.66.200.217:9010";
    NSString *host = [JXAppConfig sharedInstance].sipServer;
    
    
    NSString *changanhost = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_HOST"];
    if ([type isEqualToString:@"zhchangan"]) {
        if ([changanhost containsString:@"uat"]) {//uat环境
//            host = @"183.66.200.217:9010";
            host = [JXAppConfig sharedInstance].sipServer;
        }else {//生产环境
//            host = @"183.66.200.89:9010";
            host = [JXAppConfig sharedInstance].sipServer;
        } } else {
            host = @"183.66.200.217:9010";
        }
    JXALogMsg(@"音视频注册地址=%@",host);
    
    //测试环境
//        NSString *uid = @"997323480920016";
//        NSString *password = @"15494uad";
//        NSString *host = @"14.23.86.58:9060";
    
    _sipConfig.userName = uid;
    _sipConfig.password = password;
    _sipConfig.displayName = uid;
    _sipConfig.authorizationUserName = uid;

    if ([host containsString:@":"]) {
        NSRange searchStringRange = [host rangeOfString:@":"];
        NSString *domain = [host substringToIndex:searchStringRange.location];
        NSString *port = [host substringFromIndex:searchStringRange.location + 1];
        _sipConfig.domain = domain;  //环境地址
        _sipConfig.proxyServer = domain; // 环境地址
        _sipConfig.port = [port intValue]; //
    } else {
        _sipConfig.domain = @"14.23.86.58";  // 环境地址
        _sipConfig.proxyServer = @"14.23.86.58"; // 环境地址
        _sipConfig.port = 9060; // zcg: TCP */
    }

    _sipConfig.orgName = [JXAppConfig sharedInstance].enterpriseId;
    _sipConfig.appName = self.workgroup.appName;
    _sipConfig.sessionId = [sClient.mcsManager sessionId];
    
    _sipConfig.turnServer = [JXAppConfig sharedInstance].turnServer;
    _sipConfig.turnUser = [JXAppConfig sharedInstance].turnUser;
    _sipConfig.turnPassword = [JXAppConfig sharedInstance].turnPassword;
    
    [CallApi setConfig:_sipConfig];
    NSMutableArray *codec = [[NSMutableArray alloc] init];
    _preferAudioCodec = PREFER_AUDIO_CODEC;
    [self setPreferAudioCodecArray:codec];
    [CallApi setPreferredAudioCodecs: codec];
    
    NSMutableArray *videoCodec = [[NSMutableArray alloc] init];
    _preferVideoCodec = PREFER_VIDEO_CODEC;
    [self setPreferVideoCodecArray:videoCodec];
    [CallApi setPreferredVideoCodecs: videoCodec];
    

//    if(!self.regInfo || SipRegStatus_Offline == _regInfo.regStatus || SipRegStatus_Failed == _regInfo.regStatus){
        JXALogMsg(@"开始注册音视频");
        [CallApi startRegister];
//    }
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

// 云下单
- (void)creatOrderOnline {
    [[JXMCSUserManager sharedInstance] createOrderOnlineForUI: self workgroup:self.workgroup];
}

#pragma mark tipView相关方法

///**
// *  显示tipView
// */
//- (void)setShowTipView:(BOOL)showTipView {
////    if (_showTipView == showTipView) {
////        return;
////    }
//    _showTipView = showTipView;
//    if (showTipView) {
//        [self.view addSubview:self.tipView];
//        [self.view bringSubviewToFront:self.tipView];
//    } else {
////        [self.tipView removeFromSuperview];
//        self.tipView = nil;
////        self.showSubTipeView = NO;
//    }
//     self.messageToolbar.hidden = self.isHKBN ? YES : NO;
//}

//- (void)setShowSubTipeView:(BOOL)showSubTipeView {
//    if (_showSubTipeView == showSubTipeView) {
//        return;
//    }
//    _showSubTipeView = showSubTipeView;
//    if (showSubTipeView) {
//        [self.view addSubview:self.subTipView];
//        [self.view bringSubviewToFront:self.subTipView];
//    } else {
//        JXALogMsg(@"subTipView移除");
//        self.subTipView.hidden = YES;
////        [self.subTipView removeFromSuperview];
////        self.subTipView = nil;
//    }
//    self.messageToolbar.hidden = self.isHKBN ? YES : NO;
//}

- (void)setIsRobot:(BOOL)isRobot {
    _isRobot = isRobot;
    [_changeCSBtn setHidden:!self.isRobot];
}

/**
 *  展示快捷提问或满意度评价view
 *
 *  @param isEval 是否为满意度评价
 */
- (void)showCommandView:(BOOL)isEval {
    [self.messageToolbar endEditing:YES];
    if (_commandView) [_commandView hideView];

    NSString *title;
    id model;
    if (isEval) {
        title = JXUIString(@"evaluation");
        model = [[JXMCSUserManager sharedInstance] evaluation];
    } else {
        title = JXUIString(@"quick questions");
        model = [[JXMCSUserManager sharedInstance] quickQuestions];
    }
    _commandView = [[JXCommandView alloc] initWithTtile:title delegate:self model:model frame:self.view.bounds];
    [self.messageToolbar resignFirstResponder];
    [_commandView showInView:self.view];
}

- (void)showCommonQuestions {

    if (!self.coverView.datasource.count) {
        [sJXHUD showMessage:@"没有常见问题" duration:1.5 inView:self.view];
        return;
    }
    [self.view addSubview:self.coverView];
    [self.view bringSubviewToFront:self.coverView];
}

- (void)showEvaluationView {
    [self.messageToolbar endEditing:YES];
    CGRect frame = self.view.bounds;
    
    NSArray *satisfyList;
//    = @[@"非常满意",@"满意",@"对其他不满意",@"对客服不满意"];
    NSArray *optionItems ;
//    = @[@"解决",@"未解决"];
    
    JXMcsEvaluation *evaluation = [[JXMCSUserManager sharedInstance] evaluation];
    satisfyList = evaluation.itemList;
    optionItems = evaluation.evaluationTagEntity;
//    if (!self.EvaluationView) {
        JXEvaluationView *EvaluationView = [[JXEvaluationView alloc] initWithSatisfyList:satisfyList optionItems:optionItems delegate:self frame:frame];
        EvaluationView.userInteractionEnabled = YES;
        EvaluationView.evaluation = evaluation;
    //设置行高
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
       paragraphStyle.lineSpacing = 4; // 设置行间距
    // 创建属性字符串
        NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:evaluation.title];
        [attributedText addAttribute:NSParagraphStyleAttributeName
                               value:paragraphStyle
                               range:NSMakeRange(0, attributedText.length)];
    [attributedText
     addAttribute:NSFontAttributeName
     value:[UIFont systemFontOfSize:15]
     range:NSMakeRange(0, [attributedText.string length])];
    UIColor *color = [UIColor hexColor:@"#7C7C7C"];
    [attributedText addAttribute:NSForegroundColorAttributeName
                                   value:color
                        range:NSMakeRange(0, [attributedText.string length])];
    
//        EvaluationView.satifyLabel.text = evaluation.title;
    EvaluationView.satifyLabel.attributedText = attributedText;
//        [self.view addSubview:EvaluationView];
        self.EvaluationView = EvaluationView;
//    }
//    [self.view bringSubviewToFront:self.EvaluationView ];
    
    
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    EvaluationView.frame = window.bounds;
    [window addSubview:EvaluationView];
    [window bringSubviewToFront:self.EvaluationView ];
    
    if (self.quickEntranceView) {
        self.quickEntranceView.hidden = YES;
    }
    
    
}

- (void)showRobotEvaluationViewWithDict:(NSDictionary *)dic {
    [self.messageToolbar endEditing:YES];
    CGRect frame = self.view.bounds;
    
    NSArray *satisfyList;
//    = @[@"非常满意",@"满意",@"对其他不满意",@"对客服不满意"];
    NSArray *optionItems = @[@"已解决",@"未解决"];
    
    NSArray *betterItems ;
    
    NSDictionary *value = dic[@"value"];
    NSString *guideText = value[@"guideText"];
    
    NSArray *starDetails = value[@"starDetails"];
    satisfyList = starDetails;
    
//    JXMcsEvaluation *evaluation = [[JXMCSUserManager sharedInstance] evaluation];
//    satisfyList = evaluation.itemList;
  
    
    
//    if (!self.EvaluationView) {
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        JXRobotEvaluationView *robotEvaluationView = [[JXRobotEvaluationView alloc] initWithSatisfyList:satisfyList optionItems:optionItems delegate:self frame:frame];
    robotEvaluationView.userInteractionEnabled = YES;
    robotEvaluationView.frame = window.bounds;
//        EvaluationView.evaluation = evaluation;
    
    robotEvaluationView.etitleLabel.text = guideText;
    robotEvaluationView.isFirstOpenRobotEV = YES;
 
    
    [window addSubview:robotEvaluationView];
    
//        [self.view addSubview:robotEvaluationView];
        self.robotEvaluationView = robotEvaluationView;
//    }
//    [self.view bringSubviewToFront:self.robotEvaluationView ];
    [window bringSubviewToFront:self.robotEvaluationView ];
//    if (self.quickEntranceView) {
//        self.quickEntranceView.hidden = YES;
//    }
    
    
}
#pragma mark - UI内容控制

// 设置下拉刷新
- (void)setupTableViewRefreshHeader {
    // 从服务端加载更多消息
    WEAKSELF;
    self.tableView.mj_header = [JXRefreshNormalHeader headerWithRefreshingBlock:^{
        if (weakSelf.isNoMoreMessages) {
            JXALogMsg(@"无历史消息了");
            [weakSelf.tableView.mj_header endRefreshing];
            return;
        }
        
        if (weakSelf.dataSource.count <=1) {
            JXALogMsg(@"就一条消息");
        }
//        JXMessage *firstMsg = weakSelf.dataSource.count > 1 ? weakSelf.dataSource[1] : nil;
        JXMessage * firstMsg;
        
        for (int i = 0; i <weakSelf.dataSource.count; i++) {
            NSObject *objc = weakSelf.dataSource[i];
            if ([objc isKindOfClass:[JXMessage class]]) {
                firstMsg = (JXMessage *)objc;
                break;
            }
        }
        if (firstMsg) {
            JXALogMsg(@"firstMsg=%@",firstMsg);
        }
        [weakSelf.tableView.mj_header endRefreshing];
        [sClient.mcsManager
                fetchChatLogForConversation:weakSelf.conversation
                                  withLimit:20
                                fromMessage:firstMsg
                               withWorkgroup:weakSelf.workgroup
                               withCallBack:^(NSArray *historyMessages, JXError *error) {
                                   dispatch_async(dispatch_get_main_queue(), ^{
                                       [weakSelf.tableView.mj_header endRefreshing];
                                       if (!historyMessages.count) {
//                                           weakSelf.isNoMoreMessages = YES;
                                           
                                           //没有数据就先隐藏排队，等没数据动画出现后隐藏再展示
                                           if ( weakSelf.showSubTipeView && weakSelf.subTipView.hidden == NO) {
                                               weakSelf.showSubTipeView = NO;
                                               weakSelf.subTipView.hidden = YES;
                                               weakSelf.noMoreHistoryHiddenTipView = YES;
                                           }
                                          
                                           
                                       }
                                       if (error) {
                                           JXALogMsg(@"%@", [error description]);
                                       } else {
                                           BOOL refresh = firstMsg ? NO : YES;
                                           [weakSelf insertHistoryMessages:historyMessages
                                                                   refresh:refresh];
                                       }
                                   });
                               }];
    }];
}

// 加载消息并请求服务
- (void)loadAndRequire {
    WEAKSELF;
//    [[SLHudView sharedHUD] hideHUD];
//    [sJXHUD showMessageWithActivityIndicatorView:JXUIString(@"loading") inView:self.view];
    if (sClient.mcsManager.activeService && sClient.mcsManager.activeService.isLoginGetLastActiveSession) {
        [[SLHudView sharedHUD] showHUD];
        JXALogMsg(@"转圈2");
//        [sClient.mcsManager transferCustomerServiceWithPageTitle:_pageTitle andPageUrl:_pageUrl];
        [weakSelf loadAndRequire1];
        sClient.mcsManager.activeService.isLoginGetLastActiveSession = NO;
        return;
    }
    
    if (sClient.mcsManager.activeService && (sClient.mcsManager.activeService.status == JXMCSUserStatusInService ||sClient.mcsManager.activeService.status == JXMCSUserStatusInRecall)) {
        [[SLHudView sharedHUD] showHUD];
        JXALogMsg(@"转圈3");
//        [weakSelf.tableView scrollToBottomWithAnimation:NO];
        // 4. 禁用动画确保直接跳转
             [CATransaction begin];
             [CATransaction setDisableActions:YES];
             [weakSelf.tableView scrollToBottomWithAnimation:NO];
             [CATransaction commit];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [sClient.mcsManager transferCustomerServiceWithPageTitle:_pageTitle andPageUrl:_pageUrl];
        });
        
    } else {
        [[SLHudView sharedHUD] showHUD];
        JXALogMsg(@"转圈4");
        
//        [weakSelf.tableView scrollToBottomWithAnimation:NO];
        // 4. 禁用动画确保直接跳转
             [CATransaction begin];
             [CATransaction setDisableActions:YES];
             [weakSelf.tableView scrollToBottomWithAnimation:NO];
             [CATransaction commit];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [sClient.mcsManager requestCustomerService:self.workgroup pageTitle:_pageTitle andPageUrl:_pageUrl];
        });
       
    }
    
//    [weakSelf.tableView scrollToBottomWithAnimation:YES];

}

    // 加载消息并请求服务
- (void)loadAndRequire1 {
        WEAKSELF;
        [sClient.mcsManager
         fetchChatLogForConversation:self.conversation
         withLimit:20
         fromMessage:nil
         withWorkgroup:weakSelf.workgroup
         withCallBack:^(NSArray *historyMessages, JXError *error) {
             dispatch_async(dispatch_get_main_queue(), ^{
                 [weakSelf hideHUD];
                 [sJXHUD hideHUD];
                 [[SLHudView sharedHUD] hideHUD];
                 JXALogMsg(@"关闭转圈4");
                 if (!historyMessages.count) {
                     weakSelf.isNoMoreMessages = YES;
                 }
                 if (error) {
                     JXALogMsg(@"%@", [error description]);
                 } else {
                     [weakSelf insertHistoryMessages:historyMessages
                                             refresh:YES];
                 }

                 dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                     [sClient.mcsManager transferCustomerServiceWithPageTitle:_pageTitle andPageUrl:_pageUrl];
                 });
                
             });
         }];
    }
    
// 插入本地提示消息
- (void)addTipsMessage:(NSString *)content {
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setTipsContent:content];
    [self addMessage:message];
}

// 插入本地系统消息
- (void)addTempMessage:(NSString *)content {
    JXMessage *message =
            [[JXMessage alloc] initWithSender:JXUIString(@"system name") andType:JXChatTypeCS];
    [message setTextContent:content];
    message.isNotCheckPhone = YES;
    message.extData[@"isSystem"] = @(1);
    [self addMessage:message];
}

// 请求人工客服
- (void)transferCustomerService {
    if (self.isRobot) {
        UIAlertView *alertView =
                [[UIAlertView alloc] initWithTitle:JXUIString(@"switch agent title")
                                           message:JXUIString(@"switch agent question")
                                          delegate:self
                                 cancelButtonTitle:JXUIString(@"cancel")
                                 otherButtonTitles:JXUIString(@"ok"), nil];
        alertView.tag = transAgentTypeTag;
        [alertView show];
    }
}

// 机器人回答答案点击转人工
- (void)robotRransferCustomerService:(JXMessage *)message {
    [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:nil withMessage:message];
}
// 关闭会话
- (void)terminateSession {
    if ([JXAppConfig sharedInstance].satisfyNotifyFlag) {
        UIAlertView *alertView =
                [[UIAlertView alloc] initWithTitle:JXUIString(@"end session title")
                                           message:nil
                                          delegate:self
                                 cancelButtonTitle:JXUIString(@"cancel")
                                 otherButtonTitles:JXUIString(@"ok"), nil];
        alertView.tag = endSessionTag;
        [alertView show];
    }
}

// 在线留言
- (void)leaveMessageOnline {
    [[JXMCSUserManager sharedInstance] leaveMessageOnlineForUI:self workgroup:self.workgroup];
    _isTouchLeaveMessage = YES;
    [sClient.mcsManager cancelWait];
}

- (void)cancelWait {
    _isTouchCancelWait = YES;
    [sClient.mcsManager cancelWait];
}

// 显示未读消息通知
- (void)showMsgBoxUnreadTip {
    if (![JXMCSUserManager sharedInstance].unreadMessageCount) {    // 未读消息为空不显示提示
        self.showTipView = NO;
        self.showSubTipeView = NO;
        return;
    } else if (self.showTipView) {    // 如果当前为显示请求客服排队状态不显示通知
        return;
    }

    JXTipView *tipView = self.tipView;
    tipView.contentString = JXUIString(@"unread message tips");

    NSDictionary *attDict = @{
        NSForegroundColorAttributeName : [UIColor grayColor],
        NSUnderlineStyleAttributeName : [NSNumber numberWithInteger:NSUnderlineStyleNone]
    };
    NSAttributedString *attStr =
            [[NSMutableAttributedString alloc] initWithString:JXUIString(@"check message")
                                                   attributes:attDict];

    [tipView addAttributedString:attStr withTarget:self andAction:@selector(openMsgBox)];
    tipView.identify = @"msgbox";
    tipView.showCloseBtn = YES;
}

// 重写父类发送文本消息方法
- (void)sendTextMessage:(NSString *)text {
    // 发送文字消息前发送取消输入消息
    if (self.workgroup.status == JXMCSUserStatusInService &&
        [JXAppConfig sharedInstance].prepareFlag) {
        [self sendForeseeMessage:nil];
    }
    if (self.isRobot) {
        [self sendRobotAssociationQuestion:@""];
    }

    [super sendTextMessage:text];
}

// 打开消息盒子
- (void)openMsgBox {
    JXMsgBoxViewController *msgBoxVC = [[JXMsgBoxViewController alloc] init];
    [self.navigationController pushViewController:msgBoxVC animated:YES];
    
    
//    JXItemDetailViewController *mallVC = [[JXItemDetailViewController alloc] init];
//    [self.navigationController pushViewController:mallVC animated:YES];
    
}

- (void)enterOtherIMWorkgroups {
    NSArray *imroutes = self.IMInfo[@"imroutes"];
    BOOL hasString = NO;
    for (NSDictionary *workgroupDic in imroutes) {
        NSDictionary *main = workgroupDic[@"main"];
        NSDictionary *alternative = workgroupDic[@"alternative"];
        if ([main[@"workgroupJID"] containsString:self.workgroup.serviceID]) {
            hasString = YES;
            NSString *workgroupJID = alternative[@"workgroupJID"];
            NSString *agentJID = alternative[@"agentJID"];
            NSRange range = [workgroupJID rangeOfString:@"_"];
            NSString *workGroupName = [workgroupJID substringFromIndex:(range.location + 1)];

            for (JXWorkgroup *workgroup in self.workgroupList) {
                if ([workGroupName isEqualToString:workgroup.serviceID]) {
                    self.workgroup = workgroup;
                    _agentJID = agentJID;
                    if (_agentJID) {
                        if (self.hasRobot) {
                            [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:self.agentJID withMessage:nil];
                        } else {
                           [sClient.mcsManager requestCustomerService:self.workgroup andAgentJID:self.agentJID];
                        }
                        hasString = NO;
                        return;
                    }else {
                        if (self.hasRobot) {
                        [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:nil withMessage:nil];
                        } else {
                        [sClient.mcsManager requestCustomerService:self.workgroup];
                        }
                        hasString = NO;
                        return;
                    }
                }
            }
        }
    }

    if (!hasString) {
        hasString = NO;
        UIAlertView *alertView =
        [[UIAlertView alloc] initWithTitle:nil
                                   message:self.channelLeaveMessage
                                  delegate:self
                         cancelButtonTitle:JXUIString(@"exit")
                         otherButtonTitles:JXUIString(@"leave message"), JXUIString(@"view leave message"),nil];
        alertView.tag = transRobotTag;
        [alertView show];
        return;
    }
}

- (void)enterexclusiveIMWorkgroup {
    BOOL hasString = NO;
    NSArray *imroutes = self.IMInfo[@"imroutes"];
    for (NSDictionary *workgroupDic in imroutes) {
        NSDictionary *main = workgroupDic[@"main"];
        NSDictionary *alternative = workgroupDic[@"alternative"];
        if ([main[@"workgroupJID"] containsString:@"exclusive"]) {
            hasString = YES;
            NSString *workgroupJID = alternative[@"workgroupJID"];
            NSString *agentJID = alternative[@"agentJID"];
            NSRange range = [workgroupJID rangeOfString:@"_"];
            NSString *workGroupName = [workgroupJID substringFromIndex:(range.location + 1)];

            for (JXWorkgroup *workgroup in self.workgroupList) {
                if ([workGroupName isEqualToString:workgroup.serviceID]) {
                    self.workgroup = workgroup;
                    _agentJID = agentJID;
                    if (_agentJID) {
//                        [sClient.mcsManager requestCustomerService:self.workgroup andAgentJID:self.agentJID];
                        [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:self.agentJID withMessage:nil];
                        hasString = NO;
                        _hasExclusiveAgent = NO;
                        return;
                    }else {
//                        [sClient.mcsManager requestCustomerService:self.workgroup];
                        [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:nil withMessage:nil];
                        hasString = NO;
                        _hasExclusiveAgent = NO;
                        return;
                    }
                }
            }
        }
    }
    if (!hasString) {
        hasString = NO;
        UIAlertView *alertView =
        [[UIAlertView alloc] initWithTitle:nil
                                   message:self.channelLeaveMessage
                                  delegate:self
                         cancelButtonTitle:JXUIString(@"exit")
                         otherButtonTitles:JXUIString(@"leave message"),JXUIString(@"view leave message"),JXUIString(@"switch to robot"), nil];
        alertView.tag = transRobotTag;
        [alertView show];
        return;
    }
}

#pragma mark - KVO

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary<NSKeyValueChangeKey, id> *)change
                       context:(void *)context {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSInteger count = [change[NSKeyValueChangeNewKey] integerValue];
        NSString *badgeVale = [NSString stringWithFormat:@"%zd", count];
        if (count >= 100) {
            badgeVale = @"99+";
        }
        self.msgBoxBtn.badgeValue = badgeVale;
        JXBadgeImageView *imageview = [JXMCSUserManager sharedInstance].leavemessageImageview;
        if (imageview) {
            imageview.badgeValue = badgeVale;
        }
    });
}

#pragma mark - JXChatViewControllerDelegate
// 发送失败按钮点击事件
- (void)statusButtonSelcted:(JXMessage *)message {
//    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:JXUIString(@"resend message title")
//                                                        message:nil
//                                                       delegate:self
//                                              cancelButtonTitle:JXUIString(@"no")
//                                              otherButtonTitles:JXUIString(@"yes"), nil];
//    alertView.tag = resendMessageTag;
//    self.resendMessage = message;
//    [alertView show];
    
    self.resendMessage = message;
    [self resendMessage:self.resendMessage];

}

- (void)unsatifieldBtnSelcted:(JXMessage *)message {
//    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"是否点不满意"
//                                                        message:nil
//                                                       delegate:self
//                                              cancelButtonTitle:JXUIString(@"no")
//                                              otherButtonTitles:JXUIString(@"yes"), nil];
//    alertView.tag = unsatisfiedTag;
     self.unsatisfieldMessage = message;
//    [alertView show];
    //点不满意
    [self touchUnsatisfieldWithMessage:self.unsatisfieldMessage];


}

- (void)satifieldBtnSelcted:(JXMessage *)message {
//    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"是否点满意"
//                                                        message:nil
//                                                       delegate:self
//                                              cancelButtonTitle:JXUIString(@"no")
//                                              otherButtonTitles:JXUIString(@"yes"), nil];
//    alertView.tag = satisfiedTag;
    self.satisfieldMessage = message;
//    [alertView show];
    //点满意
    
    [self touchSatisfieldWithMessage:self.satisfieldMessage];
}

- (void)editBtnSelcted:(JXMessage *)message {
    NSString *currentInputText = self.messageToolbar.inputTextView.text;
    if (currentInputText.length) {
        self.messageToolbar.inputTextView.text = [NSString stringWithFormat:@"%@%@",currentInputText,message.revokeTextMessage];
    } else {
        self.messageToolbar.inputTextView.text = message.revokeTextMessage;
    }
    [self.messageToolbar.inputTextView becomeFirstResponder];
   
}

- (CGFloat)chatViewController:(JXChatViewController *)sender
             heightForMessage:(JXMessage *)message
                    withWidth:(CGFloat)cellWidth {
    if (message.type == JXMessageTypeEvaluation) {
        return [JXEvalMessageCell cellHeightForMessage:message];
    }
    return 0;
}

- (UITableViewCell *)chatViewController:(JXChatViewController *)sender
                         cellForMessage:(JXMessage *)message {
    if (message.type == JXMessageTypeEvaluation) {
        static NSString *evalCellID = @"JXEvalMessageCell";
        JXEvalMessageCell *cell = [self.tableView dequeueReusableCellWithIdentifier:evalCellID];
        if (!cell) {
            cell = [[JXEvalMessageCell alloc] initWithStyle:UITableViewCellStyleDefault
                                            reuseIdentifier:evalCellID
                                                    message:message];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }

        // HACK: HARD CODE to fix localization issue
        [message setTextContent:JXUIString(@"evaluation message")];
        [message setCustomMessageType:JXMessageTypeEvaluation];
        cell.message = message;
        return cell;
    }
    return nil;
}

- (void)messageCellSelected:(JXMessage *)message {
    [super messageCellSelected:message];
    if (message.type == JXMessageTypeEvaluation) {
        if (self.isRobot) {
            return;
        }
        self.evaluationRequest = message;
//        [self showCommandView:YES];
        [self showEvaluationView];
    }
}
- (void)hotQuessionBtnSelctedChangeHeight:(CGFloat)height message:(JXMessage *)message {
//    message.JXMessageTypeHotQuessionHeight = height;

       NSString *heightStr = [NSString stringWithFormat:@"%f",height];
       [self.cellHeightDic setValue:heightStr forKey:message.messageId];
    
    //调整高
    JXALogMsg(@"调整高");
    [self.tableView reloadData];
}

- (void)guessYouAskShowGuessItems:(NSInteger)showGuessItems message:(JXMessage *)message {
    message.showGuessItems = showGuessItems;
    [self.tableView reloadData];
}

- (void)messagecellGuessYouAskSelectGuessItemWithWithDic:(NSDictionary *)dic {
    [self sendGuessActionWithDic:dic];
}
//图文消息
- (void)imageTextMessageChangeBtnSelctedChangeHeight:(CGFloat)height message:(JXMessage *)message {

    NSString *heightStr = [NSString stringWithFormat:@"%f",height];
    [self.cellHeightDic setValue:heightStr forKey:message.messageId];
 
 //调整高
 JXALogMsg(@"调整高");
 [self.tableView reloadData];
    
}

//物流消息
- (void)logisticsMessageChangeBtnSelctedChangeHeight:(CGFloat)height message:(JXMessage *)message {
    NSString *heightStr = [NSString stringWithFormat:@"%f",height];
    [self.cellHeightDic setValue:heightStr forKey:message.messageId];
 
 //调整高
 JXALogMsg(@"调整高");
 [self.tableView reloadData];
}

//复制物流快递单号
- (void)copyExpressNumWithMessage:(JXMessage *)message {
    [sJXHUD showMessage:@"已复制" duration:2 inView:self.view];
   
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    if ([message isKindOfClass:[JXMessage class]]) {
        NSString *text = [(JXMessage *)message number];
        [pasteboard setString:text];
    }
  
    
}

- (void)hotQuessionSelctedText:(NSString *)selectText {
    [self sendTextMessage:selectText];
}

//网点查询
- (void)branchSearchBtnSelcted {
    //跳转链接
    NSString *url = @"https://zhjhzxmcs-uat.changan.com.cn/prod/dist/index.html?&thirdJson=%7B%22to%22%3A%22LocateUrl%22%7D";
    JXWebViewController *netViewController = [[JXWebViewController alloc] init];
    netViewController.netString = url;
    netViewController.title = @"网点查询";
    [self.navigationController pushViewController:netViewController animated:YES];
    
}

//留言按钮点击
- (void)LeaveMessageBtnSelcted {
    [self leaveMessageOnline];
}

//咨询更多订单消息
- (void)consultMoreOrders:(JXMessage *)message {
    [self.messageToolbar resignFirstResponder];
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    NSArray *ordersList = message.afterSalesInfo;
    JXMoreOrdersView *moreOrderView = [[JXMoreOrdersView alloc] initWithOrdersList:ordersList delegate:self frame:window.bounds];
    moreOrderView.message = message;
    [window addSubview:moreOrderView];
    [window bringSubviewToFront:moreOrderView];
}

- (void)sendOrder:(NSDictionary *)order {
//    [self sendOrdermessageWithImageUrl:nil title:nil content:nil url:nil productId:nil];
    [self sendOrdermessageWithOrder:order];
}

- (void)consultMorePreSalesOrderOrders:(JXMessage *)message {
    [self.messageToolbar resignFirstResponder];
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    NSArray *ordersList = message.orderItems;
    JXMorePreSalesMallOrdersView *moreOrderView = [[JXMorePreSalesMallOrdersView alloc] initWithOrdersList:ordersList delegate:self frame:window.bounds];
    moreOrderView.message = message;
    [window addSubview:moreOrderView];
    [window bringSubviewToFront:moreOrderView];
}

- (void)sendPreSalesOrder:(NSDictionary *)order {
//    [self sendPreSalesMallOrdermessageWithImageUrl:nil title:nil content:nil url:nil productId:nil];
    [self sendPreSalesMallOrdermessageWithOrder:order];
}

- (void)turnAgentmessageCellSelectedMessage:(JXMessage *)message {
    if (message.aid && message.uid && message.question) {
        [self robotRransferCustomerService:message];
    } else {
        [self robotRransferCustomerService:nil];
    }
}

- (void)messageCellSatisfiedSelected {
    UIAlertView *alertView =
    [[UIAlertView alloc] initWithTitle:nil
                               message:@"是否点满意"
                              delegate:self
                     cancelButtonTitle:JXUIString(@"cancel")
                     otherButtonTitles:JXUIString(@"ok"), nil];
    alertView.tag = satisfiedTag;
    [alertView show];



}

- (void)messageCellUnsatisfiedSelected {
    UIAlertView *alertView =
    [[UIAlertView alloc] initWithTitle:nil
                               message:@"是否点不满意"
                              delegate:self
                     cancelButtonTitle:JXUIString(@"cancel")
                     otherButtonTitles:JXUIString(@"ok"), nil];
    alertView.tag = unsatisfiedTag;
    [alertView show];
    
}

-(void)hahah{
    JXALogMsg(@"erqewrq");
}
// 自定义消息头像，昵称 等
- (void)chatViewController:(JXChatViewController *)sender loadingMessage:(JXMessage *)message {
    [self.tableView.mj_header endRefreshing];
    if (message.type == JXMessageTypeTips) return;
    if (message.isSender) {
        message.avatarImage = JXChatImage(@"head_sender");
    } else {
        JXALogMsg(@"sender=%@",message.sender);
//        UIImage *avatarImage = [JXMCSUserManager sharedInstance].config.avatorImage;
//        message.avatarImage = avatarImage;
        //取缓存的坐席头像
        if (![message.sender isKindOfClass:[NSString class]]) {
            return;
        }
        if (![message.sender isEqualToString:self.workgroup.displayName]) {
            NSString *cacheAgentImageUrl = [[NSUserDefaults standardUserDefaults] objectForKey:message.from];
            if (cacheAgentImageUrl.length) {
//                NSData *data = [NSData dataWithContentsOfURL:[NSURL URLWithString:cacheAgentImageUrl]];
//                UIImage *iconImage = [UIImage imageWithData:data];
//                message.avatarImage =
//                iconImage ? iconImage : JXChatImage(@"head_receiver");
                message.avatarImage =
                                JXChatImage(@"head_receiver");
            } else {
                JXAppConfig *appConfig = [JXAppConfig sharedInstance];
//                message.avatarImage =
//                        appConfig.agentIconImage ? appConfig.agentIconImage : JXChatImage(@"head_receiver");
                message.avatarImage =
                                JXChatImage(@"head_receiver");
            }
        } else {
            JXAppConfig *appConfig = [JXAppConfig sharedInstance];
//            message.avatarImage =
//                    appConfig.agentIconImage ? appConfig.agentIconImage : JXChatImage(@"head_receiver");
            
            message.avatarImage =
                            JXChatImage(@"head_receiver");
        }
      
        
        if (message.isRobot) {
            message.nickname = self.workgroup.servicerobotNickname;
//            JXUIString(@"robot name");
            JXALogMsg(@"robotnickname=%@",self.workgroup.servicerobotNickname);
            message.avatarImage =
                    JXChatImage(@"head_robot");
        } else if (message.extData[@"isSystem"] || message.extData[@"type"]) {
            message.nickname = JXUIString(@"system name");
            message.avatarImage =
                    JXChatImage(@"head_robot");
            if (message.type == JXMessageTypeText &&
                [message.extData[@"type"] isEqualToString:@"ACFV"] &&
                [message.textToDisplay hasPrefix:@"您好，由于长时间"]) {
                // HACK: HARD CODE to fix localization issue
                [message setTextContent:JXUIString(@"system end session")];
            }
        }  else{
            //message.nickname = _workgroup.serviceNickname;
            message.nickname = message.sender;
            JXALogMsg(@"2222222=%@,%@",message.sender, message.textToDisplay);
//            message.avatarImage =
//                    JXChatImage(@"head_receiver");
            
        }
//        JXAppConfig *appConfig = [JXAppConfig sharedInstance];
//        message.avatarImage =
//                appConfig.agentIconImage ? appConfig.agentIconImage : JXChatImage(@"head_receiver");

    }
}

void SHLog(NSString *format, ...) {
    // 获取当前时间
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    NSString *currentTime = [dateFormatter stringFromDate:[NSDate date]];
    
    // 处理可变参数
    va_list args;
    va_start(args, format);
    NSString *logString = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);
    
    // 打印带有时间的日志
    JXALogMsg(@"%@ %@", currentTime, logString);
}

#pragma mark - JXMCSManagerDelegate - JXClientDelegate

// 服务状态改变
- (void)didServiceStatusUpdated:(JXWorkgroup *)workgroup {
    JXMCSUserStatus status = workgroup.status;
    dispatch_async(dispatch_get_main_queue(), ^{
        self.isChatTimeout = NO;
        [self hideHUD];
        [sJXHUD hideHUD];
        [[SLHudView sharedHUD] hideHUD];
        JXALogMsg(@"关闭转圈5");
        SHLog(@"didServiceStatusUpdated");
        [self setupChangeCSBtnWithInService:NO andIsHidden:NO];
        SHLog(@"didServiceStatusUpdated1");
        
        if (status == JXMCSUserStatusInService || status == JXMCSUserStatusInRecall ) {
            
        } else {
            [self setupToolbarItemsWithStatus:workgroup.status];
        }
       
        
        SHLog(@"didServiceStatusUpdated2");
        self.changeCSBtn.userInteractionEnabled = YES;
        self.isRobot = NO;
        self.hasEvaluated = NO;

        BOOL showTip = NO;
        BOOL hideToolbar = NO;

        switch (status) {
            case JXMCSUserStatusInRobot: {
                [JXMCSUserManager sharedInstance].isEndSession = NO;
                hideToolbar = NO;
                self.isRobot = YES;
//                self.hasRobot = YES;
                [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.serviceNickname];
//                if (_isRestartSession) {
//                    CGRect frame = self.tableView.frame;
//                    frame.size.height -= (50+10);
//                    self.tableView.frame = frame;
//                    [self.tableView autoresizingMask];
//                    [self.tableView scrollToBottomWithAnimation:YES];
//                    self.quickEntranceView = [[JXQuickEntranceView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 50+10)];
//                            self.quickEntranceView .backgroundColor = JXColorWithRGB(240, 240, 240);
//                            self.quickEntranceView .delegate = self;
//                    self.quickEntranceView .optionItems = [NSMutableArray arrayWithArray:[JXMCSUserManager sharedInstance].quickEntranceItems];
//                            [self.view addSubview: self.quickEntranceView ];
//                            [self.view bringSubviewToFront: self.quickEntranceView ];
//                    }
            } break;
            case JXMCSUserStatusAgentOffline: {
                hideToolbar = YES;
                [JXMCSUserManager sharedInstance].isEndSession = YES;
                [self setupChangeCSBtnWithInService:YES andIsHidden:NO];
                if ([JXMCSUserManager sharedInstance].isInService) {
                    [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.serviceNickname];
                } else {
                    [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.displayName];
                }
                [JXMCSUserManager sharedInstance].isInService = NO;
                return;
            } break;
            case JXMCSUserStatusWaiting: {
                hideToolbar = NO;
                [JXMCSUserManager sharedInstance].isEndSession = NO;
                if (self.isHKBN) {
                    hideToolbar = YES;
                }
                showTip = YES;
                [self->_changeCSBtn setHidden:YES];
                if (![JXMCSUserManager sharedInstance].isInService) {
                    [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.displayName];
                } else {
                    [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.serviceNickname];
                }
                [JXMCSUserManager sharedInstance].isInService = NO;
                return;
            } break;
            case JXMCSUserStatusInService: {
                [JXMCSUserManager sharedInstance].isEndSession = NO;
                showTip = NO;
                hideToolbar = NO;
                SHLog(@"已进入人工");
                [self setupTitleViewWithOnlineStatus:YES andTitle:workgroup.serviceNickname];
                [self setupChangeCSBtnWithInService:YES andIsHidden:NO];
                [self setupToolbarItemsWithStatus:workgroup.status];
                if (/*![JXMCSUserManager sharedInstance].isInService &&*/
                    ![self.serviceNickname isEqualToString:workgroup.serviceNickname]) {
                    self.serviceNickname = workgroup.serviceNickname;
                    self.hasAgentTips = NO;
                }
                SHLog(@"已进入人工1");
                if (!self.hasAgentTips) {
                    [self addTempMessage:[NSString stringWithFormat:JXUIString(@"agent ready tips"),
                                          workgroup.serviceNickname]];
                    self.hasAgentTips = YES;
                }
                if ([JXMCSUserManager sharedInstance].config.goodsInfo) {
//                    id<JXGoodsInfoModel> model = [JXMCSUserManager sharedInstance].config.goodsInfo;
//                    [self sendRichMessageWithImage:model.image
//                                             title:model.title
//                                            content:model.content
//                                                url:model.url];

//                    [JXMCSUserManager sharedInstance].config.goodsInfo = nil;
                }
                
                [JXMCSUserManager sharedInstance].isInService = YES;
                
//                CGRect frame = self.tableView.frame;
//                if (self.quickEntranceView) {
//                    frame.size.height += self.quickEntranceView.frame.size.height;
//                }
//                self.tableView.frame = frame;
//                [self.tableView autoresizingMask];
                
                if (self.quickEntranceView) {
                    CGRect frame = self.tableView.frame;
                    if (self.tableView) {
                        frame.size.height += self.quickEntranceView.frame.size.height;
                    }
                    self.tableView.frame = frame;
                    [self.tableView autoresizingMask];
                    
                    
                    [self.quickEntranceView removeFromSuperview];
                    self.quickEntranceView = nil;
                    
                    
                    if (self.goodView) {
                        CGRect goodViewFrame = self.goodView.frame;
                         goodViewFrame.origin.y += 54;//(修改436的bug，原来是60，现在变成54 zhangchao
                        self.goodView.frame = goodViewFrame;
                        [self.goodView autoresizingMask];
                        SHLog(@"goodView.y4=%lf",self.goodView.frame.origin.y);
                    }
                    
                  
                }
                [JXMCSUserManager sharedInstance].isHaveQuickEntrance = NO;
                if (self.restartView) {
                    [self.restartView removeFromSuperview];
                    self.restartView = nil;
                }
                
//                if (self.goodView) {
//                    CGRect goodViewFrame = self.goodView.frame;
//                     goodViewFrame.origin.y += 60;
//                    self.goodView.frame = goodViewFrame;
//                    [self.goodView autoresizingMask];
//                    JXALogMsg(@"goodView.y4=%lf",self.goodView.frame.origin.y);
//                }

            } break;
            case JXMCSUserStatusInRecall: {
                hideToolbar = NO;
                [JXMCSUserManager sharedInstance].isEndSession = NO;
                [self.messageToolbar setHidden:NO];
                if (self.restartView) {
                    [self.restartView removeFromSuperview];
                    self.restartView = nil;
                }
                
            } break;
            case JXMCSUserStatusEnd: {
                if (_isTouchCancelWait || _isTouchLeaveMessage) {
                    NSString *type;
                           NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
                         if (cachedType.length) {
                             type = cachedType;
                         } else {
                             type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
                         }
                    if ([type isEqualToString:@"zhchangan"]) {
                        _isTouchCancelWait = NO;
                        _isTouchLeaveMessage = NO;
                    }
                } else {
                    hideToolbar = YES;
                    [JXMCSUserManager sharedInstance].isEndSession = YES;
//                    CGRect frame = self.tableView.frame;
//                    frame.size.height += self.messageToolbar.frame.size.height;
//                    self.tableView.frame = frame;
//                    [self.tableView autoresizingMask];
    //                [self popSelf];
                }
                
            } break;
            default:
                break;
        }

        self.showTipView = showTip;
        self.showSubTipeView = showTip;
    
//        self.messageToolbar.hidden = hideToolbar;//20250406
        
        self.messageToolbar.hidden = NO;
        if ([JXMCSUserManager sharedInstance].isInService) {
            //服务进入人工隐藏排队
            self.showTipView = NO;
            self.showSubTipeView = NO;
        }
    });
   
}

// 服务结束
- (void)didServiceEnd:(JXWorkgroup *)workgroup withError:(JXError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.isChatTimeout = NO;
        JXErrorType type = error.errorCode;
        self.serviceNickname = workgroup.displayName;
        [JXMCSUserManager sharedInstance].isInService = NO;
        [self hideHUD];
        [sJXHUD hideHUD];
        [[SLHudView sharedHUD] hideHUD];
        JXALogMsg(@"关闭转圈6");
        switch (type) {
            case JXErrorTypeMcsInvalidAccess:
            case JXErrorTypeMcsSkillsIdNotExist: {
                [sJXHUD showMessage:[error getLocalDescription] duration:1.0];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
                               dispatch_get_main_queue(), ^{
                                   [self popSelf];
                               });

            } break;
            case JXErrorTypeMcsNotInService: {
                //判断是否可以通过输入框留言
                self.messageToolbar.isHiddenRecordBtn = YES;
                
                JXALogMsg(@"JXErrorTypeMcsNotInService");
                
                //输入框输入文字留言
                if ([JXMCSUserManager sharedInstance].isInputLeavemessage) {
                    [self addTempMessage:self.channelLeaveMessage];
                    self.isLeaveMessage = YES;
                    [self.tableView scrollToBottomWithAnimation:YES];
                    WEAKSELF;
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.000000001 * NSEC_PER_SEC)),
                                   dispatch_get_main_queue(), ^{
                        [weakSelf.messageToolbar.inputTextView becomeFirstResponder];
                                   });
                } else {
                    UIAlertView *alertView =
                    [[UIAlertView alloc] initWithTitle:nil
                                               message:self.channelLeaveMessage
                                              delegate:self
                                     cancelButtonTitle:JXUIString(@"exit")
                                     otherButtonTitles:JXUIString(@"leave message"),JXUIString(@"view leave message"), nil];
                    alertView.tag = transLeavemessageTag;
                    [alertView show];
                }
                
                
//                } else {
//                    if (self->_hasExclusiveAgent) {
//                        NSString *suborgId;//由外界传入
//                        NSString *channelNo; //由外界传入
//                        [sClient.mcsManager getIMRoutesWithSuborgId:suborgId channelNo:channelNo hasExclusive:YES];
//                    } else {
//                        //在这里智能路由一个个进
//                        [self enterOtherIMWorkgroups];
//                    }
//                }


            } break;
            case JXErrorTypeMcsNotInServiceWithRobot: {
                JXALogMsg(@"JXErrorTypeMcsNotInServiceWithRobot");
                if (self->_isNomalChat) {
                    UIAlertView *alertView =
                    [[UIAlertView alloc] initWithTitle:nil
                                               message:self.channelLeaveMessage
                                              delegate:self
                                     cancelButtonTitle:JXUIString(@"exit")
                                     otherButtonTitles:JXUIString(@"leave message"), JXUIString(@"view leave message"),nil];
                    alertView.tag = transRobotTag;
                    [alertView show];
                } else {
                    if (self->_hasExclusiveAgent) {
                        NSString *suborgId;//由外界传入
                        NSString *channelNo; //由外界传入
                        [sClient.mcsManager getIMRoutesWithSuborgId:suborgId channelNo:channelNo hasExclusive:YES];
                    } else {
                        //在这里智能路由一个个进
                        [self enterOtherIMWorkgroups];
                    }
                }

            } break;
            case JXErrorTypeMcsChatTimeout: {
                [JXMCSUserManager sharedInstance].dataSource = nil;
//                [self setupChangeCSBtnWithInService:NO andIsHidden:YES];
                if (_isRobot) {
                    [self addTempMessage:error.errorDescription];
                }
//                [self addTempMessage:JXUIString(@"system end session")];
//                [self.messageToolbar setHidden:YES];
//                [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.serviceNickname];
//                [self.view endEditing:YES];
//
//                self.restartView.hidden = NO;
                
                [self.messageToolbar setHidden:NO];
                [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.serviceNickname];
                [[JXAppConfig sharedInstance] setValue:nil forKey:@"agentHeadImg"];
                [self.view endEditing:YES];
                CGRect frame = self.tableView.frame;
                frame.size.height += self.messageToolbar.frame.size.height;
                if (self.quickEntranceView) {
                    frame.size.height += self.quickEntranceView.frame.size.height;
                }
                self.tableView.frame = frame;
                [self.tableView autoresizingMask];
                if (self.quickEntranceView) {
                    [self.quickEntranceView removeFromSuperview];
//                    self.quickEntranceView = nil;
                }
                
                
//                self.restartView.hidden = NO;
//                CGRect frame1 = self.tableView.frame;
//                frame1.size.height -= 80;//原来的
////                frame1.size.height -= self.restartView.frame.size.height;//张超
//                self.tableView.frame = frame1;
//                [self.tableView autoresizingMask];
                
                CGFloat safeAreaBottom = 0;
                if (@available(iOS 11.0, *)) {
                    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
                    if (window.safeAreaInsets.bottom > 0.0) {
                        safeAreaBottom = 34;
                        CGRect frame1 = self.tableView.frame;
                        frame1.size.height -= 58;//原来的
                        self.tableView.frame = frame1;
                        [self.tableView autoresizingMask];
                    } else {
                        // Fallback on earlier versions
                        CGRect frame1 = self.tableView.frame;
                        frame1.size.height -= 80;//原来的
                        self.tableView.frame = frame1;
                        [self.tableView autoresizingMask];
                    }
                } else {
                   
                }
                [self.tableView scrollToBottomWithAnimation:YES];
                //初始化restartView
                self.restartView = [[JXRestartView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 80+safeAreaBottom)];
                [self.view addSubview:self.restartView];
                [self.view bringSubviewToFront:self.restartView];
                [JXMCSUserManager sharedInstance].isEndSession = YES;
                self.restartView.delegate = self;
              
                if (self.EvaluationView) {
                    [self.view bringSubviewToFront:self.EvaluationView];;
                }
                if (self.robotEvaluationView) {
                    [self.view bringSubviewToFront:self.robotEvaluationView];;
                }
                if (self.goodView) {
                    [self.goodView removeFromSuperview];
                    self.goodView = nil;
                }
                
                [self.tableView scrollToBottomWithAnimation:YES];
                self.isChatTimeout = YES;
            } break;
            case JXErrorTypeMcsDestorySessionSuccess: {
                [JXMCSUserManager sharedInstance].dataSource = nil;
                [self.messageToolbar setHidden:NO];
                [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.serviceNickname];
                [[JXAppConfig sharedInstance] setValue:nil forKey:@"agentHeadImg"];
                [self.view endEditing:YES];
                CGRect frame = self.tableView.frame;
                frame.size.height += self.messageToolbar.frame.size.height;
                if (self.quickEntranceView) {
                    frame.size.height += self.quickEntranceView.frame.size.height;
                }
                self.tableView.frame = frame;
                [self.tableView autoresizingMask];
                if (self.quickEntranceView) {
                    [self.quickEntranceView removeFromSuperview];
//                    self.quickEntranceView = nil;
                }
                
//                self.restartView.hidden = NO;
//                CGRect frame1 = self.tableView.frame;
//                frame1.size.height -= 80;
//                self.tableView.frame = frame1;
//                [self.tableView autoresizingMask];
                
                //初始化restartView
                CGFloat safeAreaBottom = 0;
                if (@available(iOS 11.0, *)) {
                    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
                    if (window.safeAreaInsets.bottom > 0.0) {
                        safeAreaBottom = 34;
                        CGRect frame1 = self.tableView.frame;
                        frame1.size.height -= 58;//原来的
                        self.tableView.frame = frame1;
                        [self.tableView autoresizingMask];
                    } else {
                        // Fallback on earlier versions
                        CGRect frame1 = self.tableView.frame;
                        frame1.size.height -= 80;//原来的
                        self.tableView.frame = frame1;
                        [self.tableView autoresizingMask];
                    }
                } else {
                   
                }
                [self.tableView scrollToBottomWithAnimation:YES];
                self.restartView = [[JXRestartView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 80+safeAreaBottom)];
                [self.view addSubview:self.restartView];
                [self.view bringSubviewToFront:self.restartView];
                [JXMCSUserManager sharedInstance].isEndSession = YES;
                self.restartView.delegate = self;
                
                if (self.EvaluationView) {
                    [self.view bringSubviewToFront:self.EvaluationView];;
                }
                
                if (self.goodView) {
                    [self.goodView removeFromSuperview];
                    self.goodView = nil;
                }
                
                [self.tableView scrollToBottomWithAnimation:YES];
            } break;
            case JXErrorTypeMcsCancelWait: {
                [sJXHUD showMessage:JXUIString(@"cancel waiting") duration:1.0 inView:self.view];
                NSString *type;
                       NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
                     if (cachedType.length) {
                         type = cachedType;
                     } else {
                         type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
                     }
                if ([type isEqualToString:@"zhchangan"]) {
                    if (self.hasRobot) {
    //                    [sClient.mcsManager requestCustomerService:_workgroup pageTitle:_pageTitle andPageUrl:_pageUrl];
    //                    self.hasRobot = NO;
                    } else if (_isTouchLeaveMessage) {
                        [sClient.mcsManager requestCustomerService:self.workgroup pageTitle:_pageTitle andPageUrl:_pageUrl];
                    }else {
    //                    [self.navigationController popToRootViewControllerAnimated:YES];
                        [sClient.mcsManager requestCustomerService:self.workgroup pageTitle:_pageTitle andPageUrl:_pageUrl];
                    }
    //                if (self.quickEntranceView) {
    //                    [self.quickEntranceView removeFromSuperview];
    //                }
                } else {
                    if (self.hasRobot) {
    //                    [sClient.mcsManager requestCustomerService:_workgroup pageTitle:_pageTitle andPageUrl:_pageUrl];
    //                    self.hasRobot = NO;
                    } else if (_isTouchLeaveMessage) {
                        [JXMCSUserManager sharedInstance].dataSource = nil;
                        [self.messageToolbar setHidden:NO];
                        [self setupTitleViewWithOnlineStatus:NO andTitle:workgroup.serviceNickname];
                        [[JXAppConfig sharedInstance] setValue:nil forKey:@"agentHeadImg"];
                        [self.view endEditing:YES];
                        CGRect frame = self.tableView.frame;
                        frame.size.height += self.messageToolbar.frame.size.height;
                        if (self.quickEntranceView) {
                            frame.size.height += self.quickEntranceView.frame.size.height;
                        }
                        self.tableView.frame = frame;
                        [self.tableView autoresizingMask];
                        if (self.quickEntranceView) {
                            [self.quickEntranceView removeFromSuperview];
        //                    self.quickEntranceView = nil;
                        }
                        
        //                self.restartView.hidden = NO;
        //                CGRect frame1 = self.tableView.frame;
        //                frame1.size.height -= 80;
        //                self.tableView.frame = frame1;
        //                [self.tableView autoresizingMask];
                        
                        //初始化restartView
                        CGFloat safeAreaBottom = 0;
                        if (@available(iOS 11.0, *)) {
                            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
                            if (window.safeAreaInsets.bottom > 0.0) {
                                safeAreaBottom = 34;
                                CGRect frame1 = self.tableView.frame;
                                frame1.size.height -= 58;//原来的
                                self.tableView.frame = frame1;
                                [self.tableView autoresizingMask];
                            } else {
                                // Fallback on earlier versions
                                CGRect frame1 = self.tableView.frame;
                                frame1.size.height -= 80;//原来的
                                self.tableView.frame = frame1;
                                [self.tableView autoresizingMask];
                            }
                        } else {
                           
                        }
                        [self.tableView scrollToBottomWithAnimation:YES];
                        self.restartView = [[JXRestartView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 80+safeAreaBottom)];
                        [self.view addSubview:self.restartView];
                        [self.view bringSubviewToFront:self.restartView];
                        self.restartView.delegate = self;
                        [JXMCSUserManager sharedInstance].isEndSession = YES;
                        
                        if (self.EvaluationView) {
                            [self.view bringSubviewToFront:self.EvaluationView];;
                        }
                        
                        if (self.goodView) {
                            [self.goodView removeFromSuperview];
                            self.goodView = nil;
                        }
                        
                        [self.tableView scrollToBottomWithAnimation:YES];
                        
                    } else {
                        [self.navigationController popToRootViewControllerAnimated:YES];
                    }
                }
                
            } break;
            case JXErrorTypeMcsLeaveQueue: {
                [sJXHUD showMessage:JXUIString(@"agent busy") duration:1.0];
                if (self.hasRobot) {
                    [sClient.mcsManager requestCustomerService:self.workgroup pageTitle:_pageTitle andPageUrl:_pageUrl];
                    self.hasRobot = NO;
                } else {
                    self.messageToolbar.hidden = NO;
                }

            } break;
            case JXErrorTypeMcsAgentOffWork: {
                JXALogMsg(@"JXErrorTypeMcsAgentOffWork");
                JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
                [message setLeaveMessageContent:error.errorDescription];
                message.extData[@"isSystem"] = @(1);
                message.direction = JXMessageDirectionReceive;
                [self addMessage:message];
//                UIAlertView *alertView =
//                        [[UIAlertView alloc] initWithTitle:nil
//                                                   message:self.channelLeaveMessage
//                                                  delegate:self
//                                         cancelButtonTitle:JXUIString(@"exit")
//                                         otherButtonTitles:JXUIString(@"leave message"),JXUIString(@"view leave message"),nil];
//                alertView.tag = transRobotTag;
//                [alertView show];
                self.isRobot = YES;
            } break;
            case JXErrorTypeMcsRequestTimeout: {
                if (self.hasRobot) {
                    [sClient.mcsManager requestCustomerService:self.workgroup pageTitle:_pageTitle andPageUrl:_pageUrl];
                    self.hasRobot = NO;
                } else {
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
                                   dispatch_get_main_queue(), ^{
                                       [self popSelf];
                                   });
                }
            } break;
            case JXErrorTypeMcsJoinQueueForbidden : {
                UIAlertView *alertView =
                [[UIAlertView alloc] initWithTitle:nil
                                           message:JXUIString(@"join queue forbidden")
                                          delegate:self
                                 cancelButtonTitle:JXUIString(@"exit")
                                 otherButtonTitles:JXUIString(@"leave message"),JXUIString(@"view leave message"), nil];
                alertView.tag = transRobotTag;
                [alertView show];
                self.isRobot = YES;
            }
            default:
                break;
        }
//        CGRect frame = self.tableView.frame;
//        frame.size.height += self.messageToolbar.frame.size.height;
//        self.tableView.frame = frame;
//        [self.tableView autoresizingMask];
//        if (self.quickEntranceView) {
//            [self.quickEntranceView removeFromSuperview];
//        }
        //只要会话结束就取消注册，还有返回上一页也取消注册
        if (SipRegStatus_Connected == [JXMCSUserManager sharedInstance].regStatus) {
            JXALogMsg(@"取消注册");
            [CallApi unRegister];
//            if (self.videoAndAudioTimer) {
//                // 销毁定时器
//                [self.videoAndAudioTimer invalidate];
//                self.videoAndAudioTimer = nil;
//            }
        }
        //服务结束隐藏排队
        self.showTipView = NO;
        self.showSubTipeView = NO;
    });
    
   
      
    
}

// 等待队列的状态更新
- (void)didService:(JXWorkgroup *)workgroup positionChanged:(NSInteger)position queueMsgChanged:(NSString *)queueMsg{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self hideHUD];
        [sJXHUD hideHUD];
        [[SLHudView sharedHUD] hideHUD];
        JXALogMsg(@"关闭转圈7");
        if (position < 1) {
            return;
        }

//        if (!queueMsg.length) {
//            return;
//        }
        //3.7.3.1旧版本
        NSString *content = [JXUIString(@"waiting position tips") stringByAppendingFormat:@"%zd", position];
//        //3.7.6新版本
////        NSString *content = queueMsg;
//        if (self.isHKBN) {
//            content = JXUIString(@"waiting position tips HKBN");
//        }
//        NSString *subContent = JXUIString(@"abandon access tips");
//
//        NSMutableAttributedString *cancelString =
//                [[NSMutableAttributedString alloc] initWithString:JXUIString(@"cancel")];
//        NSMutableAttributedString *leaveString =
//                [[NSMutableAttributedString alloc] initWithString:JXUIString(@"leave message")];
        
        NSString *subContent = [NSString stringWithFormat:@"前方排队%zd人",position];
        NSMutableAttributedString *cancelString =
                [[NSMutableAttributedString alloc] initWithString:@"取消等待"];
        NSMutableAttributedString *leaveString =
                [[NSMutableAttributedString alloc] initWithString:@"在线留言"];

        [cancelString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor grayColor]
                             range:NSMakeRange(0, cancelString.length)];
        [leaveString addAttribute:NSForegroundColorAttributeName
                            value:[UIColor hexColor:@"#202020"]
                            range:NSMakeRange(0, leaveString.length)];
//        [cancelString addAttribute:NSUnderlineStyleAttributeName
//                             value:[NSNumber numberWithInteger:NSUnderlineStyleSingle]
//                             range:NSMakeRange(0, cancelString.length)];
//        [leaveString addAttribute:NSUnderlineStyleAttributeName
//                            value:[NSNumber numberWithInteger:NSUnderlineStyleSingle]
//                            range:NSMakeRange(0, leaveString.length)];

        JXTipView *tipView = self.tipView;
        tipView.identify = @"service";
        tipView.showCloseBtn = NO;
        tipView.contentString = content;
        self.subTipView.hidden = NO;
        self.subTipView.contentString = subContent;
//        if (self.showTipView == NO) {
            [self.subTipView addAttributedString:cancelString
                              withTarget:self
                               andAction:@selector(cancelWait)];
            
            if (![JXMCSUserManager sharedInstance].isInputLeavemessage) {
                [self.subTipView addAttributedString:leaveString
                                  withTarget:self
                                   andAction:@selector(leaveMessageOnline)];
            }
//        }
        self.showTipView = NO;
        self.showSubTipeView = YES;
        
       
    });
}

// 收到评价请求
- (void)didReceiveEvaluationRequest:(JXWorkgroup *)workgroup {
    
//    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
//    message.direction = JXMessageDirectionReceive;
//    // 判断是否显示邀请语
//    JXMcsEvaluation *evaluation = [JXMCSUserManager sharedInstance].evaluation;
//    NSString *judgeText = evaluation.satisfyInviteFlag ? evaluation.title : @"";
//
//    [message setTextContent:judgeText];
//    [message setCustomMessageType:JXMessageTypeEvaluation];
//    message.extData[@"isSystem"] = @(1);
//
//    [self addMessage:message];
    dispatch_async(dispatch_get_main_queue(), ^{
        
        NSString *type;
               NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
             if (cachedType.length) {
                 type = cachedType;
             } else {
                 type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
             }
        if ([type isEqualToString:@"zhchangan"]) {
            [self showEvaluationView];
        } else {
//            [self showCommandView:YES];//20250424 松辉
            [self showEvaluationView];
        }

        [[SLHudView sharedHUD] hideHUD];
        JXALogMsg(@"关闭转圈8");
       
    });

}

- (void)didGetExclusiveIMRoutesInfo:(NSDictionary *)info {
    [[SLHudView sharedHUD] hideHUD];
    JXALogMsg(@"关闭转圈9");
    self.IMInfo = info;
    [self enterexclusiveIMWorkgroup];
}

- (void)didUserReciveForeSeeMessage:(JXMessage *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[SLHudView sharedHUD] hideHUD];
        JXALogMsg(@"关闭转圈10");
        JXALogMsg(@"开始接收到访客的预知消息");
        NSString *text;
        if (message) {
            text = @"正在输入...";
        } else {
            text = @"";
        }
        self.showAgentForeSeeLabel.text = text;
        [self.showAgentForeSeeLabel sizeToFit];

        if (!message) {
            [self cancelForeeMessage];
        } else {
            self.secondsCountDown = 5;
            [self.agentForeeTimer fire];
        }

    });
}

- (void)didAutoTurnAgent {
//    NSString *systemTip = @"为了给您提供更好的服务体验，小爱立即给您转接高级客服处理。";
//    [self addTempMessage:systemTip];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[SLHudView sharedHUD] showHUD];
        JXALogMsg(@"转圈5");
    });
   
}

#pragma mark - JXMessageToolbarDelegate

// 输入框内值改变
- (void)inputTextViewDidValueChange:(JXMessageTextView *)inputTextView {
    if (self.isRobot) {
        if (inputTextView.text.length <= 0) {
            [self.robotTimer invalidate];
            self.robotTimer = nil;
            self.robotAssociationView.hidden = YES;
        } else {
            [self.robotTimer fire];
        }
    }

    if ([JXAppConfig sharedInstance].prepareFlag == 0) return;
    if (self.workgroup.status != JXMCSUserStatusInService) return;

    if (inputTextView.text.length <= 0) {
        [self.timer invalidate];
        self.timer = nil;
        [self sendForeseeMessage:nil];
    } else {
        [self.timer fire];
    }
}

#pragma mark - JXCommandViewDelegate

/**
 完成满意度评价回调
 */
- (void)didfinishedCommandWithScore:(int)score {
    WEAKSELF;
    dispatch_block_t block = ^{
//        [sJXHUD showMessageWithActivityIndicatorView:nil inView:weakSelf.view];
        [[SLHudView sharedHUD] showHUD];
        JXALogMsg(@"转圈6");
        [sClient.mcsManager
                evaluateService:weakSelf.workgroup
                       andScore:score
                    andCallback:^(JXError *error) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [sJXHUD hideHUD];
                            [self hideHUD];
                            [[SLHudView sharedHUD] hideHUD];
                            JXALogMsg(@"关闭转圈11");
                            if (error) return;
                            if ([JXMCSUserManager sharedInstance].evaluation.satisfyThanksFlag) {
                                [weakSelf addTempMessage:[JXMCSUserManager sharedInstance]
                                                                 .evaluation.thanksMsg];
                            }
                            [weakSelf.commandView hideView];
                            [weakSelf removeMessage:weakSelf.evaluationRequest];
                            weakSelf.hasEvaluated = YES;
                        });
                    }];
    };
    self.submitReviewBlock = block;
    self.submitReviewBlock();
//    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:JXUIString(@"evaluation")
//                                                        message:nil
//                                                       delegate:self
//                                              cancelButtonTitle:JXUIString(@"cancel")
//                                              otherButtonTitles:JXUIString(@"ok"), nil];
//    alertView.tag = submitReviewTag;
//    [alertView show];
}

- (void)didfinishedCommandWithSatisfyOptionId:(NSInteger)satisfyOptionId evaluateFeedback:(NSString *)evaluateFeedback serviceResultTagId:(NSString *)serviceResultTagId {
    WEAKSELF;
    dispatch_block_t block = ^{
//        [sJXHUD showMessageWithActivityIndicatorView:JXUIString(@"loading")];
        [[SLHudView sharedHUD] showHUD];
        JXALogMsg(@"转圈7");
        [sClient.mcsManager evaluateService:weakSelf.workgroup andScore:satisfyOptionId evaluateFeedback:evaluateFeedback serviceResultTagId:serviceResultTagId andCallback:^(JXError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [sJXHUD hideHUD];
                [self hideHUD];
                [[SLHudView sharedHUD] hideHUD];
                JXALogMsg(@"关闭转圈12");
                if (error) return;
                if ([JXMCSUserManager sharedInstance].evaluation.satisfyThanksFlag) {
                    [weakSelf addTempMessage:[JXMCSUserManager sharedInstance]
                                                     .evaluation.thanksMsg];
                }
                [weakSelf.commandView hideView];
                [weakSelf removeMessage:weakSelf.evaluationRequest];
                weakSelf.hasEvaluated = YES;
            });
        }];
    };
    
    self.submitReviewBlock = block;
    self.submitReviewBlock();
//    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"是否提交满意度评价"
//                                                        message:nil
//                                                       delegate:self
//                                              cancelButtonTitle:JXUIString(@"cancel")
//                                              otherButtonTitles:JXUIString(@"ok"), nil];
//    alertView.tag = submitReviewTag;
//    [alertView show];
}

- (void)didRobotfinishedCommandWithSolve:(int)solve
                                 comment:(int)comment
                           commentDetail:(NSString *)commentDetail
                                  reason:(NSString *)reason {
    WEAKSELF;

//        [sJXHUD showMessageWithActivityIndicatorView:JXUIString(@"loading")];
        [[SLHudView sharedHUD] showHUD];
        JXALogMsg(@"转圈5554");
    if (self.isChatTimeout) {
        [sJXHUD hideHUD];
        [self hideHUD];
        [[SLHudView sharedHUD] hideHUD];
        [sJXHUD showMessage:@"评价失败,已超过评价有效期" duration:2 inView:weakSelf.view];
        [self.quickEntranceView removeFromSuperview];
        self.quickEntranceView = nil;
        return;
    }
    
        [sClient.mcsManager robotEvaluateSolve:solve comment:comment commentDetail:commentDetail reason:reason andCallback:^(id responseObject, JXError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
               
                
                [sJXHUD hideHUD];
                [self hideHUD];
                [[SLHudView sharedHUD] hideHUD];
                JXALogMsg(@"关闭转圈124334");
                NSDictionary *resDict = (NSDictionary *)responseObject;
                NSInteger code = [[resDict valueForKey:@"code"] integerValue];
                if (code == 200) {
                    [sJXHUD showMessage:@"感谢您的评价" duration:2 inView:weakSelf.view];
                } else if (code == 500) {
                    [sJXHUD showMessage:@"提交评价失败" duration:2 inView:weakSelf.view];
                    return;
                }
              
                [self.quickEntranceView removeFromSuperview];
                self.quickEntranceView = nil;
                //将机器人评价按钮从快捷入口删除
                self.quickEntranceView = [[JXQuickEntranceView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 50+10-7-3)];
                self.quickEntranceView .backgroundColor = JXColorWithRGB(240, 240, 240);
                
                self.quickEntranceView .delegate = self;
                JXMCSUserManager* manager = [[JXMCSUserManager sharedInstance] init];
                
                NSMutableArray *array = [NSMutableArray arrayWithArray:manager.quickEntranceItems];
                for (NSDictionary *dic in manager.quickEntranceItems) {
                    if ([dic[@"type"] isEqualToString:@"appraise"]) {
                        [array removeObject:dic];
                    }
                }
                manager.quickEntranceItems = [NSArray arrayWithArray:array];
                
                NSArray* quickEntranceItems = manager.quickEntranceItems;
                self.quickEntranceView .optionItems = [NSMutableArray arrayWithArray:quickEntranceItems];
                [self.quickEntranceView loadContentView];
                [self.view addSubview: self.quickEntranceView ];
                [self.view bringSubviewToFront: self.quickEntranceView ];
            });
        }];
    
    

    
}

- (void)didSelectedQuestion:(NSString *)question {
    self.messageToolbar.inputTextView.text = question;
    [self.messageToolbar.inputTextView becomeFirstResponder];
    [_commandView hideView];
}

#pragma mark - UIAlertViewDelegate

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (alertView.tag == transAgentTypeTag) {
        if (buttonIndex == 1) {
            self.showTipView = NO;
            self.showSubTipeView = NO;
            //            if (_agentJID) {
            //           [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:_agentJID];
            //            } else {
            [sClient.mcsManager transferCustomerServiceWithPageTitle:_pageTitle andPageUrl:_pageUrl];
            //            }
        }
    } else if (alertView.tag == resendMessageTag) {
        if (buttonIndex == 1) {
            [self resendMessage:self.resendMessage];
        }
    } else if (alertView.tag == transRobotTag) {
        if (buttonIndex == 0) {
            [self popSelf];
            [sClient.mcsManager deleteCurrentWorkgroup];
        } else if (buttonIndex == 1) {
            //            [self leaveMessageOnline];
            //            if (!self.hasRobot) {
            //                [self.navigationController popToRootViewControllerAnimated:NO];
            //            }
            //输入框输入文字留言
            if ([JXMCSUserManager sharedInstance].isInputLeavemessage) {
                self.isLeaveMessage = YES;
                [self.messageToolbar.inputTextView becomeFirstResponder];
            } else {
                [self leaveMessageOnline];
                if (!self.hasRobot) {
                    [self.navigationController popToRootViewControllerAnimated:NO];
                }
            }
        } else if (buttonIndex == 2) {
            //打开留言
            [self openMsgBox];
        }
    }else if (alertView.tag == transLeavemessageTag) {
        if (buttonIndex == 0) {
            [self popSelf];
            [sClient.mcsManager deleteCurrentWorkgroup];
        } else if (buttonIndex == 1) {
            //输入框输入文字留言
            if ([JXMCSUserManager sharedInstance].isInputLeavemessage) {
                self.isLeaveMessage = YES;
                [self.messageToolbar.inputTextView becomeFirstResponder];
            } else {
                [self leaveMessageOnline];
//                if (!self.hasRobot) {
//                    [self.navigationController popToRootViewControllerAnimated:NO];
//                }
            }
            
        } else if (buttonIndex == 2) {
            //打开留言
            [self openMsgBox];
        }
    } else if (alertView.tag == submitReviewTag) {
        if (buttonIndex == 1) {
            self.submitReviewBlock();
        }
    } else if (alertView.tag == endSessionTag) {
        if (buttonIndex == 1) {
            [sClient.mcsManager leaveService];
        }
    } else if (alertView.tag == satisfiedTag) {
        if (buttonIndex == 1) {
            //点满意
            //            [self touchSatisfieldWithMessage:self.satisfieldMessage];
        }
    } else if (alertView.tag == unsatisfiedTag) {
        if (buttonIndex == 1) {
            //点不满意
            //            [self touchUnsatisfieldWithMessage:self.unsatisfieldMessage];
        }
    } else if (alertView.tag == unsatisfiedReasonTag) {
        NSString *reason = [alertView buttonTitleAtIndex:buttonIndex];
        [self sendUnsatisfieldWithMessage:self.unsatisfieldMessage reason:reason];
    } else if (alertView.tag == traJXALogMsginoutTypeTag) {
        if (buttonIndex == 0) {
            [self.navigationController popViewControllerAnimated:YES];
        }
    } else if (alertView.tag == laidianTypeTag) {
//        if (buttonIndex == 1) {
//            //接通
//            if (self.isVideo) {
//                //视频通话接通
//
//                //加到windows
//                [self jietongPhoneCall];
//                self.video.hidden = NO;
//                self.localVideoView.hidden = NO;
//                UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//                [window bringSubviewToFront:self.video];
//                [window bringSubviewToFront:self.localVideoView];
//                [self.video reset];
//                
//                
//            } else {
//                //语音通话接通
//                [self jietongPhoneCall];
//                [self openAudioCallView];
//               
//            }
//        } else {
//            //挂断
//            _isVistorHundup = YES;
//            [CallApi terminateCall];
//        }
    }

}

- (void)openAudioCallView {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        JXAudioCallView *audioCallView = [[JXAudioCallView alloc] initWithIncoming:@"" andType:SLCallTypeAudio];
        audioCallView.delegate = self;
        audioCallView.agentNickName = self.workgroup.serviceNickname;
        audioCallView.frame = window.bounds;
        [window addSubview:audioCallView];
        [window bringSubviewToFront:audioCallView];
        self.audioCallView = audioCallView;
        
        JXSmallAudioCallView *smallAudioCallView = [[JXSmallAudioCallView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - 80, 100, 80, 60)];
        [window addSubview:smallAudioCallView];
        self.smallAudioCallView = smallAudioCallView;
        self.smallAudioCallView.hidden = YES;
        self.smallAudioCallView.userInteractionEnabled = YES;
        self.smallAudioCallView.layer.cornerRadius = 8;
        self.smallAudioCallView.clipsToBounds = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openBigAudioCallView)];
        [self.smallAudioCallView addGestureRecognizer:tap];
        
        UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handPanGestureRecognizer:)];
        panGesture.delegate = self;
        [self.smallAudioCallView addGestureRecognizer:panGesture];
        
    });
    
}

- (void)initVideoCallView {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        JXVideoCallView *videoCallView = [[JXVideoCallView alloc] initWithName:@""];
        videoCallView.delegate = self;
        videoCallView.frame = window.bounds;
        [window addSubview:videoCallView];
        videoCallView.hidden= YES;
        self.video = videoCallView;
        self.localVideoView = videoCallView.localVideoView;
        self.localVideoView.hidden = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openBigVideoCallView)];
        [self.localVideoView addGestureRecognizer:tap];
        
        UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(videoHandPanGestureRecognizer:)];
        panGesture.delegate = self;
        [self.localVideoView addGestureRecognizer:panGesture];
    });
    
}



- (void)handPanGestureRecognizer:(UIPanGestureRecognizer *)gestureRecognizer {
    //20250430 打开小屏
    CGPoint translation = [(UIPanGestureRecognizer *)gestureRecognizer translationInView:gestureRecognizer.view];
    self.smallAudioCallView.center = CGPointMake(self.smallAudioCallView.center.x + translation.x, self.smallAudioCallView.center.y + translation.y);
    
    [gestureRecognizer setTranslation:CGPointZero inView:gestureRecognizer.view];
}

- (void)videoHandPanGestureRecognizer:(UIPanGestureRecognizer *)gestureRecognizer {
    CGPoint translation = [(UIPanGestureRecognizer *)gestureRecognizer translationInView:gestureRecognizer.view];
    self.localVideoView.center = CGPointMake(self.localVideoView.center.x + translation.x, self.localVideoView.center.y + translation.y);
    
    [gestureRecognizer setTranslation:CGPointZero inView:gestureRecognizer.view];
}

- (void)jietongPhoneCall {
    if (self.isVideo) {
        [self startVideoCallWithIsMakeCall:NO];
//        [CallApi acceptVideoCall];
    } else {
        [self startVoiceCallWithIsMakeCall:NO];
//        [CallApi acceptCall];
    }
}

#pragma mark -语音通话
- (void)startVoiceCallWithIsMakeCall:(BOOL)isMakeCall {
    // 检查麦克风权限状态
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];
    switch (status) {
        case AVAuthorizationStatusAuthorized:
            // 权限已授予，开始语音通话
            if (isMakeCall) {
                [self initiateMakeVoiceCall];
            } else {
                [self initiateAcceptVoiceCall];
            }
            
            break;
        case AVAuthorizationStatusDenied:
        case AVAuthorizationStatusRestricted:
            // 权限被拒绝或受限，提示用户去设置中开启权限
            [self showPermissionAlert];
            break;
        case AVAuthorizationStatusNotDetermined:
            // 权限未确定，请求权限
            [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL granted) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (granted) {
                        // 用户允许权限，开始语音通话
                        if (isMakeCall) {
                            [self initiateMakeVoiceCall];
                        } else {
                            [self initiateAcceptVoiceCall];
                        }
                    } else {
                        // 用户拒绝权限，提示用户去设置中开启权限
                        [self showPermissionAlert];
                    }
                });
            }];
            break;
//        default:
//            break;
    }
}

- (void)initiateAcceptVoiceCall {
    // 这里添加实际的语音通话初始化逻辑，例如调用 IM SDK 开启语音通话的方法
    JXALogMsg(@"开始接通语音通话");
    // 获取全局默认优先级队列（并发队列）
//        dispatch_queue_t globalQueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
//    dispatch_async(globalQueue, ^{
        [CallApi acceptCall];
//    });
   
}

- (void)initiateMakeVoiceCall {
    // 这里添加实际的语音通话初始化逻辑，例如调用 IM SDK 开启语音通话的方法
    JXALogMsg(@"开始拨打语音通话");
    [self makeVoiceCall];
}

- (void)showPermissionAlert {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"权限提示"
                                                                             message:@"应用需要访问您的麦克风以进行语音通话，请在设置中开启麦克风权限。"
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction =
    [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [CallApi terminateCall];
    }];
    
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"去设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
            [CallApi terminateCall];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

#pragma mark -视频通话
- (void)startVideoCallWithIsMakeCall:(BOOL)isMakeCall {
    // 检查相机权限
    AVAuthorizationStatus cameraStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    // 检查麦克风权限
    AVAuthorizationStatus microphoneStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];

    if (cameraStatus == AVAuthorizationStatusAuthorized && microphoneStatus == AVAuthorizationStatusAuthorized) {
        // 相机和麦克风权限都已授权，开始视频通话
        if (isMakeCall) {
            [self initiateMakeVideoCall];
        } else {
            [self initiateAcceptVideoCall];
        }
        
    } else {
        NSMutableArray<NSString *> *missingPermissions = [NSMutableArray array];
        if (cameraStatus != AVAuthorizationStatusAuthorized) {
            [missingPermissions addObject:@"相机"];
        }
        if (microphoneStatus != AVAuthorizationStatusAuthorized) {
            [missingPermissions addObject:@"麦克风"];
        }

        NSString *permissionMessage = [NSString stringWithFormat:@"应用需要访问您的%@权限来进行视频通话，请授予权限。", [missingPermissions componentsJoinedByString:@"和"]];

        if (cameraStatus == AVAuthorizationStatusNotDetermined || microphoneStatus == AVAuthorizationStatusNotDetermined) {
            // 有未确定的权限，请求权限
            [self requestPermissionsWithMessage:permissionMessage WithIsMakeCall:isMakeCall];
        } else {
            // 权限被拒绝，提示用户去设置中开启权限
            [self showPermissionAlertWithMessage:permissionMessage];
        }
    }
}

- (void)requestPermissionsWithMessage:(NSString *)message WithIsMakeCall:(BOOL)isMakeCall{
    __block BOOL needToRequestCamera = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == AVAuthorizationStatusNotDetermined;
    __block BOOL needToRequestMicrophone = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio] == AVAuthorizationStatusNotDetermined;

    if (needToRequestCamera) {
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if (granted) {
                needToRequestCamera = NO;
            }
            if (!needToRequestCamera && !needToRequestMicrophone) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if ([AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == AVAuthorizationStatusAuthorized &&
                        [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio] == AVAuthorizationStatusAuthorized) {
                        // 相机和麦克风权限都已授权，开始视频通话
                        if (isMakeCall) {
                            
                        } else {
                            [self initiateAcceptVideoCall];
                        }
                    } else {
                        [self showPermissionAlertWithMessage:message];
                    }
                });
            }
        }];
    }

    if (needToRequestMicrophone) {
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL granted) {
            if (granted) {
                needToRequestMicrophone = NO;
            }
            if (!needToRequestCamera && !needToRequestMicrophone) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if ([AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == AVAuthorizationStatusAuthorized &&
                        [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio] == AVAuthorizationStatusAuthorized) {
                        // 相机和麦克风权限都已授权，开始视频通话
                        if (isMakeCall) {
                            
                        } else {
                            [self initiateAcceptVideoCall];
                        }
                    } else {
                        [self showPermissionAlertWithMessage:message];
                    }
                });
            }
        }];
    }
}

- (void)initiateAcceptVideoCall {
    // 这里添加实际的视频通话初始化逻辑，例如调用 IM SDK 开启视频通话的方法
    JXALogMsg(@"开始视频通话");
    [CallApi acceptVideoCall];
}

- (void)initiateMakeVideoCall {
    // 这里添加实际的视频通话初始化逻辑，例如调用 IM SDK 开启视频通话的方法
    JXALogMsg(@"开始视频通话");
    [self makeVideoCall];
}
- (void)showPermissionAlertWithMessage:(NSString *)message {
    self.isVideo = YES;
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"权限提示"
                                                                             message:message
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction =
    [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [CallApi terminateCall];
    }];
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"去设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
            [CallApi terminateCall];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

- (void)openBigAudioCallView {
    //20250430 打开小屏
    self.audioCallView.hidden = NO;
    self.smallAudioCallView.hidden = YES;
}

- (void)openBigVideoCallView {
    self.video.hidden = NO;
//    self.localVideoView.hidden = YES;
    if (self.isVideoLaidian) {
        self.localVideoView.hidden = YES;
    } else {
        self.localVideoView.hidden = NO;
    }
    
}


#pragma mark - CallApiDelegate
- (void)onCallState:(CallInfo *)callInfo {
    dispatch_async(dispatch_get_main_queue(), ^{
        if(callInfo.callStatus == CallStatus_Disconnected || callInfo.callStatus == CallStatus_Failed ){
            JXALogMsg(@"呼叫挂断");
            _isVideoLaidian = NO;
            //打开小屏 20250430
            self.audioCallView.hidden = YES;
            self.smallAudioCallView.hidden = YES;
            
            if(callInfo.callStatus == CallStatus_Disconnected || callInfo.callStatus == CallStatus_Failed){
                   self.video.hidden = YES;
                self.video.smallBtn.hidden = YES;
               }
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            
            if (callInfo.sipCode == 486) {//目前还有bug，给的是480 //访客打坐席，坐席拒接 //文案：对方拒绝了你的通话请求
                [sJXHUD showMessage:@"对方拒绝了你的通话请求" duration:2 inView:window];
            } else if (callInfo.sipCode == 487) {
                /*坐席打访客，没接通，坐席主动挂  487 Request Terminated 文案：对方已挂断视频通话
                 访客打坐席没接通挂断 487 Request Terminated （语音和视频都是）文案：您已挂断视频通话，结合是否ui上点击了
                 487 Request Terminated （坐席打访客，访客不接，语音和视频都是）文案：对方已挂断视频通话 收到cancel*/
                
                //是否访客主动挂来判断，
                if (_isVistorHundup) {
                    if (_isVideo) {
                        [sJXHUD showMessage:@"您已挂断视频通话 " duration:2 inView:window];
                        _isVideo = NO;
                        _isVistorHundup = NO;
                    } else {
                        [sJXHUD showMessage:@"您已挂断语音通话 " duration:2 inView:window];
                        _isVideo = NO;
                        _isVistorHundup = NO;
                    }
                } else {
                    if (_isVideo) {
                        [sJXHUD showMessage:@"对方已挂断视频通话 " duration:2 inView:window];
                        _isVideo = NO;
                    } else {
                        [sJXHUD showMessage:@"对方已挂断语音通话 " duration:2 inView:window];
                    }
                }
                
                
               
            } else if (callInfo.sipCode == 200 || callInfo.sipCode == 408 || callInfo.sipCode == 603) {//已接通，正常结束，无法知道是坐席还是访客 语音和视频都是
                //是否访客主动挂来判断，
                if (_isVistorHundup) {
                    if (_isVideo) {
                        [sJXHUD showMessage:@"您已挂断视频通话 " duration:2 inView:window];
                        _isVistorHundup = NO;
                        _isVideo = NO;
                    } else {
                        [sJXHUD showMessage:@"您已挂断语音通话 " duration:2 inView:window];
                        _isVistorHundup = NO;
                    }
                } else {
                    if (_isVideo) {
                        [sJXHUD showMessage:@"对方已挂断视频通话 " duration:2 inView:window];
                    } else {
                        [sJXHUD showMessage:@"对方已挂断语音通话 " duration:2 inView:window];
                    }
                }
                
            } else if (callInfo.sipCode == 480) {//480 Temporarily Unavailable （访客打坐席，坐席不接，语音和视频都是） //文案：对方未应答，已结束本次通话
                [sJXHUD showMessage:@"对方未应答，已结束本次通话" duration:2 inView:window];
            }else {
    //            [sJXHUD showMessage:@"通话结束" duration:2 inView:window];
            }
            
            if (callInfo.callStatus == CallStatus_Disconnected) {
                //是否访客主动挂来判断，
                if (_isVistorHundup) {
                    if (_isVideo) {
                        [sJXHUD showMessage:@"您已挂断视频通话 " duration:2 inView:window];
                        _isVistorHundup = NO;
                        _isVideo = NO;
                    } else {
                        [sJXHUD showMessage:@"您已挂断语音通话 " duration:2 inView:window];
                        _isVistorHundup = NO;
                    }
                } else {
                    if (_isVideo) {
                        [sJXHUD showMessage:@"对方已挂断视频通话 " duration:2 inView:window];
                    } else {
                        [sJXHUD showMessage:@"对方已挂断语音通话 " duration:2 inView:window];
                    }
                }
            }
            
            [self dismissAlertView];
    //        [self.video timerinvalidate];
    //
            self.video.hidden = YES;
            self.video.smallBtn.hidden = YES;
            self.video.videoView.hidden = YES;
            self.localVideoView.hidden = YES;
            [self.video timerinvalidate];
        } else if (callInfo.callStatus == CallStatus_Connected) {
            //呼叫接通
            JXALogMsg(@"呼叫接通1122");
            if (self.isVideo) {
                self.video.smallBtn.hidden = NO;
            }
            [sJXHUD showMessage:@"呼叫接通" duration:1 inView:self.view];
            [CallApi setMuted:NO];
            [CallApi enableSpeaker:NO];
    //        [self.video timerfire];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                self.video.videoView.hidden = NO;
            });
            
           
        }
    });
  
}

///* 通知呼叫状态事件信息 */
//- (void)onCallState:(CallInfo *)callInfo {
//    if(callInfo.callStatus == CallStatus_Disconnected || callInfo.callStatus == CallStatus_Failed){
//        self.video.hidden = YES;
//    }
//
//    
//}

/* 通知呼叫来电事件信息，没权限的时候 */
- (void)onCallComing:(BOOL )isVideo callInfo:(CallInfo *)callInfo isMicAuthorized:(BOOL)isMicAuthorized isXiangjiAuthorized:(BOOL)isXiangjiAuthorized {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (isVideo) {
            //视频通话
            NSMutableArray<NSString *> *missingPermissions = [NSMutableArray array];
    
                   if (!isXiangjiAuthorized) {
                       [missingPermissions addObject:@"相机"];
//                       [self requestCameraPermission];
                   }
                   if (!isMicAuthorized) {
                       [missingPermissions addObject:@"麦克风"];
//                       [self requestMicrophonePermission];
                   }

                   NSString *permissionMessage = [NSString stringWithFormat:@"应用需要访问您的%@权限来进行视频通话，请授予权限。", [missingPermissions componentsJoinedByString:@"和"]];

           // 权限被拒绝，提示用户去设置中开启权限
                       [self showPermissionAlertWithMessage:permissionMessage];
            
        } else {
            //语音通话
            if (!isXiangjiAuthorized) {
//                [self requestMicrophonePermission];
                [self showPermissionAlert];
            }
        }
    });
   
}

//// 请求相机权限
//- (void)requestCameraPermission {
//    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
//    if (status == AVAuthorizationStatusNotDetermined) {
//        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
//            if (granted) {
//                // 用户已授权使用相机，可以进行拍照、录像等操作
//                JXALogMsg(@"已获得相机权限1");
//            } else {
//                // 用户未授权使用相机，需要提醒用户授权
//                JXALogMsg(@"未获得相机权限1");
//                // 可以在此处弹出提示框，引导用户到设置中开启权限
//            }
//        }];
//    } else if (status == AVAuthorizationStatusAuthorized) {
//        // 已经有相机权限
//        JXALogMsg(@"已获得相机权限2");
//    } else {
//        // 权限被拒绝或受限
//        JXALogMsg(@"未获得相机权限3");
//    }
//}
//
//// 请求麦克风权限
//- (void)requestMicrophonePermission {
//    AVAudioSession *audioSession = [AVAudioSession sharedInstance];
//    [audioSession requestRecordPermission:^(BOOL granted) {
//        if (granted) {
//            // 用户已授权使用麦克风，可以进行录音操作等
//            JXALogMsg(@"已获得麦克风权限1");
//        } else {
//            // 用户未授权使用麦克风，需要提醒用户授权
//            JXALogMsg(@"未获得麦克风权限1");
//            // 可以在此处弹出提示框，引导用户到设置中开启权限
//        }
//    }];
//}

//来电了
- (void)onCallComing:(BOOL)isVideo callInfo:(CallInfo *)callInfo {
    self.isVideo = isVideo;
    NSString *ys;
//    if (isVideo) {
//        ys = [NSString stringWithFormat:@"%@邀请您进行视频通话",self.workgroup.serviceNickname];
//    } else {
//        ys = [NSString stringWithFormat:@"%@邀请您进行语音通话",self.workgroup.serviceNickname];
//    }

    if (isVideo) {
        ys = @"客服邀请您进行视频通话，是否接受";
    } else {
        ys = @"客服邀请您进行语音通话，是否接受";
    }
    
//    [[JXLocalPushManager sharedInstance] scheduleLocalNotificationWithMessage:message];
//    UIAlertView *alertView =
//    [[UIAlertView alloc] initWithTitle:ys
//                               message:nil
//                                      delegate:self
//                             cancelButtonTitle:@"挂断"
//                             otherButtonTitles:@"接通", nil];
//    alertView.tag = laidianTypeTag;
//    self.alertView = alertView;
//
//    [alertView show];
    [self.messageToolbar resignFirstResponder];
    
    // 在需要显示的地方   张超0421
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        UIView *blackView = [[UIView alloc] initWithFrame:window.bounds];
        blackView.backgroundColor = [UIColor blackColor];
        blackView.alpha = 0.5;
        [window addSubview:blackView];
        [window bringSubviewToFront:blackView];
        
        
        VideoAndVoiceCustomView *alert = [[VideoAndVoiceCustomView alloc] initWithSensitiveWord:ys frame:CGRectMake(20,self.view.frame.origin.y, self.view.jx_width - 40, 165)];
                    alert.delegate = self;
        alert.blackView = blackView;
                    alert.translatesAutoresizingMaskIntoConstraints = NO;
    self.vaAlertView = alert;

    //                        [self.view addSubview:alert];
        [window addSubview:alert];
        [window bringSubviewToFront:alert];
                    
                    // 3. 添加约束：居中 + 固定大小
                        [NSLayoutConstraint activateConstraints:@[
                            // 水平居中
                            [alert.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
                            // 垂直居中
                            [alert.centerYAnchor constraintEqualToAnchor:window.centerYAnchor],
                            // 固定宽度
                            [alert.widthAnchor constraintEqualToConstant:self.view.jx_width - 40],
                            // 固定高度
                            [alert.heightAnchor constraintEqualToConstant:165]
                        ]];
}

////来电了
//- (void)onCallComing:(BOOL)isVideo callInfo:(CallInfo *)callInfo {
//    self.isVideo = isVideo;
//    NSString *ys;
//    if (isVideo) {
//        ys = @"视频通话";
//    } else {
//        ys = @"语音通话";
//    }
//    
////    UIAlertView *alertView =
////    [[UIAlertView alloc] initWithTitle:callInfo.remote
////                               message:ys
////                                      delegate:self
////                             cancelButtonTitle:@"挂断"
////                             otherButtonTitles:@"接通", nil];
////
////    [alertView show];
//    
//    // 创建 UIAlertController
//        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:callInfo.remote
//                                                                                 message:ys
//                                                                          preferredStyle:UIAlertControllerStyleAlert];
//        
//        // 创建取消按钮动作
//        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"挂断"
//                                                               style:UIAlertActionStyleCancel
//                                                             handler:^(UIAlertAction * _Nonnull action) {
//            // 处理挂断按钮点击事件
//            JXALogMsg(@"用户点击了挂断按钮");
//            //挂断
//            [CallApi terminateCall];
//        }];
//        
//        // 创建接通按钮动作
//        UIAlertAction *answerAction = [UIAlertAction actionWithTitle:@"接通"
//                                                               style:UIAlertActionStyleDefault
//                                                             handler:^(UIAlertAction * _Nonnull action) {
//            // 处理接通按钮点击事件
//            JXALogMsg(@"用户点击了接通按钮");
//            //接通
//            if (self.isVideo) {
//                //视频通话接通
//    //            JXVideoViewController *videoVC = [[JXVideoViewController alloc] initWithCallNumber:@"" fangxiang:YES];
//    //            [self.navigationController pushViewController:videoVC animated:YES];
//    //            JXVideoView *video = [[JXVideoView alloc] initWithIncoming:@""];
//    //            video.backgroundColor = [UIColor yellowColor];
//    //            video.frame = self.view.bounds;
//    //            [self.view addSubview:video];
//    //            [self.view bringSubviewToFront:video];
//                [self jietongPhoneCall];
//                self.video.hidden = NO;
//                [self.view bringSubviewToFront:self.video];
//                
//            } else {
//                //语音通话接通
//                SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:@"" fangxiang:YES];
//                [self.navigationController pushViewController:callVC animated:NO];
//            }
//        }];
//        
//        // 将动作添加到 UIAlertController
//        [alertController addAction:cancelAction];
//        [alertController addAction:answerAction];
//        
//        // 显示 UIAlertController
//        [self presentViewController:alertController animated:YES completion:nil];
//}

- (void)dismissAlertView {
    if (self.alertView) {
        // 取消显示 UIAlertView
        [self.alertView dismissWithClickedButtonIndex:self.alertView.cancelButtonIndex animated:YES];
    }
    
    if (self.vaAlertView) {
        [self.vaAlertView removeFromSuperview];
        [self.vaAlertView.blackView removeFromSuperview];
    }
   
}

#pragma mark - private

- (UIViewController *)topViewController {
    return [self topViewControllerWithRootViewController:[UIApplication sharedApplication]
                                                                 .keyWindow.rootViewController];
}

- (UIViewController *)topViewControllerWithRootViewController:
        (UIViewController *)rootViewController {
    if ([rootViewController isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tabBarController = (UITabBarController *)rootViewController;
        return [self
                topViewControllerWithRootViewController:tabBarController.selectedViewController];
    } else if ([rootViewController isKindOfClass:[UINavigationController class]]) {
        UINavigationController *navigationController = (UINavigationController *)rootViewController;
        return [self
                topViewControllerWithRootViewController:navigationController.visibleViewController];
    } else if (rootViewController.presentedViewController) {
        UIViewController *presentedViewController = rootViewController.presentedViewController;
        return [self topViewControllerWithRootViewController:presentedViewController];
    } else {
        return rootViewController;
    }
}

 //通知注册状态事件信息
- (void)onRegisterState:(RegInfo *)regInfo {
    dispatch_async(dispatch_get_main_queue(), ^{
        _regInfo = regInfo;
        [JXMCSUserManager sharedInstance].regStatus = regInfo.regStatus;
        
        
//        if(SipRegStatus_Connecting == regInfo.regStatus){
//            JXALogMsg(@"注册中");
//            [sJXHUD showMessage:@"注册中" duration:1];
//        } else if(SipRegStatus_Disconnecting == regInfo.regStatus) {
//            [sJXHUD showMessage:@"退出注册中" duration:1];
//            JXALogMsg(@"退出注册中");
//        } else if(SipRegStatus_Offline == regInfo.regStatus) {
//            [sJXHUD showMessage:@"离线" duration:1];
//            JXALogMsg(@"离线");
//        } else if(SipRegStatus_Failed == regInfo.regStatus) {
//            [sJXHUD showMessage:@"注册失败" duration:1];
//            JXALogMsg(@"注册失败");
//        } else if(SipRegStatus_Connected == regInfo.regStatus) {
//            [sJXHUD showMessage:@"注册成功" duration:2];
//            JXALogMsg(@"注册成功");
//        }
    });

}

/* 呼叫接通后，通知当前通话的网络状态 */
- (void)onCallStatString:(NSString*)callStat {
    
}
#pragma mark - getter

- (NSTimer *)timer {
    if (!_timer) {
        WEAKSELF;
        _timer = [NSTimer
                scheduledTimerWithTimeInterval:1.f
                                         block:^{
                                             if (weakSelf.messageToolbar.text.length &&
                                                 ![weakSelf.messageToolbar.text
                                                         isEqualToString:
                                                                 weakSelf.lastForeseeText]) {
                                                 weakSelf.lastForeseeText =
                                                         weakSelf.messageToolbar.text;
                                                 [weakSelf sendForeseeMessage:
                                                                   weakSelf.lastForeseeText];


                                             }
                                         }
                                       repeats:YES];
    }
    return _timer;
}

- (NSTimer *)robotTimer {

    if (!_robotTimer) {
        WEAKSELF;
        _robotTimer = [NSTimer
                  scheduledTimerWithTimeInterval:1.f
                  block:^{
                      if (weakSelf.messageToolbar.text.length &&
                          ![weakSelf.messageToolbar.text
                            isEqualToString:
                            weakSelf.lastForeseeText]) {
                              if (weakSelf.isRobot) {
                                  weakSelf.lastForeseeText =
                                  weakSelf.messageToolbar.text;
                                  //请求机器人联想
                                  [weakSelf sendRobotAssociationQuestion:weakSelf.lastForeseeText];
                              }
                          }
                  }
                  repeats:YES];
    }
    return _robotTimer;
}



- (NSTimer *)agentForeeTimer {
    if (!_agentForeeTimer) {
        WEAKSELF;
        _agentForeeTimer = [NSTimer
                            scheduledTimerWithTimeInterval:1.f
                            block:^{
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    if (weakSelf.secondsCountDown <= 0) {
                                        [weakSelf cancelForeeMessage];
                                    }else if (weakSelf.secondsCountDown <= 5 && weakSelf.secondsCountDown > 0) {
                                        weakSelf.secondsCountDown--;
                                    }
                                    JXALogMsg(@"secondsCountDown=%zd",weakSelf.secondsCountDown);
                                });
                            }
                            repeats:YES];
    }
    return _agentForeeTimer;
}

//// 当前队列提示view
//- (JXTipView *)tipView {
//    if (_tipView == nil) {
//        _tipView = [[JXTipView alloc] init];
//        _tipView.frame = CGRectMake(0, 0, self.view.jx_width, 30);
//        WEAKSELF;
//        [_tipView setClosedComplete:^(JXTipView *tipview) {
//            weakSelf.showTipView = NO;
//        }];
//    }
//    return _tipView;
//}
//
//- (JXTipView *)subTipView {
//    if (!_subTipView) {
//        _subTipView = [[JXTipView alloc] init];
//        _subTipView.frame = CGRectMake(0, 0, self.view.jx_width, 40);
//        _subTipView.showCloseBtn = NO;
//    }
//    return _subTipView;
//}



- (JXCoverView *)coverView {
    if (!_coverView) {
        _coverView = [[JXCoverView alloc] init];
        _coverView.frame = CGRectMake(0, 0, self.view.jx_width, self.view.jx_height);
        NSMutableArray *arr = [NSMutableArray array];
        for (NSDictionary *dict in [JXMCSUserManager sharedInstance].commonQuestions) {
            JXQuestion *question = [[JXQuestion alloc] init];
            question.question = dict[@"question"];
            question.answer = dict[@"answer"];
            [arr addObject:question];
        }
        _coverView.datasource = arr;
    }
    return _coverView;
}


- (JXAssociationView *)robotAssociationView {
    if (_robotAssociationView == nil) {
        CGFloat safeAreaBottom = 0;
        if (@available(iOS 11.0, *)) {
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            if (window.safeAreaInsets.bottom > 0.0) {
                safeAreaBottom = 34;
            }
        } else {
            // Fallback on earlier versions
        }
        _robotAssociationView = [[JXAssociationView alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(self.tableView.frame)-150-60 -safeAreaBottom,
                                                                                    self.view.frame.size.width, 150)];
        _robotAssociationView.delegate = self;
        _robotAssociationView.hidden = YES;
    }
    return _robotAssociationView;
}
/**
 登陆成功回调
 */
- (void)didLoginSuccess {
    // 加载数据并请求客服
    dispatch_async(dispatch_get_main_queue(), ^{
        JXALogMsg(@"登陆成功回调");
//        if (self.restartView) {
//            [self.restartView removeFromSuperview];
//            self.restartView = nil;
//        }
//[self loadAndRequire];
        [self restartSession];
                if (self.restartView) {
                    [self.restartView removeFromSuperview];
                    self.restartView = nil;
                }
        
        if (self.EvaluationView) {
            [self.EvaluationView reset];
        }
        
        if (self.robotEvaluationView) {
            [self.robotEvaluationView reset];
        }
        
        //注册音频通话,音频或者视频其中有一个有权限就注册 app需要放开限制，只要进入人工就要注册和初始化，只有语音通话和视频通话按钮要权限控制 0513
//        if ([JXMCSUserManager sharedInstance].userSendAudioFlag || [JXMCSUserManager sharedInstance].userSendVideoFlag) {
//            [self initAccoutAndRegister];
//            if ([JXMCSUserManager sharedInstance].userSendVideoFlag) {
//                [self initVideoCallView];
//            }
//        }
    });
    
}

#pragma mark- 发送机器人问题联想
- (void)sendRobotAssociationQuestion:(NSString *)question {
    if (![JXAppConfig sharedInstance].robotQuestionCompleteSwitch) {
        return;
    }
    [sClient.mcsManager sendRobotAssociationQuestion:question WithCallback:^(id responseObject, JXError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSDictionary *resDict = (NSDictionary *)responseObject;
            NSInteger code = [[resDict valueForKey:@"code"] integerValue];
            if (code == 200) {
                NSArray *questions = resDict[@"data"];
                [self.robotAssociationQuestions removeAllObjects];
                for (NSString *question in questions) {
                    JXALogMsg(@"%@",question);
                    [self.robotAssociationQuestions addObject:question];
                }
                if (questions.count) {
                    self.robotAssociationView.hidden = NO;
                    [self.view bringSubviewToFront:self.robotAssociationView];
                    self.robotAssociationView.dataSource = self.robotAssociationQuestions;
                    [self.robotAssociationView.mainTableView reloadData];
                } else {
                    self.robotAssociationView.hidden = YES;
                }
            }


        });
    }];
}

#pragma mark- 点满意和不满意
//- (void)touchSatisfieldWithMessage:(JXMessage *)message {
//
//    [sClient.mcsManager sendRobotSatisfieldMessage:message useful:YES reason:nil WithCallback:^(id responseObject, JXError *error) {
//        NSDictionary *resDict = (NSDictionary *)responseObject;
//        NSInteger code = [[resDict valueForKey:@"code"] integerValue];
//        if (code == 200) {
//            NSString *showMessage = resDict[@"message"];
//            JXALogMsg(@"%@",showMessage);
//            dispatch_async(dispatch_get_main_queue(), ^{
////          [sJXHUD showMessage:showMessage duration:1.5 inView:self.view];
////                message.type = JXMessageTypeSatisfield;
////                message.evaluationResult = @"感谢您的评价，我们将竭诚为你服务，谢谢！";
//                message.evaluationResult = showMessage;
//                for (JXMessage *msg in self.dataSource) {
//                    if (msg == message) {
//                        msg.isSatisfy = YES;
//                    }
//                }
////                [self.tableView reloadData];
//                [self reloadCellForMessage:message];
//
//
//            });
//
//        }
//    }];
//}

- (void)touchSatisfieldWithMessage:(JXMessage *)message {
//发送有用满意度评价消息
    [self sendRobotAnswerSatifyMessage:message];
}

- (void)touchUnsatisfieldWithMessage:(JXMessage *)message {
    //发送无用满意度评价消息
        [self sendRobotAnswerUnSatifyMessage:message];
}
//- (void)touchUnsatisfieldWithMessage:(JXMessage *)message {
//    if ([JXMCSUserManager sharedInstance].isShowRobotUnsatifyReason) {
//        if (self.robotNotSatisfyReasons.count) {
//            UIAlertView *alertView =
//            [[UIAlertView alloc] initWithTitle:nil
//                                       message:@"不满意原因"
//                                      delegate:self
//                             cancelButtonTitle:@"退出评价"
//                             otherButtonTitles:nil, nil];
//            for (NSString *reason in self.robotNotSatisfyReasons) {
//                [alertView addButtonWithTitle:reason];
//            }
//            alertView.tag = unsatisfiedReasonTag;
//            [alertView show];
//        } else {
//            [sClient.mcsManager sendRobotSatisfieldMessage:message useful:NO reason:nil WithCallback:^(id responseObject, JXError *error) {
//                NSDictionary *resDict = (NSDictionary *)responseObject;
//                NSInteger code = [[resDict valueForKey:@"code"] integerValue];
//                if (code == 200) {
//                    NSString *showMessage = resDict[@"message"];
//                    JXALogMsg(@"%@",showMessage);
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        message.evaluationResult = showMessage;
//                        for (JXMessage *msg in self.dataSource) {
//                            if (msg == message) {
//                                msg.isSatisfy = YES;
//                            }
//                        }
//                        //                    [self.tableView reloadData];
//                        [self reloadCellForMessage:message];
//                    });
//                }
//            }];
//        }
//    } else {
//        [sClient.mcsManager sendRobotSatisfieldMessage:message useful:NO reason:nil WithCallback:^(id responseObject, JXError *error) {
//            NSDictionary *resDict = (NSDictionary *)responseObject;
//            NSInteger code = [[resDict valueForKey:@"code"] integerValue];
//            if (code == 200) {
//                NSString *showMessage = resDict[@"message"];
//                JXALogMsg(@"%@",showMessage);
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    message.evaluationResult = showMessage;
//                    for (JXMessage *msg in self.dataSource) {
//                        if (msg == message) {
//                            msg.isSatisfy = YES;
//                        }
//                    }
//                    //                    [self.tableView reloadData];
//                    [self reloadCellForMessage:message];
//                });
//            }
//        }];
//    }
//}

- (void)sendUnsatisfieldWithMessage:(JXMessage *)message reason:(NSString *)reason {
    [sClient.mcsManager sendRobotSatisfieldMessage:message useful:NO reason:reason WithCallback:^(id responseObject, JXError *error) {
        NSDictionary *resDict = (NSDictionary *)responseObject;
        NSInteger code = [[resDict valueForKey:@"code"] integerValue];
        if (code == 200) {
            NSString *showMessage = resDict[@"message"];
            JXALogMsg(@"%@",showMessage);
            dispatch_async(dispatch_get_main_queue(), ^{
                //                [sJXHUD showMessage:showMessage duration:1.5 inView:self.view];
                //                message.evaluationResult = @"您的意见我们已经收到了，感谢你的大力配合，谢谢！";
                message.evaluationResult = showMessage;
                for (JXMessage *msg in self.dataSource) {
                    if (msg == message) {
                        msg.isSatisfy = YES;
                    }
                }
                //                [self.tableView reloadData];
                [self reloadCellForMessage:message];
            });
        }
    }];
}

#pragma mark- toolbarDelegate
- (void)didChangeFrameToHeight:(CGFloat)toHeight {
    [super didChangeFrameToHeight:toHeight];

//    [UIView animateWithDuration:0.3
//                     animations:^{
                         /*
                          CGRect rect = self.robotAssociationView.frame;
                          rect.origin.y = rect.origin.y - toHeight + 40;
                          self.robotAssociationView.frame = rect; */

                         if (toHeight > 100) {
                             self.robotAssociationView.transform =
                             CGAffineTransformMakeTranslation(0, -toHeight + 46);
                         } else {
                             self.robotAssociationView.transform = CGAffineTransformIdentity;
                             self.robotAssociationView.hidden = YES;                         }
//                     }];
    [self.robotAssociationView.mainTableView scrollToBottomWithAnimation:YES];
    
    
}

- (void)didSendText:(NSString *)text {
    [super didSendText:text];
    self.robotAssociationView.hidden = YES;
}

/**
 *  moreView选择语音通话
 */
- (void)didSelectedAudioCallAction:(UIView *)moreView {
    [super didSelectedAudioCallAction:moreView];
//    [self makeVoiceCall];
    [self startVoiceCallWithIsMakeCall:YES];
}

/**
 *  moreView选择视频通话
 */
- (void)didSelectedVideoCallAction:(UIView *)moreView {
    [super didSelectedVideoCallAction:moreView];
//    [self makeVideoCall]; //加到加到window的视频通话
    [self startVideoCallWithIsMakeCall:YES];
}

//主动打视频通话
- (void)makeVideoCall {
    _isVideo = YES;
    [self makeVideoPhoneCall];
    self.video.hidden = NO;
    self.localVideoView.hidden = NO;
    self.video.isLaiDian = NO;
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    [window bringSubviewToFront:self.video];
    [window bringSubviewToFront:self.localVideoView];
    [self.video reset];
    
    
//    [self makeVideoPhoneCall];
//    self.video.hidden = NO;
//    [self.view bringSubviewToFront:self.video];
}



- (void)makeVideoPhoneCall {
    NSString *callNumber = self.workgroup.currentAgentJID;
    callNumber = [callNumber stringByReplacingOccurrencesOfString:@"#" withString:@"_"];//智慧交互uat环境
    JXALogMsg(@"%@", callNumber);
    if(!callNumber || callNumber.length <= 0){
       
    }
    else{
#if TARGET_OS_IPHONE
        [CallApi enableSpeaker:NO];
#endif
        [CallApi makeVideoCall:callNumber];
    }
}



- (void)makeVoiceCall {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        NSString *callNumber = self.workgroup.currentAgentJID;
        callNumber = [callNumber stringByReplacingOccurrencesOfString:@"#" withString:@"_"];//智慧交互uat环境
        JXALogMsg(@"callNumber=%@",callNumber);
//        callNumber = @"997291573650007";//测试环境
        JXAudioCallView *audioCallView = [[JXAudioCallView alloc] initWithOutgoing:callNumber andType:SLCallTypeAudio];
        audioCallView.delegate = self;
        audioCallView.agentNickName = self.workgroup.serviceNickname;
        [audioCallView makePhoneCall];
        audioCallView.frame = window.bounds;
        [window addSubview:audioCallView];
        [window bringSubviewToFront:audioCallView];
        self.audioCallView = audioCallView;
        
        JXSmallAudioCallView *smallAudioCallView = [[JXSmallAudioCallView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - 90, 100, 80, 60)];
        [window addSubview:smallAudioCallView];
        self.smallAudioCallView = smallAudioCallView;
        self.smallAudioCallView.hidden = YES;
        self.smallAudioCallView.userInteractionEnabled = YES;
        self.smallAudioCallView.layer.cornerRadius = 8;
        self.smallAudioCallView.clipsToBounds = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openBigAudioCallView)];
        [self.smallAudioCallView addGestureRecognizer:tap];
        
        UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handPanGestureRecognizer:)];
        panGesture.delegate = self;
        [self.smallAudioCallView addGestureRecognizer:panGesture];
       
        
    });
//    NSString *callNumber = self.workgroup.currentAgentJID;
//           callNumber = [callNumber stringByReplacingOccurrencesOfString:@"#" withString:@"_"];//智慧交互uat环境
//    
//    SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:callNumber andUID:sClient.mcsManager.ccClientNumber];
//        [self.navigationController pushViewController:callVC animated:NO];
//        return;
}
#pragma mark- JXAssociationViewDelegate
- (void)didSelectRobotQuestion:(NSString *)question {
    self.robotAssociationView.hidden = YES;
    self.messageToolbar.inputTextView.text = question;
    [self.robotTimer invalidate];
    self.robotTimer = nil;
}

#pragma mark- jxchatviewDelegate
- (void)didReceiveMessage:(JXMessage *)message {
    [super didReceiveMessage:message];
    dispatch_async(dispatch_get_main_queue(), ^{
    JXALogMsg(@"收到消息");
//    [self didUserReciveForeSeeMessage:message];
    if (message.autoTurnAgent) {
        NSString *systemTip = @"为了给您提供更好的服务体验，立即给您转接高级客服处理。";
//        [self insertTipsMessage:];
        [self addTempMessage:systemTip];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            self.showTipView = NO;
            self.showSubTipeView = NO;
            if (_agentJID) {
                [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:_agentJID withMessage:nil];
            } else {
                JXALogMsg(@"执行自动转接人工");
                [sClient.mcsManager transferCustomerService:self.workgroup andAgentJID:nil withMessage:nil];
            }
        });

    }

    if (![JXMCSUserManager sharedInstance].isHaveQuickEntrance) {
        JXALogMsg(@"isHaveQuickEntrance=0");
    }
        if (message.type == JXMessageTypeQuickEntrance &&[JXMCSUserManager sharedInstance].isHaveQuickEntrance && self.isRobot) {
            [JXMCSUserManager sharedInstance].quickEntranceItems = message.quickEntranceItems;
            self.quickEntranceView .optionItems = [NSMutableArray arrayWithArray:message.quickEntranceItems];
        [self.quickEntranceView loadContentView];
        }
    //快捷入口消息
        if (message.type == JXMessageTypeQuickEntrance && ![JXMCSUserManager sharedInstance].isHaveQuickEntrance && self.isRobot) {
        [JXMCSUserManager sharedInstance].isHaveQuickEntrance = YES;
        [JXMCSUserManager sharedInstance].quickEntranceItems = message.quickEntranceItems;
       
            //快捷入口
            JXALogMsg(@"快捷入口2");
        if (_isRestartSession) {
            CGRect frame = self.tableView.frame;
            frame.size.height -= (50+10-7-3);
            self.tableView.frame = frame;
        } else {
            CGRect frame = self.tableView.frame;
            frame.size.height -= (50+10-7-3);
            self.tableView.frame = frame;
        }
            
        
       
            [self.tableView autoresizingMask];
            [self.tableView scrollToBottomWithAnimation:YES];
        
            [self.quickEntranceView removeFromSuperview];
            self.quickEntranceView = nil;
        self.quickEntranceView.hidden = NO;
            if (!self.quickEntranceView) {
                self.quickEntranceView = [[JXQuickEntranceView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 50+10-7-3)];
                    self.quickEntranceView .backgroundColor = JXColorWithRGB(240, 240, 240);
                    self.quickEntranceView .delegate = self;
                    self.quickEntranceView .optionItems = [NSMutableArray arrayWithArray:message.quickEntranceItems];
                [self.quickEntranceView loadContentView];
                
                BOOL isContainQuickEntranceView = 0;
                for (NSObject *objc in self.view.subviews) {
                    if ([objc isKindOfClass:[JXQuickEntranceView class]]) {
                        isContainQuickEntranceView = YES;
                    }
                }
                if (!isContainQuickEntranceView) {
                    [self.view addSubview: self.quickEntranceView ];
                    [self.view bringSubviewToFront: self.quickEntranceView ];
                }
                   
            }
         

            if ([JXMCSUserManager sharedInstance].config.goodsInfo) {
//                if (self.goodView) {
//                    CGRect frame = self.goodView.frame;
//                    frame.origin.y = frame.origin.y - self.quickEntranceView.frame.size.height;
//                    self.goodView.frame = frame;
//                    JXALogMsg(@"goodView.y3=%lf",self.goodView.frame.origin.y);
//                    [self.view bringSubviewToFront:self.goodView];
//                    JXALogMsg(@"有商品1");
//                }
                
                if (self.goodView) {
                                CGRect frame = self.goodView.frame;
            //                    frame.origin.y = frame.origin.y - self.quickEntranceView.frame.size.height; （原代码）
                                frame.origin.y = self.quickEntranceView.frame.origin.y - frame.size.height - 14;//张超修改 （首次进入界面，y的赋值）
                                self.goodView.frame = frame;
                                JXALogMsg(@"goodView.y3=%lf",self.goodView.frame.origin.y);
                                [self.view bringSubviewToFront:self.goodView];
                                JXALogMsg(@"有商品1");
                            }

            }
            
            
       
    }
    });
}

// 接受到坐席离线消息
- (void)didReceiveAgentLeaveMessage:(NSDictionary *)info {
    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
//    self.unreadMessageCount++;
    JXALogMsg(@"unreadMessageCountunreadMessageCount");
    
    [JXMCSUserManager sharedInstance].unreadMessageCount++;
    
//    dispatch_async(dispatch_get_main_queue(), ^{
//        NSInteger count = [change[NSKeyValueChangeNewKey] integerValue];
//        NSString *badgeVale = [NSString stringWithFormat:@"%zd", count];
//        if (count >= 100) {
//            badgeVale = @"99+";
//        }
//        self.msgBoxBtn.badgeValue = badgeVale;
//        JXBadgeImageView *imageview = [JXMCSUserManager sharedInstance].leavemessageImageview;
//        if (imageview) {
//            imageview.badgeValue = badgeVale;
//        }
//    });
}

#pragma mark SelectOrderVCDelegate
- (void)selectOrderVC:(JXSelectOrderVC *)orderVC model:(JXSelectOrder *)model{
    NSString *orderId = [NSString stringWithFormat:@"订单号:%@", model.OrderId];
    NSString *storename = [NSString stringWithFormat:@"商户名称:%@", model.StoreName];
    NSString *orderCreatTime = [NSString stringWithFormat:@"下单时间:%@", model.orderCreatTime];
    [self sendRichMessageWithImageUrl:model.StoreLogoUrl
                                title:orderId
                              content:storename
                              subText:orderCreatTime
                              linkUrl:model.ProdUrl];
}

#pragma mark 重写父类发送消息方法
- (JXMessage *)sendMessageWithContentType:(JXMessageType)type textContent:(NSString *)text filePath:(NSString *)filePath image:(UIImage *)image videoThumb:(NSString *)videoThumb audioDuration:(NSInteger)millisecond latitude:(double)latitude longitude:(double)longitude {
    NSString *showText = [self getsensitiveWordStringWithSwords:self.sensitiveWords andCheckText:text];
    if (text && self.sensitiveWords.count && type == JXMessageTypeText && showText) {
//        [self.view addSubview:self.coverView];
//        self.coverView.contentString = showText;
//        [self.view bringSubviewToFr ont:self.coverView];新
        //3.7.6新版本
        /*
        //发送敏感词统计
        NSMutableArray *sensitiveWords = [self getsensitiveWordsWithSwords:self.sensitiveWords andCheckText:text];
        if (sensitiveWords.count) {
            [sClient.mcsManager sendSwordtxtInterceptRecordWithSentence:text sensitiveWords:sensitiveWords userType:1 WithCallback:^(id responseObject, JXError *error) {
                NSDictionary *resDict = (NSDictionary *)responseObject;
                NSInteger code = [[resDict valueForKey:@"code"] integerValue];
                if (code == 200) {
                    NSString *showMessage = resDict[@"message"];
                    JXALogMsg(@"%@",showMessage);
                }
            }];
        }
         */

        [self.messageToolbar resignFirstResponder];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                    UIAlertView *alertView =
//                    [[UIAlertView alloc] initWithTitle:showText
//                                               message:nil
//                                              delegate:self
//                                     cancelButtonTitle:@"确定"
//                                     otherButtonTitles:nil, nil];
//            //        alertView.tag = transRobotTag;
//                    [alertView show];
            
            // 在需要显示的地方   张超0419
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            UIView *blackView = [[UIView alloc] initWithFrame:window.bounds];
            blackView.backgroundColor = [UIColor blackColor];
            blackView.alpha = 0.5;
            [window addSubview:blackView];
            [window bringSubviewToFront:blackView];
            
            
                        CustomAlertView *alert = [[CustomAlertView alloc] initWithSensitiveWord:showText frame:CGRectMake(20,self.view.frame.origin.y, self.view.frame.size.width-20*2, 178)];
                        alert.delegate = self;
            alert.tag = 10000;
            alert.blackView = blackView;
                        alert.translatesAutoresizingMaskIntoConstraints = NO;
        
//                        [self.view addSubview:alert];
            [window addSubview:alert];
            [window bringSubviewToFront:alert];
                        
                        // 3. 添加约束：居中 + 固定大小
                            [NSLayoutConstraint activateConstraints:@[
                                // 水平居中
                                [alert.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
                                // 垂直居中
                                [alert.centerYAnchor constraintEqualToAnchor:window.centerYAnchor],
                                // 固定宽度
                                [alert.widthAnchor constraintEqualToConstant:self.view.frame.size.width-20*2],
                                // 固定高度
                                [alert.heightAnchor constraintEqualToConstant:178]
                            ]];
            
        });
//        UIAlertView *alertView =
//        [[UIAlertView alloc] initWithTitle:showText
//                                   message:nil
//                                  delegate:self
//                         cancelButtonTitle:@"确定"
//                         otherButtonTitles:nil, nil];
////        alertView.tag = transRobotTag;
//        [alertView show];
        
//        [self.messageToolbar endEditing:YES];
//        [self.messageToolbar resignFirstResponder];
//        [self.revokeBtn removeFromSuperview];
//        [self.cpBtn removeFromSuperview];
//        [self.translateBtn removeFromSuperview];
//        [self.cpAndRevokeimageview removeFromSuperview];
            return nil;
    }
   return  [super sendMessageWithContentType:type textContent:text filePath:filePath image:image videoThumb:videoThumb audioDuration:millisecond latitude:latitude longitude:longitude];
}

//// 实现代理方法 张超0419
- (void)alertView:(CustomAlertView *)alertView didClickButtonAtIndex:(NSInteger)index {
    if (alertView.tag == 10000) {
        if (index == 0) {
            [alertView removeFromSuperview];
            [alertView.blackView removeFromSuperview];
            JXALogMsg(@"点击了拒接");
        } else {
            JXALogMsg(@"点击了接受");
            [alertView removeFromSuperview];
            [alertView.blackView removeFromSuperview];
        }
    } else if (alertView.tag == 10001)
    if (index == 0) {
        [alertView removeFromSuperview];
        [alertView.blackView removeFromSuperview];
        [self.navigationController popViewControllerAnimated:YES];
        JXALogMsg(@"点击了拒接");
    } else {
        JXALogMsg(@"点击了接受");
        [alertView removeFromSuperview];
        [alertView.blackView removeFromSuperview];
        [self.navigationController popViewControllerAnimated:YES];
    }
}


- (NSString *)getsensitiveWordStringWithSwords:(NSArray *)swords andCheckText:(NSString *)text {
    if (!text) {
        return nil;
    }

    NSMutableString *minganStr = [NSMutableString string];
    NSMutableString *pattern = [NSMutableString string];

    for (NSString *sword in swords) {
        [pattern appendFormat:@"%@|",sword];
    }
    if (pattern.length) {
        pattern = (NSMutableString *)[pattern substringToIndex:pattern.length -1];
    }

    JXALogMsg(@"pattern=%@",pattern);

    //第一个参数填正则表达式
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:nil];
    NSArray *matches = [regex matchesInString:text options:0 range:NSMakeRange(0,text.length)];
    JXALogMsg(@"matches = %zd",matches.count);
    if (!matches.count) {
        return nil;
    }
    for(NSTextCheckingResult *result in [matches objectEnumerator]) {
        NSRange matchRange = [result range];
        [minganStr appendFormat:@"%@,",[text substringWithRange:matchRange]];
    }
    JXALogMsg(@"minganStr = %@",minganStr);

    return [NSString stringWithFormat:@"您在%zd处词语过于敏感，敏感词为：%@ 系统目前不允许发送，请修改后发送",matches.count,minganStr];
}

- (NSMutableArray *)getsensitiveWordsWithSwords:(NSArray *)swords andCheckText:(NSString *)text {
    if (!text) {
        return nil;
    }

//    NSMutableString *minganStr = [NSMutableString string];
    NSMutableString *pattern = [NSMutableString string];
    NSMutableArray *sensitiveWords = [NSMutableArray array];

    for (NSString *sword in swords) {
        [pattern appendFormat:@"%@|",sword];
    }
    if (pattern.length) {
        pattern = (NSMutableString *)[pattern substringToIndex:pattern.length -1];
    }

    JXALogMsg(@"pattern=%@",pattern);

    //第一个参数填正则表达式
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:nil];
    NSArray *matches = [regex matchesInString:text options:0 range:NSMakeRange(0,text.length)];
    JXALogMsg(@"matches = %zd",matches.count);
    if (!matches.count) {
        return nil;
    }
    for(NSTextCheckingResult *result in [matches objectEnumerator]) {
        NSRange matchRange = [result range];
//        [minganStr appendFormat:@"%@,",[text substringWithRange:matchRange]];
        [sensitiveWords addObject:[text substringWithRange:matchRange]];
    }
//    JXALogMsg(@"minganStr = %@",minganStr);

    return sensitiveWords;
}

#pragma mark -坐席正在输入取消
/**
 坐席正在输入取消
 */
- (void)cancelForeeMessage {

    dispatch_async(dispatch_get_main_queue(), ^{
        self.showAgentForeSeeLabel.text = @"";
        [self.showAgentForeSeeLabel sizeToFit];

        // 销毁定时器
        [self.agentForeeTimer invalidate];
        self.agentForeeTimer = nil;
    });
}


- (void)didForceLogoutWithError:(JXError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
//        [sJXHUD showMessage:[error getLocalDescription] duration:1.0];
        if (error.errorCode == JXErrorTypeLoginConflict){
            [JXMCSUserManager sharedInstance].dataSource = nil;
            
            if ([[self topViewController] isKindOfClass:[JXChatViewController class]]) {
                // 在需要显示的地方   张超0419
                UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
                UIView *blackView = [[UIView alloc] initWithFrame:window.bounds];
                blackView.backgroundColor = [UIColor blackColor];
                blackView.alpha = 0.5;
                [window addSubview:blackView];
                [window bringSubviewToFront:blackView];
                
                
                            CustomAlertView *alert = [[CustomAlertView alloc] initWithSensitiveWord:@"您已在其他设备登录！" frame:CGRectMake(20,self.view.frame.origin.y, self.view.frame.size.width-20*2, 178)];
                            alert.delegate = self;
                alert.tag = 10001;
                alert.blackView = blackView;
                            alert.translatesAutoresizingMaskIntoConstraints = NO;
                [self.messageToolbar resignFirstResponder];
            
    //                        [self.view addSubview:alert];
                [window addSubview:alert];
                [window bringSubviewToFront:alert];
                            
                            // 3. 添加约束：居中 + 固定大小
                                [NSLayoutConstraint activateConstraints:@[
                                    // 水平居中
                                    [alert.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
                                    // 垂直居中
                                    [alert.centerYAnchor constraintEqualToAnchor:window.centerYAnchor],
                                    // 固定宽度
                                    [alert.widthAnchor constraintEqualToConstant:self.view.frame.size.width-20*2],
                                    // 固定高度
                                    [alert.heightAnchor constraintEqualToConstant:178]
                                ]];
            } else {
                _isOtherDeviceLogin = YES;
            }
           
            
      
        
//            UIAlertView *alertView =
//                    [[UIAlertView alloc] initWithTitle:@"您已在其他设备登录！"
//                                               message:nil
//                                              delegate:self
//                                     cancelButtonTitle:JXUIString(@"ok")
//                                     otherButtonTitles:nil, nil];
//            alertView.tag = traJXALogMsginoutTypeTag;
//            [alertView show];
        }
       
        
        
        
    });
}

//关闭所有的弹窗
- (void)closeModalView {
    for(UIWindow* window in [UIApplication sharedApplication].windows){
        for(UIView* view in window.subviews) {
            [self dismissActionSheetAndAletrtViewInView:view];}
    }
}

- (void)dismissActionSheetAndAletrtViewInView:(UIView*)view {
    if ([view isKindOfClass:[UIActionSheet class]]){
        UIActionSheet *actionView = (UIActionSheet *)view;
        [actionView dismissWithClickedButtonIndex:actionView.cancelButtonIndex animated:NO];
    }
    else if ([view isKindOfClass:[UIAlertView class]]){
        UIAlertView *alertView = (UIAlertView *)view;
        [alertView dismissWithClickedButtonIndex:alertView.cancelButtonIndex animated:NO];
    } else { for (UIView* subView in view.subviews){
        [self dismissActionSheetAndAletrtViewInView:subView];
    }
    }
}
//2、隐藏所有键盘：
- (void)hideKeyBoard {
    for (UIWindow* window in [UIApplication sharedApplication].windows){
        for (UIView* view in window.subviews) {
            [self dismissAllKeyBoardInView:view];
        }
    }
}

-(BOOL) dismissAllKeyBoardInView:(UIView *)view {
    if([view isFirstResponder]){
        [view resignFirstResponder];
        return YES;
    }
    for(UIView *subView in view.subviews){
        if([self dismissAllKeyBoardInView:subView]){
            return YES;
        }
    }
    return NO;
}

#pragma mark -JXSendGoodViewDelegate
- (void)didSendGoodsMessage {
    id<JXGoodsInfoModel> model = [JXMCSUserManager sharedInstance].config.goodsInfo;
//        [self sendRichMessageWithImage:model.image
//                                 title:model.title
//                                content:model.content
//                                    url:model.url];
    [self sendRichmessageWithImageUrl:model.picture title:model.title content:model.price url:model.url productId:model.productId];
}

#pragma mark -JXQuickEntranceViewDelegate
- (void)selectQuickEntranceItem:(NSDictionary *)selectItem {
    NSDictionary *dic = selectItem;
//    NSString *text = dic[@"text"];
    NSString *type = dic[@"type"];
    NSString *value;

    if ([type isEqualToString:@"message"]) {
        //发送消息
        value = dic[@"value"];
        [self sendTextMessage:value];
    } else if ([type isEqualToString:@"link"]){
        //链接跳转
        value = dic[@"value"];
        JXWebViewController *netViewController = [[JXWebViewController alloc] init];
        netViewController.netString = value;
        [self.navigationController pushViewController:netViewController animated:YES];
    }else if ([type isEqualToString:@"action"]){
        //关联知识，在这里发送
//        value = dic[@"text"];
//        [self sendTextMessage:value];
        [self sendRobotActionWithDic:selectItem];
    }else if ([type isEqualToString:@"appraise"]){
        //机器人满意度评价
//        value = dic[@"text"];
//        [self sendTextMessage:value];
//        [self sendRobotActionWithDic:selectItem];
        
        [self showRobotEvaluationViewWithDict:selectItem];
//        [self showEvaluationView];
        
    } else{
    }
}

#pragma mark -JXQuickCardTableViewCellDelegate
- (void)selectQuickCardItem:(NSDictionary *)selectItem {
    NSDictionary *dic = selectItem;
//    NSString *text = dic[@"text"];
    NSString *type = dic[@"type"];
    NSString *value;

    if ([type isEqualToString:@"message"]) {
        //发送消息
        value = dic[@"value"];
        [self sendTextMessage:value];
    } else if ([type isEqualToString:@"link"]){
        //链接跳转
        value = dic[@"value"];
        JXWebViewController *netViewController = [[JXWebViewController alloc] init];
        netViewController.netString = value;
        [self.navigationController pushViewController:netViewController animated:YES];
    }else if ([type isEqualToString:@"action"]){
        //关联知识
//        value = dic[@"text"];
//        [self sendTextMessage:value];
        [self sendRobotActionWithDic:selectItem];
    }else{
    }
}

#pragma mark -JXAudioCallViewDelegate
- (void)hangupWithDuration:(int)duration withReason:(NSString *)reason {
    if ([reason isEqualToString:@"vistorHundup"]) {
        _isVistorHundup = YES;
    }
        [CallApi init];
        [CallApi setDelegate:self];
//    [sJXHUD showMessage:@"通话结束" duration:1 inView:self.view];
    [self dismissAlertView];
    if(self.audioCallView){//张超0422
        [self.audioCallView removeFromSuperview];
    }
    if(self.smallAudioCallView){
        [self.smallAudioCallView removeFromSuperview];
    }
    self.audioCallView = nil;
    self.smallAudioCallView = nil;
}

- (void)smallBtnClickWithDuration:(int)duration {
    //一个新的视图，支持拖动，支持点击，点击就打开audiocallview
    self.audioCallView.hidden = YES;
    self.smallAudioCallView.hidden = NO;
    
}

- (void)audioCallConnectTimeUpdate:(NSString *)time {
    self.smallAudioCallView.timeLabel.text = time;
}

#pragma mark -JXVideoCallViewDelegate
- (void)videoHangupWithDuration:(int)duration withReason:(NSString *)reason {
    _isVideo = YES;
    if ([reason isEqualToString:@"vistorHundup"]) {
        _isVistorHundup = YES;
    }
    [CallApi init];
    [CallApi setDelegate:self];
//    [sJXHUD showMessage:@"通话结束" duration:1 inView:self.view];
    [self dismissAlertView];
    self.video.hidden = YES;
    self.video.smallBtn.hidden = YES;
    self.video.videoView.hidden = YES;
    self.localVideoView.hidden = YES;
}

- (void)smallBtnClick {
    if (self.isVideoLaidian) {
        self.localVideoView.hidden = NO;
    } else {
        self.localVideoView.hidden = NO;
    }
   
}

#pragma mark -JXRestartViewDelegate

- (void)restartSession {//张超0414 解决超时退出，重新进入，没有弹出快捷窗口的bug
    [JXMCSUserManager sharedInstance].dataSource = self.dataSource;
//    [self setupTitleViewWithOnlineStatus:NO andTitle:self.workgroup.servicerobotNickname];
    
    if(!self.quickEntranceView){
        _isRestartSession = YES;
        CGFloat safeAreaBottom = 0;
        if (@available(iOS 11.0, *)) {
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            if (window.safeAreaInsets.bottom > 0.0) {
                safeAreaBottom = 34;
            }
        } else {
            // Fallback on earlier versions
        }
       
        //
        
        CGRect frame = CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height - safeAreaBottom - [JXMessageToolbar defaultHeight] +0);
        self.tableView.frame = frame;
        [self.tableView autoresizingMask];


        [self loadAndRequire];
    }else{
        //张超 0419
        [self.quickEntranceView removeFromSuperview];
        self.quickEntranceView = nil;
        
        _isRestartSession = YES;
        CGFloat safeAreaBottom = 0;
        
        if (@available(iOS 11.0, *)) {
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            if (window.safeAreaInsets.bottom > 0.0) {
                safeAreaBottom = 34;
            }
        } else {
            // Fallback on earlier versions
        }
        CGFloat quickCardHeight = 50;
        CGRect frame = CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height - safeAreaBottom - [JXMessageToolbar defaultHeight] +0);
        //    CGRect frame = CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height - safeAreaBottom - [JXMessageToolbar defaultHeight]);
        self.tableView.frame = frame;
        //    [self.tableView autoresizingMask];
        if (_isRestartSession) {
            CGRect frame = self.tableView.frame;
            frame.size.height -= (50+10-7-3);
            self.tableView.frame = frame;
        } else {
            CGRect frame = self.tableView.frame;
            frame.size.height -= (50+10-7-3);
            self.tableView.frame = frame;
        }
        
        [self.tableView autoresizingMask];
        [self.tableView scrollToBottomWithAnimation:YES];
        
        self.quickEntranceView = [[JXQuickEntranceView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 50+10-7-3)];
        self.quickEntranceView .backgroundColor = JXColorWithRGB(240, 240, 240);
        
        self.quickEntranceView .delegate = self;
        JXMCSUserManager* manager = [[JXMCSUserManager sharedInstance] init];
        
        NSArray* quickEntranceItems = manager.quickEntranceItems;
        self.quickEntranceView .optionItems = [NSMutableArray arrayWithArray:quickEntranceItems];
        [self.quickEntranceView loadContentView];
        
        BOOL isContainQuickEntranceView = 0;
        for (NSObject *objc in self.view.subviews) {
            if ([objc isKindOfClass:[JXQuickEntranceView class]]) {
                isContainQuickEntranceView = YES;
            }
        }
        if (!isContainQuickEntranceView) {
            [self.view addSubview: self.quickEntranceView ];
            [self.view bringSubviewToFront: self.quickEntranceView ];
        }
//        [self.view reloadInputViews];
        [self loadAndRequire];

    }
}

//- (void)restartSession {//yuanlaide
//    _isRestartSession = YES;
//    CGFloat safeAreaBottom = 0;
//    if (@available(iOS 11.0, *)) {
//        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//        if (window.safeAreaInsets.bottom > 0.0) {
//            safeAreaBottom = 34;
//        }
//    } else {
//        // Fallback on earlier versions
//    }
//    CGRect frame = CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height - safeAreaBottom - [JXMessageToolbar defaultHeight]);
//    self.tableView.frame = frame;
//    [self.tableView autoresizingMask];
//
//
//    [self loadAndRequire];
//}

#pragma mark VideoAndVoiceCustomViewDelegate
//张超0421
-(void)VideoAndVoicealertView:(VideoAndVoiceCustomView *)alertView didClickButtonAtIndex:(NSInteger)index {
    if (index == 0) {
          
        //挂断
          _isVistorHundup = YES;
           [CallApi terminateCall];
            JXALogMsg(@"点击了拒接");
        [alertView removeFromSuperview];
        [alertView.blackView removeFromSuperview];
        } else {
            JXALogMsg(@"点击了接受");
            //接通
            if (self.isVideo) {
                //视频通话接通
                self.isVideoLaidian = YES;
                //加到windows
                [self jietongPhoneCall];
                self.video.hidden = NO;
                self.video.isLaiDian = YES;
                self.localVideoView.hidden = YES;
                UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
                [window bringSubviewToFront:self.video];
                [window bringSubviewToFront:self.localVideoView];
                [self.video reset];
                
                
            } else {
                //语音通话接通
                [self jietongPhoneCall];
                [self openAudioCallView];
                
                //语音通话接通
//                               SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:@"" fangxiang:YES];
//                               [self.navigationController pushViewController:callVC animated:NO];
               
            }
            
//            if (self.isVideo) {
//                //视频通话接通
//    //            JXVideoViewController *videoVC = [[JXVideoViewController alloc] initWithCallNumber:@"" fangxiang:YES];
//    //            [self.navigationController pushViewController:videoVC animated:YES];
//    //            JXVideoView *video = [[JXVideoView alloc] initWithIncoming:@""];
//    //            video.backgroundColor = [UIColor yellowColor];
//    //            video.frame = self.view.bounds;
//    //            [self.view addSubview:video];
//    //            [self.view bringSubviewToFront:video];
//                [self jietongPhoneCall];
//                self.video.hidden = NO;
//                [self.view bringSubviewToFront:self.video];
//                
//            } else {
//                //语音通话接通
//                SHViewController *callVC = [[SHViewController alloc] initWithCallNumber:@"" fangxiang:YES];
//                [self.navigationController pushViewController:callVC animated:NO];
//            }
            [alertView removeFromSuperview];
            [alertView.blackView removeFromSuperview];
        }
    
}

#pragma mark-JXMoreOrdersViewDelegate
- (void)moreViewSendOrder:(NSDictionary *)order message:(JXMessage *)message{
//    [self reloadCellForMessage:message];
    JXMessageCell *cell = [self cellForMessage:message];
    [cell.bubbleView.ordersTableView reloadData];
    cell.bubbleView.ConsultmoreBtn.userInteractionEnabled = NO;
    [cell.bubbleView.ConsultmoreBtn setTitleColor:[[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
    [cell.bubbleView.ConsultmoreBtn setImage:JXChatImage(@"arr04") forState:UIControlStateNormal];
    
    [self sendOrdermessageWithOrder:order];
}
#pragma mark-JXMorePreSalesMallOrdersViewDelegate
- (void)moreViewSendPreSalesMallOrder:(NSDictionary *)order message:(JXMessage *)message{
//    [self reloadCellForMessage:message];
    JXMessageCell *cell = [self cellForMessage:message];
    [cell.bubbleView.ordersTableView reloadData];
    cell.bubbleView.ConsultmoreBtn.userInteractionEnabled = NO;
    [cell.bubbleView.ConsultmoreBtn setTitleColor:[[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
    [cell.bubbleView.ConsultmoreBtn setImage:JXChatImage(@"arr04") forState:UIControlStateNormal];
    
    [self sendPreSalesMallOrdermessageWithOrder:order];
}
#pragma mark-yp_navigtionBarConfiguration
- (YPNavigationBarConfigurations)yp_navigtionBarConfiguration {
    return YPNavigationBarShow | YPNavigationBarBackgroundStyleImage | YPNavigationBarBackgroundStyleColor;
}
- (UIColor *) yp_navigationBarTintColor {
    return [UIColor hexColor:@"#F7F8F9"];;
}

- (UIImage *)yp_navigationBackgroundImageWithIdentifier:(NSString *__autoreleasing *)identifier {
    return JXChatImage(@"bg01");//bg01
}

- (UIColor *) yp_navigationBackgroundColor {
    return [UIColor hexColor:@"#F7F8F9"];
}


@end
