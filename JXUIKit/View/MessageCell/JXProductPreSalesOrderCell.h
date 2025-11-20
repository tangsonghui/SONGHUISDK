//
//  JXProductPreSalesOrderCell.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol JXProductPreSalesOrderCellDelegate<NSObject>

@optional

- (void)sendPreSalesOrder:(NSDictionary *)order;

@end

@interface JXProductPreSalesOrderCell : UITableViewCell
@property(nonatomic, strong) UILabel *oddNumbersLabel;//单号
@property(nonatomic, strong) UILabel *orderContentLabel;//内容
//@property(nonatomic, strong) UILabel *timeLabel;//时间
@property(nonatomic, strong) UILabel *orderStatusLabel;//状态
@property(nonatomic, strong) UIButton *sendBtn;//发送按钮
@property (nonatomic, strong) UIButton *separatorView;//分割线
@property (nonatomic, assign) BOOL shouldHideSeparator;//是否隐藏分割线
@property (nonatomic, assign) BOOL isHiddenSendBtn;//是否隐藏发送按钮
@property(nonatomic, weak) id<JXProductPreSalesOrderCellDelegate> delegate;
@property(nonatomic, strong)NSDictionary *order;

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier isHiddenSendBtn:(BOOL)isHiddenSendBtn;
@end

NS_ASSUME_NONNULL_END
