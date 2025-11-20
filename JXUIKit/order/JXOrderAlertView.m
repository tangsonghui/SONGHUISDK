//
//  OrderAlertView.m
//  GXEJisMobile
//
//  Created by ECOOP on 2017/9/8.
//  Copyright © 2017年 COM.GXEJ. All rights reserved.
//

#import "JXOrderAlertView.h"
#import "JXSDKHelper.h"

@interface JXOrderAlertView ()

@property (nonatomic, strong) UIView *alertView;
@property(nonatomic, strong) UIImageView *imageView;
@property(nonatomic, strong) UILabel *idLabel;
@property(nonatomic, strong) UILabel *timeLabel;
@property(nonatomic, strong) UILabel *nameLabel;
@property(nonatomic, strong) UIButton *cancelBtn;
@property(nonatomic, strong) UIButton *confirmBtn;
@property(nonatomic, strong) UIView *vSeparator;
@property(nonatomic, strong) UIView *hSeparator;

@end

static JXOrderAlertView *orderView = nil;
@implementation JXOrderAlertView

+ (instancetype)initWithFrame:(CGRect)frame bgView:(UIView *)bgView orderModel:(JXSelectOrder *)model
{
    if (!orderView) {
        orderView = [[self alloc] initWithFrame:bgView.bounds];
        orderView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.4];
        [bgView addSubview:orderView];
        
        if (CGRectEqualToRect(frame, CGRectZero)) {
            CGFloat alertW = 300;
            CGFloat alertH = 190;
            CGFloat alertX = (orderView.frame.size.width - alertW)/2;
            CGFloat alertY = (orderView.frame.size.height - alertH)/2 - 80;
            frame = CGRectMake(alertX, alertY, alertW, alertH);
        }
        orderView.alertView.frame = frame;
        [orderView addSubview:orderView.alertView];
        [orderView createView:model];
    }
    [orderView configUIWithModel:model];
    return orderView;
}

- (void)createView:(JXSelectOrder *)model{
    
    [self addSubview:self.alertView];
    [self.alertView addSubview:self.imageView];
    [self.alertView addSubview:self.idLabel];
    [self.alertView addSubview:self.timeLabel];
    [self.alertView addSubview:self.nameLabel];
    [self.alertView addSubview:self.cancelBtn];
    [self.alertView addSubview:self.confirmBtn];
    [self.alertView addSubview:self.hSeparator];
    [self.alertView addSubview:self.vSeparator];
    
    NSDictionary *views = @{
                            @"av" : self.alertView,
                            @"iv" : self.imageView,
                            @"il" : self.idLabel,
                            @"tl" : self.timeLabel,
                            @"nl" : self.nameLabel,
                            @"clb" : self.cancelBtn,
                            @"cmb" : self.confirmBtn,
                            @"vs" : self.vSeparator,
                            @"hs" : self.hSeparator
                            };
    // alertView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.alertView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.alertView
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.alertView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:345]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.alertView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:207]];
    
    // imageView
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-38-[iv(80)]"
                                                                           options:0
                                                                           metrics:nil
                                                                             views:views]];
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-14-[iv(80)]-10-[il]-(>=8)-|"
                                                                           options:0
                                                                           metrics:nil
                                                                             views:views]];
    
    // label
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-46-[il]-10-[tl]-10-[nl]"
                                                                           options:0
                                                                           metrics:nil
                                                                             views:views]];
    [self.alertView addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                               attribute:NSLayoutAttributeLeft
                                                               relatedBy:NSLayoutRelationEqual
                                                                  toItem:self.idLabel
                                                               attribute:NSLayoutAttributeLeft
                                                              multiplier:1
                                                                constant:0]];
    [self.alertView addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                               attribute:NSLayoutAttributeRight
                                                               relatedBy:NSLayoutRelationEqual
                                                                  toItem:self.alertView
                                                               attribute:NSLayoutAttributeRight
                                                              multiplier:1
                                                                constant:-8]];
    [self.alertView addConstraint:[NSLayoutConstraint constraintWithItem:self.nameLabel
                                                               attribute:NSLayoutAttributeLeft
                                                               relatedBy:NSLayoutRelationEqual
                                                                  toItem:self.idLabel
                                                               attribute:NSLayoutAttributeLeft
                                                              multiplier:1
                                                                constant:0]];
    [self.alertView addConstraint:[NSLayoutConstraint constraintWithItem:self.nameLabel
                                                               attribute:NSLayoutAttributeRight
                                                               relatedBy:NSLayoutRelationEqual
                                                                  toItem:self.alertView
                                                               attribute:NSLayoutAttributeRight
                                                              multiplier:1
                                                                constant:-8]];
    
    // button
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-0-[clb(172)]-0-[vs(1)]-0-[cmb(172)]-0-|"
                                                                           options:0
                                                                           metrics:nil
                                                                             views:views]];
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:[hs(1)]-0-[clb(56)]-0-|"
                                                                          options:0
                                                                          metrics:nil
                                                                            views:views]];
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:[cmb(56)]-0-|"
                                                                           options:0
                                                                           metrics:nil
                                                                             views:views]];
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:[vs(56)]-0-|"
                                                                           options:0
                                                                           metrics:nil
                                                                             views:views]];
    [self.alertView addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-0-[hs]-0-|"
                                                                          options:0
                                                                          metrics:nil
                                                                            views:views]];
    
}

- (void)configUIWithModel:(JXSelectOrder *)order {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
    SEL setImage = NSSelectorFromString(@"sd_setImageWithURL:");
    if ([self.imageView respondsToSelector:setImage]) {
        NSURL *imageUrl = [NSURL URLWithString:order.StoreLogoUrl];
        [self.imageView performSelector:setImage withObject:imageUrl];
    }
#pragma clang diagnostic pop
    self.idLabel.text = order.OrderId;
    self.timeLabel.text = order.orderCreatTime;
    self.nameLabel.text = order.StoreName;
}

- (void)buttonClick:(UIButton *)sender{
    
    if ([_delegate respondsToSelector:@selector(clickOrderAlertView:)]) {
        [_delegate clickOrderAlertView:self];
    }
    
    [self removeView];
}
- (void)removeView{
    [self removeFromSuperview];
    orderView = nil;
}
-(void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [super touchesEnded:touches withEvent:event];
    UITouch *touch = touches.anyObject;
    CGPoint point = [touch locationInView:self];
    CGPoint p = [self convertPoint:point toView:self.alertView];
    if ([self.alertView.layer containsPoint:p]) {
        return;
    }
    [self removeView];
}

#pragma mark - lazy load

- (UIView *)alertView {
    if (!_alertView) {
        _alertView = [[UIView alloc] init];
        _alertView.translatesAutoresizingMaskIntoConstraints = NO;
        _alertView.backgroundColor = [UIColor whiteColor];
        _alertView.layer.cornerRadius = 8;
        _alertView.layer.masksToBounds = YES;
    }
    return _alertView;
}

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _imageView;
}

- (UILabel *)idLabel {
    if (!_idLabel) {
        _idLabel = [[UILabel alloc] init];
        _idLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _idLabel.font = JXSystemFont(16.f);
        _idLabel.textColor = JXColor16RGB(0x000000);
    }
    return _idLabel;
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

- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _cancelBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _cancelBtn.titleLabel.font = JXSystemFont(16);
        [_cancelBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [_cancelBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        [_cancelBtn setBackgroundImage:[UIImage imageWithColor:JXColor16RGB(0xf6f6f6)] forState:UIControlStateHighlighted];
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
        [_cancelBtn addTarget:self action:@selector(removeView) forControlEvents:UIControlEventTouchUpInside];
    }
    return _cancelBtn;
}

- (UIButton *)confirmBtn {
    if (!_confirmBtn) {
        _confirmBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _confirmBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _confirmBtn.titleLabel.font = JXSystemFont(16);
        [_confirmBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [_confirmBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        [_confirmBtn setBackgroundImage:[UIImage imageWithColor:JXColor16RGB(0xf6f6f6)] forState:UIControlStateHighlighted];
        [_confirmBtn setTitle:@"确定" forState:UIControlStateNormal];
        [_confirmBtn addTarget:self action:@selector(buttonClick:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _confirmBtn;
}

- (UIView *)vSeparator {
    if (!_vSeparator) {
        _vSeparator = [[UIView alloc] init];
        _vSeparator.translatesAutoresizingMaskIntoConstraints = NO;
        _vSeparator.backgroundColor = JXColorRGB(180, 180, 180);
    }
    return _vSeparator;
}

- (UIView *)hSeparator {
    if (!_hSeparator) {
        _hSeparator = [[UIView alloc] init];
        _hSeparator.translatesAutoresizingMaskIntoConstraints = NO;
        _hSeparator.backgroundColor = JXColorRGB(180, 180, 180);
    }
    return _hSeparator;
}

@end
