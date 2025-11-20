//
//  JXSelectOrderVC.h
//  JXUIKit
//
//  Created by 刘佳 on 2017/10/26.
//  Copyright © 2017年 DY. All rights reserved.
//

#import "JXBaseTableViewController.h"
#import "JXSelectOrder.h"

@class JXSelectOrderVC;
@protocol JXSelectOrderVCDelegate <NSObject>


/**
 订单弹框确定后回调事件
 
 @param orderVC 当前控制器
 @param model   订单数据模型
 */
- (void)selectOrderVC:(JXSelectOrderVC *)orderVC model:(JXSelectOrder *)model;

@end

@interface JXSelectOrderVC : JXBaseTableViewController

@property(nonatomic, copy) NSString *pId;

@property(nonatomic, weak) id<JXSelectOrderVCDelegate> delegate;

@end
