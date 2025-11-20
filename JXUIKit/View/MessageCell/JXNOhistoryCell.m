//
//  JXNOhistoryCell.m
//  mcs_user
//
//  Created by tangsonghui on 2025/3/19.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import "JXNOhistoryCell.h"

CGFloat const JXNOhistoryCellPadding = 10;

@interface JXNOhistoryCell ()<CAAnimationDelegate>


@property(nonatomic,strong) UIButton *editBtn;
@property(nonatomic, strong) UIImageView *imageview;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;

@end


@implementation JXNOhistoryCell

+ (void)initialize {
    // UIAppearance Proxy Defaults
    JXNOhistoryCell *cell = [self appearance];
    cell.titleLabelColor =  [UIColor hexColor:@"#202020"];
    cell.titleLabelFont = [UIFont systemFontOfSize:15];
    cell.titleLabelCornerRadious = cell.titleLabelFont.lineHeight * 0.35;
    cell.titleLabelBkgColor = [UIColor clearColor];
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self _setupSubview];
        //        [self yansejianbian];
    }
    
    return self;
}

/*
 - (void)yansejianbian {
 JXALogMsg(@"创建渐变图层");
 // 创建渐变图层
 CAGradientLayer *gradientLayer = [CAGradientLayer layer];
 UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
 gradientLayer.frame = CGRectMake(0, 0, window.jx_width, self.contentView.jx_height);
 // 设置起始颜色 #FFFFFF
 UIColor *startColor = [UIColor hexColor:@"#FFFFFF"];
 // 设置结束颜色 #DDEFFC
 UIColor *endColor = [UIColor hexColor:@"#DDEFFC"];
 gradientLayer.colors = @[(id)startColor.CGColor, (id)endColor.CGColor];
 gradientLayer.startPoint = CGPointMake(0.0, 0.5);
 gradientLayer.endPoint = CGPointMake(1.0, 0.5);
 
 // 添加渐变图层到内容视图的图层
 [self.contentView.layer insertSublayer:gradientLayer atIndex:0];
 
 // 创建渐变动画
 CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"colors"];
 animation.fromValue = @[(id)startColor.CGColor, (id)endColor.CGColor];
 // 为了实现渐变效果，这里反向设置颜色
 animation.toValue = @[(id)endColor.CGColor, (id)startColor.CGColor];
 animation.duration = 2.0;
 animation.repeatCount = 0;
 animation.autoreverses = NO;
 animation.fillMode = kCAFillModeForwards;
 animation.removedOnCompletion = NO;
 animation.delegate = self;
 
 // 将动画添加到渐变图层
 [gradientLayer addAnimation:animation forKey:@"colorGradientAnimation"];
 }
 
 - (void)layoutSubviews {
 [super layoutSubviews];
 _titleLabel.layer.cornerRadius = _titleLabelCornerRadious;
 _titleLabel.clipsToBounds = YES;
 _titleLabel.backgroundColor = [UIColor clearColor];
 //    self.imageView.image = JXChatImage(@"bg03");
 }
 */

- (void)yansejianbian {
    // 创建渐变图层
       self.gradientLayer = [CAGradientLayer layer];
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//    self.gradientLayer.frame = CGRectMake(0, 0, window.jx_width, self.contentView.jx_height);;
    self.gradientLayer.frame = CGRectMake(0, 0, window.jx_width, 40);
       
    // 定义起始颜色和结束颜色
//    UIColor *startColor = [UIColor hexColor:@"#DDEFFC"]; // #FFFFFF
    UIColor *startColor = [UIColor hexColor:@"#DDEFFC"]; // #FFFFFF
    UIColor *endColor = [UIColor hexColor:@"#FFFFFF"]; // #DDEFFC
    
    
//    UIColor *startColor = [UIColor hexColor:@"#DDEFFC"]; // #FFFFFF
//    UIColor *endColor = [UIColor hexColor:@"#FFFFFF"]; // #DDEFFC
       
       // 将 UIColor 转换为 CGColor
       NSArray *colors = @[(__bridge id)startColor.CGColor, (__bridge id)endColor.CGColor];
       self.gradientLayer.colors = colors;
       
       // 设置渐变方向为从左到右
       self.gradientLayer.startPoint = CGPointMake(0.0, 0.5);
       self.gradientLayer.endPoint = CGPointMake(1.0, 0.5);
       
       // 初始渐变位置
       self.gradientLayer.locations = @[@0.0, @0.0];
       
       // 将渐变图层添加到视图的图层上
    [self.contentView.layer insertSublayer:self.gradientLayer atIndex:0];
       
       // 创建渐变位置动画
       CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"locations"];
       animation.fromValue = @[@0.0, @0.0];
       animation.toValue = @[@1.0, @1.0];
       animation.duration = 0.8; // 动画时长 2 秒
       animation.autoreverses = NO; // 不自动反转
       animation.repeatCount = 0; // 不重复
       animation.fillMode = kCAFillModeForwards;
       animation.removedOnCompletion = NO;
       animation.delegate = self;
       
       // 将动画添加到渐变图层上
       [self.gradientLayer addAnimation:animation forKey:@"gradientScroll"];
}
#pragma mark - setup subviews

- (void)_setupSubview {
    _imageview = [[UIImageView alloc] init];
//    _imageview.translatesAutoresizingMaskIntoConstraints = NO;
//    _imageview.contentMode = UIViewContentModeScaleToFill;
//    [_imageview setImage:JXChatImage(@"bg03")];
//    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//    _imageview.frame = CGRectMake(0, 0, window.jx_width, self.contentView.jx_height);
//    [self.contentView addSubview:_imageview];
//    _imageview.hidden = YES;
    
    _titleLabel = [[UILabel alloc] init];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _titleLabel.textAlignment = NSTextAlignmentLeft;
    _titleLabel.textColor = _titleLabelColor;
    _titleLabel.font = _titleLabelFont;
    [self.contentView addSubview:_titleLabel];
    [self _setupTitleLabelConstraints];
}

#pragma mark - Setup Constraints

- (void)_setupTitleLabelConstraints {
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.imageView
//                                                     attribute:NSLayoutAttributeTop
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                     attribute:NSLayoutAttributeTop
//                                                    multiplier:1.0
//                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.imageView
//                                                     attribute:NSLayoutAttributeBottom
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                     attribute:NSLayoutAttributeBottom
//                                                    multiplier:1.0
//                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.imageView
//                                                     attribute:NSLayoutAttributeLeft
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                     attribute:NSLayoutAttributeLeft
//                                                    multiplier:1.0
//                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.imageView
//                                                     attribute:NSLayoutAttributeRight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                     attribute:NSLayoutAttributeRight
//                                                    multiplier:1.0
//                                                      constant:0]];
    
    
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
//                                                     attribute:NSLayoutAttributeTop
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                     attribute:NSLayoutAttributeTop
//                                                    multiplier:1.0
//                                                      constant:JXNOhistoryCellPadding]];
    
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1.0
                                                      constant:0]];
    
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
//                                                     attribute:NSLayoutAttributeBottom
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                     attribute:NSLayoutAttributeBottom
//                                                    multiplier:1.0
//                                                      constant:-JXNOhistoryCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
//                                                     attribute:NSLayoutAttributeBottom
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                     attribute:NSLayoutAttributeBottom
//                                                    multiplier:1.0
//                                                      constant:-JXNOhistoryCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:20]];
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
    return @"JXNOhistoryCell";
}

- (BOOL)isCustomBubbleView:(JXMessage *)message {
    return NO;
}

- (void)updateMessageStatus {
    
}

- (void)edit:(UIButton *)button {
    
}

//- (UIImageView *)imageview {
//    if (!_imageview) {
//        _imageview = [[UIImageView alloc] init];
//        _imageview.translatesAutoresizingMaskIntoConstraints = NO;
//        _imageview.backgroundColor = [UIColor yellowColor];
//        [_imageview setImage:JXChatImage(@"bg03")];
//    }
//    return _imageview;
//}

#pragma mark -CAAnimationDelegate
- (void)animationDidStop:(CAAnimation *)anim finished:(BOOL)flag {
    JXALogMsg(@"donghuawan2");
    if (flag) {
        JXALogMsg(@"donghuawanl");
        [self removeGradientLayerFromCell];
        if ([self.delegate respondsToSelector:@selector(animationDidStop)]) {
            [self.delegate animationDidStop];
        }
//           if (self.isEndReached) {
//               self.isEndReached = NO;
//               [self.data removeLastObject];
//               [self.tableView reloadData];
//           }
       }
}

- (void)removeGradientLayerFromCell {
//    for (CALayer *layer in self.contentView.layer.sublayers) {
//        if ([layer isKindOfClass:[CAGradientLayer class]]) {
//            [layer removeFromSuperlayer];
////            break;
//        }
//    }
    
    [self.contentView.layer removeAllAnimations];
}

@end
