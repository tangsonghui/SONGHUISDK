//
//  JXBadgeImageView.m
//  JXUIKit
//
//  Created by tangsonghui on 2022/11/22.
//  Copyright © 2022 DY. All rights reserved.
//

#import "JXBadgeImageView.h"
#import "JXMacros.h"
#import "NSString+Extends.h"
#import "UIView+Extends.h"

@interface JXBadgeImageView ()

@property(nonatomic, strong) UIButton *badgeView;

@end

@implementation JXBadgeImageView
- (instancetype)initWithCoder:(NSCoder *)aDecoder {
    if (self = [super initWithCoder:aDecoder]) {
        [self setupSubviews];
    }

    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupSubviews];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.badgeView.frame = CGRectMake(self.jx_width - 10, -4, 16, 16);
}

- (void)setupSubviews {
    [self addSubview:self.badgeView];
}

#pragma mark - public

- (void)setBadgeValue:(NSString *)badgeValue {
    _badgeValue = badgeValue.copy;
    if (![badgeValue isPureInt]) return;
    self.badgeView.hidden = badgeValue.integerValue <= 0;
    [self.badgeView setTitle:badgeValue forState:UIControlStateNormal];
    
}

#pragma mark - lazy load

- (UIButton *)badgeView {
    if (!_badgeView) {
        _badgeView = [[UIButton alloc] init];
        [_badgeView setBackgroundImage:JXChatImage(@"corner_uiclick")
                              forState:UIControlStateNormal];
        [_badgeView setBackgroundColor:JXColorWithRGB(38, 165, 239)];
        [_badgeView setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _badgeView.titleLabel.font = [UIFont systemFontOfSize:10];
        _badgeView.layer.cornerRadius = 8;
        _badgeView.layer.masksToBounds = YES;
        _badgeView.hidden = YES;
        _badgeView.userInteractionEnabled = NO;
    }
    return _badgeView;
}
/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
