//
//  JXActivityIndicatorView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/4/29.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXActivityIndicatorView.h"
#import "JXSDKHelper.h"

@interface JXActivityIndicatorView ()
@property(nonatomic, strong) UIImageView *animationImageView;
@property(nonatomic, strong) NSArray *animationImages;


@end

@implementation JXActivityIndicatorView

/*
 // Only override drawRect: if you perform custom drawing.
 // An empty implementation adversely affects performance during animation.
 - (void)drawRect:(CGRect)rect {
 // Drawing code
 }
 */

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        [self setupSubviews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        [self setupSubviews];
    }
    return self;
}

- (void)setupSubviews {
   
    JXALogMsg(@"创建动画转圈");
    [self addSubview:self.animationImageView];
    

    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                          attribute:NSLayoutAttributeLeft
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeLeft
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.animationImageView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
    
//    [self playAnimation:@"jx_transfer_label_000" imageCount:29];
}

- (void)startAnimating {
    [self playAnimation:@"jx_transfer_label_000" imageCount:28];
}

- (void)stopAnimating {
    if ([self.animationImageView isAnimating]) {
           [self.animationImageView stopAnimating];
           JXALogMsg(@"动画已停止");
       } else {
           JXALogMsg(@"动画未在播放");
       }
   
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
        self.animationImageView.animationDuration = 1; // 设置动画执行时间
     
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
