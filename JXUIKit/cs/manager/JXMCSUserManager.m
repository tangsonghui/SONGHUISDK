//
//  JXMCSUserManager.m
//

#import "JXMCSUserManager.h"

#import "JXMcsChatViewController.h"
#import "JXWebViewController.h"
#import "JXWorkgroupListController.h"
#import "JXLocalPushManager.h"
#import "JXLeaveMessageViewController.h"
#import "JXLocationWebController.h"

#import "JXIMClient+Helper.h"
#import "JXLocalizeHelper.h"

#import <sys/sysctl.h>


static NSString *JX_APPKEY = nil;

@interface JXMCSUserManager ()<JXClientDelegate>

@property(nonatomic, copy) JXUserActiveResponseBlock logoutResponseBlock;
@property(nonatomic, copy) JXUserActiveResponseBlock loginResponse;

@property(nonatomic, assign) BOOL isLogin;

// 评价列表显示
@property(nonatomic, strong) JXMcsEvaluation *evaluation;
// 快速提问列表
@property(nonatomic, strong) NSArray *quickQuestions;
// 常见问题列表
@property(nonatomic, strong) NSArray *commonQuestions;
// 未读消息数
//@property(nonatomic, assign) NSInteger unreadMessageCount;

@property(nonatomic, strong) UINavigationController *nav;

@property(nonatomic, strong) NSArray *workgroups;

// 敏感词列表
@property(nonatomic, strong) NSArray *sensitiveWords;

// 机器人错误原因列表
@property(nonatomic, strong) NSArray *robotNotSatisfyReasons;

@property(nonatomic, strong) UIViewController *pushVC;

@end

@implementation JXMCSUserManager

+ (instancetype)sharedInstance {
    static JXMCSUserManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
        sharedInstance.isLogin = NO;
    });
    return sharedInstance;
}

static bool disable_debug_sysctl(void) {
    int mib[4];
    struct kinfo_proc info;
    size_t info_size = sizeof(info);
    
    // 初始化 flag，如果 sysctl 因一些奇怪的原因查询失败，用这个预设值
    info.kp_proc.p_flag = 0;
    
    // 初始化 mib 数组，用来告诉 sysctl 我们需要查询的进程信息
    mib[0] = CTL_KERN;
    mib[1] = KERN_PROC;
    mib[2] = KERN_PROC_PID;
    mib[3] = getpid();
    
    if (sysctl(mib, sizeof(mib) / sizeof(*mib), &info, &info_size, NULL, 0) == -1) {
        perror("perror sysctl");
        exit(-1);  // 错误处理：查询失败时退出程序（可根据需求修改）
    }
    
    return ((info.kp_proc.p_flag & P_TRACED) != 0);
}

- (instancetype)init {
    if (self = [super init]) {
        [sClient.loginManager addDelegate:self];
        [sClient.mcsManager addDelegate:self];
        [sClient.chatManager addDelegate:[JXLocalPushManager sharedInstance]];
        [sClient.mcsManager addDelegate:[JXLocalPushManager sharedInstance]];
        _unreadMessageCount = -1;
        _config = [JXMcsChatConfig defaultConfig];
    }
    return self;
}

- (void)dealloc {
    [sClient.loginManager removeDelegate:self];
    [sClient.mcsManager removeDelegate:self];
    [sClient.chatManager removeDelegate:[JXLocalPushManager sharedInstance]];
    [sClient.mcsManager removeDelegate:[JXLocalPushManager sharedInstance]];
}

#pragma mark - public

/**
 注册账号
 */
- (void)registerWithUserName:(NSString *)userName
                    password:(NSString *)password
                    callback:(void (^)(JXError *))callback {
    [sClient.loginManager registerWithUserName:userName password:password callback:callback];
}

- (void)loginWithCallback:(JXUserActiveResponseBlock)loginResponse {
    // 检查是否正在被调试
       if (disable_debug_sysctl()) {
           NSLog(@"⚠️ 应用正在被调试，可能存在安全风险");
           // 可以选择限制功能、退出应用或记录日志
//           UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//           [sJXHUD showMessage:@"应用正在被调试，可能存在安全风险" duration:2 inView:window];
//           return;
       }
    if (self.isLogin) {
        loginResponse(YES,nil);
        return;
    }
    [[SLHudView sharedHUD] showHUD];
    JXALogMsg(@"转圈8");
    JX_APPKEY = [JXIMClient appkey];
    JXDebugAssert(JX_APPKEY);

    NSDictionary *clientConfig = [JXIMClient clientConfig];
    NSString *cid = [clientConfig objectForKey:@"cid"];
    
    if ([cid length]) {
        if (![cid isEqualToString:[self mcsCid:JX_APPKEY]]) {
//            [self clearAccount];
        }

        void (^regCallback)(JXError *, NSString *) = ^(JXError *error, NSString *token) {
            if (!error || error.errorCode == JXErrorTypeUsernameExist) {
                [self loginWithCid:cid responseObject:loginResponse];
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                [sJXHUD showMessage:[error getLocalDescription] duration:1.6];
            });
        };

        NSString *mcsAccount = [self mcsAccountForApp:JX_APPKEY];
        if (!mcsAccount.length) {
            [sClient.loginManager registerWithConfig:[JXIMClient clientConfig]
                                            callback:regCallback];
        } else {
            [self loginWithCid:cid responseObject:loginResponse];
        }
        return;
    }
     
    [self loginWithAppKey:[JXIMClient appkey] responseObject:loginResponse];
}

/**
 通过appkey随机生成账号登陆
 @param appKey
 @param loginResponse
 */
- (void)loginWithAppKey:(NSString *)appKey responseObject:(JXUserActiveResponseBlock)loginResponse {
    
    JXDebugAssert(appKey);
    
    self.loginResponse = loginResponse;
    JXError *error = [sClient registerSDKWithAppKey:appKey];
    if (error) {
        loginResponse(NO, error);
        return;
    }

    JX_APPKEY = appKey;
    __block NSString *mcsAccount = [self mcsAccountForApp:appKey];
    __block NSString *mcsPassword;

    void (^regCallback)(JXError *) = ^(JXError *error) {
        if (error.errorCode == JXErrorTypeUsernameExist) {
            [self clearAccount];
            [self loginWithAppKey:appKey responseObject:loginResponse];
        } else if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (self.loginResponse) {
                    self.loginResponse(NO, error);
                }
            });
        } else {
            [self loginWithUserName:mcsAccount password:mcsPassword responseObject:loginResponse];
        }
    };
    // 账号没有缓存则重新生成
    if (!mcsAccount.length) {
        mcsAccount = [self generateMCSUsername];
        mcsPassword = [self mcsPasswordForAccount:mcsAccount];
        [self registerWithUserName:mcsAccount password:mcsPassword callback:regCallback];
    } else {
        mcsPassword = [self mcsPasswordForAccount:mcsAccount];
        [self loginWithUserName:mcsAccount password:mcsPassword responseObject:loginResponse];
    }
}

// 必须要注册appkey才能调用该方法
- (void)loginWithUserName:(NSString *)userName
                    token:(NSString *)token
               customerId:(NSString *)customerId
           responseObject:(JXUserActiveResponseBlock)loginResponse {
    self.loginResponse = loginResponse;
    self.isLogin = NO;
    [sClient.loginManager loginWithUserName:userName token:token customerId:customerId];
}

// 必须要注册appkey才能调用该方法
- (void)loginWithShortToken:(NSString *)token
           responseObject:(JXUserActiveResponseBlock)loginResponse {
    self.loginResponse = loginResponse;
    self.isLogin = NO;
    [sClient.loginManager loginWithShortToken:token];
}

- (void)loginWithCid:(NSString *)cid responseObject:(JXUserActiveResponseBlock)loginResponse {
    self.loginResponse = loginResponse;
    self.isLogin = NO;
    //把cid存起来
    [[NSUserDefaults standardUserDefaults] setObject:cid
                                              forKey:@"cachedCid"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    [sClient.loginManager loginWithShortToken:cid.jxmd5String];
}

// 必须要注册appkey才能调用该方法
- (void)loginWithUserName:(NSString *)userName
                 password:(NSString *)password
           responseObject:(JXUserActiveResponseBlock)loginResponse {
    self.loginResponse = loginResponse;
    self.isLogin = NO;
    [sClient.loginManager loginWithUserName:userName password:password];
}

/**
 退出登录
 */
- (void)logoutWithResponseBlock:(JXUserActiveResponseBlock)logoutResponse {
    self.logoutResponseBlock = logoutResponse;
//    [sJXHUD showMessageWithActivityIndicatorView:nil];
    [JXMCSUserManager sharedInstance].dataSource = nil;
    [sClient.loginManager logout];
}

/**
 请求服务客服服务
 @param navC current navigationController
 */
- (void)requestCSForUI:(UINavigationController *)navC {
    [self requestCSForUI:navC witConfig:[JXMcsChatConfig defaultConfig]];
}

- (void)requestCSForUI:(UINavigationController *)navC agentMail:(NSString *)agentMail {
    self.nav = navC;
    JXWorkgroup *service = [sClient.mcsManager activeService];
    UIViewController *nextVC;
    if (service && service.status != JXMCSUserStatusInRobot) {
        nextVC = [[JXMcsChatViewController alloc] initWithWorkgroup:service agentJID:nil workgroups:nil];
        nextVC.hidesBottomBarWhenPushed = YES;
        [navC pushViewController:nextVC animated:IOSVersion > 8.0];
        return;
    }
    //1、先调rest接口拿到专属客服当前登录的技能组
    [sClient.mcsManager getExclusiveAgentOnServiceWithAgentMail:agentMail];
}

- (void)requestCSForUI:(UINavigationController *)navC witConfig:(JXMcsChatConfig *)config {
    _config = config;
//     [sJXHUD showMessageWithActivityIndicatorView:nil];
    
    _originNavImage = [navC.navigationBar backgroundImageForBarMetrics:UIBarMetricsDefault];
    _originNavAttributes = navC.navigationBar.titleTextAttributes;
    
//    if ([JXIMClient clientConfig]) { // 在
        if ([JXIMClient clientConfig]) {
            [sClient.mcsManager updateVisitorInfo:[JXIMClient clientConfig]];
            [JXIMClient clearClientConfig];
        } else {
            [sClient.mcsManager updateVisitorInfo:[NSDictionary dictionary]];
        }
//    }
//    _evaluation = [sClient.mcsManager fetchEvaluationConfigSync];
//    _quickQuestions = [sClient.mcsManager fetchQuickQuestionsSync];
//    _sensitiveWords = [sClient.mcsManager fetchSensitiveWordsSync];
//    _robotNotSatisfyReasons = [sClient.mcsManager fetchRobotNotSatisfyReasonSync];
//    _commonQuestions = [sClient.mcsManager fetchCommonQuestionsSync];

    JXWorkgroup *service = [sClient.mcsManager activeService];
    UIViewController *nextVC;
    if (service && service.status != JXMCSUserStatusInRobot) {
//        // 1. 查找当前是否已显示目标页
//        if ([self isJXMcsViewControllerVisible]) {//当前控制器的最上一个页面就是mcsviewcontroller，什么都不用做
//            return;
//        }
//        // 2. 查找导航栈中是否存在实例
//        JXMcsChatViewController *existingVC = [self findExistingJXMcsViewControllerInNavigationStackWithNav:navC];
//         if (existingVC) {
////             // 直接 Pop 回该页面
////             [navC popToViewController:existingVC animated:YES];
//             // 1. 获取当前导航控制器
//             UINavigationController *navigationController = navC;
//
//             // 2. 过滤掉导航栈中所有旧的 JXMcsChatViewController 实例
//             NSMutableArray<UIViewController *> *newViewControllers = [NSMutableArray array];
//             for (UIViewController *vc in navigationController.viewControllers) {
//                 if (![vc isKindOfClass:[JXMcsChatViewController class]]) {
//                     [newViewControllers addObject:vc]; // 保留非聊天页面的控制器
//                 }
//             }
//
//             // 3. 创建新的聊天页实例
//             nextVC = [[JXMcsChatViewController alloc] initWithWorkgroup:service agentJID:nil workgroups:nil];
//             nextVC.hidesBottomBarWhenPushed = YES;
//
//             // 4. 将新实例添加到栈顶
//             [newViewControllers addObject:nextVC];
//
//             // 5. 更新导航栈（无动画直接替换，或使用动画）
//             [navigationController setViewControllers:newViewControllers animated:YES]; // 根据需求选择是否动画
//             
//             
//             
//             
//             
//             return;
//         }
//        // 3. 不存在则创建新实例并跳转
//        nextVC = [[JXMcsChatViewController alloc] initWithWorkgroup:service agentJID:nil workgroups:nil];
//        nextVC.hidesBottomBarWhenPushed = YES;
//        [navC pushViewController:nextVC animated:IOSVersion > 8.0];
        
        [self pushMcsChatviewControllerWithNav:navC andPushVC:nextVC andWorkGroup:service];
    } else {
//        [sJXHUD showMessageWithActivityIndicatorView:nil];
        __weak typeof(navC) weakNav = navC;
        [sClient.mcsManager fetchCustomServicesWithCallback:^(id responseObject, JXError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [sJXHUD hideHUD];
                [[SLHudView sharedHUD] hideHUD];
                JXALogMsg(@"关闭转圈1");
                if (!error) {
                    NSArray *workgrouplist = responseObject;
                    if (workgrouplist.count == 1) {
//                        JXMcsChatViewController *chatVC = [[JXMcsChatViewController alloc] initWithWorkgroup:workgrouplist.firstObject agentJID:nil workgroups:nil];
//                        chatVC.hidesBottomBarWhenPushed = YES;
//                        [weakNav pushViewController:chatVC animated:IOSVersion > 8.0];
                        
                        [self pushMcsChatviewControllerWithNav:weakNav andPushVC:nextVC andWorkGroup:workgrouplist.firstObject];
                        return;
                    } else if (workgrouplist.count == 0) {
                        sJXHUDMes(JXUIString(@"no workgroup tips"), 1.f);
                        return;
                    }
                    JXWorkgroupListController *workListVC = [[JXWorkgroupListController alloc] init];
                    workListVC.workgroupList = workgrouplist;
                    workListVC.hidesBottomBarWhenPushed = YES;
                    [weakNav pushViewController:workListVC animated:IOSVersion > 8.0];
                } else {
                    sJXHUDMes(JXUIString(@"fail to get workgroup tips"), 1.f);
                }
            });
        }];
    }
}

- (void)pushMcsChatviewControllerWithNav:(UINavigationController *)navC andPushVC:(UIViewController *)nextVC andWorkGroup:(JXWorkgroup *)service {
    if ([self isJXMcsViewControllerVisible]) {//当前控制器的最上一个页面就是mcsviewcontroller，什么都不用做
        return;
    }
    // 2. 查找导航栈中是否存在实例
    JXMcsChatViewController *existingVC = [self findExistingJXMcsViewControllerInNavigationStackWithNav:navC];
     if (existingVC) {
//             // 直接 Pop 回该页面
//             [navC popToViewController:existingVC animated:YES];
         // 1. 获取当前导航控制器
         UINavigationController *navigationController = navC;

         // 2. 过滤掉导航栈中所有旧的 JXMcsChatViewController 实例
         NSMutableArray<UIViewController *> *newViewControllers = [NSMutableArray array];
         for (UIViewController *vc in navigationController.viewControllers) {
             if (![vc isKindOfClass:[JXMcsChatViewController class]]) {
                 [newViewControllers addObject:vc]; // 保留非聊天页面的控制器
             }
         }

         // 3. 创建新的聊天页实例
         nextVC = [[JXMcsChatViewController alloc] initWithWorkgroup:service agentJID:nil workgroups:nil];
         nextVC.hidesBottomBarWhenPushed = YES;

         // 4. 将新实例添加到栈顶
         [newViewControllers addObject:nextVC];

         // 5. 更新导航栈（无动画直接替换，或使用动画）
         [navigationController setViewControllers:newViewControllers animated:YES]; // 根据需求选择是否动画
        
         return;
     }
    // 3. 不存在则创建新实例并跳转
    nextVC = [[JXMcsChatViewController alloc] initWithWorkgroup:service agentJID:nil workgroups:nil];
    nextVC.hidesBottomBarWhenPushed = YES;
    [navC pushViewController:nextVC animated:IOSVersion > 8.0];
}
#pragma mark -查找是否存在mcschatviewcontroller
// 获取当前显示的 ViewController（支持导航控制器、标签栏、模态弹出等）
- (UIViewController *)topVisibleViewController {
    UIViewController *rootVC = [UIApplication sharedApplication].keyWindow.rootViewController;
    return [self findTopViewController:rootVC];
}

// 递归查找顶层控制器
- (UIViewController *)findTopViewController:(UIViewController *)vc {
    if ([vc isKindOfClass:[UINavigationController class]]) {
        // 处理导航控制器
        return [self findTopViewController:[(UINavigationController *)vc visibleViewController]];
    } else if ([vc isKindOfClass:[UITabBarController class]]) {
        // 处理标签栏控制器
        return [self findTopViewController:[(UITabBarController *)vc selectedViewController]];
    } else if (vc.presentedViewController) {
        // 处理模态弹出的控制器
        return [self findTopViewController:vc.presentedViewController];
    } else {
        return vc;
    }
}

// 检查当前是否在目标页面
- (BOOL)isJXMcsViewControllerVisible {
    UIViewController *topVC = [self topVisibleViewController];
    return [topVC isKindOfClass:[JXMcsChatViewController class]];
}

// 查找导航栈中是否存在 JXMcsViewController
- (JXMcsChatViewController *)findExistingJXMcsViewControllerInNavigationStackWithNav:(UINavigationController*)navVC {
    // 假设 navigationController 是当前的 UINavigationController 实例
    UINavigationController *navigationController = navVC; // 或其他已知的导航控制器

    // 遍历栈中的控制器
    for (UIViewController *vc in navigationController.viewControllers) {
        if ([vc isKindOfClass:[JXMcsChatViewController class]]) {
            JXMcsChatViewController *targetVC = (JXMcsChatViewController *)vc;
            // 找到目标控制器
            return targetVC;
            break;
        }
    }
    
    return nil;
}
//#######################


// UI加载线上下单
- (void)createOrderOnlineForUI:(UIViewController *)vc workgroup:(JXWorkgroup *)workgroup {
    NSString *urlString = [sClient.mcsManager createOrderURL:workgroup].absoluteString;
    NSString *lang = [[JXLocalizeHelper sharedLocalSystem] getLanguage];
    if ([lang length]) {
        urlString = [NSString stringWithFormat:@"%@&lang=%@", urlString, lang];
    }
    JXALogMsg(@"load: %@", urlString);
    JXWebViewController *webVC = [[JXWebViewController alloc] init];
    webVC.title = JXUIString(@"online creat order");
    webVC.netString = urlString;
    webVC.isModal = YES;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:webVC];
//    if ([JXMCSUserManager sharedInstance].config.navColor) {
//        UIImage *image = [UIImage imageWithColor:[JXMCSUserManager sharedInstance].config.navColor];
//        [nav.navigationBar setBackgroundImage:image
//                                forBarMetrics:(UIBarMetricsDefault)];
//    }
//    [nav.navigationBar setTitleTextAttributes:@{
//                                                NSForegroundColorAttributeName :[JXMCSUserManager sharedInstance].config.navTitleColor,
//                                                NSFontAttributeName : [JXMCSUserManager sharedInstance].config.navFont
//                                                }];

    @try {
        nav.modalPresentationStyle = 0;
        [vc presentViewController:nav animated:YES completion:nil];
    } @catch (NSException *exception) {
        JXALogMsg(@"%@", exception.reason);
    }
}

// UI调用请求客服api
- (void)requestCSForUI:(UINavigationController *)navC indexPath:(NSInteger)indexPath {
    [self requestCSForUI:navC];
}

- (void)requestCSForUI:(UINavigationController *)navC withPageTitle:(NSString *)pageTitle andPageUrl:(NSString *)pageUrl {
    _config = [JXMcsChatConfig defaultConfig];
//     [sJXHUD showMessageWithActivityIndicatorView:nil];
    [[SLHudView sharedHUD] showHUD];
    JXALogMsg(@"转圈9");

    _originNavImage = [navC.navigationBar backgroundImageForBarMetrics:UIBarMetricsDefault];
    _originNavAttributes = navC.navigationBar.titleTextAttributes;

    //    if ([JXIMClient clientConfig]) { // 在
    if ([JXIMClient clientConfig]) {
        [sClient.mcsManager updateVisitorInfo:[JXIMClient clientConfig]];
        [JXIMClient clearClientConfig];
    } else {
        [sClient.mcsManager updateVisitorInfo:[NSDictionary dictionary]];
    }
    //    }
//    _evaluation = [sClient.mcsManager fetchEvaluationConfigSync];
//    _quickQuestions = [sClient.mcsManager fetchQuickQuestionsSync];
//    _sensitiveWords = [sClient.mcsManager fetchSensitiveWordsSync];
//    _robotNotSatisfyReasons = [sClient.mcsManager fetchRobotNotSatisfyReasonSync];
//    _commonQuestions = [sClient.mcsManager fetchCommonQuestionsSync];

    JXWorkgroup *service = [sClient.mcsManager activeService];
    UIViewController *nextVC;
    if (service && service.status != JXMCSUserStatusInRobot) {
        nextVC = [[JXMcsChatViewController alloc] initWithWorkgroup:service pageTitle:pageTitle andPageUrl:pageUrl];
        nextVC.hidesBottomBarWhenPushed = YES;
        [navC pushViewController:nextVC animated:IOSVersion > 8.0];
    } else {
//        [sJXHUD showMessageWithActivityIndicatorView:nil];
        __weak typeof(navC) weakNav = navC;
        [sClient.mcsManager fetchCustomServicesWithCallback:^(id responseObject, JXError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
//                [sJXHUD hideHUD];
                [[SLHudView sharedHUD] hideHUD];
                JXALogMsg(@"关闭转圈14");
                if (!error) {
                    NSArray *workgrouplist = responseObject;
                    if (workgrouplist.count == 1) {
                        JXMcsChatViewController *chatVC = [[JXMcsChatViewController alloc] initWithWorkgroup:workgrouplist.firstObject pageTitle:pageTitle andPageUrl:pageUrl];
                        chatVC.hidesBottomBarWhenPushed = YES;
                        [weakNav pushViewController:chatVC animated:IOSVersion > 8.0];
                        return;
                    } else if (workgrouplist.count == 0) {
                        sJXHUDMes(JXUIString(@"no workgroup tips"), 1.f);
                        return;
                    }
                    JXWorkgroupListController *workListVC = [[JXWorkgroupListController alloc] init];
                    workListVC.workgroupList = workgrouplist;
                    workListVC.pageTitle = pageTitle;
                    workListVC.pageUrl = pageUrl;
                    workListVC.hidesBottomBarWhenPushed = YES;
                    [weakNav pushViewController:workListVC animated:IOSVersion > 8.0];
                } else {
                    sJXHUDMes(JXUIString(@"fail to get workgroup tips"), 1.f);
                }
            });
        }];
    }

}

// UI加载在线留言
- (void)leaveMessageOnlineForUI:(UIViewController *)vc workgroup:(JXWorkgroup *)workgroup {
    NSString *urlString = [sClient.mcsManager leaveMessageURL:workgroup].absoluteString;
    NSString *type;
    NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
  if (cachedType.length) {
      type = cachedType;
  } else {
      type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
  }
    if ([type isEqualToString:@"zhchangan"]) {
        urlString = [urlString stringByReplacingOccurrencesOfString:@"jiaxin-phone" withString:@"shenlan-phone"];
    }
//    NSString *lang = [[JXLocalizeHelper sharedLocalSystem] getLanguage];
//    if ([lang length]) {
//        urlString = [NSString stringWithFormat:@"%@&lang=%@", urlString, lang];
//    }
    //深蓝写死多语言语种为中文
    urlString = [NSString stringWithFormat:@"%@&lang=%@", urlString, @"zh-Hans"];
    
    JXALogMsg(@"load: %@", urlString);
    JXLeaveMessageViewController *webVC = [[JXLeaveMessageViewController alloc] init];
//    JXLocationWebController *webVC = [[JXLocationWebController alloc] init];
    webVC.title = JXUIString(@"leave message");
    webVC.netString = urlString;
    [vc.navigationController pushViewController:webVC animated:YES];
    
    
    
//    webVC.isModal = YES;
//    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:webVC];
//    if ([JXMCSUserManager sharedInstance].config.navColor) {
//        UIImage *image = [UIImage imageWithColor:[JXMCSUserManager sharedInstance].config.navColor];
//        [nav.navigationBar setBackgroundImage:image
//                                forBarMetrics:(UIBarMetricsDefault)];
//    }
//    [nav.navigationBar setTitleTextAttributes:@{
//                                              NSForegroundColorAttributeName :[JXMCSUserManager sharedInstance].config.navTitleColor,
//                                              NSFontAttributeName : [JXMCSUserManager sharedInstance].config.navFont
//                                               }];
//
//    @try {
//        nav.modalPresentationStyle = 0;
//        [vc presentViewController:nav animated:YES completion:nil];
       
//    } @catch (NSException *exception) {
//        JXLog(@"%@", exception.reason);
//    }
}

/**
 消息箱未读消息数
 */
- (NSInteger)getTheunreadMessageCount {
//    if (_unreadMessageCount >= 0) {
//        return _unreadMessageCount;
//    }
    NSString *api = [NSString stringWithFormat:@"visitor/msgbox/getUnreadCount?username=%@",
                                               [sClient.loginManager username]];
    NSURL *url = [JXRestUtil getRestURLWithAppName:nil andApi:api];
    NSMutableURLRequest *request = [JXRestUtil requestWithURL:url];
    id response = nil;
    NSError *error = nil;
    [JXRestUtil sendSyncRequest:request withRes:&response error:&error];
    if (error || [response[@"code"] integerValue] != 200) {
        _unreadMessageCount = -1;
    } else {
        _unreadMessageCount = [response[@"receipt"][@"unreadCount"] integerValue];
    }
    return _unreadMessageCount;
}

/**
 设置所有离线消息已读
 */
- (BOOL)setAllMessageRead {
    if (self.unreadMessageCount == 0) return YES;

    NSDictionary *params = @{ @"username" : [sClient.loginManager username] };
    NSURL *url = [JXRestUtil getRestURLWithAppName:nil andApi:@"visitor/msgbox/markAllAsRead"];
    NSMutableURLRequest *request = [JXRestUtil requestWithURL:url];
    request.HTTPMethod = @"PUT";
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:params
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:nil];
    id response = nil;
    NSError *error = nil;
    [JXRestUtil sendSyncRequest:request withRes:&response error:&error];
    if ([response[@"code"] integerValue] == 200) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [UIApplication sharedApplication].applicationIconBadgeNumber = 0;
        });
        self.unreadMessageCount = 0;
        return YES;
    } else {
        return NO;
    }
}

#pragma mark - rest API

+ (void)GETWithApi:(NSString *)api
              params:(NSDictionary *)params
        withCallBack:(JXRestCallback)callback {
    NSURL *url = [JXRestUtil getRestURLWithAppName:nil andApi:api];
    NSMutableString *urlString = [NSMutableString stringWithString:url.absoluteString];
    if (params && params.count > 0) {
        [urlString appendString:@"?"];
        for (NSString *key in params.allKeys) {
            [urlString appendString:[NSString stringWithFormat:@"%@=%@&", key, params[key]]];
        }
        [urlString deleteCharactersInRange:NSMakeRange(urlString.length - 1, 1)];
    }
    urlString = (NSMutableString *)[urlString
            stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSMutableURLRequest *request = [JXRestUtil requestWithURL:[NSURL URLWithString:urlString]];
    request.HTTPMethod = @"GET";
    [JXRestUtil sendRequest:request withCallback:callback];
}

+ (void)POSTWithApi:(NSString *)api
              params:(NSDictionary *)params
        withCallBack:(JXRestCallback)callback {
    NSURL *url = [JXRestUtil getRestURLWithAppName:nil andApi:api];
    NSMutableURLRequest *request = [JXRestUtil requestWithURL:url];
    if (params) {
        NSData *data = [NSJSONSerialization dataWithJSONObject:params options:0 error:nil];
        request.HTTPBody = data;
    }
    request.HTTPMethod = @"POST";
    [JXRestUtil sendRequest:request withCallback:callback];
}

+ (void)PUTWithApi:(NSString *)api
              params:(NSDictionary *)params
        withCallBack:(JXRestCallback)callback {
    NSURL *url = [JXRestUtil getRestURLWithAppName:nil andApi:api];
    NSMutableURLRequest *request = [JXRestUtil requestWithURL:url];
    if (params) {
        NSData *data = [NSJSONSerialization dataWithJSONObject:params options:0 error:nil];
        request.HTTPBody = data;
    }
    request.HTTPMethod = @"PUT";
    [JXRestUtil sendRequest:request withCallback:callback];
}

#pragma mark - account

/**
 清除账号
 */
- (void)clearAccount {
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:JX_APPKEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

/**
 保存账号
 @param account 账号
 */
- (void)saveAccount:(NSString *)account {
    [[NSUserDefaults standardUserDefaults] setObject:account forKey:JX_APPKEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)saveCid:(NSString *)cid {
    if (![cid length]) {
        return;
    }
    NSString *cidKey = [NSString stringWithFormat:@"%@|cid", JX_APPKEY];
    [[NSUserDefaults standardUserDefaults] setObject:cid forKey:cidKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (NSString *)mcsCid:(NSString *)appkey {
    NSString *cidKey = [NSString stringWithFormat:@"%@|cid", JX_APPKEY];
    return [[NSUserDefaults standardUserDefaults] objectForKey:cidKey];
}

/**
 已保存的账号
 */
- (NSString *)mcsAccountForApp:(NSString *)appkey {
    return [[NSUserDefaults standardUserDefaults] objectForKey:appkey];
}

/**
 已保存的密码
 */
- (NSString *)mcsPasswordForAccount:(NSString *)account {
    NSString *ret = [[NSUserDefaults standardUserDefaults] objectForKey:account];
    if (!ret.length) {
        ret = [self generateMCSPassword];
        [[NSUserDefaults standardUserDefaults] setObject:ret forKey:account];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    return ret;
}

/**
 生成随机账号
 */
- (NSString *)generateMCSUsername {
    long currentTimeTamp = [[NSDate date] timeIntervalSince1970];
    NSString *usernameString = [NSString stringWithFormat:@"mcsios%ld", currentTimeTamp];
    NSString *usernameResult = [usernameString
            stringByAppendingString:[NSString stringWithFormat:@"%d", arc4random_uniform(1000)]];
    return usernameResult;
}

/**
 生成随机密码
 */
- (NSString *)generateMCSPassword {
    int number = (arc4random() % 900000) + 100000;
    return [NSString stringWithFormat:@"%d", number];
}

#pragma mark - loginManagerDelegate


/**
 登陆成功回调
 */
- (void)didLoginSuccess {
    //获取评价类型(登录完成请求一次)
//    _evaluation = [sClient.mcsManager fetchEvaluationConfigSync];
//    _quickQuestions = [sClient.mcsManager fetchQuickQuestionsSync];
//    _sensitiveWords = [sClient.mcsManager fetchSensitiveWordsSync];
//    _robotNotSatisfyReasons = [sClient.mcsManager fetchRobotNotSatisfyReasonSync];
//    _commonQuestions = [sClient.mcsManager fetchCommonQuestionsSync];
//    if (!_robotNotSatisfyReasons.count) {
//        _robotNotSatisfyReasons = @[@"服务态度差",@"答非所问",@"回答不正确"];
//    }
    
    [sClient.mcsManager fetchEvaluationConfigWithCallback:^(id res, JXError *error) {
        if (res) {
            _evaluation = (JXMcsEvaluation *)res;
        }
    }];
    
    [sClient.mcsManager fetchCommonQuestionsWithCallback:^(id res, JXError *error) {
        if (res) {
            _commonQuestions = (NSArray *)res;
        }
    }];
    
    [sClient.mcsManager fetchSensitiveWordsWithCallback:^(id res, JXError *error) {
        if (res) {
            _sensitiveWords = (NSArray *)res;
        }
    }];

    [sClient.mcsManager fetchRobotNotSatisfyReasonWithCallback:^(id res, JXError *error) {
        if (res) {
            _robotNotSatisfyReasons = (NSArray *)res;
        }
    }];
    
    [sClient.mcsManager fetchLeavemessagesWithCallback:^(id res, JXError *error) {
        JXALogMsg(@"%@",res);
        NSDictionary *dic = (NSDictionary *)res;
        NSDictionary *dic1 = dic[@"channelConfig"];
        if( [dic1[@"leaveMsgMode"] isEqualToString:@"message"]) {
            _isInputLeavemessage = YES;
        } else {
            _isInputLeavemessage = NO;
        }
       
        _channelLeaveMessage = dic[@"channelLeaveMessage"];
        
        if (dic1[@"audioCallFlag"]) {
            _userSendAudioFlag = [dic1[@"audioCallFlag"] boolValue];
        }
        if (dic1[@"videoCallFlag"]) {
            _userSendVideoFlag = [dic1[@"videoCallFlag"] boolValue];
        }
        
    }];
    
  
    [self unreadMessageCount];
    
    [sClient.mcsManager getCurrentCountVoip];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.loginResponse /*&& !self.isLogin*/) {
            self.loginResponse(YES, nil);
            self.loginResponse = nil;
        }
        self.isLogin = YES;
        NSString * cid = [JXIMClient clientConfig][@"cid"];
        if (cid.length) {
            JXALogMsg(@"sClient.loginManager dic=%@",[sClient.loginManager username]);
            JXALogMsg(@"cid=%@",[JXIMClient clientConfig][@"cid"]);
            [self saveCid:[JXIMClient clientConfig][@"cid"]];
        } else {
            JXALogMsg(@"sClient.loginManager username=%@",[sClient.loginManager username]);
            [self saveAccount:[sClient.loginManager username]];
        }
        [kDefaultNotificationCenter postNotificationName:kNotification_loginSucess object:nil];
    });
}

// 登陆失败，若出现账号冲突则重新生成登陆账号
- (void)didLoginFailureWithError:(JXError *)error {
    WEAKSELF;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (error.errorCode == JXErrorTypeUserRemoved ||
            error.errorCode == JXErrorTypePasswordModified ||
            error.errorCode == JXErrorTypeLoginInvalidUsernameOrPassword ||
            error.errorCode == JXErrorTypeLoginUserNameNotExist) {
            [weakSelf clearAccount];
            [weakSelf loginWithCallback:weakSelf.loginResponse];
//            [weakSelf loginWithAppKey:JX_APPKEY responseObject:weakSelf.loginResponse];
            return;
        }
        weakSelf.loginResponse(NO, error);
    });
}

/**
 登出成功回调
 */
- (void)didLogoutSuccess {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.isLogin = NO;

        self->_unreadMessageCount = -1;

        if (self.logoutResponseBlock) {
            self.logoutResponseBlock(YES, nil);
        }
    });
}

- (void)didConnectionChanged:(BOOL)isConnected withError:(JXError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.isLogin = isConnected;
        if (!isConnected) {
            [kDefaultNotificationCenter postNotificationName:kNotification_disConnected object:nil];
        }
    });
}

// 被强制下线
- (void)didForceLogoutWithError:(JXError *)error {
    if (self.logoutResponseBlock) {
        self.logoutResponseBlock(NO, error);
    }
}

#pragma mark - JXMCSManagerDelegate

//// 接受到坐席离线消息
//- (void)didReceiveAgentLeaveMessage:(NSDictionary *)info {
//    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
//    self.unreadMessageCount++;
//}

//获取到专属客服信息
- (void)didGetExclusiveAgentInfo:(NSDictionary *)info {
    /*
     response:
     {"code":200,"orgName":"cm5vdddja2vtoq",
     "workgroupJIDNode":"cm5vdddja2vtoq#xgs077_service",
     "agentJIDNode":"cm5vdddja2vtoq#mcs_3dceddddec3e651160156f7478460824",
     "timestamp":1521434552678}*/
    NSString *workgroupJIDNode = info[@"workgroupJIDNode"];
    NSString *agentJIDNode = info[@"agentJIDNode"];
    if (workgroupJIDNode.length) {
        NSRange range = [workgroupJIDNode rangeOfString:@"_"];
        NSString *workGroupName = [workgroupJIDNode substringFromIndex:(range.location + 1)];
        [sClient.mcsManager fetchAllCustomServicesWithCallback:^(id responseObject, JXError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (!error) {
                    NSArray *workgrouplist = responseObject;
                    self.workgroups = workgrouplist;
                    for (JXWorkgroup *workgroup in workgrouplist) {
                        if ([workgroup.serviceID isEqualToString:workGroupName]) {
                            JXMcsChatViewController *chatVC = [[JXMcsChatViewController alloc] initWithWorkgroup:workgroup agentJID:agentJIDNode workgroups:workgrouplist];
                            chatVC.hidesBottomBarWhenPushed = YES;
                            [self.nav pushViewController:chatVC animated:IOSVersion > 8.0];
                            return;
                        }
                    }
                } else {
                }
            });
        }];
    } else {
        //获取IM路由
        NSString *suborgId;//由外界传入
        NSString *channelNo; //由外界传入
    [sClient.mcsManager getIMRoutesWithSuborgId:suborgId channelNo:channelNo hasExclusive:NO];
    }


}

- (void)didGetIMRoutesInfo:(NSDictionary *)info {
    if (self.workgroups) {
        dispatch_async(dispatch_get_main_queue(), ^{
            JXMcsChatViewController *chatVC = [[JXMcsChatViewController alloc] initWithIMInfo:info workgroups:self.workgroups];
            chatVC.hidesBottomBarWhenPushed = YES;
            [self.nav pushViewController:chatVC animated:IOSVersion > 8.0];
        });
    } else {
        [sClient.mcsManager fetchAllCustomServicesWithCallback:^(id responseObject, JXError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (!error) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSArray *workgrouplist = responseObject;
                        self.workgroups = workgrouplist;
                        JXMcsChatViewController *chatVC = [[JXMcsChatViewController alloc] initWithIMInfo:info workgroups:self.workgroups];
                        chatVC.hidesBottomBarWhenPushed = YES;
                        [self.nav pushViewController:chatVC animated:IOSVersion > 8.0];
                    });
                }
            });
        }];
    }
}

@end
