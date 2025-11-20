//
//  JXChatViewController.m
//

#import "JXChatViewController.h"

#import "JXChatViewController+Chatroom.h"
#import "JXChatViewController+MessageSend.h"
#import "JXChatViewController+Toolbar.h"
#import "JXImageViewController.h"

#import "JXMessageFileDownloader.h"
#import "JXReminder.h"
#import "JXVideoViewController.h"
#import "JXVoiceMessagePlayer.h"
#import "JXWebViewController.h"
#import "JXLocationWebController.h"
#import "JXQuickCardTableViewCell.h"
#import "JXFlow.h"
#import "JXFlowViewController.h"

#import "JXShowView.h"
#import "JXTurnAgent.h"
#import "JXSDKHelper.h"


#import <objc/objc.h>
#import "JYTextView.h"
#import "JYBubbleMenuView.h"
#import "JXhistoryCell.h"
#import "JXNOhistoryCell.h"

#import <Photos/Photos.h> // 张超0507 （解决340bug） 新增相册权限相关

#define kMinTimeSpace 60
// 定义常量 张超0422
#define PI 3.14159265358979324
#define X_PI (PI * 3000.0 / 180.0)

@interface JXChatViewController ()<JXShowViewDelegate, UIDocumentInteractionControllerDelegate,UITextViewDelegate,UIGestureRecognizerDelegate,JXNOhistoryCellDelegate> {
    dispatch_queue_t _messageQueue;
}

@property (nonatomic, assign)CGFloat big;
@property (nonatomic, assign)CGFloat small;

@end

@implementation JXChatViewController

+ (void)initialize {
    // Custom UI
//    
//    [[JXMessageCell appearance]
//            setSendBubbleBackgroundImage:[JXChatImage(@"bubbles_sender")
//                                                 stretchableImageWithLeftCapWidth:20
//                                                                     topCapHeight:24]];
//    [[JXMessageCell appearance]
//            setRecvBubbleBackgroundImage:[JXChatImage(@"bubbles_reciever")
//                                                 stretchableImageWithLeftCapWidth:20
//                                                                     topCapHeight:24]];
    
    [[JXMessageCell appearance]
            setSendBubbleBackgroundImage:[JXChatImage(@"bubbles_sender")
                                                 stretchableImageWithLeftCapWidth:30
                                                                     topCapHeight:30]];
    [[JXMessageCell appearance]
            setRecvBubbleBackgroundImage:[JXChatImage(@"bubbles_reciever")
                                                 stretchableImageWithLeftCapWidth:30
                                                                     topCapHeight:30]];

}

- (instancetype)initWithConversation:(JXConversation *)conversation {
    return [self initWithChatter:conversation.chatter andChatType:conversation.type];
}


- (instancetype)initWithChatter:(NSString *)chatter andChatType:(JXChatType)chatType {
    if (self = [super init]) {
        self.hidesBottomBarWhenPushed = YES;
        _conversation = [sClient.chatManager conversationForChatter:chatter andType:chatType];
        if (!_conversation) return nil;

        _lastMessageTimestamp = -1;
        _messageCountOfPage = 20;
        _timeCellHeight = 30;
//        _timeCellHeight = 36;
        if (![JXMCSUserManager sharedInstance].dataSource) {
            _dataSource = [NSMutableArray array];
            [JXMCSUserManager sharedInstance].dataSource = _dataSource;
        } else {
//            _dataSource = [JXMCSUserManager sharedInstance].dataSource;
            
            _dataSource = [NSMutableArray array];
            [_dataSource addObjectsFromArray:[JXMCSUserManager sharedInstance].dataSource];
            [JXMCSUserManager sharedInstance].dataSource = _dataSource;
        }
        if (![JXMCSUserManager sharedInstance].dataSource.count &&  !(sClient.mcsManager.activeService.isLoginGetLastActiveSession)) {
            JXHistory *history = [[JXHistory alloc] init];
         [_dataSource insertObject:history atIndex:0];
        }
//        JXHistory *history = [[JXHistory alloc] init];
//     [_dataSource insertObject:history atIndex:0];
        
//        if (sClient.mcsManager.activeService) {
//            _dataSource = [JXMCSUserManager sharedInstance].messagesDatasource;
//        }
        
        _cellHeightDic = [NSMutableDictionary dictionary];
        _allowEmojiChat = YES;
//        _allowVoiceChat = YES;
        _delegate = self;
        [_conversation resetUnRead];
        self.title = _conversation.subject;
        _messageQueue = dispatch_get_main_queue();
        // TODO: move to other thread
    }
    return self;
}


/*
- (instancetype)initWithChatter:(NSString *)chatter andChatType:(JXChatType)chatType {
    if (self = [super init]) {
        self.hidesBottomBarWhenPushed = YES;
        _conversation = [sClient.chatManager conversationForChatter:chatter andType:chatType];
        if (!_conversation) return nil;

        _lastMessageTimestamp = -1;
        _messageCountOfPage = 20;
        _timeCellHeight = 30;
        _dataSource = [NSMutableArray array];
        JXHistory *history = [[JXHistory alloc] init];
     [_dataSource insertObject:history atIndex:0];
        
//        if (sClient.mcsManager.activeService) {
//            _dataSource = [JXMCSUserManager sharedInstance].messagesDatasource;
//        }
        
        _cellHeightDic = [NSMutableDictionary dictionary];
        _allowEmojiChat = YES;
//        _allowVoiceChat = YES;
        _delegate = self;
        [_conversation resetUnRead];
        self.title = _conversation.subject;
        _messageQueue = dispatch_get_main_queue();
        // TODO: move to other thread
    }
    return self;
}
 */

- (BOOL)isMessageInConversation:(JXMessage *)message {
    return (message.chatType == _conversation.type &&
            [message.conversationChatter isEqualToString:_conversation.chatter]);
}


- (void)setupListener {
    [sClient addDelegate:self];
    [sVoiceMessagePlayer addVoiceMessagePlayerObsever:self];
    [JXMessageFileDownloader addDownloadStatusObserver:self];
    if ([self respondsToSelector:@selector(joinChatroom)]) {
        [self joinChatroom];
    }
}

- (void)removeListener {
    if ([self respondsToSelector:@selector(leaveChatroom)]) {
        [self leaveChatroom];
    }
    [sClient removeDelegate:self];
    [JXMessageFileDownloader removeDownloadStatusObserver:self];
    [sVoiceMessagePlayer removeVoiceMessagePlayerObsever:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [[UIApplication sharedApplication].keyWindow addSubview:[JYBubbleMenuView shareMenuView]];

    self.big = self.view.frame.size.height > self.view.frame.size.width ? self.view.frame.size.height : self.view.frame.size.width;
    self.small = self.view.frame.size.height < self.view.frame.size.width ? self.view.frame.size.height : self.view.frame.size.width;

//    for (UIViewController *vc in self.navigationController.viewControllers) {
//        if ([vc isKindOfClass:self.class] && vc != self) {
//            [self popSelfWithoutAnimation];
//            return;
//        }
//    }
    [self.view addSubview:self.bannerImageView];
    self.bannerImageView.frame = CGRectMake(0, 0, self.view.bounds.size.width, 430);
    [self.bannerImageView setImage:JXChatImage(@"bg02")];
//    self.bannerImageView.backgroundColor = [UIColor redColor];
    self.view.backgroundColor = [UIColor hexColor:@"#f6f8fa"];
    
    [self setupFullScreenImageView];//张超0507 （解决340bug）
    
//    [self.view setBackgroundColor:JXPureColor(245)];
    [self.view addSubview:self.tableView];
    [self.view addSubview:self.messageToolbar];
    self.messageToolbar.backgroundColor = [UIColor hexColor:@"#ffffff"];
    CGFloat safeAreaBottom = 0;
    if (@available(iOS 11.0, *)) {
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        if (window.safeAreaInsets.bottom > 0.0) {
            safeAreaBottom = 34;
        }
    } else {
        // Fallback on earlier versions
    }
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0,self.messageToolbar.frame.origin.y + self.messageToolbar.frame.size.height, self.view.jx_width, 34)];
//    view.backgroundColor = [UIColor hexColor:@"#ffffff"];
    view.backgroundColor = [UIColor yellowColor];
    [self.view addSubview:view];
    [self.view bringSubviewToFront:view];
    self.tableView.estimatedRowHeight = 0;
    self.tableView.estimatedSectionHeaderHeight = 0;
    self.tableView.estimatedSectionFooterHeight = 0;

    WEAKSELF;
    //    [self.tableView setTapActionWithBlock:^{
    //        [weakSelf.messageToolbar endEditing:YES];
    //    }];
//    [self.tableView setLongPressActionWithBlock:^(UIGestureRecognizer *gesture) {
//        [weakSelf handleLongPress:gesture];
//    }];
    
    // 添加长按手势
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleLongPress:)];
    longPress.minimumPressDuration = 0.5; // 设置长按时间
    [self.tableView addGestureRecognizer:longPress];

    SEL mj_selector = NSSelectorFromString(@"setMj_header:");
    if ([self.tableView respondsToSelector:mj_selector]) {
        Class MJNormalHeader = NSClassFromString(@"JXRefreshNormalHeader");
        SEL createHeader = NSSelectorFromString(@"headerWithRefreshingBlock:");
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
        id normalHeader = [MJNormalHeader
                performSelector:createHeader
                     withObject:^{
                         JXMessage *message;
                         for (id msg in weakSelf.dataSource) {
                             if ([msg isKindOfClass:[JXMessage class]]) {
                                 message = msg;
                                 break;
                             }
                         }
                         [weakSelf loadMessagesBefore:message];
                         [[weakSelf.tableView valueForKey:@"mj_header"] endRefreshing];
                     }];
        [self.tableView performSelector:mj_selector withObject:normalHeader];
#pragma clang diagnostic pop
    }

    [self setupDefaultLeftButtonItem];
    [self setupListener];
    
    NSString *turnAgentCellIdentifier = [JXMessageTurnAgentCell cellIdentifier];
    NSString *timeCellIdentifier = [JXMessageTimeCell cellIdentifier];
    
    [self.tableView registerClass:[JXMessageTurnAgentCell class] forCellReuseIdentifier:turnAgentCellIdentifier];
    
    [self.tableView registerClass:[JXMessageTimeCell class] forCellReuseIdentifier:timeCellIdentifier];
    
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCell"];
    
    [self.tableView registerClass:[JXQuickCardTableViewCell class] forCellReuseIdentifier:[JXQuickCardTableViewCell cellIdentifier]];
    
    
    /*
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendText"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendSatifield"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellRecvSatifield"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendVoice"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellRecvVoice"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendImage"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellRecvImage"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendLocation"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellRecvLocation"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendVideo"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellRecvVideo"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellIdentifierTips"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendFile"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellRecvFile"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellSendRichText"];
    [self.tableView registerClass:[JXMessageCell class] forCellReuseIdentifier:@"JXMessageCellRecvRichText"];
     */
    
    if (@available(iOS 15.0, *)) {
                // 关闭 cell 及数据预取
                [self.tableView setPrefetchingEnabled:NO];
                // 或者清空 prefetchDataSource，以彻底禁用预取
                self.tableView.prefetchDataSource = nil;
            }// 张超0420 解决刷新数据出现空白
    
    self.didTapNumber = 0;//tableview的单击记录
    self.didtextNumber = 0;//textview的单击记录
}

- (void)viewSafeAreaInsetsDidChange {
    [super viewSafeAreaInsetsDidChange];
    [self.view setInsetsLayoutMarginsFromSafeArea:YES];
}
-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.messageToolbar resignFirstResponder]; //张超0423
    
    
    [JXMCSUserManager sharedInstance].dataSource = _dataSource;
    
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.messageToolbar resignFirstResponder];//张超0423
}

- (void)viewDidPop {
    [super viewDidPop];
    [[JXVoiceMessagePlayer sharedInstance] stopPlayAudio];
    [self.voiceRecorder cancelCurrentRecord];
    [self removeListener];
    [_conversation resetUnRead];
    [self hideHUD];
    [[SLHudView sharedHUD] hideHUD];
    [self.cellHeightDic removeAllObjects];
}

#pragma mark - menu
- (void)handleLongPress:(UIGestureRecognizer *)gesture {
    JXALogMsg(@"handleLongPress22323");
    self.didTapNumber = 1;//// 张超0510
    if (![self.dataSource count]) return;
    CGPoint location = [gesture locationInView:self.tableView];
    NSIndexPath *indexPath = [self.tableView indexPathForRowAtPoint:location];
    _menuIndexPath = indexPath;

    if (_delegate &&
        [_delegate respondsToSelector:@selector(chatViewController:didLongPressRowAtIndexPath:)]) {
        [self.delegate chatViewController:self didLongPressRowAtIndexPath:indexPath];
    } else {
        id object = [self.dataSource objectAtIndex:indexPath.row];
        if (![object isKindOfClass:[NSString class]]) {
            JXCommonMessageCell *cell =
                    (JXCommonMessageCell *)[self.tableView cellForRowAtIndexPath:indexPath];
            [cell becomeFirstResponder];
//            [self showMenuViewController:cell andMessage:object];
            JXMessage *message = (JXMessage *)object;
            NSTimeInterval timestamp = message.timestamp;
            NSTimeInterval currenttimestamp = [[NSDate date] timeIntervalSince1970];
            JXALogMsg(@"timestamp=%f",timestamp);
            JXALogMsg(@"currenttimestamp=%f",currenttimestamp);
            
            if (message.type == JXMessageTypeAudio) {
                if (  [JXAppConfig sharedInstance].voiceTranslation) {
                    if(currenttimestamp - timestamp < 2* 60){
                        if (message.isSender) {
                            [self showRevokeAndTranslateView:cell andIndexPathRow:indexPath.row];
                        } else {
                            [self showTranslateView:cell andIndexPathRow:indexPath.row];
                        }
//                        [self showRevokeAndTranslateView:cell andIndexPathRow:indexPath.row];
                    } else {
                        [self showTranslateView:cell andIndexPathRow:indexPath.row];
                    }
                } else {
                    if(currenttimestamp - timestamp < 2* 60){
                        if (message.isSender) {
                            [self showRevokeView:cell andIndexPathRow:indexPath.row];
                        }
                    }
                   
                }
                return;
            }
            
            
            if(!message.isSender && (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage || message.type == JXMessageTypeSatisfield ||message.type == JXMessageTypeProduct)) {
                [self showCopyView:cell andIndexPathRow:indexPath.row];
            }
            if(currenttimestamp - timestamp < 2* 60){
                if(message.isSender && !message.isLeaveMessage) {
                    if (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage) {
                        [self showRevokeAndCopyView:cell andIndexPath:indexPath];
                    } else {
                        [self showRevokeView:cell andIndexPathRow:indexPath.row];
                    }
                }
                
            } else {
                    if(message.isSender && !message.isLeaveMessage) {
                        if (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage) {
                            [self showCopyView:cell andIndexPathRow:indexPath.row];
                        }
                    }
                }
                
    
}
    }
}
// 张超0510
- (void)zchandleLongPress:(NSIndexPath*)indexPath{
    JXALogMsg(@"zchandleLongPress324");
    if (![self.dataSource count]) return;
//    CGPoint location = [gesture locationInView:self.tableView];
//    NSIndexPath *indexPath = [self.tableView indexPathForRowAtPoint:location];
    _menuIndexPath = indexPath;

    if (_delegate &&
        [_delegate respondsToSelector:@selector(chatViewController:didLongPressRowAtIndexPath:)]) {
        [self.delegate chatViewController:self didLongPressRowAtIndexPath:indexPath];
    } else {
        id object = [self.dataSource objectAtIndex:indexPath.row];
        if (![object isKindOfClass:[NSString class]]) {
            JXCommonMessageCell *cell =
                    (JXCommonMessageCell *)[self.tableView cellForRowAtIndexPath:indexPath];
            [cell becomeFirstResponder];
//            [self showMenuViewController:cell andMessage:object];
            JXMessage *message = (JXMessage *)object;
            NSTimeInterval timestamp = message.timestamp;
            NSTimeInterval currenttimestamp = [[NSDate date] timeIntervalSince1970];
            JXALogMsg(@"timestamp=%f",timestamp);
            JXALogMsg(@"currenttimestamp=%f",currenttimestamp);
            
            if (message.type == JXMessageTypeAudio) {
                if (  [JXAppConfig sharedInstance].voiceTranslation) {
                    if(currenttimestamp - timestamp < 2* 60){
                        if (message.isSender) {
                            [self showRevokeAndTranslateView:cell andIndexPathRow:indexPath.row];
                        } else {
                            [self showTranslateView:cell andIndexPathRow:indexPath.row];
                        }
//                        [self showRevokeAndTranslateView:cell andIndexPathRow:indexPath.row];
                    } else {
                        [self showTranslateView:cell andIndexPathRow:indexPath.row];
                    }
                } else {
                    if(currenttimestamp - timestamp < 2* 60){
                        if (message.isSender) {
                            [self showRevokeView:cell andIndexPathRow:indexPath.row];
                        }
                    }
                   
                }
                return;
            }
            
            
            if(!message.isSender && (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage || message.type == JXMessageTypeSatisfield ||message.type == JXMessageTypeProduct )) {//张超0509
                [self showCopyView:cell andIndexPathRow:indexPath.row];
            }
            if(currenttimestamp - timestamp < 2* 60){
                if(message.isSender && !message.isLeaveMessage) {
                    if (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage) {
                        [self showRevokeAndCopyView:cell andIndexPath:indexPath];
                    } else {
                        [self showRevokeView:cell andIndexPathRow:indexPath.row];
                    }
                }
                
            } else {
                    if(message.isSender && !message.isLeaveMessage) {
                        if (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage) {
                            [self showCopyView:cell andIndexPathRow:indexPath.row];
                        }
                    }
                }
                
    
}
    }
}

//大的效果

- (void)showRevokeView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-40, showInView.jx_origin.y-40-5-30 ,
                                   80, 80);
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
        targetRect = CGRectMake(window.frame.size.width -80 - 10 , showInView.jx_origin.y-40-5-30 ,
                                80, 80);
    }

    JXShowBtn *revokeBtn = [[JXShowBtn alloc] initWithFrame:targetRect];
    [revokeBtn setBackgroundImage:JXChatImage(@"bubblefc1")
                                forState:UIControlStateNormal];
    [revokeBtn setImage:JXChatImage(@"revoke") forState:UIControlStateNormal];
    [revokeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    revokeBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    [revokeBtn setTitle:@"撤回" forState:UIControlStateNormal];
    revokeBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    revokeBtn.tag = row;
    [revokeBtn addTarget:self action:@selector(revokeBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    revokeBtn.layer.cornerRadius = 8;
//    revokeBtn.layer.masksToBounds = YES;
    revokeBtn.userInteractionEnabled = YES;
    self.revokeBtn = revokeBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
//    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//    [window addSubview:self.revokeBtn];
//    [window bringSubviewToFront:self.revokeBtn];
    
    [self.tableView addSubview:self.revokeBtn];
    [self.tableView bringSubviewToFront:self.revokeBtn];
    
}



- (void)showCopyView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.cpBtn removeFromSuperview];
    [self.revokeBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
//    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-35, showInView.jx_origin.y-60,
//                                   70, 70);
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-40, showInView.jx_origin.y-40-5-30 ,
                                   80, 80);
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
        targetRect = CGRectMake(window.frame.size.width -80 - 10 , showInView.jx_origin.y-40-5-30,
                                80, 80);
    }
    JXShowBtn *copyBtn = [[JXShowBtn alloc] initWithFrame:targetRect];
    [copyBtn setBackgroundImage:JXChatImage(@"bubblefc1")
                                forState:UIControlStateNormal];
    [copyBtn setImage:JXChatImage(@"copy") forState:UIControlStateNormal];
    [copyBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    copyBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    [copyBtn setTitle:@"复制" forState:UIControlStateNormal];
    copyBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    copyBtn.tag = row;
    [copyBtn addTarget:self action:@selector(copyBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    copyBtn.layer.cornerRadius = 8;
//    copyBtn.layer.masksToBounds = YES;
    copyBtn.userInteractionEnabled = YES;
    self.cpBtn = copyBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
//    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//    [window addSubview:self.cpBtn];
//    [window bringSubviewToFront:self.cpBtn];
    [self.tableView addSubview:self.cpBtn];
    [self.tableView bringSubviewToFront:self.cpBtn];
    
}

- (void)showRevokeAndCopyView:(JXCommonMessageCell *)showInView andIndexPath:(NSIndexPath *)indexPath /*/andIndexPathRow:(NSInteger)row */{//张超  (位置1)
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    //张超 0415 准确获取tableview的按压的位置
    CGRect cellFrame = [self.tableView rectForRowAtIndexPath:indexPath];
    showInView.frame = cellFrame;
    
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-40*2, showInView.jx_origin.y-40-5-30,
                                   80*2, 80);
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
        targetRect = CGRectMake(window.frame.size.width -80*2 - 10 , showInView.jx_origin.y-40-5-30,
                                80*2, 80);
    }
    UIImageView *imageView = [[UIImageView alloc] initWithFrame:targetRect];
    [imageView setImage:JXChatImage(@"bubblefc")];
//    imageView.contentMode = UIViewContentModeScaleAspectFit;
    imageView.userInteractionEnabled = YES;


    CGRect revokeBtnTargetRect = CGRectMake(0, 0,80, 80);
    JXShowBtn *revokeBtn = [[JXShowBtn alloc] initWithFrame:revokeBtnTargetRect];
    [revokeBtn setImage:JXChatImage(@"revoke") forState:UIControlStateNormal];
    [revokeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    revokeBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    [revokeBtn setTitle:@"撤回" forState:UIControlStateNormal];
    revokeBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    revokeBtn.tag = indexPath.row;//张超 根据上面 位置1 修改
    [revokeBtn addTarget:self action:@selector(revokeBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    revokeBtn.layer.cornerRadius = 8;
//    revokeBtn.layer.masksToBounds = YES;
    revokeBtn.userInteractionEnabled = YES;
    self.revokeBtn = revokeBtn;
    [imageView addSubview:self.revokeBtn];
    [imageView bringSubviewToFront:self.revokeBtn];
    
    CGRect copyBtnTargetRect = CGRectMake(80, 0,80, 80);
    JXShowBtn *copyBtn = [[JXShowBtn alloc] initWithFrame:copyBtnTargetRect];
    [copyBtn setImage:JXChatImage(@"copy") forState:UIControlStateNormal];
    [copyBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    copyBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    [copyBtn setTitle:@"复制" forState:UIControlStateNormal];
    copyBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    copyBtn.tag = indexPath.row;//张超 根据上面 位置1 修改
    [copyBtn addTarget:self action:@selector(copyBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    copyBtn.layer.cornerRadius = 8;
//    copyBtn.layer.masksToBounds = YES;
    copyBtn.userInteractionEnabled = YES;
    self.cpBtn = copyBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
    [imageView addSubview:self.cpBtn];
    [imageView bringSubviewToFront:self.cpBtn];
    
//    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    
//    [window addSubview:imageView];
//    [window bringSubviewToFront:imageView];
    
    [self.tableView addSubview:imageView];
    [self.tableView bringSubviewToFront:imageView];
    
//    imageView.layer.cornerRadius = 8;
//    imageView.layer.masksToBounds = YES;
    self.cpAndRevokeimageview = imageView;
    
}

//显示转译
- (void)showTranslateView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.cpBtn removeFromSuperview];
    [self.revokeBtn removeFromSuperview];
    [self.translateBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    JXMessage *message = [self.dataSource objectAtIndex:row];
    if (message.isTranslate) {
        //    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-35, showInView.jx_origin.y-60,
        //                                   70, 70);
//            CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-50, showInView.jx_origin.y-40-5-30,
//                                           100, 80);
//            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//            if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
//                targetRect = CGRectMake(window.frame.size.width -100 - 10 , showInView.jx_origin.y-40-5-30,
//                                        100, 80);
//            }

        CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-40, showInView.jx_origin.y-40-5-30,
                                       80, 80);
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
            targetRect = CGRectMake(window.frame.size.width -80 - 10 , showInView.jx_origin.y-40-5-30,
                                    80, 80);
        }
            JXShowBtn *translateBtn = [[JXShowBtn alloc] initWithFrame:targetRect];
            [translateBtn setBackgroundImage:JXChatImage(@"bubblefc1")
                                        forState:UIControlStateNormal];
            [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
            translateBtn.contentMode = UIViewContentModeScaleAspectFit;
            [translateBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            translateBtn.titleLabel.font = [UIFont systemFontOfSize:12];
            translateBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
 
                [translateBtn setTitle:@"取消转文本" forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"caceltext") forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"caceltext_click") forState:UIControlStateHighlighted];
           
            
            translateBtn.tag = row;
            [translateBtn addTarget:self action:@selector(translateBtnclick:) forControlEvents:UIControlEventTouchUpInside];
        //    translateBtn.layer.cornerRadius = 8;
        //    translateBtn.layer.masksToBounds = YES;
            translateBtn.userInteractionEnabled = YES;
            self.translateBtn = translateBtn;
        //    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
            
        //    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        //    [window addSubview:self.translateBtn];
        //    [window bringSubviewToFront:self.translateBtn];
            
            [self.tableView addSubview:self.translateBtn];
            [self.tableView bringSubviewToFront:self.translateBtn];
    } else  {
        //    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-35, showInView.jx_origin.y-60,
        //                                   70, 70);
            CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-40, showInView.jx_origin.y-40-5-30,
                                           80, 80);
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
                targetRect = CGRectMake(window.frame.size.width -80 - 10 , showInView.jx_origin.y-40-5-30,
                                        80, 80);
            }

            JXShowBtn *translateBtn = [[JXShowBtn alloc] initWithFrame:targetRect];
            [translateBtn setBackgroundImage:JXChatImage(@"bubblefc1")
                                        forState:UIControlStateNormal];
            [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
            translateBtn.contentMode = UIViewContentModeScaleAspectFit;
            [translateBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            translateBtn.titleLabel.font = [UIFont systemFontOfSize:12];
            translateBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
            JXMessage *message = [self.dataSource objectAtIndex:row];

                [translateBtn setTitle:@"转文本" forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"text_click") forState:UIControlStateHighlighted];
            
            
            translateBtn.tag = row;
            [translateBtn addTarget:self action:@selector(translateBtnclick:) forControlEvents:UIControlEventTouchUpInside];
        //    translateBtn.layer.cornerRadius = 8;
        //    translateBtn.layer.masksToBounds = YES;
            translateBtn.userInteractionEnabled = YES;
            self.translateBtn = translateBtn;
        //    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
            
        //    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        //    [window addSubview:self.translateBtn];
        //    [window bringSubviewToFront:self.translateBtn];
            
            [self.tableView addSubview:self.translateBtn];
            [self.tableView bringSubviewToFront:self.translateBtn];
    }

    
}
//显示撤回和转译
- (void)showRevokeAndTranslateView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.translateBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    JXMessage *message = [self.dataSource objectAtIndex:row];
    if (message.isTranslate) {
        //    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-25*2, showInView.jx_origin.y-40-5,
        //                                    50*2, 50);
            CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-40*2, showInView.jx_origin.y-40-5-30,
                                             80*2, 80);
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
                targetRect = CGRectMake(window.frame.size.width -80*2 - 10 , showInView.jx_origin.y-40-5-30,
                                        80*2, 80);
            }
            UIImageView *imageView = [[UIImageView alloc] initWithFrame:targetRect];
            [imageView setImage:JXChatImage(@"bubblefc")];
        //    imageView.contentMode = UIViewContentModeScaleAspectFit;
            imageView.userInteractionEnabled = YES;


            CGRect revokeBtnTargetRect = CGRectMake(0, 0,80, 80);
            JXShowBtn *revokeBtn = [[JXShowBtn alloc] initWithFrame:revokeBtnTargetRect];
            [revokeBtn setImage:JXChatImage(@"revoke") forState:UIControlStateNormal];
            revokeBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
            [revokeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            revokeBtn.titleLabel.font = [UIFont systemFontOfSize:12];
            [revokeBtn setTitle:@"撤回" forState:UIControlStateNormal];
            revokeBtn.tag = row;
            [revokeBtn addTarget:self action:@selector(revokeBtnclick:) forControlEvents:UIControlEventTouchUpInside];
        //    revokeBtn.layer.cornerRadius = 8;
        //    revokeBtn.layer.masksToBounds = YES;
            revokeBtn.userInteractionEnabled = YES;
            self.revokeBtn = revokeBtn;
            [imageView addSubview:self.revokeBtn];
            [imageView bringSubviewToFront:self.revokeBtn];
            
            CGRect copyBtnTargetRect = CGRectMake(80, 0,80, 80);
        //    CGRect copyBtnTargetRect = CGRectMake(50, 0,30, 30);
            JXShowBtn *translateBtn = [[JXShowBtn alloc] initWithFrame:copyBtnTargetRect];
            [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
            translateBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
            translateBtn.contentMode = UIViewContentModeScaleAspectFit;
            [translateBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            translateBtn.titleLabel.font = [UIFont systemFontOfSize:12];
        
                [translateBtn setTitle:@"取消转文本" forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"caceltext") forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"caceltext_click") forState:UIControlStateHighlighted];
            
           
            translateBtn.tag = row;
            [translateBtn addTarget:self action:@selector(translateBtnclick:) forControlEvents:UIControlEventTouchUpInside];
        //    copyBtn.layer.cornerRadius = 8;
        //    copyBtn.layer.masksToBounds = YES;
            translateBtn.userInteractionEnabled = YES;
            self.translateBtn = translateBtn;
        //    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
            [imageView addSubview:self.translateBtn];
            [imageView bringSubviewToFront:self.translateBtn];
            
           
        //    [window addSubview:imageView];
        //    [window bringSubviewToFront:imageView];
            
            [self.tableView addSubview:imageView];
            [self.tableView bringSubviewToFront:imageView];
            
        //    imageView.layer.cornerRadius = 8;
        //    imageView.layer.masksToBounds = YES;
            self.cpAndRevokeimageview = imageView;
    } else {
        //    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-25*2, showInView.jx_origin.y-40-5,
        //                                    50*2, 50);
            CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-40*2, showInView.jx_origin.y-40-5-30,
                                             80*2, 80);
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            if (targetRect.origin.x + targetRect.size.width > window.frame.size.width) {
                targetRect = CGRectMake(window.frame.size.width -80*2 - 10 , showInView.jx_origin.y-40-5-30,
                                        80*2, 80);
            }
            UIImageView *imageView = [[UIImageView alloc] initWithFrame:targetRect];
            [imageView setImage:JXChatImage(@"bubblefc")];
        //    imageView.contentMode = UIViewContentModeScaleAspectFit;
            imageView.userInteractionEnabled = YES;


            CGRect revokeBtnTargetRect = CGRectMake(0, 0,80, 80);
            JXShowBtn *revokeBtn = [[JXShowBtn alloc] initWithFrame:revokeBtnTargetRect];
            [revokeBtn setImage:JXChatImage(@"revoke") forState:UIControlStateNormal];
            revokeBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
            [revokeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            revokeBtn.titleLabel.font = [UIFont systemFontOfSize:12];
            [revokeBtn setTitle:@"撤回" forState:UIControlStateNormal];
            revokeBtn.tag = row;
            [revokeBtn addTarget:self action:@selector(revokeBtnclick:) forControlEvents:UIControlEventTouchUpInside];
        //    revokeBtn.layer.cornerRadius = 8;
        //    revokeBtn.layer.masksToBounds = YES;
            revokeBtn.userInteractionEnabled = YES;
            self.revokeBtn = revokeBtn;
            [imageView addSubview:self.revokeBtn];
            [imageView bringSubviewToFront:self.revokeBtn];
            
            CGRect copyBtnTargetRect = CGRectMake(80, 0,80, 80);
        //    CGRect copyBtnTargetRect = CGRectMake(50, 0,30, 30);
            JXShowBtn *translateBtn = [[JXShowBtn alloc] initWithFrame:copyBtnTargetRect];
            [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
            translateBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
            translateBtn.contentMode = UIViewContentModeScaleAspectFit;
            [translateBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            translateBtn.titleLabel.font = [UIFont systemFontOfSize:12];
            JXMessage *message = [self.dataSource objectAtIndex:row];
                [translateBtn setTitle:@"转文本" forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
                [translateBtn setImage:JXChatImage(@"text_click") forState:UIControlStateHighlighted];
            
           
            translateBtn.tag = row;
            [translateBtn addTarget:self action:@selector(translateBtnclick:) forControlEvents:UIControlEventTouchUpInside];
        //    copyBtn.layer.cornerRadius = 8;
        //    copyBtn.layer.masksToBounds = YES;
            translateBtn.userInteractionEnabled = YES;
            self.translateBtn = translateBtn;
        //    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
            [imageView addSubview:self.translateBtn];
            [imageView bringSubviewToFront:self.translateBtn];
            
           
        //    [window addSubview:imageView];
        //    [window bringSubviewToFront:imageView];
            
            [self.tableView addSubview:imageView];
            [self.tableView bringSubviewToFront:imageView];
            
        //    imageView.layer.cornerRadius = 8;
        //    imageView.layer.masksToBounds = YES;
            self.cpAndRevokeimageview = imageView;
    }

    
}


//小的效果
/*
- (void)showRevokeView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-25, showInView.jx_origin.y-40-5,
                                   50, 50);

    JXShowBtn *revokeBtn = [[JXShowBtn alloc] initWithFrame:targetRect];
    [revokeBtn setBackgroundImage:JXChatImage(@"bubblefc1")
                                forState:UIControlStateNormal];
    [revokeBtn setImage:JXChatImage(@"revoke") forState:UIControlStateNormal];
    [revokeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    revokeBtn.titleLabel.font = [UIFont systemFontOfSize:9];
    [revokeBtn setTitle:@"撤回" forState:UIControlStateNormal];
    revokeBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    revokeBtn.tag = row;
    [revokeBtn addTarget:self action:@selector(revokeBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    revokeBtn.layer.cornerRadius = 8;
//    revokeBtn.layer.masksToBounds = YES;
    revokeBtn.userInteractionEnabled = YES;
    self.revokeBtn = revokeBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
    [self.tableView addSubview:self.revokeBtn];
    [self.tableView bringSubviewToFront:self.revokeBtn];
    
}



- (void)showCopyView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.cpBtn removeFromSuperview];
    [self.revokeBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
//    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-35, showInView.jx_origin.y-60,
//                                   70, 70);
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-25, showInView.jx_origin.y-40-5,
                                   50, 50);
    JXShowBtn *copyBtn = [[JXShowBtn alloc] initWithFrame:targetRect];
    [copyBtn setBackgroundImage:JXChatImage(@"bubblefc1")
                                forState:UIControlStateNormal];
    [copyBtn setImage:JXChatImage(@"copy") forState:UIControlStateNormal];
    [copyBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    copyBtn.titleLabel.font = [UIFont systemFontOfSize:9];
    [copyBtn setTitle:@"复制" forState:UIControlStateNormal];
    copyBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    copyBtn.tag = row;
    [copyBtn addTarget:self action:@selector(copyBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    copyBtn.layer.cornerRadius = 8;
//    copyBtn.layer.masksToBounds = YES;
    copyBtn.userInteractionEnabled = YES;
    self.cpBtn = copyBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
    [self.tableView addSubview:self.cpBtn];
    [self.tableView bringSubviewToFront:self.cpBtn];
    
}

- (void)showRevokeAndCopyView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-25*2, showInView.jx_origin.y-40-5,
                                   50*2, 50);
    UIImageView *imageView = [[UIImageView alloc] initWithFrame:targetRect];
    [imageView setImage:JXChatImage(@"bubblefc")];
//    imageView.contentMode = UIViewContentModeScaleAspectFit;
    imageView.userInteractionEnabled = YES;


    CGRect revokeBtnTargetRect = CGRectMake(0, 0,50, 50);
    JXShowBtn *revokeBtn = [[JXShowBtn alloc] initWithFrame:revokeBtnTargetRect];
    [revokeBtn setImage:JXChatImage(@"revoke") forState:UIControlStateNormal];
    [revokeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    revokeBtn.titleLabel.font = [UIFont systemFontOfSize:9];
    [revokeBtn setTitle:@"撤回" forState:UIControlStateNormal];
    revokeBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    revokeBtn.tag = row;
    [revokeBtn addTarget:self action:@selector(revokeBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    revokeBtn.layer.cornerRadius = 8;
//    revokeBtn.layer.masksToBounds = YES;
    revokeBtn.userInteractionEnabled = YES;
    self.revokeBtn = revokeBtn;
    [imageView addSubview:self.revokeBtn];
    [imageView bringSubviewToFront:self.revokeBtn];
    
    CGRect copyBtnTargetRect = CGRectMake(50, 0,50, 50);
    JXShowBtn *copyBtn = [[JXShowBtn alloc] initWithFrame:copyBtnTargetRect];
    [copyBtn setImage:JXChatImage(@"copy") forState:UIControlStateNormal];
    [copyBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    copyBtn.titleLabel.font = [UIFont systemFontOfSize:9];
    [copyBtn setTitle:@"复制" forState:UIControlStateNormal];
    copyBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    copyBtn.tag = row;
    [copyBtn addTarget:self action:@selector(copyBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    copyBtn.layer.cornerRadius = 8;
//    copyBtn.layer.masksToBounds = YES;
    copyBtn.userInteractionEnabled = YES;
    self.cpBtn = copyBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
    [imageView addSubview:self.cpBtn];
    [imageView bringSubviewToFront:self.cpBtn];
    
    [self.tableView addSubview:imageView];
    [self.tableView bringSubviewToFront:imageView];
//    imageView.layer.cornerRadius = 8;
//    imageView.layer.masksToBounds = YES;
    self.cpAndRevokeimageview = imageView;
    
}

//显示转译
- (void)showTranslateView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.cpBtn removeFromSuperview];
    [self.revokeBtn removeFromSuperview];
    [self.translateBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
//    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-35, showInView.jx_origin.y-60,
//                                   70, 70);
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-25, showInView.jx_origin.y-40-5,
                                   50, 50);

    JXShowBtn *translateBtn = [[JXShowBtn alloc] initWithFrame:targetRect];
    [translateBtn setBackgroundImage:JXChatImage(@"bubblefc1")
                                forState:UIControlStateNormal];
    [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
    translateBtn.contentMode = UIViewContentModeScaleAspectFit;
    [translateBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    translateBtn.titleLabel.font = [UIFont systemFontOfSize:9];
    translateBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    JXMessage *message = [self.dataSource objectAtIndex:row];
    if (message.isTranslate) {
        [translateBtn setTitle:@"取消转文本" forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"caceltext") forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"caceltext_click") forState:UIControlStateHighlighted];
    }else{
        [translateBtn setTitle:@"转文本" forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"text_click") forState:UIControlStateHighlighted];
    }
    
    translateBtn.tag = row;
    [translateBtn addTarget:self action:@selector(translateBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    translateBtn.layer.cornerRadius = 8;
//    translateBtn.layer.masksToBounds = YES;
    translateBtn.userInteractionEnabled = YES;
    self.translateBtn = translateBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
    [self.tableView addSubview:self.translateBtn];
    [self.tableView bringSubviewToFront:self.translateBtn];
    
}
//显示撤回和转译
- (void)showRevokeAndTranslateView:(JXCommonMessageCell *)showInView andIndexPathRow:(NSInteger)row {
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.translateBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x+(showInView.bubbleView.jx_width)/2-25*2, showInView.jx_origin.y-40-5,
                                    50*2, 50);
    UIImageView *imageView = [[UIImageView alloc] initWithFrame:targetRect];
    [imageView setImage:JXChatImage(@"bubblefc")];
//    imageView.contentMode = UIViewContentModeScaleAspectFit;
    imageView.userInteractionEnabled = YES;


    CGRect revokeBtnTargetRect = CGRectMake(0, 0,50, 50);
    JXShowBtn *revokeBtn = [[JXShowBtn alloc] initWithFrame:revokeBtnTargetRect];
    [revokeBtn setImage:JXChatImage(@"revoke") forState:UIControlStateNormal];
    revokeBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [revokeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    revokeBtn.titleLabel.font = [UIFont systemFontOfSize:9];
    [revokeBtn setTitle:@"撤回" forState:UIControlStateNormal];
    revokeBtn.tag = row;
    [revokeBtn addTarget:self action:@selector(revokeBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    revokeBtn.layer.cornerRadius = 8;
//    revokeBtn.layer.masksToBounds = YES;
    revokeBtn.userInteractionEnabled = YES;
    self.revokeBtn = revokeBtn;
    [imageView addSubview:self.revokeBtn];
    [imageView bringSubviewToFront:self.revokeBtn];
    
    CGRect copyBtnTargetRect = CGRectMake(50, 0,50, 50);
//    CGRect copyBtnTargetRect = CGRectMake(50, 0,30, 30);
    JXShowBtn *translateBtn = [[JXShowBtn alloc] initWithFrame:copyBtnTargetRect];
    [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
    translateBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    translateBtn.contentMode = UIViewContentModeScaleAspectFit;
    [translateBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    translateBtn.titleLabel.font = [UIFont systemFontOfSize:9];
    JXMessage *message = [self.dataSource objectAtIndex:row];
    if (message.isTranslate) {
        [translateBtn setTitle:@"取消转文本" forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"caceltext") forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"caceltext_click") forState:UIControlStateHighlighted];
    }else{
        [translateBtn setTitle:@"转文本" forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"text") forState:UIControlStateNormal];
        [translateBtn setImage:JXChatImage(@"text_click") forState:UIControlStateHighlighted];
    }
   
    translateBtn.tag = row;
    [translateBtn addTarget:self action:@selector(translateBtnclick:) forControlEvents:UIControlEventTouchUpInside];
//    copyBtn.layer.cornerRadius = 8;
//    copyBtn.layer.masksToBounds = YES;
    translateBtn.userInteractionEnabled = YES;
    self.translateBtn = translateBtn;
//    [revokeBtn setBackgroundColor:[UIColor yellowColor]];
    [imageView addSubview:self.translateBtn];
    [imageView bringSubviewToFront:self.translateBtn];
    
    [self.tableView addSubview:imageView];
    [self.tableView bringSubviewToFront:imageView];
//    imageView.layer.cornerRadius = 8;
//    imageView.layer.masksToBounds = YES;
    self.cpAndRevokeimageview = imageView;
    
}
*/

- (void)showMenuViewController:(JXCommonMessageCell *)showInView andMessage:(JXMessage *)message {
    UIMenuController *menu = [UIMenuController sharedMenuController];
    NSArray *items = [self editMenuItemsForMessage:message];
    if ([items count] > 0) {
        [self becomeFirstResponder];
        [menu setMenuItems:items];
        CGRect targetRect = CGRectMake(showInView.bubbleView.jx_origin.x, showInView.jx_origin.y,
                                       showInView.bubbleView.jx_width, showInView.jx_height);
        [menu setTargetRect:targetRect inView:showInView.superview];
        [menu setMenuVisible:YES animated:YES];
    }
}

- (NSArray *)editMenuItemsForMessage:(JXMessage *)message {
//    UIMenuItem *delete =
//            [[UIMenuItem alloc] initWithTitle:JXUIString(@"delete") action:@selector(deleteCell:)];
    UIMenuItem *copy =
            [[UIMenuItem alloc] initWithTitle:JXUIString(@"copy") action:@selector(copyCell:)];
    UIMenuItem *revoke =
    [[UIMenuItem alloc] initWithTitle:JXUIString(@"revoke") action:@selector(revokeCell:)];
    NSArray *items = nil;
    if ([self.delegate respondsToSelector:@selector(chatViewController:menuItemsAdd2DefaultMenu:)]) {
        items = [self.delegate chatViewController:self menuItemsAdd2DefaultMenu:message];
    }
    NSMutableArray *ret = [NSMutableArray array];
    NSTimeInterval timestamp = message.timestamp;
    NSTimeInterval currenttimestamp = [[NSDate date] timeIntervalSince1970];
    JXALogMsg(@"timestamp=%f",timestamp);
    JXALogMsg(@"currenttimestamp=%f",currenttimestamp);
    if(currenttimestamp - timestamp < 2* 60){
        if(message.isSender) {
//            if (message.type == JXMessageTypeText ||message.type == JXMessageTypeSatisfield) {
//                [ret addObjectsFromArray:@[ copy,revoke]];
//            } else {
                [ret addObjectsFromArray:@[revoke]];
//            }
        }
//        else {
//            if (message.type == JXMessageTypeText || message.type == JXMessageTypeSatisfield) {
//                [ret addObjectsFromArray:@[ copy]];
//            } else {
//    //            [ret addObjectsFromArray:@[revoke]];
//            }
//        }

    }
   

    [ret addObjectsFromArray:items];
    return ret;
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    if (action == @selector(copyCell:)) {
        return YES;
    }
    if (action == @selector(deleteCell:)) {
        return YES;
    }
    if (action == @selector(mutipleSelect:)) {
        return YES;
    }
    if (action == @selector(revokeCell:)) {
        return YES;
    }
    return [super canPerformAction:action withSender:sender];
}

- (void)copyCell:(id)sender {
    id message = [self.dataSource objectAtIndex:self.menuIndexPath.row];
    
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    if ([message isKindOfClass:[JXMessage class]]) {
        [pasteboard setString:[(JXMessage *)message textToDisplay]];
    } else if ([message isKindOfClass:[NSString class]]) {
        [pasteboard setString:message];
    }
    
}

- (void)mutipleSelect:(id)sender {
    JXALogMsg(@"MessageActive TypeMutipleSelect");
}

- (void)deleteCell:(id)sender {
    JXMessage *message = [self.dataSource objectAtIndex:self.menuIndexPath.row];
    if ([self.conversation isCachedMessageId:message.messageId]) {
        [self.conversation deleteMessage:message];
    } else {
        [self removeMessage:message];
    }
}

- (void)revokeCell:(id)sender {
    JXMessage *message = [self.dataSource objectAtIndex:self.menuIndexPath.row];
    [self sendRevokeMessage:message];
    
   
    
}

- (void)revokeBtnclick:(UIButton *)btn {
    JXMessage *message = [self.dataSource objectAtIndex:btn.tag];
    NSTimeInterval timestamp = message.timestamp;
    NSTimeInterval currenttimestamp = [[NSDate date] timeIntervalSince1970];
    JXALogMsg(@"timestamp=%f",timestamp);
    JXALogMsg(@"currenttimestamp=%f",currenttimestamp);
    if(currenttimestamp - timestamp >= 2* 60){
        [[JXHUD sharedHUD] showMessage:@"发送时间超过两分钟的消息，不能被撤回" duration:1.0 inView:self.view];
        [self.revokeBtn removeFromSuperview];
        [self.cpBtn removeFromSuperview];
        [self.translateBtn removeFromSuperview];
        [self.cpAndRevokeimageview removeFromSuperview];
        return;
    }
    
    if (message.type == JXMessageTypeAudio) {
        JXVoiceMessagePlayer *voicePlayer = [JXVoiceMessagePlayer sharedInstance];
        [voicePlayer stopPlayAudio];
    }
        [self sendRevokeMessage:message];
        [btn removeFromSuperview];
        [self.cpAndRevokeimageview removeFromSuperview];
        
        
        
    }

- (void)copyBtnclick:(UIButton *)btn {
    JXMessage *message = [self.dataSource objectAtIndex:btn.tag];
    
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    if ([message isKindOfClass:[JXMessage class]]) {
        NSString *text = [(JXMessage *)message textToDisplay];
        NSString *plainText = removeHTMLTags(text);
        NSString *newPlainText = decodeHTMLEntities(plainText);
        [pasteboard setString:newPlainText];
    }
        [btn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    }

NSString *removeHTMLTags(NSString *htmlString) {
    // 创建正则表达式，匹配所有的 HTML 标签
       NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<[^>]+>" options:NSRegularExpressionCaseInsensitive error:nil];
       // 使用正则表达式将匹配到的 HTML 标签替换为空字符串
       return [regex stringByReplacingMatchesInString:htmlString options:0 range:NSMakeRange(0, htmlString.length) withTemplate:@""];
}

NSString *decodeHTMLEntities(NSString *htmlString) {
    // 将 HTML 字符串转换为 NSData
    NSData *htmlData = [htmlString dataUsingEncoding:NSUTF8StringEncoding];
    // 设置选项，指定文档类型为 HTML
    NSDictionary *options = @{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType, NSCharacterEncodingDocumentAttribute: @(NSUTF8StringEncoding)};
    NSError *error;
    // 使用 NSAttributedString 初始化，将 HTML 数据转换为富文本
    NSAttributedString *attributedString = [[NSAttributedString alloc] initWithData:htmlData options:options documentAttributes:nil error:&error];
    if (!error) {
        // 如果转换成功，返回富文本的纯文本内容
        return attributedString.string;
    }
    // 如果转换失败，返回原始字符串
    return htmlString;
}


- (void)translateBtnclick:(UIButton *)btn {
   
    JXMessage *message = [self.dataSource objectAtIndex:btn.tag];
    if (!message.textToDisplay.length) {
        JXALogMsg(@"未识别到文字");
        [sJXHUD showMessage:@"未识别到文字" duration:1 inView:self.view];
        [self.cpAndRevokeimageview removeFromSuperview];
        return;
    }
    JXALogMsg(@"btn.tag=%zd",btn.tag);
    message.isTranslate = !message.isTranslate ;
        [btn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    
    //显示翻译内容控件view
//    [self.tableView reloadData];
    NSIndexPath *indexpath = [NSIndexPath indexPathForRow:btn.tag inSection:0];
    NSArray *indexpaths = [NSArray arrayWithObject:indexpath];
    [self.tableView reloadRowsAtIndexPaths:indexpaths withRowAnimation:UITableViewRowAnimationAutomatic ];
    [self.tableView scrollToRowAtIndexPath:indexpath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
   
    }

//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
//    // 检查触摸点是否在table view的可视区域内，如果不是，则返回YES，允许手势识别器响应
//    CGPoint location = [touch locationInView:self.tableView];
//    NSIndexPath *indexPath = [self.tableView indexPathForRowAtPoint:location];
//    return indexPath == nil; // 如果触摸点不在任何cell上，则返回YES，允许手势识别器响应
//}

//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
//    return YES; // 如果你想让手势和其他的识别器同时工作，返回YES；如果你想让它们不冲突，返回NO。
//}

#pragma mark - getter

- (UITableView *)tableView {
    if (_tableView) return _tableView;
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
    _tableView = [[UITableView alloc] initWithFrame:frame style:UITableViewStylePlain];
    _tableView.autoresizingMask =
            UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    if (@available(iOS 11.0, *)) {
        _tableView.estimatedRowHeight = 0;
        
    } else {
        // Fallback on earlier versions
    }
    _tableView.delegate = self;
    _tableView.dataSource = self;
    _tableView.showsHorizontalScrollIndicator = NO;
    _tableView.showsVerticalScrollIndicator = NO;
    _tableView.backgroundColor = [UIColor clearColor];
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.allowsSelection = NO;
    _tableView.allowsMultipleSelectionDuringEditing = YES;
    //单击的手势
//       UITapGestureRecognizer *tapRecognize = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(handleTap:)];
//       tapRecognize.numberOfTapsRequired = 1;
//       tapRecognize.delegate = self;
//       [tapRecognize setEnabled :YES];
//       [tapRecognize delaysTouchesBegan];
//       tapRecognize.cancelsTouchesInView = NO;
//       [_tableView addGestureRecognizer:tapRecognize];
    
    return _tableView;
}

// 2. 实现手势代理方法
//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
//        // 长按手势直接通过
//        if ([gestureRecognizer  isKindOfClass:[UILongPressGestureRecognizer class]]) {
//            return NO;
//        }
//    if ([gestureRecognizer isKindOfClass:[UITapGestureRecognizer class]]) {
//        // 获取触摸点的视图
//        UIView *view = touch.view;
//        if ([view isKindOfClass:[JXQuickCardTableViewCell class]]) {
//            return NO;
//        }
//        
//        // 如果触摸点在子tableView或其子视图上，则不响应手势
//        while (view) {
//            if ([view isKindOfClass:[UITableView class]] && view != self.tableView) {
//                return NO;
//            }
//            view = view.superview;
//        }
//        
//        return YES;
//    } else {
//        return NO;
//    }
//   
//}

// //2. 手势代理方法
//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
//    // 长按手势直接通过
//    if ([gestureRecognizer  isKindOfClass:[UILongPressGestureRecognizer class]]) {
//        return YES;
//    }
//    
//    // 点击手势检查
//    UIView *view = touch.view;
//    while (view) {
//        // 排除所有可能拦截点击的视图
//        if ([view isKindOfClass:[UIControl class]] ||
//            [view isKindOfClass:[UITableViewCell class]] ||
//            ([view isKindOfClass:[UITableView class]] && view != self.tableView)) {
//            return NO;
//        }
//        view = view.superview;
//    }
//    
//    return YES;
//}


// 2. 实现手势代理方法
//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
//    UIView *view = touch.view;
//    
//    // 遍历视图层级
//    while (view) {
//        // 排除所有嵌套的tableView和collectionView及其子视图
//        if ([view isKindOfClass:[UITableView class]] && view != self.tableView) {
//            return NO;
//        }
//        if ([view isKindOfClass:[UICollectionView class]]) {
//            return NO;
//        }
//        
//        if ([view isKindOfClass:[UICollectionViewCell class]]) {
//            return NO;
//        }
//        // 排除所有可交互的控件
////        if (view.userInteractionEnabled && ![view isKindOfClass:[UIButton class]]) {
////            return NO;
////        }
//        view = view.superview;
//    }
//    
//    // 只响应真正点击在tableView背景上的事件
//    return YES;
//}

- (UIImageView *)bannerImageView {
    if (!_bannerImageView) {
        CGRect frame = CGRectMake(0, 0, self.view.frame.size.width, 320);
        _bannerImageView = [[UIImageView alloc] initWithFrame:frame];
//        _bannerImageView.image = JXChatImage(@"bg01");
        _bannerImageView.userInteractionEnabled = YES;
    }
    return _bannerImageView;
}

#pragma UIGestureRecognizer Handles
-(void) handleTap:(UITapGestureRecognizer *)recognizer {
    
    JXALogMsg(@"单击手势");
        
//        if(self.didTapNumber == 1){//张超0510
//            
//            self.didTapNumber = 0;
//        }
//        else{
            [self.revokeBtn removeFromSuperview];
            [self.cpBtn removeFromSuperview];
            [self.translateBtn removeFromSuperview];
            [self.cpAndRevokeimageview removeFromSuperview];
            [self.messageToolbar resignFirstResponder];
//        }

    
    
    

    
}

//- (JXQuickEntranceView *)quickEntranceView {
//    if (!_quickEntranceView) {
//        _quickEntranceView = [[JXQuickEntranceView alloc] initWithFrame:CGRectMake(0, self.tableView.bounds.size.height-10, self.view.bounds.size.width, 50)];
//        _quickEntranceView.backgroundColor = JXColorWithRGB(240, 240, 240);
//        _quickEntranceView.delegate = self;
//        _quickEntranceView.optionItems = [NSMutableArray arrayWithArray:message.quickEntranceItems];
//        [self.view addSubview: _quickEntranceView ];
//    }
//    return _quickEntranceView;
//}

- (UIView *)messageToolbar {
    if (_messageToolbar) return _messageToolbar;
    
    CGFloat toolbarHeight = [JXMessageToolbar defaultHeight];
    
    _messageToolbar = [[JXMessageToolbar alloc]
            initWithFrame:CGRectMake(0, CGRectGetMaxY(self.tableView.frame),
                                     self.view.frame.size.width, toolbarHeight)];
    [(JXMessageToolbar *)_messageToolbar setDelegate:self];
    _messageToolbar.autoresizingMask = UIViewAutoresizingFlexibleTopMargin;
    return _messageToolbar;
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    if ([UIApplication sharedApplication].statusBarOrientation == UIInterfaceOrientationPortrait) {
          self.messageToolbar.frame = CGRectMake(0, self.view.frame.size.height - [JXMessageToolbar defaultHeight],
                                                 self.big, [JXMessageToolbar defaultHeight]);
       } else {
            self.messageToolbar.frame = CGRectMake(0, self.view.frame.size.height - [JXMessageToolbar defaultHeight],
                                                   self.small, [JXMessageToolbar defaultHeight]);
       }
    [self.messageToolbar _setupSubviews];
}
#pragma mark - load data

- (void)insertHistoryMessages:(NSArray *)loading refresh:(BOOL)refresh {
    if (!loading.count) {
        JXNoMoreMessage *noMoreMessage = [[JXNoMoreMessage alloc] init];
        JXALogMsg(@"noMoreMessage1");
        id firstmessage = [self.dataSource objectAtIndex:0];
        if ([firstmessage isKindOfClass:[JXNoMoreMessage class]]) {
            [self.dataSource removeObject:firstmessage];
            [self.tableView reloadData];
            return;
        } else {
            [self.dataSource insertObject:noMoreMessage atIndex:0];
                [self reloadMessageIndex];
                [self.tableView reloadData];

        }
    
        if (refresh) {
            [self.tableView scrollToBottomWithAnimation:NO];
        } else {
            NSUInteger count = self.dataSource.count;
            NSIndexPath *indexPath =
                    [NSIndexPath indexPathForRow:self.dataSource.count - count inSection:0];
            [self.tableView scrollToRowAtIndexPath:indexPath
                                  atScrollPosition:UITableViewScrollPositionTop
                                          animated:NO];
        }
        return;
    }
    //去重
    NSMutableArray *arr  = [NSMutableArray array];
    for (JXMessage *message in loading) {
        if (![self.dataSource containsObject:message]) {
            [arr addObject:message];
        }
}
    if (!arr.count) {
        JXNoMoreMessage *noMoreMessage = [[JXNoMoreMessage alloc] init];
        JXALogMsg(@"noMoreMessage2");
        id firstmessage = [self.dataSource objectAtIndex:0];
        if ([firstmessage isKindOfClass:[JXNoMoreMessage class]]) {
            [self.dataSource removeObject:firstmessage];
            [self.tableView reloadData];
        } else {
            [self.dataSource insertObject:noMoreMessage atIndex:0];
                [self reloadMessageIndex];
                [self.tableView reloadData];
        }
   

        if (refresh) {
            [self.tableView scrollToBottomWithAnimation:NO];
        } else {
            NSUInteger count = self.dataSource.count;
            NSIndexPath *indexPath =
                    [NSIndexPath indexPathForRow:self.dataSource.count - count inSection:0];
            [self.tableView scrollToRowAtIndexPath:indexPath
                                  atScrollPosition:UITableViewScrollPositionTop
                                          animated:NO];
        }
        return;
    }
    
    self.lastMessageTimestamp = -1;
    NSUInteger count = self.dataSource.count;
    loading = [self organizeMessages:arr];
    
//    if (!refresh) {
        NSIndexSet *indexSet =
                [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, loading.count)];
        [self.dataSource insertObjects:loading atIndexes:indexSet];
//        
//    } else {
////        [self.dataSource removeAllObjects];
//        //找到hisroty这个元素的下标
//        [self.dataSource addObjectsFromArray:loading];
////        if (loading.count) {
////            JXHistory *history = [[JXHistory alloc] init];
////            [self.dataSource insertObject:history atIndex:self.dataSource.count];
////        }

//    }
    
    [self reloadMessageIndex];
    [self.tableView reloadData];
//    [JXMCSUserManager sharedInstance].messagesDatasource = self.dataSource;
    if (refresh) {
        [self.tableView scrollToBottomWithAnimation:NO];
    } else {
        NSIndexPath *indexPath =
                [NSIndexPath indexPathForRow:self.dataSource.count - count inSection:0];
        [self.tableView scrollToRowAtIndexPath:indexPath
                              atScrollPosition:UITableViewScrollPositionTop
                                      animated:NO];
    }
}

- (void)loadMessagesBefore:(JXMessage *)message {
    WEAKSELF;
    dispatch_async(_messageQueue, ^{
        if (!weakSelf.messageCountOfPage) {
            return;
        }
        NSArray *loading = [weakSelf.conversation loadMessagesBefore:message
                                                               count:weakSelf.messageCountOfPage];
        BOOL refresh = message ? NO : YES;
        [weakSelf insertHistoryMessages:loading refresh:refresh];
    });
}

/*
- (void)reloadMessageIndex {
    [self.dataSource enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop) {
        if ([obj isKindOfClass:[JXMessage class]]) {
            [obj setIndexInTableView:idx];
            self.lastMessageTimestamp = [(JXMessage *)obj timestamp];
        }
    }];
}
*/

- (void)reloadMessageIndex {
    [self.dataSource enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop) {
        if ([obj isKindOfClass:[JXMessage class]]) {
            [obj setIndexInTableView:idx];
            self.lastMessageTimestamp = [(JXMessage *)obj timestamp];
            JXALogMsg(@"IndexInTableView=%zd",idx);
        }
    }];
}

- (NSArray *)organizeMessages:(NSArray *)messages {
    if (!messages.count) return @[];
    NSMutableArray *formattedArray = [[NSMutableArray alloc] init];
    for (JXMessage *message in messages) {
        if (_lastMessageTimestamp < 0 ||
            message.timestamp - _lastMessageTimestamp >= kMinTimeSpace) {
            NSString *timeStr = [NSDate formattedTimeFromTimeInterval:message.timestamp];
            [formattedArray addObject:timeStr];
            _lastMessageTimestamp = message.timestamp;
        }
        if (_delegate &&
            [_delegate respondsToSelector:@selector(chatViewController:loadingMessage:)]) {
            [_delegate chatViewController:self loadingMessage:message];
        } else {
            message.avatarImage = JXChatImage(@"head_robot");
            JXALogMsg(@"avatarImage=%@",message.textToDisplay);
        }
        [formattedArray addObject:message];
        //隐藏显示人工客服的提示消息
        if (message.showTurnAgent /*&& message.isNewMessage*/) {
            JXTurnAgent *turnAgent = [[JXTurnAgent alloc] init];
//            NSString *turnAgentStr = @"人工客服";
            [formattedArray addObject:turnAgent];
        }
    }
    return formattedArray;
}

/*
- (void)addMessage:(JXMessage *)message {
    if (!message) return;
    WEAKSELF;
    dispatch_async(_messageQueue, ^{
        NSArray *messages = [self organizeMessages:@[ message ]];
        NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
        for (id obj in messages) {
            [weakSelf.dataSource addObject:obj];
            [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
                                                     inSection:0]];
        }
        NSInteger messageIndex = weakSelf.dataSource.count - 1;
        message.indexInTableView = messageIndex;
        if (message.showTurnAgent && message.isNewMessage) {
            messageIndex = weakSelf.dataSource.count - 2;
        }
        NSIndexPath *indexPath = indexPaths.firstObject;
        if ([weakSelf.tableView numberOfRowsInSection:0] >= indexPath.row) {
            [weakSelf.tableView insertRowsAtIndexPaths:indexPaths
                                  withRowAnimation:UITableViewRowAnimationNone];
        }

        if ([weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
            [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
                                  atScrollPosition:UITableViewScrollPositionBottom
                                          animated:NO];
        }

    });
}
*/
//- (void)addMessage:(JXMessage *)message {
//    if (!message) return;
//    WEAKSELF;
//    dispatch_async(_messageQueue, ^{
//        NSArray *messages = [self organizeMessages:@[ message ]];
//        for (id obj in messages) {
//            if ([obj isKindOfClass:[JXMessage class]]) {
//
//                JXMessage *msg = (JXMessage *)obj;
//                JXALogMsg(@"msg.indexInTableView=%zd",msg.indexInTableView);
//                JXALogMsg(@"dataSource.count=%zd",weakSelf.dataSource.count);
//                if (msg.indexInTableView > 0) {
//                    [weakSelf.dataSource insertObject:obj atIndex:msg.indexInTableView];
//                }else {
//                    [weakSelf.dataSource addObject:obj];
//                }
//            } else {
//                [weakSelf.dataSource addObject:obj];
//            }
//        }
//        NSInteger messageIndex = weakSelf.dataSource.count - 1;
//        if (message.indexInTableView > 0) {
//            messageIndex = message.indexInTableView;
//        }
//
//        message.indexInTableView = messageIndex;
//        if (message.showTurnAgent && message.isNewMessage) {
//            messageIndex = weakSelf.dataSource.count - 2;
//        }
//        JXALogMsg(@"msg.indexInTableView最后=%zd",message.indexInTableView);
//        NSInteger ff = [self.dataSource indexOfObject:message];
//        JXALogMsg(@"msg.indexInTableView最后2=%zd",ff);
//        JXALogMsg(@"message.textToDisplay=%@",message.textToDisplay);
//        //解决刷新tableView  reloadData时闪屏的bug
//        weakSelf.tableView.hidden = YES;
//        [weakSelf.tableView reloadData];
//        weakSelf.tableView.hidden = NO;
//        [weakSelf.tableView scrollToBottomWithAnimation:NO];
//
//
//    });
//}

//0516注释
//- (void)addMessage:(JXMessage *)message {
//    if (!message || message.type == JXMessageTypeRevoke || message.type == JXMessageTypeQuickEntrance) return;
//    WEAKSELF;
//    dispatch_async(_messageQueue, ^{
//      
//////松辉 20250511 解决闪的问题，还有就是点赞点踩偶现不上屏
//        [CATransaction begin];
//        [CATransaction setDisableActions:YES];
//
//        [weakSelf.tableView performBatchUpdates:^{
//            // 插入新行
//            NSArray *messages = [self organizeMessages:@[ message ]];
//            NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
//            if (message.type == JXMessageTypeQuickCard) {//当前的消息是快捷卡片
//                JXALogMsg(@"当前的消息是快捷卡片");
//              //如果快捷卡片的上一个消息是热门问题，就交换位置，不是就不交换,如果上一个消息不是jxmessage也不交换位置
//                id msg = weakSelf.dataSource.lastObject;
//                if (![msg isKindOfClass:[JXHistory class]]) {
//                    JXMessage *lastMsg = (JXMessage *)msg;
//                    if (lastMsg.type == JXMessageTypeHotQuession) {//上一个问题是热门问题
//                        //交换位置
//                        JXALogMsg(@"上一个问题是热门问题，交换");
//                        for (id obj in messages) {
//                            [weakSelf.dataSource insertObject:obj atIndex:self.dataSource.count - 1];
//                            [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 2
//                                                                     inSection:0]];
//                        }
//                        NSInteger messageIndex = weakSelf.dataSource.count - 2;
//                        message.indexInTableView = messageIndex;
//                        
//                    } else {//上一个问题不是热门问题
//                        JXALogMsg(@"上一个问题不是热门问题，不交换");
//                        for (id obj in messages) {
//                            [weakSelf.dataSource addObject:obj];
//                            [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                                     inSection:0]];
//                        }
//                        NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                        message.indexInTableView = messageIndex;
//                        if (message.showTurnAgent && message.isNewMessage) {
//                            messageIndex = weakSelf.dataSource.count - 2;
//                        }
//                    }
//                } else {
//                    JXALogMsg(@"%@",message.textToDisplay);
//                    JXALogMsg(@"当前消息不是快捷卡片，不交换0");
//                    for (id obj in messages) {
//                        [weakSelf.dataSource addObject:obj];
//                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                                 inSection:0]];
//                    }
//                    NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                    message.indexInTableView = messageIndex;
//                    if (message.showTurnAgent && message.isNewMessage) {
//                        messageIndex = weakSelf.dataSource.count - 2;
//                    }
//                }
//            
//            } else {//当前消息不是快捷卡片
//                JXALogMsg(@"%@",message.textToDisplay);
//                JXALogMsg(@"当前消息不是快捷卡片，不交换");
//                for (id obj in messages) {
//                    [weakSelf.dataSource addObject:obj];
//                    JXALogMsg(@"当前插入消息");
//                    [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                             inSection:0]];
//                }
//                NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                message.indexInTableView = messageIndex;
//                if (message.showTurnAgent && message.isNewMessage) {
//                    messageIndex = weakSelf.dataSource.count - 2;
//                }
//            }
//           
//            if (message.type == JXMessageTypeVideo) {
//                JXALogMsg(@"插入消息");
//            }
//            [weakSelf.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationNone];
//        } completion:^(BOOL finished) {
//            // 滚动到底部
//            if (finished /*&& [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count*/) {
////                [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
////                                              atScrollPosition:UITableViewScrollPositionBottom
////                                                      animated:NO];
//                [weakSelf.tableView scrollToBottomWithAnimation:NO];
//            }
//        }];
//
//        [CATransaction commit];
//        
//        //张超0415（简单处理坐席发信息，复制按钮乱跑的bug）
//        [self.revokeBtn removeFromSuperview];
//        [self.cpBtn removeFromSuperview];
//        [self.translateBtn removeFromSuperview];
//        [self.cpAndRevokeimageview removeFromSuperview];
//        JXALogMsg(@"插入消息4");
//
//    });
//}


//0516注释
//- (void)addMessage:(JXMessage *)message {
//    if (!message || message.type == JXMessageTypeRevoke || message.type == JXMessageTypeQuickEntrance) return;
//    WEAKSELF;
//    dispatch_async(_messageQueue, ^{
//
//////松辉 20250511 解决闪的问题，还有就是点赞点踩偶现不上屏
//        [CATransaction begin];
//        [CATransaction setDisableActions:YES];
//
//        [weakSelf.tableView performBatchUpdates:^{
//            // 插入新行
//            NSArray *messages = [self organizeMessages:@[ message ]];
//            NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
//            if (message.type == JXMessageTypeQuickCard) {//当前的消息是快捷卡片
//                JXALogMsg(@"当前的消息是快捷卡片");
//              //如果快捷卡片的上一个消息是热门问题，就交换位置，不是就不交换,如果上一个消息不是jxmessage也不交换位置
//                id msg = weakSelf.dataSource.lastObject;
//                if (![msg isKindOfClass:[JXHistory class]]) {
//                    JXMessage *lastMsg = (JXMessage *)msg;
//                    if (lastMsg.type == JXMessageTypeHotQuession) {//上一个问题是热门问题
//                        //交换位置
//                        JXALogMsg(@"上一个问题是热门问题，交换");
//                        for (id obj in messages) {
//                            [weakSelf.dataSource insertObject:obj atIndex:self.dataSource.count - 1];
//                            [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 2
//                                                                     inSection:0]];
//                        }
//                        NSInteger messageIndex = weakSelf.dataSource.count - 2;
//                        message.indexInTableView = messageIndex;
//
//                    } else {//上一个问题不是热门问题
//                        JXALogMsg(@"上一个问题不是热门问题，不交换");
//                        for (id obj in messages) {
//                            [weakSelf.dataSource addObject:obj];
//                            [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                                     inSection:0]];
//                        }
//                        NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                        message.indexInTableView = messageIndex;
//                        if (message.showTurnAgent && message.isNewMessage) {
//                            messageIndex = weakSelf.dataSource.count - 2;
//                        }
//                    }
//                } else {
//                    JXALogMsg(@"%@",message.textToDisplay);
//                    JXALogMsg(@"当前消息不是快捷卡片，不交换0");
//                    for (id obj in messages) {
//                        [weakSelf.dataSource addObject:obj];
//                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                                 inSection:0]];
//                    }
//                    NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                    message.indexInTableView = messageIndex;
//                    if (message.showTurnAgent && message.isNewMessage) {
//                        messageIndex = weakSelf.dataSource.count - 2;
//                    }
//                }
//
//            } else {//当前消息不是快捷卡片
//                JXALogMsg(@"%@",message.textToDisplay);
//                JXALogMsg(@"当前消息不是快捷卡片，不交换");
//                for (id obj in messages) {
//                    [weakSelf.dataSource addObject:obj];
//                    JXALogMsg(@"当前插入消息");
//                    [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                             inSection:0]];
//                }
//                NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                message.indexInTableView = messageIndex;
//                if (message.showTurnAgent && message.isNewMessage) {
//                    messageIndex = weakSelf.dataSource.count - 2;
//                }
//            }
//
//            if (message.type == JXMessageTypeVideo) {
//                JXALogMsg(@"插入消息");
//            }
//            [weakSelf.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationNone];
//        } completion:^(BOOL finished) {
//            // 滚动到底部
//            if (finished /*&& [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count*/) {
////                [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
////                                              atScrollPosition:UITableViewScrollPositionBottom
////                                                      animated:NO];
//                [weakSelf.tableView scrollToBottomWithAnimation:NO];
//            }
//        }];
//
//        [CATransaction commit];
//
//        //张超0415（简单处理坐席发信息，复制按钮乱跑的bug）
//        [self.revokeBtn removeFromSuperview];
//        [self.cpBtn removeFromSuperview];
//        [self.translateBtn removeFromSuperview];
//        [self.cpAndRevokeimageview removeFromSuperview];
//        JXALogMsg(@"插入消息4");
//
//    });
//}

//一条条插入
//- (void)addMessage:(JXMessage *)message {
//    if (!message || message.type == JXMessageTypeRevoke || message.type == JXMessageTypeQuickEntrance) return;
//    WEAKSELF;
//    dispatch_async(_messageQueue, ^{
//        NSArray *messages = [self organizeMessages:@[ message ]];
//        NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
//        if (message.type == JXMessageTypeQuickCard) {//当前的消息是快捷卡片
//            JXALogMsg(@"当前的消息是快捷卡片");
//          //如果快捷卡片的上一个消息是热门问题，就交换位置，不是就不交换,如果上一个消息不是jxmessage也不交换位置
//            id msg = weakSelf.dataSource.lastObject;
//            if (![msg isKindOfClass:[JXHistory class]]) {
//                JXMessage *lastMsg = (JXMessage *)msg;
//                if (lastMsg.type == JXMessageTypeHotQuession) {//上一个问题是热门问题
////                    //交换位置
//                    JXALogMsg(@"上一个问题是热门问题，交换");
//                    for (id obj in messages) {
//                        //假如刚开始没插入前是30条数据，下标就是29
//                        [weakSelf.dataSource insertObject:obj atIndex:self.dataSource.count - 1];
//                        //加入1条，下标就是30，数据就是31
//                        
//                        
//                        //indexpath也要从下标29开始插入，31-2
//                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 2
//                                                                 inSection:0]];
//                        
//                    }
//                    NSInteger messageIndex = weakSelf.dataSource.count - 2;
//                    message.indexInTableView = messageIndex;
//                    
//                    //张超0516
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        [CATransaction begin];
//                        [CATransaction setDisableActions:YES];
//                        
//                        [weakSelf.tableView performBatchUpdates:^{
//                            // 插入新行
//                            [weakSelf.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationNone];
//                        } completion:^(BOOL finished) {
//                            // 滚动到底部
//                            if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
//                                [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
//                                                          atScrollPosition:UITableViewScrollPositionBottom
//                                                                  animated:NO];
//                            }
//                        }];
//                        
//                        [CATransaction commit];
//                    });
//                    
//                } else {//上一个问题不是热门问题
//                    JXALogMsg(@"上一个问题不是热门问题，不交换");
//                    // 确保所有操作在主线程且线程安全//张超0516
//                        dispatch_async(dispatch_get_main_queue(), ^{
//                            @synchronized (self.dataSource) {
//                    [CATransaction begin];
//                    [CATransaction setDisableActions:YES];
//                            NSInteger oldCount = self.dataSource.count;
//                            [self.dataSource addObjectsFromArray:messages];
//                            
//                            NSMutableArray *indexPaths = [NSMutableArray array];
//                            for (NSInteger i = 0; i < messages.count; i++) {
//                                NSInteger row = oldCount + i;
//                                NSAssert(row < self.dataSource.count, @"计算错误: row=%ld, count=%ld", row, self.dataSource.count);
//                                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:row inSection:0];
//                                [indexPaths addObject:indexPath];
//                            }
//                            
//                            if (indexPaths.count > 0) {
//                                [self.tableView performBatchUpdates:^{
//                                    [self.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
//                                } completion:^(BOOL finished) {
//                                    // 更新 message.indexInTableView
//                                    for (NSInteger i = 0; i < messages.count; i++) {
//                                        id obj = messages[i];
//                                        if ([obj isKindOfClass:[JXMessage class]]) {
//                                            JXMessage *message = (JXMessage *)obj;
//                                            message.indexInTableView = oldCount + i;
//                                        } else {
//                                            JXALogMsg(@"类型：%@ 不是 Message 对象", obj);
//                                        }
//                                    }
//                                    // 滚动到底部
//                                    if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
//                                        [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
//                                                                      atScrollPosition:UITableViewScrollPositionBottom
//                                                                              animated:NO];
//                                    }
//
//                                }];
//                            }
//                    [CATransaction commit];
//                            }
//                        });
//                }
//            } else {
//                JXALogMsg(@"当前消息不是快捷卡片，不交换");
//                // 确保所有操作在主线程且线程安全 //张超0516
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        @synchronized (self.dataSource) {
//                [CATransaction begin];
//                [CATransaction setDisableActions:YES];
//                        NSInteger oldCount = self.dataSource.count;
//                        [self.dataSource addObjectsFromArray:messages];
//                        
//                        NSMutableArray *indexPaths = [NSMutableArray array];
//                        for (NSInteger i = 0; i < messages.count; i++) {
//                            NSInteger row = oldCount + i;
//                            NSAssert(row < self.dataSource.count, @"计算错误: row=%ld, count=%ld", row, self.dataSource.count);
//                            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:row inSection:0];
//                            [indexPaths addObject:indexPath];
//                        }
//                        
//                        if (indexPaths.count > 0) {
//                            [self.tableView performBatchUpdates:^{
//                                [self.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
//                            } completion:^(BOOL finished) {
//                                // 更新 message.indexInTableView
//                                for (NSInteger i = 0; i < messages.count; i++) {
//                                    id obj = messages[i];
//                                    if ([obj isKindOfClass:[JXMessage class]]) {
//                                        JXMessage *message = (JXMessage *)obj;
//                                        message.indexInTableView = oldCount + i;
//                                    } else {
//                                        JXALogMsg(@"类型：%@ 不是 Message 对象", obj);
//                                    }
//                                }
//                                // 滚动到底部
//                                if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
//                                    [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
//                                                                  atScrollPosition:UITableViewScrollPositionBottom
//                                                                          animated:NO];
//                                }
//
//                            }];
//                        }
//                [CATransaction commit];
//                        }
//                    });
//            }
//        
//        } else {//当前消息不是快捷卡片
//            JXALogMsg(@"当前消息不是快捷卡片，不交换");
//            // 确保所有操作在主线程且线程安全 //张超0516
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    @synchronized (self.dataSource) {
//            [CATransaction begin];
//            [CATransaction setDisableActions:YES];
//                    NSInteger oldCount = self.dataSource.count;
//                    [self.dataSource addObjectsFromArray:messages];
//                    
//                    NSMutableArray *indexPaths = [NSMutableArray array];
//                    for (NSInteger i = 0; i < messages.count; i++) {
//                        NSInteger row = oldCount + i;
//                        NSAssert(row < self.dataSource.count, @"计算错误: row=%ld, count=%ld", row, self.dataSource.count);
//                        NSIndexPath *indexPath = [NSIndexPath indexPathForRow:row inSection:0];
//                        [indexPaths addObject:indexPath];
//                    }
//                    
//                    if (indexPaths.count > 0) {
//                        [self.tableView performBatchUpdates:^{
//                            [self.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
//                        } completion:^(BOOL finished) {
//                            // 更新 message.indexInTableView
//                            for (NSInteger i = 0; i < messages.count; i++) {
//                                id obj = messages[i];
//                                if ([obj isKindOfClass:[JXMessage class]]) {
//                                    JXMessage *message = (JXMessage *)obj;
//                                    message.indexInTableView = oldCount + i;
//                                } else {
//                                    JXALogMsg(@"类型：%@ 不是 Message 对象", obj);
//                                }
//                            }
//                            // 滚动到底部
//                            if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
//                                [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
//                                                              atScrollPosition:UITableViewScrollPositionBottom
//                                                                      animated:NO];
//                            }
//
//                        }];
//                    }
//            [CATransaction commit];
//                    }
//                });
//        }
//       
//        if (message.type == JXMessageTypeVideo) {
//            JXALogMsg(@"插入消息");
//        }
//        //张超0415（简单处理坐席发信息，复制按钮乱跑的bug）
//                [self.revokeBtn removeFromSuperview];
//                [self.cpBtn removeFromSuperview];
//                [self.translateBtn removeFromSuperview];
//                [self.cpAndRevokeimageview removeFromSuperview];
//    });
//}

//全局刷新
//- (void)addMessage:(JXMessage *)message {
//    if (!message || message.type == JXMessageTypeRevoke || message.type == JXMessageTypeQuickEntrance) return;
//    WEAKSELF;
//    dispatch_async(_messageQueue, ^{
//        NSArray *messages = [self organizeMessages:@[ message ]];
//        NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
//        if (message.type == JXMessageTypeQuickCard) {//当前的消息是快捷卡片
//            JXALogMsg(@"当前的消息是快捷卡片");
//          //如果快捷卡片的上一个消息是热门问题，就交换位置，不是就不交换,如果上一个消息不是jxmessage也不交换位置
//            id msg = weakSelf.dataSource.lastObject;
//            if (![msg isKindOfClass:[JXHistory class]]) {
//                JXMessage *lastMsg = (JXMessage *)msg;
//                if (lastMsg.type == JXMessageTypeHotQuession) {//上一个问题是热门问题
//                    //交换位置
//                    JXALogMsg(@"上一个问题是热门问题，交换");
//                    for (id obj in messages) {
//                        [weakSelf.dataSource insertObject:obj atIndex:self.dataSource.count - 1];
//                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 2
//                                                                 inSection:0]];
//                    }
//                    NSInteger messageIndex = weakSelf.dataSource.count - 2;
//                    message.indexInTableView = messageIndex;
//                    
//                } else {//上一个问题不是热门问题
//                    JXALogMsg(@"上一个问题不是热门问题，不交换");
//                    for (id obj in messages) {
//                        [weakSelf.dataSource addObject:obj];
//                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                                 inSection:0]];
//                    }
//                    NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                    message.indexInTableView = messageIndex;
//                    if (message.showTurnAgent && message.isNewMessage) {
//                        messageIndex = weakSelf.dataSource.count - 2;
//                    }
//                }
//            } else {
//                JXALogMsg(@"当前消息不是快捷卡片，不交换");
//                for (id obj in messages) {
//                    [weakSelf.dataSource addObject:obj];
//                    [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                             inSection:0]];
//                }
//                NSInteger messageIndex = weakSelf.dataSource.count - 1;
//                message.indexInTableView = messageIndex;
//                if (message.showTurnAgent && message.isNewMessage) {
//                    messageIndex = weakSelf.dataSource.count - 2;
//                }
//            }
//        
//        } else {//当前消息不是快捷卡片
//            JXALogMsg(@"当前消息不是快捷卡片，不交换");
//            for (id obj in messages) {
//                [weakSelf.dataSource addObject:obj];
//                [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                         inSection:0]];
//            }
//            NSInteger messageIndex = weakSelf.dataSource.count - 1;
//            message.indexInTableView = messageIndex;
//            if (message.showTurnAgent && message.isNewMessage) {
//                messageIndex = weakSelf.dataSource.count - 2;
//            }
//        }
//       
//        if (message.type == JXMessageTypeVideo) {
//            JXALogMsg(@"插入消息");
//        }
//        
//        
//        //解决刷新tableView  reloadData时闪屏的bug
//        weakSelf.tableView.hidden = YES;
//        [weakSelf.tableView reloadData];
//        weakSelf.tableView.hidden = NO;
//        
//        //张超0505
//        [weakSelf.tableView layoutSubviews];
//        [weakSelf.tableView layoutIfNeeded];
//        
//        [weakSelf.tableView scrollToBottomWithAnimation:YES];
//        
//       
//   //张超0415（简单处理坐席发信息，复制按钮乱跑的bug）
//        [self.revokeBtn removeFromSuperview];
//        [self.cpBtn removeFromSuperview];
//        [self.translateBtn removeFromSuperview];
//        [self.cpAndRevokeimageview removeFromSuperview];
//        JXALogMsg(@"插入消息4");
// 
//
//    });
//}

//一条条插入
- (void)addMessageUseInsert:(JXMessage *)message {
    if (!message || message.type == JXMessageTypeRevoke || message.type == JXMessageTypeQuickEntrance) return;
    WEAKSELF;
    dispatch_async(_messageQueue, ^{
        NSArray *messages = [self organizeMessages:@[ message ]];
        NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
        if (message.type == JXMessageTypeQuickCard) {//当前的消息是快捷卡片
            JXALogMsg(@"当前的消息是快捷卡片");
          //如果快捷卡片的上一个消息是热门问题，就交换位置，不是就不交换,如果上一个消息不是jxmessage也不交换位置
            id msg = weakSelf.dataSource.lastObject;
            if (![msg isKindOfClass:[JXHistory class]]) {
                JXMessage *lastMsg = (JXMessage *)msg;
                if (lastMsg.type == JXMessageTypeHotQuession) {//上一个问题是热门问题
//                    //交换位置
                    JXALogMsg(@"上一个问题是热门问题，交换");
                    for (id obj in messages) {
                        //假如刚开始没插入前是30条数据，下标就是29
                        [weakSelf.dataSource insertObject:obj atIndex:self.dataSource.count - 1];
                        //加入1条，下标就是30，数据就是31


                        //indexpath也要从下标29开始插入，31-2
                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 2
                                                                 inSection:0]];

                    }
                    NSInteger messageIndex = weakSelf.dataSource.count - 2;
                    message.indexInTableView = messageIndex;

                    //张超0516
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [CATransaction begin];
                        [CATransaction setDisableActions:YES];

                        [weakSelf.tableView performBatchUpdates:^{
                            // 插入新行
                            [weakSelf.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationNone];
                        } completion:^(BOOL finished) {
                            // 滚动到底部
                            if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
                                [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
                                                          atScrollPosition:UITableViewScrollPositionBottom
                                                                  animated:NO];
                            }
                        }];

                        [CATransaction commit];
                    });

                } else {//上一个问题不是热门问题
                    JXALogMsg(@"上一个问题不是热门问题，不交换");
                    // 确保所有操作在主线程且线程安全//张超0516
                        dispatch_async(dispatch_get_main_queue(), ^{
                            @synchronized (self.dataSource) {
                    [CATransaction begin];
                    [CATransaction setDisableActions:YES];
                            NSInteger oldCount = self.dataSource.count;
                            [self.dataSource addObjectsFromArray:messages];

                            NSMutableArray *indexPaths = [NSMutableArray array];
                            for (NSInteger i = 0; i < messages.count; i++) {
                                NSInteger row = oldCount + i;
                                NSAssert(row < self.dataSource.count, @"计算错误: row=%ld, count=%ld", row, self.dataSource.count);
                                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:row inSection:0];
                                [indexPaths addObject:indexPath];
                            }

                            if (indexPaths.count > 0) {
                                [self.tableView performBatchUpdates:^{
                                    [self.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
                                } completion:^(BOOL finished) {
                                    // 更新 message.indexInTableView
                                    for (NSInteger i = 0; i < messages.count; i++) {
                                        id obj = messages[i];
                                        if ([obj isKindOfClass:[JXMessage class]]) {
                                            JXMessage *message = (JXMessage *)obj;
                                            message.indexInTableView = oldCount + i;
                                        } else {
                                            JXALogMsg(@"类型：%@ 不是 Message 对象", obj);
                                        }
                                    }
                                    // 滚动到底部
                                    if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
                                        [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
                                                                      atScrollPosition:UITableViewScrollPositionBottom
                                                                              animated:NO];
                                    }

                                }];
                            }
                    [CATransaction commit];
                            }
                        });
                }
            } else {
                JXALogMsg(@"当前消息不是快捷卡片，不交换");
                // 确保所有操作在主线程且线程安全 //张超0516
                    dispatch_async(dispatch_get_main_queue(), ^{
                        @synchronized (self.dataSource) {
                [CATransaction begin];
                [CATransaction setDisableActions:YES];
                        NSInteger oldCount = self.dataSource.count;
                        [self.dataSource addObjectsFromArray:messages];

                        NSMutableArray *indexPaths = [NSMutableArray array];
                        for (NSInteger i = 0; i < messages.count; i++) {
                            NSInteger row = oldCount + i;
                            NSAssert(row < self.dataSource.count, @"计算错误: row=%ld, count=%ld", row, self.dataSource.count);
                            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:row inSection:0];
                            [indexPaths addObject:indexPath];
                        }

                        if (indexPaths.count > 0) {
                            [self.tableView performBatchUpdates:^{
                                [self.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
                            } completion:^(BOOL finished) {
                                // 更新 message.indexInTableView
                                for (NSInteger i = 0; i < messages.count; i++) {
                                    id obj = messages[i];
                                    if ([obj isKindOfClass:[JXMessage class]]) {
                                        JXMessage *message = (JXMessage *)obj;
                                        message.indexInTableView = oldCount + i;
                                    } else {
                                        JXALogMsg(@"类型：%@ 不是 Message 对象", obj);
                                    }
                                }
                                // 滚动到底部
                                if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
                                    [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
                                                                  atScrollPosition:UITableViewScrollPositionBottom
                                                                          animated:NO];
                                }

                            }];
                        }
                [CATransaction commit];
                        }
                    });
            }

        } else {//当前消息不是快捷卡片
            JXALogMsg(@"当前消息不是快捷卡片，不交换");
            // 确保所有操作在主线程且线程安全 //张超0516
                dispatch_async(dispatch_get_main_queue(), ^{
                    @synchronized (self.dataSource) {
            [CATransaction begin];
            [CATransaction setDisableActions:YES];
                    NSInteger oldCount = self.dataSource.count;
                    [self.dataSource addObjectsFromArray:messages];

                    NSMutableArray *indexPaths = [NSMutableArray array];
                    for (NSInteger i = 0; i < messages.count; i++) {
                        NSInteger row = oldCount + i;
                        NSAssert(row < self.dataSource.count, @"计算错误: row=%ld, count=%ld", row, self.dataSource.count);
                        NSIndexPath *indexPath = [NSIndexPath indexPathForRow:row inSection:0];
                        [indexPaths addObject:indexPath];
                    }

                    if (indexPaths.count > 0) {
                        [self.tableView performBatchUpdates:^{
                            [self.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
                        } completion:^(BOOL finished) {
                            // 更新 message.indexInTableView
                            for (NSInteger i = 0; i < messages.count; i++) {
                                id obj = messages[i];
                                if ([obj isKindOfClass:[JXMessage class]]) {
                                    JXMessage *message = (JXMessage *)obj;
                                    message.indexInTableView = oldCount + i;
                                } else {
                                    JXALogMsg(@"类型：%@ 不是 Message 对象", obj);
                                }
                            }
                            // 滚动到底部
                            if (finished && [weakSelf.tableView numberOfRowsInSection:0] >= self.dataSource.count) {
                                [weakSelf.tableView scrollToRowAtIndexPath:indexPaths.lastObject
                                                              atScrollPosition:UITableViewScrollPositionBottom
                                                                      animated:NO];
                            }

                        }];
                    }
            [CATransaction commit];
                    }
                });
        }

        if (message.type == JXMessageTypeVideo) {
            JXALogMsg(@"插入消息");
        }
        //张超0415（简单处理坐席发信息，复制按钮乱跑的bug）
                [self.revokeBtn removeFromSuperview];
                [self.cpBtn removeFromSuperview];
                [self.translateBtn removeFromSuperview];
                [self.cpAndRevokeimageview removeFromSuperview];
    });
}

//全局刷新
- (void)addMessageUseGlobalRefresh:(JXMessage *)message {
    if (!message || message.type == JXMessageTypeRevoke || message.type == JXMessageTypeQuickEntrance) return;
    WEAKSELF;
    dispatch_async(_messageQueue, ^{
        NSArray *messages = [self organizeMessages:@[ message ]];
        NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
        if (message.type == JXMessageTypeQuickCard) {//当前的消息是快捷卡片
            JXALogMsg(@"当前的消息是快捷卡片");
            //如果快捷卡片的上一个消息是热门问题，就交换位置，不是就不交换,如果上一个消息不是jxmessage也不交换位置
            id msg = weakSelf.dataSource.lastObject;
            if (![msg isKindOfClass:[JXHistory class]]) {
                JXMessage *lastMsg = (JXMessage *)msg;
                if (lastMsg.type == JXMessageTypeHotQuession) {//上一个问题是热门问题
                    //交换位置
                    JXALogMsg(@"上一个问题是热门问题，交换");
                    for (id obj in messages) {
                        [weakSelf.dataSource insertObject:obj atIndex:self.dataSource.count - 1];
                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 2
                                                                 inSection:0]];
                    }
                    NSInteger messageIndex = weakSelf.dataSource.count - 2;
                    message.indexInTableView = messageIndex;
                    
                } else {//上一个问题不是热门问题
                    JXALogMsg(@"上一个问题不是热门问题，不交换");
                    for (id obj in messages) {
                        [weakSelf.dataSource addObject:obj];
                        [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
                                                                 inSection:0]];
                    }
                    NSInteger messageIndex = weakSelf.dataSource.count - 1;
                    message.indexInTableView = messageIndex;
                    if (message.showTurnAgent && message.isNewMessage) {
                        messageIndex = weakSelf.dataSource.count - 2;
                    }
                }
            } else {
                JXALogMsg(@"当前消息不是快捷卡片，不交换");
                for (id obj in messages) {
                    [weakSelf.dataSource addObject:obj];
                    [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
                                                             inSection:0]];
                }
                NSInteger messageIndex = weakSelf.dataSource.count - 1;
                message.indexInTableView = messageIndex;
                if (message.showTurnAgent && message.isNewMessage) {
                    messageIndex = weakSelf.dataSource.count - 2;
                }
            }
            
        } else {//当前消息不是快捷卡片
            JXALogMsg(@"当前消息不是快捷卡片，不交换");
            for (id obj in messages) {
                [weakSelf.dataSource addObject:obj];
                [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
                                                         inSection:0]];
            }
            NSInteger messageIndex = weakSelf.dataSource.count - 1;
            message.indexInTableView = messageIndex;
            if (message.showTurnAgent && message.isNewMessage) {
                messageIndex = weakSelf.dataSource.count - 2;
            }
        }
        
        if (message.type == JXMessageTypeVideo) {
            JXALogMsg(@"插入消息");
        }
        
        
        //解决刷新tableView  reloadData时闪屏的bug
        weakSelf.tableView.hidden = YES;
        [weakSelf.tableView reloadData];
        weakSelf.tableView.hidden = NO;
        
        //张超0505
        [weakSelf.tableView layoutSubviews];
        [weakSelf.tableView layoutIfNeeded];
        
        [weakSelf.tableView scrollToBottomWithAnimation:YES];
        
        
        //张超0415（简单处理坐席发信息，复制按钮乱跑的bug）
        [self.revokeBtn removeFromSuperview];
        [self.cpBtn removeFromSuperview];
        [self.translateBtn removeFromSuperview];
        [self.cpAndRevokeimageview removeFromSuperview];
        JXALogMsg(@"插入消息4");
        
        
    });
}

- (void)addMessage:(JXMessage *)message {
//    if (self.workgroup.status == JXMCSUserStatusInRobot) {
//        JXALogMsg(@"机器人模式下插入消息");
//        [self addMessageUseInsert:message];
//    } else {
        JXALogMsg(@"全局模式下插入消息");
        [self addMessageUseGlobalRefresh:message];
//    }
}
//- (void)addMessage:(JXMessage *)message {
//    if (!message || message.type == JXMessageTypeRevoke || message.type == JXMessageTypeQuickEntrance) return;
//    WEAKSELF;
//    dispatch_async(_messageQueue, ^{
//        NSArray *messages = [self organizeMessages:@[ message ]];
//        NSMutableArray *indexPaths = [NSMutableArray arrayWithCapacity:messages.count];
//        for (id obj in messages) {
//            [weakSelf.dataSource addObject:obj];
//            [indexPaths addObject:[NSIndexPath indexPathForRow:self.dataSource.count - 1
//                                                     inSection:0]];
//        }
//        NSInteger messageIndex = weakSelf.dataSource.count - 1;
//        message.indexInTableView = messageIndex;
//        if (message.showTurnAgent && message.isNewMessage) {
//            messageIndex = weakSelf.dataSource.count - 2;
//        }
////        [weakSelf.tableView reloadData];
////        [weakSelf.tableView scrollToBottomWithAnimation:NO];
//        
//        //解决刷新tableView  reloadData时闪屏的bug
//        weakSelf.tableView.hidden = YES;
//        [weakSelf.tableView reloadData];
////        if ([weakSelf.dataSource count] > 1){
////        // 动画之前先滚动到倒数第二个消息
////        [weakSelf.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:[self.dataSource count] - 2 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:NO];
////        }
//        weakSelf.tableView.hidden = NO;
//        // 添加向上顶出最后一个消息的动画
////        [weakSelf.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:[self.dataSource count] - 1 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
////
//        [weakSelf.tableView scrollToBottomWithAnimation:NO];
//        /*
//        dispatch_async(dispatch_get_main_queue(), ^{
////            [weakSelf.tableView beginUpdates];
//            NSIndexPath *indexPath = indexPaths.firstObject;
//            JXALogMsg(@"tableview多少行=%zd--%zd",[weakSelf.tableView numberOfRowsInSection:0],indexPath.row);
////            if ([weakSelf.tableView numberOfRowsInSection:0] >= indexPath.row) {
//                [weakSelf.tableView insertRowsAtIndexPaths:indexPaths
//                                      withRowAnimation:UITableViewRowAnimationNone];
//                [weakSelf.tableView reloadRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationNone];
////            }
//
////            [weakSelf.tableView endUpdates];
//            [weakSelf.tableView scrollToBottomWithAnimation:NO];
//        });
//*/
//
//    });
//}

- (void)removeMessage:(JXMessage *)message {
    NSIndexPath *indexPath = [self indexPathForMessage:message];
    message.indexInTableView = -1;
    if (!indexPath) return;

    WEAKSELF;
    dispatch_async(_messageQueue, ^{
        NSMutableIndexSet *indexs = [NSMutableIndexSet indexSetWithIndex:indexPath.row];
        NSMutableArray *indexPaths = [NSMutableArray arrayWithObjects:indexPath, nil];
        if (indexPath.row - 1 >= 0) {
            id nextMessage = nil;
            id prevMessage = [weakSelf.dataSource objectAtIndex:(indexPath.row - 1)];
            if (indexPath.row + 1 < [weakSelf.dataSource count]) {
                nextMessage = [weakSelf.dataSource objectAtIndex:(indexPath.row + 1)];
            }
            if ((!nextMessage || [nextMessage isKindOfClass:[NSString class]]) &&
                [prevMessage isKindOfClass:[NSString class]]) {
                [indexs addIndex:indexPath.row - 1];
                [indexPaths
                        addObject:[NSIndexPath indexPathForRow:(indexPath.row - 1) inSection:0]];
            }
        }
        [weakSelf.dataSource removeObjectsAtIndexes:indexs];
        JXMessage *latest = [weakSelf.dataSource lastObject];
        weakSelf.lastMessageTimestamp = latest.timestamp;
        [weakSelf.tableView beginUpdates];
        [weakSelf.tableView deleteRowsAtIndexPaths:indexPaths
                                  withRowAnimation:UITableViewRowAnimationFade];
        [weakSelf.tableView endUpdates];
        [weakSelf reloadMessageIndex];
    });
}

#pragma mark - Table view delegate

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self.messageToolbar endEditing:YES];
    [self.messageToolbar resignFirstResponder];
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.translateBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    id object = [_dataSource objectAtIndex:indexPath.row];
    if ([object isKindOfClass:[NSString class]]) {
        return self.timeCellHeight;
    }
    
    if ([object isKindOfClass:[JXTurnAgent class]]) {
        return 50-10;
    }
    if ([object isKindOfClass:[JXHistory class]]) {
        return 30;
    }
    if ([object isKindOfClass:[JXNoMoreMessage class]]) {
        return 38;
    }
    JXMessage *message = object;
    if (message.type == JXMessageTypeQuickCard) {
        return 121;
//        return 86;
    }
    if (message.type == JXMessageTypeBranchSearch) {
        if (message.isRobotEvaluate) {
            return 150 + 40;
        }else{
            return 150;
        }
       
    }
    if (message.type == JXMessageTypeFlow) {
        if (message.isRobotEvaluate) {
            return 100+8 + 50;
        }else{
            return 100+8 +50 -64;
        }
       
    }
    NSString *height1 = [self.cellHeightDic valueForKey:message.messageId];
    if (message.type == JXMessageTypeRichText) {
        JXALogMsg(@"height1=%@",height1);
    }
    if (message.type == JXMessageTypeFlow) {
        JXALogMsg(@"取出来流程消息的height1=%@",height1);
    }
    if (height1 && message.type != JXMessageTypeAudio) {
        return [height1 floatValue];
    } else {
        
        if (_delegate &&
            [_delegate respondsToSelector:@selector(chatViewController:heightForMessage:withWidth:)]) {
            CGFloat height = [_delegate chatViewController:self
                                          heightForMessage:message
                                                 withWidth:tableView.frame.size.width];
            if (height > 0) return height;
        }
        CGFloat height = [JXCommonMessageCell cellHeightForMessage:message];
        if (message.type == JXMessageTypeFlow) {
            if (message.isRobotEvaluate) {
                NSLog(@"有满意度的流程消息高=%lf",height);
            }else {
                NSLog(@"无满意度的流程消息高=%lf",height);
            }
        }
        if (message.type != JXMessageTypeGuessYouAsk && message.type != JXMessageTypeImage &&message.type != JXMessageTypeVideo && message.type != JXMessageTypeFlow && message.type != JXMessageTypeRichText && message.type != JXMessageTypeThreeInOne) {
            JXALogMsg(@"把高存起来");
            NSString *heightStr = [NSString stringWithFormat:@"%f",height];
            if (message.type == JXMessageTypeLogistics) {
                JXALogMsg(@"把高存起来=%@",heightStr);
            }
            
            if (message.type == JXMessageTypeFlow) {
                JXALogMsg(@"流程消息把高存起来=%@",heightStr);
            }
            [self.cellHeightDic setValue:heightStr forKey:message.messageId];
        }
       
        return  height;
    }
}

- (BOOL)tableView:(UITableView *)tableView shouldHighlightRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    id object = [_dataSource objectAtIndex:indexPath.row];
    return (![object isKindOfClass:[NSString class]]);
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    //     JXCommonMessageCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    //     JXMessage *message = cell.message;
    //    [self.editSelectedMessages addObject:message];
    //    [self.moreEditOperView allowActive:YES];
}

- (void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath {
    // JXCommonMessageCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    // JXMessage *message = [self messageForIndexPath:indexPath];
    //[self.editSelectedMessages removeObject:message];
}

- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView
           editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewCellEditingStyleDelete | UITableViewCellEditingStyleInsert;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}



#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
//    NSInteger uiCount = [tableView numberOfRowsInSection:section]; // 仅调试用
//    JXALogMsg(@"数据源！Section: %ld, 数据源行数: %ld, UI 行数: %ld",
//          section, _dataSource.count, uiCount);
//    // 若数据源与 UI 不一致，直接崩溃定位问题
//        NSAssert(_dataSource.count == uiCount,
//                @"数据源与 UI 不一致！Section: %ld, 数据源行数: %ld, UI 行数: %ld",
//                section, _dataSource.count, uiCount);
    
    return _dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    id object = [_dataSource objectAtIndex:indexPath.row];
    if ([object isKindOfClass:[JXTurnAgent class]]) {
        //显示人工客服消息按钮样式
        NSString *turnAgentCellIdentifier = [JXMessageTurnAgentCell cellIdentifier];
        JXMessageTurnAgentCell *turnAgentCell = (JXMessageTurnAgentCell *)[tableView
                                                            dequeueReusableCellWithIdentifier:turnAgentCellIdentifier];
        if (turnAgentCell == nil) {
            turnAgentCell = [[JXMessageTurnAgentCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                reuseIdentifier:turnAgentCellIdentifier];
            turnAgentCell.selectionStyle = UITableViewCellSelectionStyleNone;
            turnAgentCell.userInteractionEnabled = YES;
//            turnAgentCell.titleLabelBkgColor = JXColorWithRGB(228, 228, 228);
//            turnAgentCell.titleLabelColor = JXColorWithRGB(183, 183, 183);
        }
//        turnAgentCell.title = object;
        turnAgentCell.message = (JXMessage *)[_dataSource objectAtIndex:indexPath.row - 1];
        if (!turnAgentCell.delegate) turnAgentCell.delegate = self;
        return turnAgentCell;
    }
    
    if ([object isKindOfClass:[JXHistory class]]) {
        //显示"以上为历史消息"
//        NSString *timeCellIdentifier = [JXMessageTimeCell cellIdentifier];
//        JXMessageTimeCell *timeCell = (JXMessageTimeCell *)[tableView
//                dequeueReusableCellWithIdentifier:timeCellIdentifier];
//        if (timeCell == nil) {
//            timeCell = [[JXMessageTimeCell alloc] initWithStyle:UITableViewCellStyleDefault
//                                                reuseIdentifier:timeCellIdentifier];
//            timeCell.selectionStyle = UITableViewCellSelectionStyleNone;
//            timeCell.userInteractionEnabled = NO;
//            timeCell.titleLabelBkgColor = JXColorWithRGB(228, 228, 228);
//            timeCell.titleLabelColor = JXColorWithRGB(183, 183, 183);
//        }
//        timeCell.title = @"------------------以上为历史消息-------------------";
//        return timeCell;
        
        NSString *JXhistoryCellIdentifier = [JXhistoryCell cellIdentifier];
        JXhistoryCell *historyCell = (JXhistoryCell *)[tableView
                dequeueReusableCellWithIdentifier:JXhistoryCellIdentifier];
        if (historyCell == nil) {
            historyCell = [[JXhistoryCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                reuseIdentifier:JXhistoryCellIdentifier];
            historyCell.selectionStyle = UITableViewCellSelectionStyleNone;
            historyCell.userInteractionEnabled = NO;
            historyCell.titleLabel.font = [UIFont systemFontOfSize:12];
            historyCell.titleLabel.backgroundColor = [UIColor hexColor:@"#7C7C7C"];
        }
        historyCell.title = @"--------------------- 以上为历史消息 ----------------------";
        return historyCell;
        
    }
    if ([object isKindOfClass:[JXNoMoreMessage class]]) {
        //显示"以上为历史消息"
//        NSString *timeCellIdentifier = [JXMessageTimeCell cellIdentifier];
//        JXMessageTimeCell *timeCell = (JXMessageTimeCell *)[tableView
//                dequeueReusableCellWithIdentifier:timeCellIdentifier];
//        if (timeCell == nil) {
//            timeCell = [[JXMessageTimeCell alloc] initWithStyle:UITableViewCellStyleDefault
//                                                reuseIdentifier:timeCellIdentifier];
//            timeCell.selectionStyle = UITableViewCellSelectionStyleNone;
//            timeCell.userInteractionEnabled = NO;
//            timeCell.titleLabelBkgColor = JXColorWithRGB(228, 228, 228);
//            timeCell.titleLabelColor = JXColorWithRGB(183, 183, 183);
//        }
//        timeCell.title = @"到底啦，您暂无更多历史消息";
//        return timeCell;
        
        NSString *NOhistoryCellIdentifier = [JXNOhistoryCell cellIdentifier];
//        JXNOhistoryCell *NOhistoryCell = (JXNOhistoryCell *)[tableView
//                dequeueReusableCellWithIdentifier:NOhistoryCellIdentifier];
        //需要每次创建新的cell，要不然只有第一次有动画，后面没有
        JXNOhistoryCell *NOhistoryCell = nil;
        if (NOhistoryCell == nil) {
            NOhistoryCell = [[JXNOhistoryCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                reuseIdentifier:NOhistoryCellIdentifier];
            NOhistoryCell.selectionStyle = UITableViewCellSelectionStyleNone;
            NOhistoryCell.userInteractionEnabled = NO;
            NOhistoryCell.titleLabel.font = [UIFont systemFontOfSize:15];
            NOhistoryCell.titleLabel.backgroundColor = [UIColor hexColor:@"#202020"];
            NOhistoryCell.backgroundColor = [UIColor hexColor:@"#F5FAFE"];
           
        }
        NOhistoryCell.title = @"到底啦，您暂无更多历史消息";
        [NOhistoryCell yansejianbian];
        NOhistoryCell.delegate = self;
       
        JXALogMsg(@"到底啦，您暂无更多历史消息");
        return NOhistoryCell;
    }
    
    if ([object isKindOfClass:[NSString class]]) {
//        if ([object isEqualToString:@"人工客服"]) {
//            NSString *turnAgentCellIdentifier = [JXMessageTurnAgentCell cellIdentifier];
//            JXMessageTurnAgentCell *turnAgentCell = (JXMessageTurnAgentCell *)[tableView
//                                                                dequeueReusableCellWithIdentifier:turnAgentCellIdentifier];
//            if (turnAgentCell == nil) {
//                turnAgentCell = [[JXMessageTurnAgentCell alloc] initWithStyle:UITableViewCellStyleDefault
//                                                    reuseIdentifier:turnAgentCellIdentifier];
//                turnAgentCell.selectionStyle = UITableViewCellSelectionStyleNone;
//                turnAgentCell.userInteractionEnabled = YES;
//                turnAgentCell.titleLabelBkgColor = JXColorWithRGB(228, 228, 228);
//                turnAgentCell.titleLabelColor = JXColorWithRGB(183, 183, 183);
//            }
//            turnAgentCell.title = object;
//            turnAgentCell.message = (JXMessage *)[_dataSource objectAtIndex:indexPath.row - 1];
//            if (!turnAgentCell.delegate) turnAgentCell.delegate = self;
//            return turnAgentCell;
//        }

        NSString *timeCellIdentifier = [JXMessageTimeCell cellIdentifier];
        JXMessageTimeCell *timeCell = (JXMessageTimeCell *)[tableView
                dequeueReusableCellWithIdentifier:timeCellIdentifier];
        if (timeCell == nil) {
            timeCell = [[JXMessageTimeCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                reuseIdentifier:timeCellIdentifier];
            timeCell.selectionStyle = UITableViewCellSelectionStyleNone;
            timeCell.userInteractionEnabled = NO;
            timeCell.titleLabelBkgColor = JXColorWithRGB(228, 228, 228);
            timeCell.titleLabelColor = JXColorWithRGB(183, 183, 183);
        }
        timeCell.title = object;
        return timeCell;
    }

   
    if ([object isKindOfClass:[JXMessage class]]) {
        JXMessage *message = (JXMessage *)object;
        if (message.type == JXMessageTypeQuickCard) {
            //快捷卡片消息
            JXALogMsg(@"进入快捷卡片消息");
            NSString *quickCardCellIdentifier = [JXQuickCardTableViewCell cellIdentifier];
            JXQuickCardTableViewCell *quickCardCell = (JXQuickCardTableViewCell *)[tableView
                    dequeueReusableCellWithIdentifier:quickCardCellIdentifier];
            if (quickCardCell == nil) {
                quickCardCell = [[JXQuickCardTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                    reuseIdentifier:quickCardCellIdentifier];
                quickCardCell.selectionStyle = UITableViewCellSelectionStyleNone;
                quickCardCell.userInteractionEnabled = YES;
            }
            quickCardCell.title = object;
            quickCardCell.delegate = self;
            quickCardCell.optionItems = message.quickCardItems;
            return quickCardCell;
            
        }

    }
    
    
    
   
    if (_delegate && [_delegate respondsToSelector:@selector(chatViewController:cellForMessage:)]) {
        UITableViewCell *cell = [_delegate chatViewController:self cellForMessage:object];
        if (cell) {
            if ([cell isKindOfClass:[JXMessageCell class]]) {
                JXMessageCell *msgCell = (JXMessageCell *)cell;
                if (!msgCell.delegate) msgCell.delegate = self;
                if (msgCell.bubbleView.textLabel) {
                    msgCell.bubbleView.textLabel.delegate = self;
                }
            }
            return cell;
        }
    }

    
    ///--------张超（下）0416添加代码，修改长按气泡，出现系统框的bug-----/
  
//    JXMessage *message = (JXMessage *)object;//张超
//    NSTimeInterval timestamp = message.timestamp;
//    NSTimeInterval currenttimestamp = [[NSDate date] timeIntervalSince1970];
//    NSString *cellIdentifier = [JXMessageCell cellIdentifierForMessage:object];
//    JXALogMsg(@"cellIdentifier2=%@",cellIdentifier);
//    JXCommonMessageCell *msgCell =
//    (JXCommonMessageCell *)[tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//    if (!msgCell) {
//        JXALogMsg(@"新建msgcell");
//        msgCell = [[JXCommonMessageCell alloc] initWithStyle:UITableViewCellStyleDefault
//                                             reuseIdentifier:cellIdentifier
//                                                     message:object];
//        msgCell.selectionStyle = UITableViewCellSelectionStyleDefault;
//        msgCell.avatarCornerRadius = 45/2;
//        msgCell.delegate = self;
//        if(!message.isSender && (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage || message.type == JXMessageTypeSatisfield)) {
//            __weak typeof(self) weakSelf = self;
//            __weak typeof(msgCell) weakMsgCell = msgCell;
//            msgCell.onTapAction = ^{
//                // 如果希望确保在 block 作用域内对象不被释放，可以转化为一个临时的强引用
//                __strong typeof(weakMsgCell) strongMsgCell = weakMsgCell;
//                [weakSelf showCopyView:strongMsgCell andIndexPathRow:indexPath.row];
//            };
//        }
//        if(currenttimestamp - timestamp < 2* 60){
//            if(message.isSender && !message.isLeaveMessage) {
//                if (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage) {
//
//
//                    __weak typeof(self) weakSelf = self;
//                    __weak typeof(msgCell) weakMsgCell = msgCell;
//                    msgCell.onTapAction = ^{
//                        // 如果希望确保在 block 作用域内对象不被释放，可以转化为一个临时的强引用
//                        __strong typeof(weakMsgCell) strongMsgCell = weakMsgCell;
//                        [weakSelf showRevokeAndCopyView:weakMsgCell andIndexPath:indexPath];
//                    };
//
//                } else {
//
//                    __weak typeof(self) weakSelf = self;
//                    __weak typeof(msgCell) weakMsgCell = msgCell;
//                    msgCell.onTapAction = ^{
//                        // 如果希望确保在 block 作用域内对象不被释放，可以转化为一个临时的强引用
//                        __strong typeof(weakMsgCell) strongMsgCell = weakMsgCell;
//                        [weakSelf showRevokeView:weakMsgCell andIndexPathRow:indexPath.row];
//                    };
//
//                }
//            }
//
//        } else {
//            if(message.isSender && !message.isLeaveMessage) {
//                if (message.type == JXMessageTypeText || message.type == JXMessageTypeLeaveMessage) {
//
//                    __weak typeof(self) weakSelf = self;
//                    __weak typeof(msgCell) weakMsgCell = msgCell;
//                    msgCell.onTapAction = ^{
//                        // 如果希望确保在 block 作用域内对象不被释放，可以转化为一个临时的强引用
//                        __strong typeof(weakMsgCell) strongMsgCell = weakMsgCell;
//                        [weakSelf showCopyView:weakMsgCell andIndexPathRow:indexPath.row];
//                    };
//                }
//            }
//        }
//            if (msgCell.bubbleView.textLabel) {
//                msgCell.bubbleView.textLabel.delegate = self;
//
//            }
// }
    
        ///--------张超（上）-----/
    ///张超0510
        NSString *cellIdentifier = [JXMessageCell cellIdentifierForMessage:object];
        JXALogMsg(@"cellIdentifier2=%@",cellIdentifier);
        JXCommonMessageCell *msgCell =
                (JXCommonMessageCell *)[tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        if (!msgCell) {
            JXALogMsg(@"新建msgcell");
            msgCell = [[JXCommonMessageCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                 reuseIdentifier:cellIdentifier
                                                         message:object];
            msgCell.selectionStyle = UITableViewCellSelectionStyleDefault;
            msgCell.avatarCornerRadius = 45/2;
            msgCell.delegate = self;
            WEAKSELF;
            msgCell.onTapAction = ^(UITapGestureRecognizer *gesture){

                [weakSelf handleLongPress:gesture]; //张超0513

                                };
            if (msgCell.bubbleView.textLabel) {
                msgCell.bubbleView.textLabel.delegate = self;
            }
        }
    
//    NSString *cellIdentifier = [JXMessageCell cellIdentifierForMessage:object];
//    JXALogMsg(@"cellIdentifier2=%@",cellIdentifier);
//    JXCommonMessageCell *msgCell =
//            (JXCommonMessageCell *)[tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//    if (!msgCell) {
//        JXALogMsg(@"新建msgcell");
//        msgCell = [[JXCommonMessageCell alloc] initWithStyle:UITableViewCellStyleDefault
//                                             reuseIdentifier:cellIdentifier
//                                                     message:object];
//        msgCell.selectionStyle = UITableViewCellSelectionStyleDefault;
//        msgCell.avatarCornerRadius = 45/2;
//        msgCell.delegate = self;
//        if (msgCell.bubbleView.textLabel) {
//            msgCell.bubbleView.textLabel.delegate = self;
//        }
//    }
    
    
    
    
    if ([object isKindOfClass:[JXMessage class]]) {
        JXMessage *shMessage = (JXMessage *)object;
        if (shMessage.type == JXMessageTypeAudio) {
            JXALogMsg(@"新建语音msgcell");
            msgCell = [[JXCommonMessageCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                 reuseIdentifier:cellIdentifier
                                                         message:object];
            msgCell.selectionStyle = UITableViewCellSelectionStyleDefault;
            msgCell.avatarCornerRadius = 45/2;
            msgCell.delegate = self;
            if (msgCell.bubbleView.textLabel) {
                msgCell.bubbleView.textLabel.delegate = self;
            }
        }
    }
    
    if (msgCell.message != object) {
        msgCell.message = object;
        [msgCell updateMessageStatus];
    } else {
        msgCell.message = object;
        [msgCell updateMessageStatus];
    }
    if (msgCell.message.type == JXMessageTypeText) {

    }
    
    
    return msgCell;
}

#pragma mark - private method

- (NSIndexPath *)indexPathForMessage:(JXMessage *)message {
    if (!message || message.indexInTableView < 0) return nil;
    return [NSIndexPath indexPathForRow:message.indexInTableView inSection:0];
}

- (JXMessageCell *)cellForMessage:(JXMessage *)message {
    NSIndexPath *indexPath = [self indexPathForMessage:message];
    if (!indexPath) return nil;
    return (JXMessageCell *)[self.tableView cellForRowAtIndexPath:indexPath];
}

- (void)reloadCellForMessage:(JXMessage *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSIndexPath *indexPath = [self indexPathForMessage:message];
        if (!indexPath ) return;
            // Fallback on earlier versions
        UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
        if (!cell) {
            return;
        }
        [self.tableView reloadRowsAtIndexPaths:@[ indexPath ]
                              withRowAnimation:UITableViewRowAnimationNone];
    });
}

- (void)loadDocument:(NSString *)documentPath name:(NSString *)name {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self hideHUD];
        [[SLHudView sharedHUD] hideHUD];
        UIDocumentInteractionController *doc= [UIDocumentInteractionController
                                               interactionControllerWithURL:[NSURL fileURLWithPath:documentPath]];
        doc.name = name;
        doc.delegate = self;
        [doc presentPreviewAnimated:YES];
    });
   
}

//- (void)loadDocument:(NSString *)documentPath name:(NSString *)name {
//    dispatch_async(dispatch_get_main_queue(), ^{
//        [self hideHUD];
//        [[SLHudView sharedHUD] hideHUD];
//        
//        // 通过 CFStringConvertEncodingToNSStringEncoding 获取 GB18030 编码
//               NSStringEncoding gb18030Encoding = CFStringConvertEncodingToNSStringEncoding(kCFStringEncodingGB_18030_2000);
//        NSURL *fileURL = [NSURL fileURLWithPath:documentPath];
//        NSError *error;
//        // 指定编码方式为UTF - 8
//        NSString *fileContent = [[NSString alloc] initWithContentsOfURL:fileURL encoding:gb18030Encoding error:&error];
//        if (fileContent!= nil) {
//            // 处理文件内容
//        } else {
//            // 处理错误
//            JXALogMsg(@"Error reading file: %@", error);
//        }
//       
//        UIDocumentInteractionController *doc= [UIDocumentInteractionController
//                                               interactionControllerWithURL:[NSURL fileURLWithPath:fileContent]];
//        doc.name = name;
//        doc.delegate = self;
//        [doc presentPreviewAnimated:YES];
//    });
//   
//}

#pragma mark - JXVoiceMessagePlayerDelegate

- (void)stopCellAudioPlayAnimationWithMessageID:(NSString *)messageID {
    if (![_conversation isCachedMessageId:messageID]) return;
    JXMessage *message = [_conversation messageForId:messageID];
    message.isMediaPlaying = NO;
    [self reloadCellForMessage:message];
}

- (void)audioFilePlayFinishedWithMessageID:(NSString *)messageID {
    [self stopCellAudioPlayAnimationWithMessageID:messageID];
}

- (void)audioFilePlayFailedWithMessageID:(NSString *)messageID error:(NSString *)error {
    [self stopCellAudioPlayAnimationWithMessageID:messageID];
    [sJXHUD showMessage:[NSString stringWithFormat:@"%@", error] duration:1.2];
}

#pragma mark - JXMessageFileDownloaderDelegate

- (void)didMessage:(NSString *)messageID updateProgress:(float)progress {
    if (![_conversation isCachedMessageId:messageID]) return;
    JXMessage *message = [_conversation messageForId:messageID];
    message.progress = progress;
    JXMessageCell *cell = [self cellForMessage:message];
    dispatch_async(dispatch_get_main_queue(), ^{
        [cell updateMessageStatus];
    });
    // 若调用该方法会阻塞线程
    //    [self reloadCellForMessage:message];
}

- (void)messageFileDownloadSuccesed:(NSString *)messageID {
    if (![_conversation isCachedMessageId:messageID]) return;
    JXMessage *message = [_conversation messageForId:messageID];
    message.progress = 1.0;
    if(message.type == JXMessageTypeFile) {
        [self loadDocument:message.localURL name:message.fileName];
    }
    
    [self reloadCellForMessage:message];
}

- (void)messageFileDownloadFailed:(NSString *)messageID {
    if (![_conversation isCachedMessageId:messageID]) return;
    JXMessage *message = [_conversation messageForId:messageID];
    message.progress = -1;
    [sJXHUD showMessage:JXUIString(@"fail to download") duration:0.8];

    [self reloadCellForMessage:message];
}

#pragma mark - JXChatManagerDelegate

- (void)didRemoveMessage:(JXMessage *)message {
    if ([self isMessageInConversation:message]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (message.isResendMessage) {
                [self removeMessage:message];
                return;
            }
            
            if (message.type == JXMessageTypeRevoke) {
//                NSInteger row = [self.dataSource indexOfObject:message];
                [self.dataSource removeObject:message];
//                NSIndexPath *indexpath = [NSIndexPath indexPathWithIndex:row];
//                [self.tableView reloadRowsAtIndexPaths:@[indexpath] withRowAnimation:UITableViewRowAnimationNone ];
            }
            if ([self.dataSource containsObject:message] && message.type != JXMessageTypeRevoke) {
                JXMessage *revokeTipMessage = [[JXMessage alloc] initWithConversation:self.conversation];
                if (message.direction == JXMessageDirectionSend) {
                    if (message.type == JXMessageTypeText) {
                        [revokeTipMessage setTipsContent:@"你撤回了一条消息"];
                        //通过这个属性来判断是需要重新编辑
                        revokeTipMessage.isEditMessage = YES;
                        revokeTipMessage.revokeTextMessage = message.textToDisplay;
                        
                    } else {
                        [revokeTipMessage setTipsContent:@"你撤回了一条消息"];
                    }
                    
                } else {
                    [revokeTipMessage setTipsContent:@"客服撤回了一条消息"];
                }
                NSInteger row = [self.dataSource indexOfObject:message];
                [self.dataSource replaceObjectAtIndex:row withObject:revokeTipMessage];
//                [self.tableView reloadData];
//                [self.tableView scrollToBottomWithAnimation:YES];
                NSIndexPath *indexpath = [NSIndexPath indexPathForRow:row inSection:0];
                NSArray *indexpaths = [NSArray arrayWithObject:indexpath];
                [self.tableView reloadRowsAtIndexPaths:indexpaths withRowAnimation:UITableViewRowAnimationAutomatic ];
            }
        });
    }
}

- (void)didReceiveMessage:(JXMessage *)message {
    if ([self isMessageInConversation:message]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (message.type == JXMessageTypeText || message.type == JXMessageTypeSatisfield|| message.type == JXMessageTypeLeaveMessage) {
                message.isRead = YES;

            }
            if (message.isRobot && [message.textToDisplay isEqualToString:@"ROBOT_ENTER"]) {
                return;
            }
            [self addMessage:message];
        });
    }
}

- (void)didReceiveRevokeMessage:(JXMessage *)message {
    if ([self.conversation isCachedMessageId:message.messageId]) {
        [self.conversation deleteMessage:message];
    } else {
        [self removeMessage:message];
    }
//    JXMessage *revokeTipMessage = [[JXMessage alloc] initWithConversation:self.conversation];
//    [revokeTipMessage setTipsContent:@"对方撤回了一条消息"];
//    [self addMessage:revokeTipMessage];
}

- (void)didInsertMessage:(JXMessage *)message {
    if ([self isMessageInConversation:message]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self addMessage:message];
        });
    }
}

- (void)didMessageStatusChanged:(JXMessage *)message {
    JXMessageStatus status = message.status;
    if ([self isMessageInConversation:message]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (status == JXMessageStatusDownload) {
                message.cellHeight = 0;
                if (message.type == JXMessageTypeVideo ||message.type == JXMessageTypeImage) {
                    JXALogMsg(@"视频缩略图下载完成");
//                    [self.tableView reloadData];
                    
                }
            } else if (status == JXMessageStatusSend) {
                message.progress = 1;
                if (message.type == JXMessageTypeRevoke) {
                    if ([self.conversation isCachedMessageId:message.receiptId]) {
                        [self.conversation deleteMessage:message];

                    } else {
                        [self removeMessage:message];
                    }
//                    JXMessage *revokeTipMessage = [[JXMessage alloc] initWithConversation:self.conversation];
//                    [revokeTipMessage setTipsContent:@"你撤回了一条消息"];
//                    [self addMessage:revokeTipMessage];
//                    return;
                }
            }
            [self reloadCellForMessage:message];
        });
    }
}

- (void)didMessageUploadStatusChanged:(JXMessage *)message progress:(float)progress {
    if ([self isMessageInConversation:message]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            //20250429 删除发送视频进度百分比
            //20250514 注释掉有进度就更新转圈，转圈就正常了
//            message.progress = progress;
//            [self reloadCellForMessage:message];
        });
    }
}

#pragma mark - JXMessageCellDelegate

- (void)richMessageCellSelected:(JXMessage *)message isImage:(BOOL)isImage {
    if (isImage) {
//        JXImageViewController *reviewVC = [[JXImageViewController alloc] initWithMessage:message];
//        self.isTouchImageOrVideo = YES;
//        [self.navigationController pushViewController:reviewVC animated:YES];
        
        [self setupFullScreenImageView];
        //张超0507 （解决340bug）
        NSData *imgData = [NSData dataWithContentsOfFile:message.localURL];
        if (!imgData) {
            imgData = [NSData dataWithContentsOfFile:message.thumbUrlToDisplay];
        }
        UIImage* image = [UIImage animatedImageWithAnimatedGIFData:imgData];
        [self showFullScreenImage:image];
        
    } else {//唐松辉 20250423
        if (message.type == JXMessageTypeProduct) {
//            [self sendTextMessage:message.linkURL];
            if ([JXMCSUserManager sharedInstance].deepalProductRoute) {
                [JXMCSUserManager sharedInstance].deepalProductRoute(message.linkURL);
            } else {
                JXWebViewController *netViewController = [[JXWebViewController alloc] init];
                self.isTouchImageOrVideo = YES;
                netViewController.netString = message.linkURL;
                [self.navigationController pushViewController:netViewController animated:YES];
            }
           
        } else {
            JXWebViewController *netViewController = [[JXWebViewController alloc] init];
            netViewController.netString = message.linkURL;
            [self.navigationController pushViewController:netViewController animated:YES];
        }
    }
}

//流程消息
- (void)flowMessageCellSelected:(JXMessage *)message {
    JXALogMsg(@"流程消息点击了");
    //取出标题和答案
    NSMutableArray *array = [NSMutableArray array];
    NSArray *items = message.flowItems;
    for (NSDictionary *item in items) {
        JXFlow *fow = [[JXFlow alloc] init];
        NSString *itemName = item[@"itemName"];
        NSDictionary *itemValue = item[@"itemValue"];
        NSString *html = itemValue[@"html"];
        html = [html stringByReplacingPatternInString:@"<p>" withTemplate:@""];
        html = [html stringByReplacingPatternInString:@"</p>" withTemplate:@""];
        fow.title = itemName;
        fow.content = html;
        
        [array addObject:fow];
    }
        JXFlowViewController *flowViewController =
        [[JXFlowViewController alloc] init];
        flowViewController.title = message.flowTitle;
    flowViewController.flowArray = array;
        [self.navigationController
         pushViewController:flowViewController
         animated:YES];
}

- (void)messageCellSelected:(JXMessage *)message {
    JXMessageCell *cell = [self cellForMessage:message];
    
    if (![cell isKindOfClass:[JXMessageCell class]]&& ![cell isKindOfClass:[JXMessageTurnAgentCell class]]) return;

    if ([cell isCustomBubbleView:message]) {
        // callback here
        return;
    }

    switch (message.type) {
        case JXMessageTypeText:
        case JXMessageTypeLeaveMessage:
        case JXMessageTypeSatisfield:
            [self textMessageCellSelected:message];
            break;
        case JXMessageTypeImage: {
            self.isTouchImageOrVideo = YES;
            message.isRead = YES;
//            JXImageViewController *reviewVC =
//                    [[JXImageViewController alloc] initWithMessage:message];
//            [self.navigationController pushViewController:reviewVC animated:YES];
            [self.messageToolbar resignFirstResponder];
            [self setupFullScreenImageView];
            //张超0507 （解决340bug）
            NSData *imgData = [NSData dataWithContentsOfFile:message.localURL];
            if (!imgData) {
                imgData = [NSData dataWithContentsOfFile:message.thumbUrlToDisplay];
            }
            UIImage* image = [UIImage animatedImageWithAnimatedGIFData:imgData];
            [self showFullScreenImage:image];
            
            
        } break;
        case JXMessageTypeLocation: {
           
            message.isRead = YES;
            NSString *placeName;
            NSString *loction;
//            [JXMCSUserManager sharedInstance].deepalMapRoute(@"");
            if ([message.label containsString:@"|"]) {
                NSRange range = [message.label rangeOfString:@"|"];
                if (range.length) {
                    placeName =  [message.label substringToIndex:range.location];
                    loction = [message.label substringFromIndex:range.location + 1];
                }
            } else {
                placeName = message.label;
            }
            if ([JXMCSUserManager sharedInstance].deepalMapRoute) {
                NSString *type;
                NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
              if (cachedType.length) {
                  type = cachedType;
              } else {
                  type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
              }
                if ([type isEqualToString:@"zhchangan"]) {
                    CLLocationCoordinate2D baiduLocation = CLLocationCoordinate2DMake(message.latitude, message.longitude);
                    
                    CLLocationCoordinate2D amapLocationBack = JXbaiduToAmap(baiduLocation);
                    double latitude = amapLocationBack.latitude;
                    double longitude = amapLocationBack.longitude;
                    [JXMCSUserManager sharedInstance].deepalMapRoute(longitude, latitude, placeName, loction);
                } else {
                    [JXMCSUserManager sharedInstance].deepalMapRoute(message.longitude, message.latitude, placeName, loction);
                }
                
            } else {
                //旧版
                CLLocation *location = [[CLLocation alloc] initWithLatitude:message.latitude
                                                                  longitude:message.longitude];
                JXLocationViewController *positionVC =
                        [[JXLocationViewController alloc] initWithLoction:location];
                NSString *placeName;
                NSString *loction;
    //            [JXMCSUserManager sharedInstance].deepalMapRoute(@"");
                if ([message.label containsString:@"|"]) {
                    NSRange range = [message.label rangeOfString:@"|"];
                    if (range.length) {
                        placeName =  [message.label substringToIndex:range.location];
                        loction = [message.label substringFromIndex:range.location + 1];
                    }
                }
                positionVC.locationDescribe = message.label;
//                positionVC.locationDescribe = loction;
                [self.navigationController pushViewController:positionVC animated:YES];
//                UINavigationController *nav =
//                        [[UINavigationController alloc] initWithRootViewController:positionVC];
//                nav.modalPresentationStyle = 0;
//                [self presentViewController:nav animated:YES completion:nil];
            }
           
           // 新版本
//            JXWebViewController * locationWebVC = [[JXWebViewController alloc] init];
//            locationWebVC.title = message.label;
//            locationWebVC.netString = [NSString stringWithFormat:@"https://uri.amap.com/navigation?to=%f,%f",message.longitude,message.latitude];
//            JXALogMsg(@"locationWebVC.netString=%@",locationWebVC.netString);
//            [self.navigationController pushViewController:locationWebVC animated:YES];
            
            
//            [self onClickButtonWithMessage:message];

        } break;
        case JXMessageTypeAudio: {
            JXVoiceMessagePlayer *voicePlayer = [JXVoiceMessagePlayer sharedInstance];
            [voicePlayer playAudioWithFilePath:message.localURL messageID:message.messageId];
            message.isRead = YES;
        } break;
        case JXMessageTypeFile: {
            NSURL *URL = [NSURL URLWithString:message.remoteURL];
            JXALogMsg(@"remoteURL=%@",message.remoteURL);
            if ([[UIApplication sharedApplication] canOpenURL:URL]) {
                    [[UIApplication sharedApplication] openURL:URL options:@{} completionHandler:nil];
                } else {
                    JXALogMsg(@"无法打开该链接");
                }
            /*
            NSData *data = [NSData dataWithContentsOfFile:message.localURL];
            if (data.length == message.fileSize) {
                [self loadDocument:message.localURL name:message.fileName];
                return;
            }
            if ([data length] != message.fileSize) {
                if ([data length] < message.fileSize) {
                    NSTimeInterval date = [[NSDate date] timeIntervalSince1970] * 1000;
                    if (date < message.expiredTime) {
                        [JXMessageFileDownloader downloadFileForMessage:message];
                    } else {
                        [sJXHUD showMessage:JXUIString(@"file timeout tips") duration:0.8];
                    }
                }
            }
             */
           
//            [self loadDocument:message.localURL name:message.fileName];
//            UIActivityViewController *controller =
//                    [[UIActivityViewController alloc] initWithActivityItems:@[ data ]
//                                                      applicationActivities:nil];
//            [self presentViewController:controller animated:YES completion:nil];
            
        } break;
        case JXMessageTypeVideo: {
            self.isTouchImageOrVideo = YES;
            JXVideoViewController *videoVC =
                    [[JXVideoViewController alloc] initWithMessage:message];
            videoVC.modalPresentationStyle = 0;
            [self presentViewController:videoVC animated:YES completion:nil];
        } break;
        default:
            break;
    }
}

////开始导航
//- (void)onClickButtonWithMessage:(JXMessage *)message {
//    
//    UIAlertController *alertController =
//    [UIAlertController alertControllerWithTitle:nil
//                                        message:nil
//                                 preferredStyle:UIAlertControllerStyleActionSheet];
//    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:JXUIString(@"cancel") style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
////        [self dismissViewControllerAnimated:YES completion:nil];
//    }];
//    [alertController addAction:cancelAction];
//    
//    //腾讯地图
//    UIAlertAction *txdtAction = [UIAlertAction actionWithTitle:@"腾讯地图" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
//        WEAKSELF;
//        NSString *urlsting;
//        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"qqmap://"]]){
//            urlsting =[[NSString stringWithFormat:@"qqmap://map/routeplan?type=drive&from=%@&to=%@&tocoord=%lf,%lf&referer=OB4BZ-D4W3U-B7VVO-4PJWW-6TKDJ-WPB77",@"我的位置",message.locationDescribe,message.currentLocation.coordinate.latitude,message.currentLocation.coordinate.longitude] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
//        } else {
//            [[JXHUD sharedHUD] showMessage:@"请先下载腾讯地图" duration:1.0 inView:self.view];
//        }
//        
//        if (@available(iOS 10.0, *)) {
//            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting] options:@{} completionHandler:nil];
//        } else {
//            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting]];
//        }
//        
//    }];
//    [alertController addAction:txdtAction];
//    
//    
//    //高德地图
//    UIAlertAction *gddtAction = [UIAlertAction actionWithTitle:@"高德地图" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
//        WEAKSELF;
//        NSString *urlsting;
//        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"iosamap://"]]) {
//            urlsting =[[NSString stringWithFormat:@"iosamap://path?sourceApplication=applicationName&sid=BGVIS1&did=BGVIS2&dlat=%lf&dlon=%lf&dname=%@&dev=0&t=0",weakSelf.currentLocation.coordinate.latitude,weakSelf.currentLocation.coordinate.longitude,weakSelf.locationDescribe] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
//        }else {
//            [[JXHUD sharedHUD] showMessage:@"请先下载高德地图" duration:1.0 inView:self.view];
//        }
//     
//        if (@available(iOS 10.0, *)) {
//            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting] options:@{} completionHandler:nil];
//        } else {
//            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting]];
//        }
//        
//    }];
//    [alertController addAction:gddtAction];
//    
//    //百度地图
//    UIAlertAction *bddtAction = [UIAlertAction actionWithTitle:@"百度地图" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
//        WEAKSELF;
//        NSString *urlsting;
//        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"baidumap://"]]){
////            //转换百度坐标
////            CLLocationCoordinate2D xcoordinate=[self getBaiDuCoordinateByGaoDeCoordinate:coordinate];
//            urlsting =[[NSString stringWithFormat:@"baidumap://map/direction?origin=我的位置&destination=latlng:%f,%f|name:%@&mode=driving&coord_type=gcj02",weakSelf.currentLocation.coordinate.latitude,message.currentLocation.coordinate.longitude,message.locationDescribe] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
//        } else {
//            [[JXHUD sharedHUD] showMessage:@"请先下载百度地图" duration:1.0 inView:self.view];
//        }
//        
//        if (@available(iOS 10.0, *)) {
//            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting] options:@{} completionHandler:nil];
//        } else {
//            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting]];
//        }
//        
//    }];
//    [alertController addAction:bddtAction];
//        
//    alertController.modalPresentationStyle = 0;
//    [self presentViewController:alertController animated:YES completion:nil];
//}

- (void)textMessageCellSelected:(JXMessage *)message {
/*
    NSArray *matchs = [message urlMatches];
    NSMutableArray *resultArray = [NSMutableArray array];
    CGFloat showViewHeight = 0;
    for (NSTextCheckingResult *match in matchs) {
        if (match.resultType == NSTextCheckingTypePhoneNumber) {
            [resultArray addObject:match];
            CGFloat textHeight = [self getTextHeightWithText:match.phoneNumber];
            textHeight = textHeight > 60 ? textHeight : 60;
            showViewHeight += textHeight;

        } else if (match.resultType == NSTextCheckingTypeLink) {
            [resultArray addObject:match];
            CGFloat textHeight = [self getTextHeightWithText:match.URL.absoluteString];
            textHeight = textHeight > 60 ? textHeight : 60;
            showViewHeight += textHeight;
        }
    }

    [self.view endEditing:YES];
    if (resultArray.count) {
        if ([UIDevice currentDevice].systemVersion.floatValue < 8.0) {
            JXShowView *showView =
            [[JXShowView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width,
                                                         self.view.frame.size.height)];
            showView.message = message;
            showView.delegate = self;
            [self.view addSubview:showView];
            [self.view bringSubviewToFront:self.showView];
            [showView loadShowView];

        } else {
            UIAlertController *alertController =
            [UIAlertController alertControllerWithTitle:JXUIString(@"please select")
                                                message:@""
                                         preferredStyle:UIAlertControllerStyleActionSheet];
            UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:JXUIString(@"cancel")
                                                                   style:UIAlertActionStyleCancel
                                                                 handler:nil];
            [alertController addAction:cancelAction];
            for (NSTextCheckingResult *result in resultArray) {
                NSString *text;
                UIAlertAction *archiveAction;
                if (result.resultType == NSTextCheckingTypePhoneNumber) {
                    text = result.phoneNumber;
                    if(![text isPhoneNumber] && message.hasHTMLTag) {
                        continue;
                    }
                    WEAKSELF;
                    archiveAction = [UIAlertAction
                                     actionWithTitle:text
                                     style:UIAlertActionStyleDefault
                                     handler:^(UIAlertAction *_Nonnull action) {
                                         UIActionSheet *sheet = [[UIActionSheet alloc]
                                                                 initWithTitle:result.phoneNumber
                                                                 delegate:self
                                                                 cancelButtonTitle:JXUIString(@"cancel")
                                                                 destructiveButtonTitle:nil
                                                                 otherButtonTitles:JXUIString(@"call"), nil];
                                         [sheet showInView:weakSelf.view];
                                     }];
                } else if (result.resultType == NSTextCheckingTypeLink) {
                    text = result.URL.absoluteString;
                    archiveAction = [UIAlertAction
                                     actionWithTitle:text
                                     style:UIAlertActionStyleDefault
                                     handler:^(UIAlertAction *_Nonnull action) {
                                         if([result.URL.absoluteString containsString:@"download.jiaxincloud.com"]) {
                                             [sJXHUD showMessageWithActivityIndicatorView:@"正在下载中" inView:self.view];
                                             [sClient.chatManager downloadfile:result.URL.absoluteString progress:^(float progress) {
                                             } success:^(NSString *localUrl) {
                                                 dispatch_async(dispatch_get_main_queue(), ^{
                                                     [sJXHUD hideHUD];
                                                     [self loadDocument:localUrl name:result.URL.lastPathComponent];
                                                 });
                                             } failure:^(JXError *error) {
                                                 dispatch_async(dispatch_get_main_queue(), ^{
                                                     [sJXHUD hideHUD];
                                                     [sJXHUD showMessage:@"下载失败" duration:1.5 inView:self.view];
                                                 });
                                             }];
                                         } else {
                                             JXWebViewController *netViewController =
                                             [[JXWebViewController alloc] init];
                                             netViewController.netString = result.URL.absoluteString;
                                             [self.navigationController
                                              pushViewController:netViewController
                                              animated:YES];
                                         }

                                     }];
                }
                [alertController addAction:archiveAction];
            }
            [self presentViewController:alertController animated:YES completion:nil];
        }
    }
*/
}

- (void)textMessageCellSelectedLink:(NSTextCheckingResult *)result isPhoneNum:(BOOL)isPhoneNum {
    if (isPhoneNum) {
        [[UIApplication sharedApplication]
         openURL:[NSURL URLWithString:[NSString stringWithFormat:@"telprompt://%@",
                                       result.phoneNumber]]];
    } else {
        JXWebViewController *netViewController = [[JXWebViewController alloc] init];
        netViewController.netString = result.URL.absoluteString;
        [self.navigationController pushViewController:netViewController animated:YES];
    }
}


- (CGFloat)getTextHeightWithText:(NSString *)text {

    CGSize size = [text boundingRectWithSize:CGSizeMake(self.view.bounds.size.width, CGFLOAT_MAX)
                                       options:NSStringDrawingUsesLineFragmentOrigin |
                                               NSStringDrawingUsesFontLeading
                                    attributes:@{
                                        NSFontAttributeName : [UIFont systemFontOfSize:16]
                                    }
                                       context:nil]
                          .size;
    return size.height;
}

- (CGRect)getTextRectWithText:(NSString *)text {

    CGRect rect = [text boundingRectWithSize:CGSizeMake(self.view.bounds.size.width, CGFLOAT_MAX)
                                     options:NSStringDrawingUsesLineFragmentOrigin |
                   NSStringDrawingUsesFontLeading
                                  attributes:@{
                                               NSFontAttributeName : [UIFont systemFontOfSize:16]
                                               }
                                     context:nil];
    return rect;
}

- (void)messageCell:(JXMessageCell *)cell fileMessageIconViewSelected:(JXMessage *)message {
    NSData *data = [NSData dataWithContentsOfFile:message.localURL];
    if ([data length] < message.fileSize) {
        NSTimeInterval date = [[NSDate date] timeIntervalSince1970] * 1000;
        if (date < message.expiredTime) {
            [JXMessageFileDownloader downloadFileForMessage:message];
        } else {
            [sJXHUD showMessage:JXUIString(@"file timeout tips") duration:0.8];
        }
    }
}

#pragma mark - UIDocumentInteractionControllerDelegate

- (UIViewController *)documentInteractionControllerViewControllerForPreview:(UIDocumentInteractionController *)controller{
    
    return self;
}

- (UIView*)documentInteractionControllerViewForPreview:(UIDocumentInteractionController*)controller {
    
    return self.tableView;
}

- (CGRect)documentInteractionControllerRectForPreview:(UIDocumentInteractionController*)controller {
    
    return CGRectMake(0, 30, [UIScreen mainScreen].bounds.size.width, [UIScreen mainScreen].bounds.size.height);
}


#pragma mark - UIActionSheetDelegate

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == actionSheet.firstOtherButtonIndex) {
        [[UIApplication sharedApplication]
                openURL:[NSURL URLWithString:[NSString stringWithFormat:@"telprompt://%@",
                                                                        actionSheet.title]]];
    }
}

#pragma mark - JXShowViewDelegate
- (void)didSelectedUrlString:(NSString *)urlString {
    JXWebViewController *netViewController = [[JXWebViewController alloc] init];
    netViewController.netString = urlString;
    [self.navigationController pushViewController:netViewController animated:YES];
}

- (CGRect)boundingRectForCharacterRange:(NSRange)range andAttributedString:(NSAttributedString *)attributedstr size:(CGSize)size{
    NSTextStorage *textStorage = [[NSTextStorage alloc] initWithAttributedString:attributedstr];
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];
    [textStorage addLayoutManager:layoutManager];
    NSTextContainer *textContainer = [[NSTextContainer alloc] initWithSize:size];
    textContainer.lineFragmentPadding = 0;
    [layoutManager addTextContainer:textContainer];

    NSRange glyphRange;

    [layoutManager characterRangeForGlyphRange:range actualGlyphRange:&glyphRange];

    CGRect rect = [layoutManager boundingRectForGlyphRange:glyphRange inTextContainer:textContainer];
    rect.origin.y += 8;
    return rect;
}

#pragma mark - UITextviewDelegate
    
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange {
   //0501 张超
    if ([URL.scheme isEqualToString:@"applewebdata"] && [URL.path hasPrefix:@"/www."]) {
                                        // 3. 移除开头的斜杠，构建完整 URL
                                        NSString *domain = [URL.path substringFromIndex:1];
                                        NSURL *correctURL = [NSURL URLWithString:[NSString stringWithFormat:@"https://%@", domain]];
                                        
                                        if ([[UIApplication sharedApplication] canOpenURL:correctURL]) {
                                            [[UIApplication sharedApplication] openURL:correctURL options:@{} completionHandler:nil];
                                        } else {
                                            JXALogMsg(@"无法打开该链接");
                                        }
        return NO;
                                    }
    
    
    if ([URL.absoluteString isEqualToString:@"about:blank"]) {
        if ([[UIApplication sharedApplication] canOpenURL:URL]) {
            [[UIApplication sharedApplication] openURL:URL options:@{} completionHandler:nil];
        } else {
            JXALogMsg(@"无法打开该链接");
        }
        return NO;
    }
    
    //#####
    
    JXALogMsg(@"url = %@",URL.absoluteString);
    NSString *urlString = URL.absoluteString;
    NSString *utf8String = [urlString stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    JXALogMsg(@"urlString= %@",urlString);
    JXALogMsg(@"utf8String= %@",utf8String);
    if (containsChineseCharacters(utf8String)) {
                JXALogMsg(@"链接中包含中文");
        // 对链接进行 URL 编码处理
        utf8String = [utf8String stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
            }
    
    
    if ([URL.scheme hasPrefix:@"tel"]) {
        if ([[UIApplication sharedApplication] canOpenURL:URL]) {
            [[UIApplication sharedApplication] openURL:URL options:@{} completionHandler:^(BOOL success) {
            }];
        }
        return NO;
    }
    if ([utf8String hasPrefix:@"jiaxin://"]) {
        NSString *sendText = [utf8String substringFromIndex:9];
        [self sendTextMessage:sendText];
    } else {
        
        if ([utf8String hasPrefix:@"robotflow://"]) {
            //机器人的流程消息
            NSDictionary *flowDic = [self getParamsWithUrlString:utf8String];
            
            NSString *currentQuestion = flowDic[@"currentQuestion"];
            NSString *fid = flowDic[@"fid"];
           NSString *originalQuestion = flowDic[@"originalQuestion"];
           
            [self addCurrentFlowQuestionMessage:currentQuestion];
            //查询流程问题的答案
            WEAKSELF;
        /*
            [sClient.mcsManager getRobotFlowAnswerWithFid:fid originalQuestion:originalQuestion WithCallback:^(id responseObject, NSError *error) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (responseObject) {
                        NSDictionary *dic = (NSDictionary *)responseObject;
                        NSString *flowAnswer = dic[@"data"];
                        JXALogMsg(@"flowAnswer=%@",flowAnswer);
                        [weakSelf addFlowQuestionResponeMessage:flowAnswer andOriginalQuestion:originalQuestion];
                    }
                });
            }];
         */
            
            [sClient.mcsManager getMcsRobotFlowAnswerWithFid:fid originalQuestion:originalQuestion WithCallback:^(id responseObject, NSError *error) {
                if (responseObject) {
                    NSDictionary *dic = (NSDictionary *)responseObject;
                    NSString *flowAnswer = dic[@"answer"];
                    JXALogMsg(@"flowAnswer=%@",flowAnswer);
                    [weakSelf addFlowQuestionResponeMessage:flowAnswer andOriginalQuestion:originalQuestion];
                }
            }];
        } else {
            //        if ([self.delegate respondsToSelector:@selector(didTouchLink:)]) {
            //            [self.delegate didTouchLink:URL.absoluteString];
            //        }else {
            if ([JXMCSUserManager sharedInstance].deepalRoute) {
                
                NSString *regexPattern = generateRegexForHttpUrls();
                NSError *error = nil;
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regexPattern options:NSRegularExpressionCaseInsensitive error:&error];
                if (error) {
                    JXALogMsg(@"正则表达式创建出错: %@", error.localizedDescription);
                   
                }

                NSTextCheckingResult *result = [regex firstMatchInString:utf8String options:0 range:NSMakeRange(0, utf8String.length)];
                if (result) {
                    if ([[UIApplication sharedApplication] canOpenURL:URL]) {
                            [[UIApplication sharedApplication] openURL:URL options:@{} completionHandler:nil];
                        } else {
                            JXALogMsg(@"无法打开该链接");
                        }
                } else {
                    if ([urlString containsString:@"http://"]) {
                        if ([[UIApplication sharedApplication] canOpenURL:URL]) {
                                [[UIApplication sharedApplication] openURL:URL options:@{} completionHandler:nil];
                            } else {
                                JXALogMsg(@"无法打开该链接");
                            }
                    } else {
                        //执行深蓝的链接代码
                        id obj = [[NSUserDefaults standardUserDefaults] objectForKey:urlString];
                        
                        int type = 0;
                        if (obj && [obj isKindOfClass:[NSString class]]) {
                            type = [[[NSUserDefaults standardUserDefaults] objectForKey:urlString] intValue];
                        }
                        [JXMCSUserManager sharedInstance].deepalRoute(type, utf8String);
                    }
                }
                
                
               
                
            } else {
                if ([[UIApplication sharedApplication] canOpenURL:URL]) {
                        [[UIApplication sharedApplication] openURL:URL options:@{} completionHandler:nil];
                    } else {
                        JXALogMsg(@"无法打开该链接");
                    }
            }
            
          
            
//                                    JXWebViewController *netViewController =
//                                    [[JXWebViewController alloc] init];
//                                    netViewController.netString = utf8String;
//                                    [self.navigationController
//                                     pushViewController:netViewController
//                                     animated:YES];
         
        }

    }
    return NO;
}


//张超0507  （解决340bug） 下
//- (void)setupFullScreenImageView {
//    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//    window.backgroundColor = [UIColor blackColor];
//    
//    CGRect selfFrame = window.frame;
//    self.scrollView = [[UIScrollView alloc] initWithFrame:selfFrame];
//    self.scrollView.backgroundColor = [UIColor blackColor];
//    self.scrollView.delegate = self;
//    self.scrollView.minimumZoomScale = 1;
//    self.scrollView.maximumZoomScale = 3.0;
//    self.scrollView.scrollEnabled = YES;
//    self.scrollView.userInteractionEnabled = YES;
//    
//
//    
//    self.fullScreenImageView = [[UIImageView alloc] initWithFrame:window.frame];
//    self.fullScreenImageView.contentMode = UIViewContentModeScaleAspectFit;
//    self.fullScreenImageView.backgroundColor = [UIColor blackColor];
//    self.fullScreenImageView.userInteractionEnabled = YES;
//
//    self.fullScreenImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
//    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hideFullScreenImage)];
//    [self.scrollView addGestureRecognizer:tap];//把imageview 换成了 scrollview 0514张超
//    [self.scrollView addSubview:self.fullScreenImageView];
//    self.scrollView.hidden = YES;
//
//    // 添加长按手势下载图片
//    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
//        initWithTarget:self action:@selector(DownLoadImageHandleLongPress:)];
//    longPress.minimumPressDuration = 0.5; // 设置长按时间
//    [self.scrollView addGestureRecognizer:longPress];
//    
//    
//}

//- (void)showFullScreenImage:(UIImage *)image {
//    if(image == nil){
//        self.scrollView.hidden = NO;
//        return;
//    }
//    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//    [window addSubview:self.scrollView];
//    [window bringSubviewToFront:self.scrollView];
//    self.currentFullScreenImage = image;
//    self.fullScreenImageView.image = image;
//
////    [UIView animateWithDuration:0.3 animations:^{
//        self.scrollView.hidden = NO;
//
////    }];
//}

//- (void)hideFullScreenImage {
////    [UIView animateWithDuration:0.3 animations:^{
//        self.scrollView.hidden = YES;
//        [self.scrollView removeFromSuperview];
////    }];
//}

// 手势冲突处理
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}


//########songhui 20250223 重写图片打开缩放
- (void)setupFullScreenImageView {
    [self.scrollView removeFromSuperview];
    [self.fullScreenImageView removeFromSuperview];
    
    
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    window.backgroundColor = [UIColor blackColor];
    
    CGRect selfFrame = window.frame;
        self.scrollView = [[UIScrollView alloc] initWithFrame:selfFrame];
        self.scrollView.backgroundColor = [UIColor blackColor];
        self.scrollView.delegate = self;
        self.scrollView.minimumZoomScale = 1;
        self.scrollView.maximumZoomScale = 3.0;
        self.scrollView.scrollEnabled = YES;
        self.scrollView.userInteractionEnabled = YES;
        self.scrollView.alpha = 0.0; // 初始透明
        self.scrollView.hidden = NO; // 确保视图在层级中
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hideFullScreenImage)];
        [self.scrollView addGestureRecognizer:tap];
        // 添加长按手势
        UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(DownLoadImageHandleLongPress:)];
        longPress.minimumPressDuration = 0.5;
        [self.scrollView addGestureRecognizer:longPress];
        // 将scrollView添加到window并初始隐藏
        [window addSubview:self.scrollView];

   

        self.fullScreenImageView = [[UIImageView alloc] initWithFrame:window.frame];
        self.fullScreenImageView.contentMode = UIViewContentModeScaleAspectFit;
        self.fullScreenImageView.backgroundColor = [UIColor blackColor];
        self.fullScreenImageView.userInteractionEnabled = YES;
        self.fullScreenImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self.scrollView addSubview:self.fullScreenImageView];

   
    [window bringSubviewToFront:self.scrollView];
    self.scrollView.hidden = YES; // 初始隐藏，使用hidden控制
}


- (void)showFullScreenImage:(UIImage *)image {
    
        if(image == nil){
            self.scrollView.hidden = NO;
            return;
        }
    // 确保显示前在窗口层级中
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    if (self.scrollView.superview == nil) {
        [window addSubview:self.scrollView];
    }
    self.scrollView.hidden = NO;
    self.scrollView.alpha = 1.0;
    self.scrollView.userInteractionEnabled = YES;
    
        self.currentFullScreenImage = image;
        self.fullScreenImageView.image = image;

}

- (void)hideFullScreenImage {
    [UIView animateWithDuration:0.1 animations:^{
        self.scrollView.alpha = 0.0;
    } completion:^(BOOL finished) {
        self.scrollView.hidden = YES;
        // 可选：根据需求决定是否移除，若不移除则注释下一行
        // [self.scrollView removeFromSuperview];
    }];
}
//########

- (void)scrollViewDidZoom:(UIScrollView *)scrollView {
    [self resetImageFrame];
}



- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
    return self.fullScreenImageView;
}


- (void)resetImageFrame {
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    UIImage *image = self.fullScreenImageView.image;
    CGFloat scale = image.size.height / image.size.width;
    if (!image) {
        scale = 0;
    }

    CGFloat width = self.fullScreenImageView.frame.size.width;
    CGFloat height = width * scale;
    NSInteger top = 0;
    if (scale < 1 || height < window.frame.size.height) {
        top = fabs(window.frame.size.height - height) * 0.5;
    }
    if (height) {
        self.fullScreenImageView.frame = CGRectMake(0, top, width, height);
    }
}


- (void)handlePinch:(UIPinchGestureRecognizer *)gesture {
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    if (gesture.state == UIGestureRecognizerStateBegan) {
        self.originalTransform = self.fullScreenImageView.transform;
    }
    
    if (gesture.state == UIGestureRecognizerStateChanged) {
        CGFloat scale = gesture.scale;
        self.fullScreenImageView.transform = CGAffineTransformScale(self.originalTransform, scale, scale);
    }
    
    // 手势结束时处理复位
    if (gesture.state == UIGestureRecognizerStateEnded) {
        CGFloat currentScale = sqrt(self.fullScreenImageView.transform.a * self.fullScreenImageView.transform.a +
                                  self.fullScreenImageView.transform.c * self.fullScreenImageView.transform.c);
        
        // 如果缩放比例小于1则恢复原状
        if (currentScale < 1) {
            [UIView animateWithDuration:0.3 animations:^{
                self.fullScreenImageView.transform = CGAffineTransformIdentity;
                self.fullScreenImageView.center = window.center;
            }];
        }
    }
}

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    static CGPoint originalCenter;
    
    if (gesture.state == UIGestureRecognizerStateBegan) {
        originalCenter = self.fullScreenImageView.center;
    }
    
    if (gesture.state == UIGestureRecognizerStateChanged) {
        CGPoint translation = [gesture translationInView:window];
        self.fullScreenImageView.center = CGPointMake(originalCenter.x + translation.x,
                                                     originalCenter.y + translation.y);
    }
    
    // 手势结束时限制边界
    if (gesture.state == UIGestureRecognizerStateEnded) {
        [UIView animateWithDuration:0.3 animations:^{
            self.fullScreenImageView.center = window.center;
        }];
    }
}

// 新增长按手势处理方法
- (void)DownLoadImageHandleLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [self showDownloadAlert];
    }
}
// 新增下载确认弹窗
- (void)showDownloadAlert {
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"保存图片"
        message:@"是否要保存此图片到相册？"
        preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *cancel = [UIAlertAction
        actionWithTitle:@"取消"
        style:UIAlertActionStyleCancel
        handler:nil];
    
    UIAlertAction *confirm = [UIAlertAction
        actionWithTitle:@"保存"
        style:UIAlertActionStyleDefault
        handler:^(UIAlertAction * _Nonnull action) {
            [self saveImageToPhotosAlbum];
        }];
    
    [alert addAction:cancel];
    [alert addAction:confirm];
    
    [self presentViewController:alert animated:YES completion:nil];
}
// 新增保存到相册方法
- (void)saveImageToPhotosAlbum {
    if (!self.currentFullScreenImage) return;

    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status == PHAuthorizationStatusDenied) {
        [self showAuthAlert];
        return;
    }
    
    [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (status == PHAuthorizationStatusAuthorized) {
                UIImageWriteToSavedPhotosAlbum(self.currentFullScreenImage,
                    self,
                    @selector(image:didFinishSavingWithError:contextInfo:),
                    nil);
            } else {
                [self showAuthAlert];
            }
        });
    }];
}


// 新增保存结果回调
- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    NSString *title = error ? @"保存失败" : @"保存成功";
    NSString *message = error ? error.localizedDescription : @"图片已保存到相册";
    
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:title
        message:message
        preferredStyle:UIAlertControllerStyleAlert];
    
    [alert addAction:[UIAlertAction
        actionWithTitle:@"确定"
        style:UIAlertActionStyleDefault
        handler:nil]];
    
    [self presentViewController:alert animated:YES completion:nil];
}

// 新增权限提示
- (void)showAuthAlert {
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"无相册权限"
        message:@"请在设置中允许访问相册以保存图片"
        preferredStyle:UIAlertControllerStyleAlert];
    
    [alert addAction:[UIAlertAction
        actionWithTitle:@"取消"
        style:UIAlertActionStyleCancel
        handler:nil]];
    
    [alert addAction:[UIAlertAction
        actionWithTitle:@"去设置"
        style:UIAlertActionStyleDefault
        handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]
                                               options:@{}
                                     completionHandler:nil];
        }]];
    
    [self presentViewController:alert animated:YES completion:nil];
}


//张超0507  （解决340bug） 上



//松辉 20250423
// 定义文件后缀数组
static NSString * const fileExtensions[] = {
    @".3gp", @".apk", @".asf", @".avi", @".bin", @".bmp", @".c", @".class", @".conf", @".cpp",
    @".doc", @".docx", @".xls", @".xlsx", @".exe", @".gif", @".gtar", @".gz", @".h", @".htm",
    @".html", @".jar", @".java", @".jpeg", @".jpg", @".js", @".log", @".m3u", @".m4a", @".m4b",
    @".m4p", @".m4u", @".m4v", @".mov", @".mp2", @".mp3", @".mp4", @".mpc", @".mpe", @".mpeg",
    @".mpg", @".mpg4", @".mpga", @".msg", @".ogg", @".pdf", @".png", @".pps", @".ppt", @".pptx",
    @".prop", @".rc", @".rmvb", @".rtf", @".sh", @".tar", @".tgz", @".txt", @".wav", @".wma",
    @".wmv", @".wps", @".xml", @".z", @".zip"
};

// 生成正则表达式
NSString *generateRegexForHttpUrls() {
    NSMutableString *extensionsPattern = [NSMutableString string];
    NSUInteger count = sizeof(fileExtensions) / sizeof(fileExtensions[0]);
    for (NSUInteger i = 0; i < count; i++) {
        NSString *extension = fileExtensions[i];
        if (i > 0) {
            [extensionsPattern appendString:@"|"];
        }
        NSString *escapedExtension = [extension stringByReplacingOccurrencesOfString:@"." withString:@"\\."];
        [extensionsPattern appendString:escapedExtension];
    }

    NSString *regex = [NSString stringWithFormat:@"^(http|https)://[^\\s]*?(%@)$", extensionsPattern];
    return regex;
}


//判断链接是否包含中文
BOOL containsChineseCharacters(NSString *string) {
    for (NSUInteger i = 0; i < string.length; i++) {
        unichar c = [string characterAtIndex:i];
        if (c >= 0x4E00 && c <= 0x9FA5) {
            return YES;
        }
    }
    return NO;
}

////这个方法取不到图片,可以取到图片url的最后一个图片名   张超0509
//- (BOOL)textView:(UITextView *)textView shouldInteractWithTextAttachment:(NSTextAttachment *)textAttachment inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction {
//    JXALogMsg(@"shouldInteractWithTextAttachment");
//    JXALogMsg(@"preferredFilename=%@",textAttachment.fileWrapper.preferredFilename);
//    NSString *processedLinkWithChinese = JXprocessLink(textAttachment.fileWrapper.preferredFilename);
//    NSArray *array = self.tableView.visibleCells;
//    for (UITableViewCell *cell in array) {
//        if ([cell isKindOfClass:[JXMessageCell class]]) {
//            
//            JXMessageCell *messageCell = (JXMessageCell *)cell;
//            if (messageCell.textLabel) {
//                if ([messageCell.bubbleView.textLabel isEqual:textView]) {
//                    JXMessage *message = messageCell.message;
//                    if (message.type == JXMessageTypeText || message.type == JXMessageTypeSatisfield) {
//                        NSArray *urlArr = message.imageUrlStrings;
//                        for (NSString *urlString in urlArr) {
////                            JXALogMsg(@"打开的图片链接=%@",urlString);
//                            if ([urlString containsString:textAttachment.fileWrapper.preferredFilename]||[urlString containsString:processedLinkWithChinese]) {
//                                JXALogMsg(@"打开的图片链接=%@",urlString);
//                                
//                             BOOL hasChinese = NO;
//                            for (NSInteger i = 0; i < urlString.length; i++) {
//                                 unichar c = [urlString characterAtIndex:i];
//                                 // 检查字符是否在中文字符的 Unicode 范围内
//                                 if (c >= 0x4E00 && c <= 0x9FFF) {
//                                      hasChinese = YES;
//                                      break;
//                                 }
//                              }
//                            JXWebViewController *netViewController = [[JXWebViewController alloc] init];
//                          NSURL* url;
//                          if (hasChinese) {
//                              NSString *encodedString = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
//                              url = [NSURL URLWithString:encodedString];
//                              netViewController.netString = encodedString;
//                          } else {
//                              JXALogMsg(@"字符串不包含中文字符");
//                              url = [NSURL URLWithString:urlString];
//                              netViewController.netString = urlString;
//                              
//                          }
//                                self.isTouchImageOrVideo = YES;
//                                netViewController.title = @"图片";
//                                [self.navigationController pushViewController:netViewController animated:YES];
//                                
//                            }
//                        }
//                        
//                    }
//                }
//                
//            }
//        }
//    }
//    return NO;
//}

//这个方法取不到图片,可以取到图片url的最后一个图片名
//- (BOOL)textView:(UITextView *)textView shouldInteractWithTextAttachment:(NSTextAttachment *)textAttachment inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction {
//    JXALogMsg(@"shouldInteractWithTextAttachment");
//    JXALogMsg(@"preferredFilename=%@",textAttachment.fileWrapper.preferredFilename);
//    NSString *processedLinkWithChinese = JXprocessLink(textAttachment.fileWrapper.preferredFilename);
//    NSArray *array = self.tableView.visibleCells;
//    for (UITableViewCell *cell in array) {
//        if ([cell isKindOfClass:[JXMessageCell class]]) {
//            
//            JXMessageCell *messageCell = (JXMessageCell *)cell;
//            if (messageCell.textLabel) {
//                if ([messageCell.bubbleView.textLabel isEqual:textView]) {
//                    JXMessage *message = messageCell.message;
//                    if (message.type == JXMessageTypeText || message.type == JXMessageTypeSatisfield) {
//                        NSArray *urlArr = message.imageUrlStrings;
//                        for (NSString *urlString in urlArr) {
////                            JXALogMsg(@"打开的图片链接=%@",urlString);
//                            if ([urlString containsString:processedLinkWithChinese]) {
//                                JXALogMsg(@"打开的图片链接=%@",urlString);
//                                self.isTouchImageOrVideo = YES;
//                                JXWebViewController *netViewController = [[JXWebViewController alloc] init];
//                                netViewController.netString = urlString;
//                                netViewController.title = @"图片";
//                                [self.navigationController pushViewController:netViewController animated:YES];
//                                
//                            }
//                        }
//                        
//                    }
//                }
//                
//            }
//        }
//    }
//    return NO;
//}

////这个方法取不到图片,可以取到图片url的最后一个图片名
- (BOOL)textView:(UITextView *)textView shouldInteractWithTextAttachment:(NSTextAttachment *)textAttachment inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction {
    JXALogMsg(@"shouldInteractWithTextAttachment");
    JXALogMsg(@"preferredFilename=%@",textAttachment.fileWrapper.preferredFilename);
    NSString *processedLinkWithChinese = JXprocessLink(textAttachment.fileWrapper.preferredFilename);
    NSArray *array = self.tableView.visibleCells;
    for (UITableViewCell *cell in array) {
        if ([cell isKindOfClass:[JXMessageCell class]]) {
            
            JXMessageCell *messageCell = (JXMessageCell *)cell;
            if (messageCell.textLabel) {
                if ([messageCell.bubbleView.textLabel isEqual:textView]) {
                    JXMessage *message = messageCell.message;
                    if (message.type == JXMessageTypeText || message.type == JXMessageTypeSatisfield) {
                        NSArray *urlArr = message.imageUrlStrings;
                        for (NSString *urlString in urlArr) {
//张超0508
                            if ([urlString containsString:textAttachment.fileWrapper.preferredFilename]||[urlString containsString:processedLinkWithChinese]) {
                                JXALogMsg(@"打开的图片链接=%@",urlString);
                                self.isTouchImageOrVideo = YES;
//                                JXWebViewController *netViewController = [[JXWebViewController alloc] init];
//                                netViewController.netString = urlString;
                                
                                BOOL hasChinese = NO;
                                for (NSInteger i = 0; i < urlString.length; i++) {
                                    unichar c = [urlString characterAtIndex:i];
                                    // 检查字符是否在中文字符的 Unicode 范围内
                                    if (c >= 0x4E00 && c <= 0x9FFF) {
                                        hasChinese = YES;
                                        break;
                                    }
                                }
                                NSURL* url;
                                if (hasChinese) {
                                    NSString *encodedString = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
                                    url = [NSURL URLWithString:encodedString];
                                } else {
                                    JXALogMsg(@"字符串不包含中文字符");
                                    url = [NSURL URLWithString:urlString];
                                }
[self.messageToolbar resignFirstResponder];//0514
                                [self setupFullScreenImageView];
                                [self showFullScreenImage:nil];
                                WEAKSELF;
                              __block  UIImage *oneimage;
                                NSURLSessionDownloadTask *downloadTask = [[NSURLSession sharedSession] downloadTaskWithURL:url completionHandler:^(NSURL *location, NSURLResponse *response, NSError *error) {
                                    if (error) {
                                        JXALogMsg(@"下载失败: %@", error);
                                        return;
                                    }
                                    
                                    NSData *data = [NSData dataWithContentsOfURL:location];
                                    UIImage *image = [UIImage imageWithData:data];
                                    
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        //张超0507 （解决340bug）
                                        [weakSelf showFullScreenImage:image];
                                    });
                                }];
                                [downloadTask resume];
                               
                            }
                        }
                        
                    }
                }
                
            }
        }
    }
    return NO;
}


// 处理链接，如果包含中文则进行转译
NSString *JXprocessLink(NSString *link) {
    if (JXcontainsChineseCharacters(link)) {
        NSString *encodedLink = [link stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
        return encodedLink;
    }
    return link;
}

// 判断字符串中是否包含中文
BOOL JXcontainsChineseCharacters(NSString *string) {
    for (NSUInteger i = 0; i < string.length; i++) {
        unichar c = [string characterAtIndex:i];
        if (c >= 0x4E00 && c <= 0x9FFF) {
            return YES;
        }
    }
    return NO;
}

#pragma mark -addLocalmessage
- (void)addCurrentFlowQuestionMessage:(NSString *)content {
    JXMessage *message =
            [[JXMessage alloc] initWithSender:JXUIString(@"system name") andType:JXChatTypeCS];
    [message setTextContent:content];
    message.extData[@"isSystem"] = @(1);
    [message setDirection:JXMessageDirectionSend];
    [self addMessage:message];
}


- (void)addFlowQuestionResponeMessage:(NSString *)content andOriginalQuestion:(NSString *)originalQuestion {
    JXMessage *message =
            [[JXMessage alloc] initWithSender:JXUIString(@"system name") andType:JXChatTypeCS];
    [message setTextContent:content];
    message.question = originalQuestion;
    message.extData[@"isSystem"] = @(1);
    message.isRobot = YES;
    [message setDirection:JXMessageDirectionReceive];
    [self addMessage:message];
}

#pragma mark -解析链接中的键值对
- (NSDictionary *)getParamsWithUrlString:(NSString*)urlString {
    if(urlString.length==0) {
        JXALogMsg(@"链接为空！");
        return @{};
    }
    //先截取问号
    NSArray* allElements = [urlString componentsSeparatedByString:@"?"];
    NSMutableDictionary* params = [NSMutableDictionary dictionary];//待set的参数字典
    
    if(allElements.count == 2) {
        //有参数或者?后面为空
        NSString* paramsString = allElements[1];
        //获取参数对
        NSArray*paramsArray = [paramsString componentsSeparatedByString:@"&"];
        if(paramsArray.count>=2) {
            for(NSInteger i =0; i < paramsArray.count; i++) {
                NSString* singleParamString = paramsArray[i];
                NSArray* singleParamSet = [singleParamString componentsSeparatedByString:@"="];
                if(singleParamSet.count==2) {
                    NSString* key = singleParamSet[0];
                    NSString* value = singleParamSet[1];
                    if(key.length>0|| value.length>0) {
                        [params setObject: value.length>0? value:@"" forKey:key.length>0?key:@""];
                    }
                }
            }
        }else if(paramsArray.count == 1) {//无 &。url只有?后一个参数
            NSString* singleParamString = paramsArray[0];
            
            NSArray* singleParamSet = [singleParamString componentsSeparatedByString:@"="];
            if(singleParamSet.count==2) {
                NSString* key = singleParamSet[0];
                NSString* value = singleParamSet[1];
                if(key.length>0 || value.length>0) {
                    [params setObject:value.length>0?value:@""forKey:key.length>0?key:@""];
                }
            }else{
                //问号后面啥也没有 xxxx?  无需处理
            }
        }
        //整合url及参数
        return params;
    }else if(allElements.count>2) {
        JXALogMsg(@"链接不合法！链接包含多个\"?\"");
        return @{};
    }else{
        JXALogMsg(@"链接不包含参数！");
        return @{};
    }
}

#pragma mark JXNOhistoryCell
- (void)animationDidStop {
    if (self.noMoreHistoryHiddenTipView) {
        self.showSubTipeView = YES;
        self.subTipView.hidden = NO;
        self.noMoreHistoryHiddenTipView = NO;
    }
   
    JXALogMsg(@"动画结束了");
//               if (self.isEndReached) {
//                   self.isEndReached = NO;
//                   [self.data removeLastObject];
//                   [self.tableView reloadData];
//               }
    NSIndexPath *lastIndexPath = [[self.tableView indexPathsForVisibleRows] lastObject];
               UITableViewCell *lastCell = [self.tableView cellForRowAtIndexPath:lastIndexPath];
               if (lastCell) {
                   [self removeGradientLayerFromCell:lastCell];
               }
    [self.dataSource removeObjectAtIndex:0];
    [self.tableView reloadData];
}

- (void)removeGradientLayerFromCell:(UITableViewCell *)cell {
    for (CALayer *layer in cell.contentView.layer.sublayers) {
        if ([layer isKindOfClass:[CAGradientLayer class]]) {
            [layer removeFromSuperlayer];
            break;
        }
    }
}

// 当前队列提示view
- (JXTipView *)tipView {
    if (_tipView == nil) {
        _tipView = [[JXTipView alloc] init];
        _tipView.frame = CGRectMake(0, 0, self.view.jx_width, 30);
        WEAKSELF;
        [_tipView setClosedComplete:^(JXTipView *tipview) {
            weakSelf.showTipView = NO;
        }];
    }
    return _tipView;
}

- (JXTipView *)subTipView {
    if (!_subTipView) {
        _subTipView = [[JXTipView alloc] init];
        _subTipView.frame = CGRectMake(0, 0, self.view.jx_width, 40);
        _subTipView.showCloseBtn = NO;
    }
    return _subTipView;
}

#pragma mark tipView相关方法

/**
 *  显示tipView
 */
- (void)setShowTipView:(BOOL)showTipView {
//    if (_showTipView == showTipView) {
//        return;
//    }
    _showTipView = showTipView;
    if (showTipView) {
        [self.view addSubview:self.tipView];
        [self.view bringSubviewToFront:self.tipView];
    } else {
//        [self.tipView removeFromSuperview];
        self.tipView = nil;
//        self.showSubTipeView = NO;
    }
}

- (void)setShowSubTipeView:(BOOL)showSubTipeView {
    if (_showSubTipeView == showSubTipeView) {
        return;
    }
    _showSubTipeView = showSubTipeView;
    if (showSubTipeView) {
        [self.view addSubview:self.subTipView];
        [self.view bringSubviewToFront:self.subTipView];
    } else {
        JXALogMsg(@"subTipView移除");
        self.subTipView.hidden = YES;
//        [self.subTipView removeFromSuperview];
//        self.subTipView = nil;
    }
}
#pragma mark -高德地图和百度地图经纬度互转
// 判断是否在中国范围内
BOOL JXoutOfChina(double lat, double lon) {
    if (lon < 72.004 || lon > 137.8347)
        return true;
    if (lat < 0.8293 || lat > 55.8271)
        return true;
    return false;
}

// 转换算法中的辅助函数
double JXtransformLat(double x, double y) {
    double ret = -100.0 + 2.0 * x + 3.0 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * sqrt(fabs(x));
    ret += (20.0 * sin(6.0 * x * PI) + 20.0 * sin(2.0 * x * PI)) * 2.0 / 3.0;
    ret += (20.0 * sin(y * PI) + 40.0 * sin(y / 3.0 * PI)) * 2.0 / 3.0;
    ret += (160.0 * sin(y / 12.0 * PI) + 320 * sin(y * PI / 30.0)) * 2.0 / 3.0;
    return ret;
}

double JXtransformLon(double x, double y) {
    double ret = 300.0 + x + 2.0 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * sqrt(fabs(x));
    ret += (20.0 * sin(6.0 * x * PI) + 20.0 * sin(2.0 * x * PI)) * 2.0 / 3.0;
    ret += (20.0 * sin(x * PI) + 40.0 * sin(x / 3.0 * PI)) * 2.0 / 3.0;
    ret += (150.0 * sin(x / 12.0 * PI) + 300.0 * sin(x / 30.0 * PI)) * 2.0 / 3.0;
    return ret;
}

// WGS84 转 GCJ02（高德地图使用的坐标系）
CLLocationCoordinate2D JXwgs84ToGcj02(CLLocationCoordinate2D wgsLoc) {
    if (JXoutOfChina(wgsLoc.latitude, wgsLoc.longitude)) {
        return wgsLoc;
    }
    double dLat = JXtransformLat(wgsLoc.longitude - 105.0, wgsLoc.latitude - 35.0);
    double dLon = JXtransformLon(wgsLoc.longitude - 105.0, wgsLoc.latitude - 35.0);
    double radLat = wgsLoc.latitude / 180.0 * PI;
    double magic = sin(radLat);
    magic = 1 - 0.00669342162296594323 * magic * magic;
    double sqrtMagic = sqrt(magic);
    dLat = (dLat * 180.0) / ((6378245.0 * (1 - 0.00669342162296594323)) / (magic * sqrtMagic) * PI);
    dLon = (dLon * 180.0) / (6378245.0 / sqrtMagic * cos(radLat) * PI);
    double mgLat = wgsLoc.latitude + dLat;
    double mgLon = wgsLoc.longitude + dLon;
    return CLLocationCoordinate2DMake(mgLat, mgLon);
}

// GCJ02 转 WGS84
CLLocationCoordinate2D JXgcj02ToWgs84(CLLocationCoordinate2D gcjLoc) {
    CLLocationCoordinate2D wgsLoc;
    CLLocationCoordinate2D temp = JXwgs84ToGcj02(gcjLoc);
    double dLat = temp.latitude - gcjLoc.latitude;
    double dLon = temp.longitude - gcjLoc.longitude;
    wgsLoc.latitude = gcjLoc.latitude - dLat;
    wgsLoc.longitude = gcjLoc.longitude - dLon;
    return wgsLoc;
}

// GCJ02 转 BD09（百度地图使用的坐标系）
CLLocationCoordinate2D JXgcj02ToBd09(CLLocationCoordinate2D gcjLoc) {
    double x = gcjLoc.longitude, y = gcjLoc.latitude;
    double z = sqrt(x * x + y * y) + 0.00002 * sin(y * X_PI);
    double theta = atan2(y, x) + 0.000003 * cos(x * X_PI);
    double bdLon = z * cos(theta) + 0.0065;
    double bdLat = z * sin(theta) + 0.006;
    return CLLocationCoordinate2DMake(bdLat, bdLon);
}

// BD09 转 GCJ02
CLLocationCoordinate2D JXbd09ToGcj02(CLLocationCoordinate2D bdLoc) {
    double x = bdLoc.longitude - 0.0065, y = bdLoc.latitude - 0.006;
    double z = sqrt(x * x + y * y) - 0.00002 * sin(y * X_PI);
    double theta = atan2(y, x) - 0.000003 * cos(x * X_PI);
    double gcjLon = z * cos(theta);
    double gcjLat = z * sin(theta);
    return CLLocationCoordinate2DMake(gcjLat, gcjLon);
}

// 高德（GCJ02）转百度（BD09）
CLLocationCoordinate2D JXamapToBaidu(CLLocationCoordinate2D amapLoc) {
    return JXgcj02ToBd09(amapLoc);
}

// 百度（BD09）转高德（GCJ02）
CLLocationCoordinate2D JXbaiduToAmap(CLLocationCoordinate2D baiduLoc) {
    return JXbd09ToGcj02(baiduLoc);
}



@end
