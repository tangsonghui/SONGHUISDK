//
//  ShortTimeCustomView.h
//  mcs_user
//
//  Created by 张超 on 2025/4/20.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ShortTimeCustomView : UIView

@property (nonatomic, strong) UIImageView *iconImageView;
@property (nonatomic, strong) UILabel *messageLabel;
@property (nonatomic, strong) UIView *blackView;
- (instancetype)initWithMessage:(NSString *)message frame:(CGRect)frame;

@end

NS_ASSUME_NONNULL_END
