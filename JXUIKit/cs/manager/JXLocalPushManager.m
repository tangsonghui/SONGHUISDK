//
//  JXLocalPushManager.m
//

#import "JXLocalPushManager.h"
#import "JXChatViewController.h"
#import "JXMsgBoxViewController.h"

#define JXMCSPush @"JXMCS"

@interface JXLocalPushManager () {
    NSInteger unreadNum;
}

@property(nonatomic, strong) UIView *localPushView;

@end

@implementation JXLocalPushManager

+ (JXLocalPushManager *)sharedInstance {
    static JXLocalPushManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[JXLocalPushManager alloc] init];
    });
    return sharedInstance;
}

//注册本地推送
- (void)registerLocalNotification {
//    UIApplication *application = [UIApplication sharedApplication];
//    if ([application respondsToSelector:@selector(registerUserNotificationSettings:)]) {
//        [application
//                registerUserNotificationSettings:
//                        [UIUserNotificationSettings settingsForTypes:UIUserNotificationTypeAlert |
//                                                                     UIUserNotificationTypeBadge |
//                                                                     UIUserNotificationTypeSound
//                                                          categories:nil]];
//    }
}

//接收到本地通知的回调
- (void)didReceiveLocalNotification:(UILocalNotification *)notification {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (notification.alertBody == nil) {
            return;
        }
        if (![[self topViewController] isKindOfClass:[JXChatViewController class]] &&
            [UIApplication sharedApplication].applicationState == UIApplicationStateActive) {
            UILabel *label = [self.localPushView viewWithTag:3];
            label.text = notification.alertBody;
            AudioServicesPlayAlertSound(kSystemRemindVoiceTypeMessage);
            [UIView animateWithDuration:0.5
                    delay:0.5
                    options:UIViewAnimationOptionTransitionFlipFromTop
                    animations:^{
                        self.localPushView.transform = CGAffineTransformMakeTranslation(0, 65);
                    }
                    completion:^(BOOL finished) {
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)),
                                       dispatch_get_main_queue(), ^{
                                           [UIView animateWithDuration:0.5
                                                            animations:^{
                                                                self.localPushView.transform =
                                                                        CGAffineTransformIdentity;
                                                            }];
                                       });
                    }];
        }
    });
    
}

- (void)resetApplicationIconBadgeNumber {
    
    dispatch_async(dispatch_get_main_queue(), ^{
        UIApplication *app = [UIApplication sharedApplication];
        app.applicationIconBadgeNumber = 0;
        // 获得 UIApplication
        self->unreadNum = 0;
        //获取本地推送数组
        NSArray *localArray = [app scheduledLocalNotifications];
        if (localArray) {
            for (UILocalNotification *noti in localArray) {
                [app cancelLocalNotification:noti];
            }
        }
    });
   
}

- (void)scheduleLocalNotificationWithSession:(id)session {
    UILocalNotification *notification = [[UILocalNotification alloc] init];
    [self sendLocalNotification:notification userInfo:@{JXMCSPush : session} alertBody:JXUIString(@"agent message")];
}

- (void)scheduleLocalNotificationWithMessage:(JXMessage *)message {
    if ([message.textToDisplay isEqualToString:@"ROBOT_ENTER"]) {
        return;
    }
    //引导卡片，快捷入口、热门问题不推送
    if (message.type == JXMessageTypeQuickEntrance || message.type == JXMessageTypeQuickCard || message.type == JXMessageTypeHotQuession) {
        return;
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([UIApplication sharedApplication].applicationState == UIApplicationStateBackground ||
            ![[self topViewController] isKindOfClass:[JXChatViewController class]]) {
            UILocalNotification *notification = [[UILocalNotification alloc] init];
            
            if (![[self topViewController] isKindOfClass:[JXChatViewController class]] && ![self isJXMCSChatViewControllerOpenAndHasOtherPagesOnTop]) {
                if (!message.isAgentLeavePush) {
                    [[JXMCSUserManager sharedInstance].dataSource addObject:message];
                }
            }
            
            if (message.isSystemMessage) {
                message.sender = @"系统消息";
            }
            
            switch (message.type) {
                case JXMessageTypeText:
                    if (message.isAgentLeavePush) {
                        notification.alertBody = [NSString
                                stringWithFormat:@"%@ : %@", @"留言消息",
                                                 message.textToDisplay];
                    } else {
                        if (message.attributedText) {
                            NSString *sender;
                            if (message.isRobot) {
                                sender = @"智能客服小蓝";
                            } else {
                                sender = message.sender;
                            }
//                            notification.alertBody = [NSString
//                                    stringWithFormat:@"%@ : %@", sender,
//                                                     [NSString convertToSystemEmoji:message.attributedText.string]];
                            if (message.isRobot) {
                                notification.alertBody = [NSString
                                        stringWithFormat:@"%@ : %@", sender,
                                                         @"[富文本]"];
                            } else {
                                notification.alertBody = [NSString
                                        stringWithFormat:@"%@ : %@", sender,
                                                         message.attributedText.string];
                            }
                          
                        } else {
                            NSString *sender;
                            if (message.isRobot) {
                                sender = @"智能客服小蓝";
                            } else {
                                sender = message.sender;
                            }
                            notification.alertBody = [NSString
                                    stringWithFormat:@"%@ : %@", sender,
                                                     [NSString convertToSystemEmoji:message.textToDisplay]];
                        }
                    }
                    
                   
                    break;
                case JXMessageTypeImage:
                    notification.alertBody =
                            [NSString stringWithFormat:@"%@ : %@", message.sender, @"[图片]"];
                    break;
                case JXMessageTypeAudio:
                    notification.alertBody =
                            [NSString stringWithFormat:@"%@ : %@", message.sender, @"[语音]"];
                    break;
                case JXMessageTypeVideo:
                    notification.alertBody =
                            [NSString stringWithFormat:@"%@ : %@", message.sender, @"[视频]"];
                    break;
                case JXMessageTypeFile:
                    notification.alertBody =
                            [NSString stringWithFormat:@"%@ : %@", message.sender, @"[文件]"];
                    break;
                case JXMessageTypeRichText:
                    notification.alertBody =
                            [NSString stringWithFormat:@"%@ : %@", message.sender, @"[图文]"];
                    break;
                case JXMessageTypeLocation:
                    notification.alertBody =
                            [NSString stringWithFormat:@"%@ : %@", message.sender, @"[地图]"];
                    break;
                default:
                    break;
            }
            [self sendLocalNotification:notification userInfo:nil alertBody:nil];
        }
    });
   
}

//- (void)sendLocalNotification:(UILocalNotification *)notification
//                     userInfo:(NSDictionary *)userInfo
//                    alertBody:(NSString *)alertBody {
//    if (!notification) {
//        return;
//    }
//    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
//        unreadNum++;
//        if (IOSVersion < 10.0) {
//            NSDate *pushDate = [NSDate dateWithTimeIntervalSinceNow:0];
//            notification.fireDate = pushDate;
//            notification.timeZone = [NSTimeZone defaultTimeZone];
////            notification.repeatInterval = kCFCalendarUnitDay;
//            notification.soundName = UILocalNotificationDefaultSoundName;
//            if (alertBody) {
//                notification.alertBody = alertBody;
//            }
//            if (userInfo) {
//                notification.userInfo = userInfo;
//            }
//            [[UIApplication sharedApplication] scheduleLocalNotification:notification];
//        } else {
//            UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
//            content.body = notification.alertBody;
//            content.userInfo = notification.userInfo;
//            content.sound = [UNNotificationSound defaultSound];
//            UNTimeIntervalNotificationTrigger *trigger =
//                    [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:0.1 repeats:NO];
//            // 可以添加特定信息
//            content.userInfo = @{@"noticeId":@"00001"};

//            UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:JXMCSPush
//                                                                                  content:content
//                                                                                  trigger:trigger];
//            [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request
//                                                                   withCompletionHandler:nil];
//        }
//    });
//}

//0519
//- (void)sendLocalNotification:(UILocalNotification *)notification
//                     userInfo:(NSDictionary *)userInfo
//                    alertBody:(NSString *)alertBody {
//    if (!notification) {
//        return;
//    }
//    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
//        unreadNum++;
//        if (IOSVersion < 10.0) {
//            NSDate *pushDate = [NSDate dateWithTimeIntervalSinceNow:0];
//            notification.fireDate = pushDate;
//            notification.timeZone = [NSTimeZone defaultTimeZone];
////            notification.repeatInterval = kCFCalendarUnitDay;
//            notification.soundName = UILocalNotificationDefaultSoundName;
//            if (alertBody) {
//                notification.alertBody = alertBody;
//            }
//            if (userInfo) {
//                notification.userInfo = userInfo;
//            }
//            [[UIApplication sharedApplication] scheduleLocalNotification:notification];
//        } else {
//            UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
//            content.body = notification.alertBody;
//            content.userInfo = notification.userInfo;
//            content.sound = [UNNotificationSound defaultSound];
//            NSTimeInterval time = 1;
//            if ([UIApplication sharedApplication].applicationState == UIApplicationStateBackground) {
//                time = 1;
//            }
//            UNTimeIntervalNotificationTrigger *trigger =
//            [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:time repeats:NO];
//            // 可以添加特定信息
////            content.userInfo = @{@"noticeId":@"00001"};
////            content.userInfo = @{@"url":@"deepalcar://native/service/chat"};
//            
//            NSError *parseError;
//            NSData *jsonData = [NSJSONSerialization dataWithJSONObject:@{@"url":@"deepalcar://native/service/chat",
//                                                                         @"messageId":@"123"} options:NSJSONWritingPrettyPrinted error:&parseError];
//            if (parseError) {
//              //解析出错
//            }
//            NSString * custom = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
//
//            content.userInfo = @{@"custom":custom};
//            //20250516添加 松辉
//            JXALogMsg(@"推送本地推送，推送消息内容=%@",notification.alertBody);
//            UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:JXMCSPush
//                            content:content
//                            trigger:trigger];
//            [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request
//                withCompletionHandler:nil];
//        }
//    });
//}


- (void)sendLocalNotification:(UILocalNotification *)notification
                     userInfo:(NSDictionary *)userInfo
                    alertBody:(NSString *)alertBody {
    if (!notification) {
        return;
    }
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        unreadNum++;
        if (IOSVersion < 10.0) {
            NSDate *pushDate = [NSDate dateWithTimeIntervalSinceNow:0];
            notification.fireDate = pushDate;
            notification.timeZone = [NSTimeZone defaultTimeZone];
//            notification.repeatInterval = kCFCalendarUnitDay;
            notification.soundName = UILocalNotificationDefaultSoundName;
            if (alertBody) {
                notification.alertBody = alertBody;
            }
            if (userInfo) {
                notification.userInfo = userInfo;
            }
            [[UIApplication sharedApplication] scheduleLocalNotification:notification];
        } else {
           
            
            UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
            content.body = notification.alertBody;
            content.userInfo = notification.userInfo;
            content.sound = [UNNotificationSound defaultSound];
            
            NSTimeInterval time = 1;
//            if ([UIApplication sharedApplication].applicationState == UIApplicationStateBackground) {
//                time = 1;
//            }
            UNTimeIntervalNotificationTrigger *trigger =
            [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:time repeats:NO];
            // 可以添加特定信息
//            content.userInfo = @{@"noticeId":@"00001"};
//            content.userInfo = @{@"url":@"deepalcar://native/service/chat"};
            
            // 生成设备唯一标识符
               NSString *deviceId = [[[UIDevice currentDevice] identifierForVendor] UUIDString];
            
            NSError *parseError;
            NSData *jsonData = [NSJSONSerialization dataWithJSONObject:@{@"url":@"deepalcar://native/service/chat",
                                                                         @"messageId":@"123",@"deviceId": deviceId} options:NSJSONWritingPrettyPrinted error:&parseError];
            if (parseError) {
              //解析出错
            }
            NSString * custom = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];

            content.userInfo = @{@"custom":custom};
            //20250516添加 松辉
            JXALogMsg(@"推送本地推送，推送消息内容=%@",notification.alertBody);
            
            
            //  生成唯一标识符
                       NSString *identifier = [NSUUID UUID].UUIDString;
                       UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:identifier
                                                                                            content:content
                                                                                            trigger:trigger];
            
//            UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:JXMCSPush
//                            content:content
//                            trigger:trigger];
            
            // 切换到主线程
            dispatch_async(dispatch_get_main_queue(), ^{
                [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request
                    withCompletionHandler:nil];
            });
           
        }
    });
}


#pragma mark - UNUserNotificationCenterDelegate

- (void)userNotificationCenter:(UNUserNotificationCenter *)center
didReceiveNotificationResponse:(UNNotificationResponse *)response
         withCompletionHandler:(void (^)(void))completionHandler {
    completionHandler();
    JXALogMsg(@"completionHandler");
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center
       willPresentNotification:(UNNotification *)notification
         withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler {
    
    completionHandler(UNNotificationPresentationOptionBadge
                      | UNNotificationPresentationOptionSound
                      | UNNotificationPresentationOptionAlert);
    JXALogMsg(@"withCompletionHandler");
}

#pragma mark - JXChatManagerDelegate

- (void)didReceiveMessage:(JXMessage *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([[self topViewController] isKindOfClass:[UIAlertController class]]) {
            return;
        }
    //    if (![[self topViewController] isKindOfClass:[JXChatViewController class]]) {
        JXALogMsg(@"收到消息了20250516=%@",message.textToDisplay);
            [[JXLocalPushManager sharedInstance] scheduleLocalNotificationWithMessage:message];
       
    //    }
    });
    
}

#pragma mark - jxmcsmanagerdelegate
- (void)didReceiveAgentLeaveMessage:(NSDictionary *)info {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([[self topViewController] isKindOfClass:[UIAlertController class]]) {
            return;
        }
        if ([[self topViewController] isKindOfClass:[JXMsgBoxViewController class]]) {
            return;
        }
        
    //    if (![[self topViewController] isKindOfClass:[JXChatViewController class]]) {
        JXMessage *message = [[JXMessage alloc] init];
        if (info[@"Content"] && [info[@"Content"] isKindOfClass:[NSString class]] ) {
            [message setTextContent:info[@"Content"]];
            message.isAgentLeavePush = YES;
            [[JXLocalPushManager sharedInstance] scheduleLocalNotificationWithMessage:message];
        }
        
       
       
    //    }
    });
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

//判断 JXMCSChatViewController 是否已经打开，并且其上方是否还有其他页面
- (BOOL)isJXMCSChatViewControllerOpenAndHasOtherPagesOnTop {
    UIViewController *topViewController = [self topViewController];
    UINavigationController *navigationController = topViewController.navigationController;
    if (!navigationController) {
        return NO;
    }
    
    NSArray<UIViewController *> *viewControllers = navigationController.viewControllers;
    NSUInteger index = [viewControllers indexOfObjectPassingTest:^BOOL(UIViewController * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        return [obj isKindOfClass:[JXChatViewController class]];
    }];
    
    if (index != NSNotFound && index < viewControllers.count - 1) {
        return YES;
    }
    
    return NO;
}

@end
