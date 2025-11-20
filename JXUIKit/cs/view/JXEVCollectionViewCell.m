//
//  JXEVCollectionViewCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/7.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXEVCollectionViewCell.h"
#import "JXSDKHelper.h"

@implementation JXEVCollectionViewCell
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _button = [UIButton buttonWithType:UIButtonTypeCustom];
        _button.translatesAutoresizingMaskIntoConstraints = NO;
        _button.layer.masksToBounds = YES;
        _button.layer.cornerRadius = 8.0;
        _button.backgroundColor = JXColorWithRGB(221, 231, 253);
        _button.titleLabel.font = [UIFont systemFontOfSize:15];
        [_button setTitleColor:[UIColor hexColor:@"#1C58F6"] forState:UIControlStateSelected];
        [_button setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
        [_button addTarget:self action:@selector(touch) forControlEvents:UIControlEventTouchUpInside];
        
        [_button setBackgroundImage:[UIImage imageWithColor:[UIColor hexColor:@"#E4ECFE"]] forState:UIControlStateSelected];
        [_button setBackgroundImage:[UIImage imageWithColor:[UIColor hexColor:@"#F7F8F9"]] forState:UIControlStateNormal];
       
        
        _button.userInteractionEnabled = NO;

        [self.contentView addSubview:_button];
    }
    return self;
}

- (void)touch {
    JXALogMsg(@"点击了按钮");
    _button.selected = !_button.selected;
    if (_button.selected) {
        JXALogMsg(@"已经选中了%@",_button.titleLabel.text);
    } else {
        JXALogMsg(@"已经取消了%@",_button.titleLabel.text);
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    CGFloat width = (window.bounds.size.width - (20+20+10) ) / 2;
    _button.frame = CGRectMake(0, 0,width,36);
//    _titleLabel.frame = CGRectMake(0, 0,width,40);


}

@end
