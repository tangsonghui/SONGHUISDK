//  代码地址: https://github.com/CoderMJLee/MJRefresh
//  代码地址: http://code4app.com/ios/%E5%BF%AB%E9%80%9F%E9%9B%86%E6%88%90%E4%B8%8B%E6%8B%89%E4%B8%8A%E6%8B%89%E5%88%B7%E6%96%B0/52326ce26803fabc46000000
#import <UIKit/UIKit.h>
#import <objc/message.h>

// 日志输出
#ifdef DEBUG
#define MJRefreshLog(...) JXALogMsg(__VA_ARGS__)
#else
#define MJRefreshLog(...)
#endif

// 过期提醒
#define MJRefreshDeprecated(instead) NS_DEPRECATED(2_0, 2_0, 2_0, 2_0, instead)

// 运行时objc_msgSend
#define MJRefreshMsgSend(...) ((void (*)(void *, SEL, UIView *))objc_msgSend)(__VA_ARGS__)
#define MJRefreshMsgTarget(target) (__bridge void *)(target)

// RGB颜色
#define MJRefreshColor(r, g, b) [UIColor colorWithRed:(r)/255.0 green:(g)/255.0 blue:(b)/255.0 alpha:1.0]

// 文字颜色
#define MJRefreshLabelTextColor MJRefreshColor(90, 90, 90)

// 字体大小
#define MJRefreshLabelFont [UIFont systemFontOfSize:14]

// 图片路径
#define MJRefreshSrcName(file) [@"JXRefresh.bundle" stringByAppendingPathComponent:file]
#define MJRefreshFrameworkSrcName(file) [@"Frameworks/MJRefresh.framework/JXRefresh.bundle" stringByAppendingPathComponent:file]

// 常量
UIKIT_EXTERN const CGFloat JXRefreshHeaderHeight;
UIKIT_EXTERN const CGFloat JXRefreshFooterHeight;
UIKIT_EXTERN const CGFloat JXRefreshFastAnimationDuration;
UIKIT_EXTERN const CGFloat JXRefreshSlowAnimationDuration;

UIKIT_EXTERN NSString *const JXRefreshKeyPathContentOffset;
UIKIT_EXTERN NSString *const JXRefreshKeyPathContentSize;
UIKIT_EXTERN NSString *const JXRefreshKeyPathContentInset;
UIKIT_EXTERN NSString *const JXRefreshKeyPathPanState;

UIKIT_EXTERN NSString *const JXRefreshHeaderLastUpdatedTimeKey;

UIKIT_EXTERN NSString *const JXRefreshHeaderIdleText;
UIKIT_EXTERN NSString *const JXRefreshHeaderPullingText;
UIKIT_EXTERN NSString *const JXRefreshHeaderRefreshingText;

UIKIT_EXTERN NSString *const JXRefreshAutoFooterIdleText;
UIKIT_EXTERN NSString *const JXRefreshAutoFooterRefreshingText;
UIKIT_EXTERN NSString *const JXRefreshAutoFooterNoMoreDataText;

UIKIT_EXTERN NSString *const JXRefreshBackFooterIdleText;
UIKIT_EXTERN NSString *const JXRefreshBackFooterPullingText;
UIKIT_EXTERN NSString *const JXRefreshBackFooterRefreshingText;
UIKIT_EXTERN NSString *const JXRefreshBackFooterNoMoreDataText;

// 状态检查
#define MJRefreshCheckState \
MJRefreshState oldState = self.state; \
if (state == oldState) return; \
[super setState:state];
