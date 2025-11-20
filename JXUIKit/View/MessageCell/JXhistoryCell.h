//
//  JXhistoryCell.h
//  mcs_user
//
//  Created by tangsonghui on 2025/3/19.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXMessage.h"
#import "JXSDKHelper.h"
NS_ASSUME_NONNULL_BEGIN

@interface JXhistoryCell : UITableViewCell

@property(nonatomic) NSString *title;

// default [UIFont systemFontOfSize:12]
@property(nonatomic) UIFont *titleLabelFont UI_APPEARANCE_SELECTOR;
// default [UIColor whiteColor]
@property(nonatomic) UIColor *titleLabelColor UI_APPEARANCE_SELECTOR;
// default [UIColor colorWithWhite:0.8 alpha:1]
@property (nonatomic, strong) UIColor *titleLabelBkgColor UI_APPEARANCE_SELECTOR;
// default [UIColor colorWithWhite:0.8 alpha:1]
@property (nonatomic, assign) CGFloat titleLabelCornerRadious UI_APPEARANCE_SELECTOR;

@property(nonatomic,strong) UILabel *titleLabel;

+ (NSString *)cellIdentifier;

- (BOOL)isCustomBubbleView:(JXMessage *)message;

- (void)updateMessageStatus;
@end

NS_ASSUME_NONNULL_END
