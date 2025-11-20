//
//  JXMorePreSalesMallOrdersView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/28.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXProductPreSalesOrderCell.h"
#import "JXMessage.h"

NS_ASSUME_NONNULL_BEGIN
@protocol JXMorePreSalesMallOrdersViewDelegate <NSObject>

- (void)moreViewSendPreSalesMallOrder:(NSDictionary *)order message:(JXMessage *)message;


@end


@interface JXMorePreSalesMallOrdersView : UIView<UITableViewDelegate, UITableViewDataSource,JXProductPreSalesOrderCellDelegate>
@property(nonatomic, strong) UIView *bgView;
@property(nonatomic, strong) UIView *EView;
@property(nonatomic, strong) UILabel *ordersLabel;
@property(nonatomic, strong) UIButton *closeBtn;
@property(nonatomic, strong) UITableView *ordersTableView;
@property(nonatomic, strong) NSArray *dataSource;
@property(nonatomic, strong)JXMessage *message;
@property (nonatomic,weak) id<JXMorePreSalesMallOrdersViewDelegate> delegate;

- (instancetype)initWithOrdersList:(NSArray *)dataSource
                           delegate:(id<JXMorePreSalesMallOrdersViewDelegate>)delegate
                              frame:(CGRect)frame;
@end

NS_ASSUME_NONNULL_END
