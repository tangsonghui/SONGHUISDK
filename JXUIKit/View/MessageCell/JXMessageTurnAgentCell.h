//
//  JXMessageTurnAgentCell.h
//  JXUIKit
//
//  Created by tangsonghui on 2018/12/24.
//  Copyright © 2018年 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXMessage.h"

NS_ASSUME_NONNULL_BEGIN

@protocol JXMessageTurnAgentCellDelegate<NSObject>

@optional

- (void)turnAgentmessageCellSelectedMessage:(JXMessage *)message;

@end

@interface JXMessageTurnAgentCell : UITableViewCell

@property(nonatomic,copy) NSString *title;

@property(nonatomic,strong) JXMessage *message;

@property(nonatomic, weak) id<JXMessageTurnAgentCellDelegate> delegate;

// default [UIFont systemFontOfSize:12]
@property(nonatomic) UIFont *titleLabelFont UI_APPEARANCE_SELECTOR;
// default [UIColor whiteColor]
@property(nonatomic) UIColor *titleLabelColor UI_APPEARANCE_SELECTOR;
// default [UIColor colorWithWhite:0.8 alpha:1]
@property (nonatomic, strong) UIColor *titleLabelBkgColor UI_APPEARANCE_SELECTOR;
// default [UIColor colorWithWhite:0.8 alpha:1]
@property (nonatomic, assign) CGFloat titleLabelCornerRadious UI_APPEARANCE_SELECTOR;

+ (NSString *)cellIdentifier;

- (BOOL)isCustomBubbleView:(JXMessage *)message;

- (void)updateMessageStatus;
@end

NS_ASSUME_NONNULL_END
