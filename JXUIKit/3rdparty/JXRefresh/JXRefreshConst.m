//  代码地址: https://github.com/CoderMJLee/MJRefresh
//  代码地址: http://code4app.com/ios/%E5%BF%AB%E9%80%9F%E9%9B%86%E6%88%90%E4%B8%8B%E6%8B%89%E4%B8%8A%E6%8B%89%E5%88%B7%E6%96%B0/52326ce26803fabc46000000
#import <UIKit/UIKit.h>

const CGFloat JXRefreshHeaderHeight = 54.0;
const CGFloat JXRefreshFooterHeight = 44.0;
const CGFloat JXRefreshFastAnimationDuration = 0.25;
const CGFloat JXRefreshSlowAnimationDuration = 0.4;

NSString *const JXRefreshKeyPathContentOffset = @"contentOffset";
NSString *const JXRefreshKeyPathContentInset = @"contentInset";
NSString *const JXRefreshKeyPathContentSize = @"contentSize";
NSString *const JXRefreshKeyPathPanState = @"state";

NSString *const JXRefreshHeaderLastUpdatedTimeKey = @"JXRefreshHeaderLastUpdatedTimeKey";

//NSString *const JXRefreshHeaderIdleText = @"pull down to refresh";
//NSString *const JXRefreshHeaderPullingText = @"release to refresh";
//NSString *const JXRefreshHeaderRefreshingText = @"loading";

//NSString *const JXRefreshAutoFooterIdleText = @"pull up to load more";
//NSString *const JXRefreshAutoFooterRefreshingText = @"loading";
//NSString *const JXRefreshAutoFooterNoMoreDataText = @"done";

//NSString *const JXRefreshBackFooterIdleText = @"pull up to load more";
//NSString *const JXRefreshBackFooterPullingText = @"release to load more";
//NSString *const JXRefreshBackFooterRefreshingText = @"loading";
//NSString *const JXRefreshBackFooterNoMoreDataText = @"done";

NSString *const JXRefreshHeaderIdleText = @"下拉刷新";
NSString *const JXRefreshHeaderPullingText = @"松开开始刷新";
NSString *const JXRefreshHeaderRefreshingText = @"正在刷新";

NSString *const JXRefreshAutoFooterIdleText = @"上拉加载更多";
NSString *const JXRefreshAutoFooterRefreshingText = @"正在加载";
NSString *const JXRefreshAutoFooterNoMoreDataText = @"加载完毕";

NSString *const JXRefreshBackFooterIdleText = @"上拉加载更多";
NSString *const JXRefreshBackFooterPullingText = @"松开开始加载";
NSString *const JXRefreshBackFooterRefreshingText = @"正在加载";
NSString *const JXRefreshBackFooterNoMoreDataText = @"加载完毕";
