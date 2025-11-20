//
//  JXMCSUserManager.h
//

#import "JXRestUtil.h"
#import "JXMcsEvaluation.h"
#import "JXWorkgroup.h"
#import "JXError.h"
#import "JXSDKHelper.h"
#import "JXMcsChatConfig.h"
#import <Foundation/Foundation.h>


#define kNotification_loginSucess @"KNotification_loginSucess"
#define kNotification_logoutUser @"kNotification_logoutUser"
#define kNotification_disConnected @"kNotification_disConnected"

typedef void (^JXUserActiveResponseBlock)(BOOL success, id response);

typedef void (^deepalRouteBlock)(int type, NSString *urlString);
typedef void (^deepalRouteMapBlock)(double longitude,double latitude, NSString *label, NSString *desc);
typedef void (^deepalRouteProductBlock)(NSString *urlString);

@interface JXMCSUserManager : NSObject

+ (instancetype)sharedInstance;

/**
 评价模型
 */
- (JXMcsEvaluation *)evaluation;

/**
 快捷提问问题
 */
- (NSArray *)quickQuestions;

/**
 常见问题
 */
- (NSArray *)commonQuestions;

/**
 敏感词列表
 */
- (NSArray *)sensitiveWords;

/**
 机器人不满意原因列表
 */
- (NSArray *)robotNotSatisfyReasons;

/**
 是否已经登陆
 */
- (BOOL)isLogin;

/**
 是否有快捷入口
 */
@property(nonatomic, assign) BOOL isHaveQuickEntrance;

/**
 快捷入口数据数组
 */
@property(nonatomic, strong) NSArray *quickEntranceItems;
/**
 是否显示机器人不满意原因
 */
@property (nonatomic, assign) BOOL isShowRobotUnsatifyReason;

/**
 留言是否输入框留言
 */
@property (nonatomic, assign) BOOL isInputLeavemessage;

/**
 留言提示语
 */
@property (nonatomic, copy) NSString *channelLeaveMessage;

/**
呼叫状态
 */
@property(nonatomic, assign)NSInteger regStatus;

/**
深蓝传入的链接点击事件block
 */
@property(nonatomic, copy) deepalRouteBlock deepalRoute;


/**
深蓝传入的地图事件block
 */
@property(nonatomic, copy) deepalRouteMapBlock deepalMapRoute;

/**
深蓝传入的商品事件block
 */
@property(nonatomic, copy) deepalRouteProductBlock deepalProductRoute;

/**
录制语音是否移动到取消发送位置
 */
@property(nonatomic, assign) BOOL isMovetoCancel;

/**
访客是否允许视频通话
 */
@property(nonatomic, assign) BOOL userSendVideoFlag;

/**
访客是否允许语音通话
 */
@property(nonatomic, assign) BOOL userSendAudioFlag;

//聊天记录消息列表
@property(nonatomic, strong) NSMutableArray *dataSource;

/**
 加载线上下单界面

 @param vc 当前控制器
 @param workgroup 当前技能组
 */
- (void)createOrderOnlineForUI:(UIViewController *)vc workgroup:(JXWorkgroup *)workgroup;

/*!
 @method
 @brief 通过用户名，密码来注册账号
 @discussion
 @param userName    用户名
 @param password    密码
 @param callback    没有返回值，参数为JXError的回调
 @result
 */
- (void)registerWithUserName:(NSString *)userName
                    password:(NSString *)password
                    callback:(void (^)(JXError *error))callback;

/**
 @param loginResponse
 */
- (void)loginWithCallback:(JXUserActiveResponseBlock)loginResponse;

/**
 通过appkey随机生成账号登陆(demo随机生成账号，方便测试，可能不符合企业业务需求，不建议使用)
 @param appKey
 @param loginResponse
 */
- (void)loginWithAppKey:(NSString *)appKey responseObject:(JXUserActiveResponseBlock)loginResponse;

/**
 通过token及customerId登陆
 */
- (void)loginWithUserName:(NSString *)userName
                    token:(NSString *)token
               customerId:(NSString *)customerId
           responseObject:(JXUserActiveResponseBlock)loginResponse;

/**
 退出登录
 */
- (void)logoutWithResponseBlock:(JXUserActiveResponseBlock)logoutResponse;

/**
 请求服务客服服务
 
 @param navC 当前控制器的navigationController,用于push界面
 */
- (void)requestCSForUI:(UINavigationController *)navC;

- (void)requestCSForUI:(UINavigationController *)navC witConfig:(JXMcsChatConfig *)config;

- (void)requestCSForUI:(UINavigationController *)navC isShowRobotUnsatifyReason:(BOOL)isShowRobotUnsatifyReason;

- (void)requestCSForUI:(UINavigationController *)pushViewController withPageTitle:(NSString *)pageTitle andPageUrl:(NSString *)pageUrl;


/**
 请求服务客服服务

 @param navC 当前控制器的navigationController,用于push界面
 @param agentMail    专属客服账号
 */
- (void)requestCSForUI:(UINavigationController *)navC agentMail:(NSString *)agentMail;

@property(nonatomic, strong, readonly) JXMcsChatConfig *config;
@property(nonatomic, strong, readonly) UIImage *originNavImage;
@property(nonatomic, strong, readonly) NSDictionary *originNavAttributes;
@property(nonatomic, strong) JXBadgeImageView *leavemessageImageview;

/**
 请求服务客服服务
 
 @param navC 当前控制器的navigationController,用于push界面
 @param indexPath
 */
- (void)requestCSForUI:(UINavigationController *)navC
             indexPath:(NSInteger)indexPath DEPRECATED("use requestCSForUI:");

/**
 加载离线消息界面

 @param vc 当前控制器
 @param workgroup 当前技能组
 */
- (void)leaveMessageOnlineForUI:(UIViewController *)vc workgroup:(JXWorkgroup *)workgroup;

/**
 消息箱未读消息数
 */
@property(nonatomic, assign) NSInteger unreadMessageCount;

- (NSInteger)getTheunreadMessageCount;

/**
 客服是否在线
 */
@property(nonatomic, assign, readwrite) BOOL isInService;


/**
 客服是否在线
 */
@property(nonatomic, assign, readwrite) BOOL isEndSession;
/**
 聊天消息
 */
//@property(nonatomic, strong) NSMutableArray *messagesDatasource;

/**
 设置所有离线消息已读
 */
- (BOOL)setAllMessageRead;

#pragma mark - rest API

+ (void)GETWithApi:(NSString *)api
              params:(NSDictionary *)params
        withCallBack:(JXRestCallback)callback;

+ (void)POSTWithApi:(NSString *)api
              params:(NSDictionary *)params
        withCallBack:(JXRestCallback)callback;

+ (void)PUTWithApi:(NSString *)api
              params:(NSDictionary *)params
        withCallBack:(JXRestCallback)callback;

@end
