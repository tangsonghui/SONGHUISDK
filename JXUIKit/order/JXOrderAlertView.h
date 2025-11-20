//
//  OrderAlertView.h
//  GXEJisMobile
//
//  Created by ECOOP on 2017/9/8.
//  Copyright © 2017年 COM.GXEJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXSelectOrder.h"


@class JXOrderAlertView;
@protocol OrderAlertViewDelegate <NSObject>

/**
 *点击确定按钮回调
 */
- (void)clickOrderAlertView:(JXOrderAlertView *)view ;

@end
@interface JXOrderAlertView : UIView

@property (nonatomic, weak)id<OrderAlertViewDelegate> delegate;


/**
    创建选择订单的弹出视图

 @param frame 弹出视图坐标
 @param bgView 弹出视图父视图
 @param model 数据模型
 @return 视图
 */
+ (instancetype)initWithFrame:(CGRect)frame bgView:(UIView *)bgView orderModel:(JXSelectOrder *)model;

@end
