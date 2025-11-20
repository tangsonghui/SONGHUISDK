//
//  JXhistoryCell.m
//  mcs_user
//
//  Created by tangsonghui on 2025/3/19.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import "JXhistoryCell.h"

CGFloat const JXhistoryCellPadding = 5;

@interface JXhistoryCell ()


@property(nonatomic,strong) UIButton *editBtn;

@end

@implementation JXhistoryCell
+ (void)initialize {
    // UIAppearance Proxy Defaults
    JXhistoryCell *cell = [self appearance];
    cell.titleLabelColor = [UIColor hexColor:@"#90979D"];
    cell.titleLabelFont = [UIFont systemFontOfSize:12];
    cell.titleLabelCornerRadious = cell.titleLabelFont.lineHeight * 0.35;
    cell.titleLabelBkgColor = [UIColor clearColor];
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self _setupSubview];
    }

    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _titleLabel.layer.cornerRadius = _titleLabelCornerRadious;
    _titleLabel.clipsToBounds = YES;
    _titleLabel.backgroundColor = [UIColor clearColor];
}

#pragma mark - setup subviews

- (void)_setupSubview {
    _titleLabel = [[UILabel alloc] init];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
//    _titleLabel.textAlignment = NSTextAlignmentCenter;
    _titleLabel.textColor = _titleLabelColor;
    _titleLabel.font = _titleLabelFont;
    [self.contentView addSubview:_titleLabel];
    [self _setupTitleLabelConstraints];
}

#pragma mark - Setup Constraints

- (void)_setupTitleLabelConstraints {
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXhistoryCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:-JXhistoryCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1.0
                                                      constant:0]];
}

#pragma mark - setter

- (void)setTitle:(NSString *)title {
    _title = [NSString stringWithFormat:@" %@ ", title];
    _titleLabel.text = _title;
}

- (void)setTitleLabelFont:(UIFont *)titleLabelFont {
    _titleLabelFont = titleLabelFont;
    _titleLabel.font = _titleLabelFont;
}

- (void)setTitleLabelColor:(UIColor *)titleLabelColor {
    _titleLabelColor = titleLabelColor;
    _titleLabel.textColor = _titleLabelColor;
}

- (void)setTitleLabelBkgColor:(UIColor *)titleLabelBkgColor {
    _titleLabelBkgColor = titleLabelBkgColor;
    _titleLabel.backgroundColor = [UIColor clearColor];
}

- (void)setTitleLabelCornerRadious:(CGFloat)titleLabelCornerRadious {
    _titleLabelCornerRadious = titleLabelCornerRadious;
    _titleLabel.layer.cornerRadius = titleLabelCornerRadious;
}

#pragma mark - public

+ (NSString *)cellIdentifier {
    return @"JXhistoryCell";
}

- (BOOL)isCustomBubbleView:(JXMessage *)message {
    return NO;
}

- (void)updateMessageStatus {
    
}

- (void)edit:(UIButton *)button {
    
}

@end
