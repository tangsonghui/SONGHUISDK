//
//  SLHudView.m
//  mcs_user
//
//  Created by tangsonghui on 2024/12/17.
//  Copyright © 2024 jiaxin. All rights reserved.
//

#import "SLHudView.h"
#import "JXMacros.h"
#import "JXSDKHelper.h"

@interface SLHudView ()
@property(nonatomic, strong) UIView *bgView;
@property(nonatomic, strong) UIImageView *bgImageView;
@property(nonatomic, strong) UIImageView *animationImageView;
@property(nonatomic, strong) UILabel *label;
@property(nonatomic, strong) NSArray *animationImages;


@end

@implementation SLHudView

+ (instancetype)sharedHUD {
    static SLHudView *HUD = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        UIWindow *keyWindow =[UIApplication sharedApplication].keyWindow;
        HUD = [[SLHudView alloc] initWithFrame:keyWindow.bounds];
        [keyWindow addSubview:HUD];
        [keyWindow bringSubviewToFront:HUD];
        HUD.hidden = YES;
        
    });
    return HUD;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        
        [self setupSubviews];
        
    }
    return self;
}

- (UIWindow *)topUIWindow {
    NSArray *windows = [[UIApplication sharedApplication] windows];
    return [windows lastObject];
}

- (void)setupSubviews {
    [self addSubview:self.bgView];
    [self  addSubview:self.bgImageView];
    [self  addSubview:self.animationImageView];
    [self  addSubview:self.label];
  
    //bgView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    
    //bgImageView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
   
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1
                                                      constant:0]];
    
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:120]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:120]];
    
    //animationImageView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
   
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bgImageView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:25]];
    
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:36]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:36]];

    //label
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.label
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
   
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.label
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.animationImageView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:16]];
    
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.label
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:120]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.label
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
    
    [self playAnimation:@"Toast_Loading_000" imageCount:69];
}

#pragma mark -初始化
- (UIView *)bgView {
    if (_bgView == nil) {
        _bgView = [[UIView alloc] init];
        _bgView.translatesAutoresizingMaskIntoConstraints = NO;
        _bgView.backgroundColor = [UIColor blackColor];
        _bgView.alpha = 0.1;
    }
    return _bgView;
}

- (UIImageView *)bgImageView {
    if (_bgImageView == nil) {
        _bgImageView = [[UIImageView alloc] init];
        _bgImageView.translatesAutoresizingMaskIntoConstraints = NO;
        _bgImageView.backgroundColor = JXColorRGB(55, 63, 57);
        _bgImageView.layer.cornerRadius = 16;
        _bgImageView.layer.masksToBounds = YES;

    }
    return _bgImageView;
}

- (UIImageView *)animationImageView {
    if (_animationImageView == nil) {
        _animationImageView = [[UIImageView alloc] init];
        _animationImageView.translatesAutoresizingMaskIntoConstraints = NO;
//        _animationImageView.backgroundColor = [UIColor redColor];
//        _animationImageView.image = JXChatImage(@"Toast_Loading");
    }
    return _animationImageView;
}

- (UILabel *)label {
    if (!_label) {
        _label = [[UILabel alloc] init];
        _label.translatesAutoresizingMaskIntoConstraints = NO;
        _label.textColor = JXColorRGB(194, 195, 194);
//        _label.backgroundColor = [UIColor whiteColor];
        _label.font = [UIFont systemFontOfSize:12];
        _label.numberOfLines = 1;
        _label.textAlignment = NSTextAlignmentCenter;
        _label.text = @"加载中...";
    }
    return _label;
}

#pragma mark - 实现方法
- (void)showHUD {
    self.hidden = NO;
}

- (void)hideHUD {
    self.hidden = YES;
}

- (void)playAnimation:(NSString *)imageName imageCount:(NSInteger)count{
         
     
        /**********************  执行指定动作动画一次 start   ******************************/
         
        // 1. 获取到执行动作的所有图片集合
        NSMutableArray *imagesArray = [NSMutableArray array];
        // 图片下标从 1 开始
        for (int i = 0; i<=count; i++) {
             
            NSString *name = [NSString stringWithFormat:@"%@%i", imageName, i]; // stand_1.png
             
            JXALogMsg(@"name=%@",name);
            /*
              UIImage *image = [UIImage imageNamed:name];使用UIImage的imageNamed:方法，会导致内存不断上升，因为该方法会不断地缓存图片，不会立即释放，而使用UIImage的imageWithContentsOfFile:图片会使用完毕后立即释放，而不会引发内存不断上升导致泄露问题
               
             [UIImage imageNamed:name]会导致内存爆增, 并且动画执行完毕之后也没有下降的原因
             imageNamed:这个方法会自动缓存创建的图片
             如果图片不是经常使用, 并且图片非常占用资源, 那么不建议大家使用imageNamed方法加载图片
             UIImage *image = [UIImage imageNamed:imageNmae];
             [UIImage imageWithContentsOfFile:name]， OfFile需要传递一个图片全路径
             */
            UIImage *image = JXChatImage(name);
            
//            UIImage *image = [UIImage imageNamed:[NSString stringWithFormat:@"JXUIResources.bundle/%@",name]];
            [imagesArray addObject:image];
        }
        // 2. 设置imageView的动画图片集
        self.animationImageView.animationImages = imagesArray;
     
        // 3. 执行动画操作
         
        self.animationImageView.animationRepeatCount = 0; // 动画执行次数，若为0时循环执行将
        self.animationImageView.animationDuration = 2; // 设置动画执行时间
     
        [self.animationImageView startAnimating];
         
//    /**********************  执行指定动作动画一次 end   ******************************/
//         
//        // 如果不是站立，在执行上面动画后，延时执行站立动画
//        if (![@"stand" isEqualToString:imageName]) {
//             
//            [self performSelector:@selector(stand) withObject:nil afterDelay:self.imageview.animationDuration inModes:nil];
//             
//        }
    }

@end
