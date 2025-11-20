//
//  JXOrderCell.m
//  JXUIKit
//
//  Created by 刘佳 on 2017/10/26.
//  Copyright © 2017年 DY. All rights reserved.
//

#import "JXOrderCell.h"
#import "JXSDKHelper.h"

@interface JXOrderCell ()

@property(nonatomic, strong) UIImageView *iconView;
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) UILabel *timeLabel;
@property(nonatomic, strong) UILabel *nameLabel;
@property(nonatomic, strong) UIView *separatorLine;

@end

@implementation JXOrderCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupSubviews];
        self.selectionStyle = UITableViewCellSeparatorStyleNone;
    }
    return self;
}

- (void)setupSubviews {
    [self.contentView addSubview:self.iconView];
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.timeLabel];
    [self.contentView addSubview:self.nameLabel];
    [self.contentView addSubview:self.separatorLine];
    
    NSDictionary *views = @{
                            @"ic" : self.iconView,
                            @"tl" : self.titleLabel,
                            @"tml" : self.timeLabel,
                            @"nl" : self.nameLabel,
                            @"sl" : self.separatorLine
                            };
    // iconView
    [self.contentView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-14-[ic(80)]-10-[tl]-(>=8)-|"
                                                                             options:0
                                                                             metrics:nil
                                                                               views:views]];
    [self.contentView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-14-[ic]-14-|"
                                                                             options:0
                                                                             metrics:nil
                                                                               views:views]];
    // titleLabel、timeLabel、nameLabel
    [self.contentView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-14-[tl]-13-[tml]-13-[nl]"
                                                                             options:0
                                                                             metrics:nil
                                                                               views:views]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                                 attribute:NSLayoutAttributeLeft
                                                                 relatedBy:NSLayoutRelationEqual
                                                                    toItem:self.titleLabel
                                                                 attribute:NSLayoutAttributeLeft
                                                                multiplier:1
                                                                  constant:0]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                                 attribute:NSLayoutAttributeRight
                                                                 relatedBy:NSLayoutRelationGreaterThanOrEqual
                                                                    toItem:self.contentView
                                                                 attribute:NSLayoutAttributeRight
                                                                multiplier:1
                                                                  constant:-8]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.nameLabel
                                                                 attribute:NSLayoutAttributeLeft
                                                                 relatedBy:NSLayoutRelationEqual
                                                                    toItem:self.titleLabel
                                                                 attribute:NSLayoutAttributeLeft
                                                                multiplier:1
                                                                  constant:0]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                                 attribute:NSLayoutAttributeRight
                                                                 relatedBy:NSLayoutRelationGreaterThanOrEqual
                                                                    toItem:self.contentView
                                                                 attribute:NSLayoutAttributeRight
                                                                multiplier:1
                                                                  constant:-8]];
    [self.contentView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-0-[sl]-0-|"
                                                                             options:0
                                                                             metrics:nil
                                                                               views:views]];
    [self.contentView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:[sl(0.5)]-0-|"
                                                                             options:0
                                                                             metrics:nil
                                                                               views:views]];
    
}

- (void)setOrder:(JXSelectOrder *)order {
    _order = order;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
//    SEL setImage = NSSelectorFromString(@"sd_setImageWithURL:");
//    if ([self.iconView respondsToSelector:setImage]) {
//        NSURL *imageUrl = [NSURL URLWithString:order.StoreLogoUrl];
//        [self.iconView performSelector:setImage withObject:imageUrl];
//    }
    UIImage *image = [UIImage imageWithContentsOfFile:order.StoreLogoUrl];
    self.iconView.image = image;

#pragma clang diagnostic pop
    self.titleLabel.text = [NSString stringWithFormat:@"订单号:%@", order.OrderId];
    self.timeLabel.text = [NSString stringWithFormat:@"下单日期:%@", order.orderCreatTime];
    self.nameLabel.text = [NSString stringWithFormat:@"订单状态:%@", order.StoreName];
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    UIColor *color = selected ? JXColorRGB(246, 246, 246) : [UIColor whiteColor];
    self.contentView.backgroundColor = color;

    // Configure the view for the selected state
}

#pragma mark - lazy load

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _iconView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _titleLabel.font = JXSystemFont(16.f);
        _titleLabel.textColor = JXColor16RGB(0x000000);
    }
    return _titleLabel;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _timeLabel.font = JXSystemFont(14.f);
        _timeLabel.textColor = JXColor16RGB(0x666666);
    }
    return _timeLabel;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _nameLabel.font = JXSystemFont(14.f);
        _nameLabel.textColor = JXColor16RGB(0x666666);
    }
    return _nameLabel;
}

- (UIView *)separatorLine {
    if (!_separatorLine) {
        _separatorLine = [[UIView alloc] init];
        _separatorLine.translatesAutoresizingMaskIntoConstraints = NO;
        _separatorLine.backgroundColor = JXColorRGB(226, 226, 226);
    }
    return _separatorLine;
}

@end
