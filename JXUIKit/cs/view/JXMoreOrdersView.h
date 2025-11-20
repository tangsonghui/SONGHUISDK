//
//  JXMoreOrdersView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXProductOrderCell.h"
#import "JXMessage.h"

NS_ASSUME_NONNULL_BEGIN
@protocol JXMoreOrdersViewDelegate <NSObject>

- (void)moreViewSendOrder:(NSDictionary *)order message:(JXMessage *)message;


@end

@interface JXMoreOrdersView : UIView<UITableViewDelegate, UITableViewDataSource,JXProductOrderCellDelegate>

@property(nonatomic, strong) UIView *bgView;
@property(nonatomic, strong) UIView *EView;
@property(nonatomic, strong) UILabel *ordersLabel;
@property(nonatomic, strong) UIButton *closeBtn;
@property(nonatomic, strong) UITableView *ordersTableView;
@property(nonatomic, strong) NSArray *dataSource;
@property (nonatomic,weak) id<JXMoreOrdersViewDelegate> delegate;
@property(nonatomic, strong)JXMessage *message;


- (instancetype)initWithOrdersList:(NSArray *)dataSource
                           delegate:(id<JXMoreOrdersViewDelegate>)delegate
                              frame:(CGRect)frame;
@end

NS_ASSUME_NONNULL_END
