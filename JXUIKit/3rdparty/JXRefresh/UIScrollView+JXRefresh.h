//
//  UIScrollView+JXRefresh.h
//  JXUIKit
//
//  Created by tangsonghui on 2019/5/27.
//  Copyright © 2019年 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXRefreshConst.h"
NS_ASSUME_NONNULL_BEGIN

@class JXRefreshHeader, JXRefreshFooter;
@interface UIScrollView (JXRefresh)
/** 下拉刷新控件 */
@property (strong, nonatomic) JXRefreshHeader *mj_header;
@property (strong, nonatomic) JXRefreshHeader *header MJRefreshDeprecated("使用mj_header");
/** 上拉刷新控件 */
@property (strong, nonatomic) JXRefreshFooter *mj_footer;
@property (strong, nonatomic) JXRefreshFooter *footer MJRefreshDeprecated("使用mj_footer");

#pragma mark - other
- (NSInteger)mj_totalDataCount;
@property (copy, nonatomic) void (^mj_reloadDataBlock)(NSInteger totalDataCount);
@end



NS_ASSUME_NONNULL_END
