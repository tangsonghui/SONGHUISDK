//
//  JXProductOrderCell.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol JXProductOrderCellDelegate<NSObject>

@optional

- (void)sendOrder:(NSDictionary *)order;

@end

@interface JXProductOrderCell : UITableViewCell

@property(nonatomic, strong) UILabel *oddNumbersLabel;//单号
@property(nonatomic, strong) UILabel *orderContentLabel;//内容
@property(nonatomic, strong) UILabel *timeLabel;//时间
@property(nonatomic, strong) UILabel *orderStatusLabel;//状态
@property(nonatomic, strong) UIButton *sendBtn;//发送按钮
@property (nonatomic, strong) UIView *separatorView;//分割线
@property (nonatomic, assign) BOOL shouldHideSeparator;//是否隐藏分割线
@property(nonatomic, weak) id<JXProductOrderCellDelegate> delegate;
@property(nonatomic, strong)NSDictionary *order;

@end

NS_ASSUME_NONNULL_END
