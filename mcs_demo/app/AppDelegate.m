//
//  AppDelegate.m
//

#import "AppDelegate.h"

#import "JXLoginViewController.h"
#import "JXTabBarController.h"
#import "JXMCSUserManager.h"
#import "JXLocalPushManager.h"
#import "JXItemDetailViewController.h"
//#import "CABaseNavigationController.h"

//static NSString *APPKEY = @"adl2mwv6cnvtcw#xgs093#10001";
//static NSString *APPKEY = @"cgdsatv5djrkzq#zxkf363#10001";
static NSString *APPKEY = nil;

@interface AppDelegate ()<UNUserNotificationCenterDelegate>
@property (nonatomic,assign) UIBackgroundTaskIdentifier bgTask;
@property (nonatomic, strong) NSTimer *bgTimer;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
        didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
//    [self redirectLogToFile];
//       NSLog(@"App 启动，日志开始记录");   //这条日志会被写入文件
    
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor whiteColor];
    // optional
    [self setupDefaultUI];

    // show your own main view
    [self showMainView];
//    [JXMCSUserManager sharedInstance].config.showMsgBoxItem = NO;
    
    // 获取通知中心实例
        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        center.delegate = self; // 设置代理
        
        // 请求通知权限（弹窗提示用户）
        [center requestAuthorizationWithOptions:(UNAuthorizationOptionAlert | UNAuthorizationOptionSound | UNAuthorizationOptionBadge)
                             completionHandler:^(BOOL granted, NSError * _Nullable error) {
            if (granted) {
                NSLog(@"通知权限已授权");
            } else {
                NSLog(@"通知权限被拒绝");
            }
        }];
        
    [self resetDisplayMode];
    [self logScreenInfo];
   

    return YES;
}

- (void)logScreenInfo {
    UIScreen *screen = [UIScreen mainScreen];
    NSLog(@"【屏幕诊断】");
    NSLog(@"尺寸: %@", NSStringFromCGRect(screen.bounds));
    NSLog(@"原生尺寸: %@", NSStringFromCGRect(screen.nativeBounds));
    NSLog(@"缩放因子: %.2f", screen.scale);
    NSLog(@"当前模式: %@", screen.currentMode);
    NSLog(@"方向: %ld", (long)[UIApplication sharedApplication].statusBarOrientation);
    // 检查是否放大模式
    if ([UIScreen mainScreen].nativeScale > [UIScreen mainScreen].scale) {
        NSLog(@"⚠️ 当前处于显示放大模式");
    }
}

- (void)resetDisplayMode {
    UIScreen *screen = [UIScreen mainScreen];
    for (UIScreenMode *mode in screen.availableModes) {
        if (CGSizeEqualToSize(mode.size, screen.nativeBounds.size)) {
            screen.currentMode = mode;
            break;
        }
    }
}

// 将日志写入文件
- (void)redirectLogToFile {
//    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
//    NSString *documentsDirectory = [paths objectAtIndex:0];
//    NSString *logPath = [documentsDirectory stringByAppendingPathComponent:@"app.log"];
//    
//    // 如果文件不存在则创建
//    if (![[NSFileManager defaultManager] fileExistsAtPath:logPath]) {
//        [[NSFileManager defaultManager] createFileAtPath:logPath contents:nil attributes:nil];
//    }
//    
//    // 重定向 NSLog 输出到文件
//    freopen([logPath cStringUsingEncoding:NSASCIIStringEncoding], "a+", stderr);
}

- (void)showMainView {
    _rootVC = [[JXTabBarController alloc] init];
    self.window.rootViewController = _rootVC;
    [self.window makeKeyAndVisible];

    if ([APPKEY length]) {
        // if appkey is not empty, auto login
        [[JXMCSUserManager sharedInstance] loginWithCallback:^(BOOL success, id response) {
            //
        }];
        return;
    }

    // optional, for demo only
    dispatch_async(dispatch_get_main_queue(), ^{
        JXLoginViewController *loginVC = [[JXLoginViewController alloc] init];
        UINavigationController *loginNav =
                [[UINavigationController alloc] initWithRootViewController:loginVC];
//        UINavigationController *loginNav = [[CABaseNavigationController alloc] initWithRootViewController:loginVC];
        loginNav.modalPresentationStyle = 0;
        [_rootVC presentViewController:loginNav
                              animated:YES
                            completion:^{
                            }];
    });
}

#pragma mark - RemoteNotificationWithDeviceToken

- (void)application:(UIApplication *)application
        didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [sClient bindDeviceToken:deviceToken];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    application.applicationIconBadgeNumber = 0;
}

- (void)application:(UIApplication *)application didReceiveLocalNotification:(UILocalNotification *)notification {
    NSDictionary *userInfo = notification.userInfo;
    NSLog(@"点击推送");
        [[JXLocalPushManager sharedInstance] didReceiveLocalNotification:notification] ;

}

/*
 1.开启后台模式
 2.调用completionHandler,告诉系统你现在是否有新的数据更新
 3.userInfo添加一个字段:"content-available" : "1" : 只要添加了该字段,接受到通知都会在后台运行
 */
- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler {
    NSLog(@"%@", userInfo);
    completionHandler(UIBackgroundFetchResultNewData);
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void (^)(void))completionHandler {
    NSDictionary *userinfo = response.notification.request.content.userInfo;
    NSLog(@"userinfo1 = %@",userinfo);
    NSLog(@"点击推送消息");
    
    
    // set your own app key here
    NSDictionary *config =
            @{
              @"cid" : @"13456788765",
              @"crm": @{
                    @"name": @"采蘑菇",
                    @"province": @"广东省",
                    @"city": @"广州市",
                    @"remark": @"帅哥4一个",
                    @"mobile": @"13565432346"
              }
               };
    
    
    [sClient initializeSDKWithAppKey:@"edk4zhnicxdtbw#qmtllzx861#10002"
                    andLaunchOptions:nil
                           andConfig:config];
//    [sJXHUD showMessageWithActivityIndicatorView:@"正在登录..."];
    [[SLHudView sharedHUD] showHUD];
    [[JXMCSUserManager sharedInstance] loginWithCallback:^(BOOL success, id responseObject) {
        if (success) {
            [sJXHUD hideHUD];
            [[SLHudView sharedHUD] hideHUD];
            UIViewController *topViewcontroller = [self topViewController];
            [[JXMCSUserManager sharedInstance] requestCSForUI:topViewcontroller.navigationController];
        } else {
            JXError *error = responseObject;
            [sJXHUD showMessage:[error getLocalDescription] duration:1.f];
        }
    }];

}

//本地推送会走这个方法
- (void)userNotificationCenter:(UNUserNotificationCenter *)center
       willPresentNotification:(UNNotification *)notification
         withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler {

    UNNotificationRequest *request = notification.request;
    UNNotificationContent *content = request.content;
    NSDictionary *userInfo = content.userInfo;
    //这个userinfo是调本地推送的时候传的，可以传任意字典
    NSLog(@"userinfo = %@",userInfo);
//    if ([userInfo[@"source"] isEqualToString:@"JXMCS"]) {
        completionHandler(UNNotificationPresentationOptionBadge
                          | UNNotificationPresentationOptionSound
                          | UNNotificationPresentationOptionAlert);
//    }

}

//- (void)applicationDidEnterBackground:(UIApplication *)application {
//    [[UIApplication sharedApplication] beginBackgroundTaskWithExpirationHandler:nil];//开启后台任务
//}
//
//- (void)applicationWillEnterForeground:(UIApplication *)application {
//    [[UIApplication sharedApplication] endBackgroundTask:UIBackgroundTaskInvalid];//结束后台任务
//}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    [self comeToBackground];

}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    //回到前台将用到的timer销毁，很重要
    [self.bgTimer invalidate];
    self.bgTimer = nil;
    [[UIApplication sharedApplication] endBackgroundTask:self.bgTask];
    self.bgTask = UIBackgroundTaskInvalid;
}

#pragma mark - other

- (void)setupDefaultUI {
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowColor = [UIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:0.8];
    shadow.shadowOffset = CGSizeMake(0, 0);
    [[UINavigationBar appearance] setTitleTextAttributes:@{
        NSForegroundColorAttributeName : JXColorWithRGB(100, 100, 100),
//        NSFontAttributeName : [UIFont boldSystemFontOfSize:20.0],
        NSShadowAttributeName : shadow
    }];
//    [[UINavigationBar appearance] setBackgroundImage:JXImage(@"basicNav")
//                                       forBarMetrics:UIBarMetricsDefault];

}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url
  sourceApplication:(NSString *)sourceApplication annotation:(id)annotation {
    JXTabBarController *rootTB = (JXTabBarController *)self.window.rootViewController;
    if(url){

        //根据传过来的url的host进行一些操作
        if ([[url host] isEqualToString:@"openBSecondPage"]) {
            //跳转到第二个界面
            //            [self performSegueWithIdentifier:@"second" sender:nil];
            rootTB.selectedIndex = 1;
        } else if ([[url host] isEqualToString:@"openShangpinPage"]) {
            rootTB.selectedIndex = 0;
            UINavigationController * mainVC = rootTB.childViewControllers[rootTB.selectedIndex];
            JXItemDetailViewController *item = [[JXItemDetailViewController alloc] init];
            item.selectedIndexPath = 1;
            [mainVC pushViewController:item animated:YES];
        }
    }
    return YES;
}

-(void)comeToBackground {
    //初始化一个后台任务BackgroundTask，这个后台任务的作用就是告诉系统当前app在后台有任务处理，需要时间
    self.bgTask = [[UIApplication sharedApplication] beginBackgroundTaskWithExpirationHandler:^{
        [[UIApplication sharedApplication] endBackgroundTask:self.bgTask];
        self.bgTask = UIBackgroundTaskInvalid;
    }];

    //开启定时器 不断向系统请求后台任务执行的时间
    self.bgTimer = [NSTimer scheduledTimerWithTimeInterval:25.0 target:self selector:@selector(makeMoreTime) userInfo:nil repeats:YES];
    [self.bgTimer fire];
}

-(void)makeMoreTime {
    //如果系统给的剩余时间小于60秒 就终止当前的后台任务，再重新初始化一个后台任务，重新让系统分配时间，这样一直循环下去，保持APP在后台一直处于active状态。
    if ([UIApplication sharedApplication].backgroundTimeRemaining < 60) {
        [[UIApplication sharedApplication] endBackgroundTask:self.bgTask];
        self.bgTask = [[UIApplication sharedApplication] beginBackgroundTaskWithExpirationHandler:^{
            [[UIApplication sharedApplication] endBackgroundTask:self.bgTask];
            self.bgTask = UIBackgroundTaskInvalid;
        }];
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
@end
