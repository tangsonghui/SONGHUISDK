//
//  JXRobotEvaluationView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/7.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXRobotEvaluationView.h"
#import "JXMacros.h"
#import "JXEVCollectionViewCell.h"
#import "JXSDKHelper.h"
#import "JXMessageTextView.h"

#define kItemHeight 36
#define kItemSpacing 10

#define kChatMoreOptionViewRowHeight2 100
#define kItemSpace2 10
#define kEndageSpaceX2 20
//#define kItemWidth2 80
#define kItemHeight2 30+6

@interface JXRobotEvaluationView ()<UICollectionViewDataSource, UICollectionViewDelegate,UITextViewDelegate>

@property(nonatomic, strong) UIView *bgView;
@property(nonatomic, strong) UIView *EView;
@property(nonatomic, strong) UIScrollView *scrollView;
@property(nonatomic, strong) UIView *contentView;
@property(nonatomic, strong) UIButton *closeBtn;

@property(nonatomic, strong) UICollectionView *evaluationCollectionView;
@property(nonatomic, strong) UILabel *askLabel;
@property(nonatomic, strong) UICollectionView *askCollectionView;

@property(nonatomic, strong) UILabel *betterLabel;
@property(nonatomic, strong) UICollectionView *betterCollectionView;

@property(nonatomic, strong) UILabel *opinionAskLabel;
@property(nonatomic, strong) JXMessageTextView *inputTextView;

@property(nonatomic, strong) UIButton *sendBtn;
@property(nonatomic, strong) UIView *whiteView;

@property(nonatomic, strong) NSMutableArray *evaluationCollectionViewCells;
@property(nonatomic, strong) NSMutableArray *askCollectionViewCells;
@property(nonatomic, strong) NSMutableArray *betterCollectionViewCells;

@property(nonatomic, assign) int solve;
@property(nonatomic, assign) int comment;
@property(nonatomic, copy) NSString *commentDetail;
@property(nonatomic, strong) NSMutableArray *reasons;
@property(nonatomic, assign) BOOL hassolve;
@property(nonatomic, assign) BOOL markNeed;
@property(nonatomic, assign) BOOL keyboradShow;
@property(nonatomic, assign) BOOL isFirstkeyboradShow;
@property(nonatomic, assign) CGFloat lastKeybordHeight;
@property(nonatomic, assign) CGFloat lastTransformheight;

@property(nonatomic, strong) NSLayoutConstraint *evaluationHeightConstraint;
@property(nonatomic, strong) NSLayoutConstraint *askHeightConstraint;
@property(nonatomic, strong) NSLayoutConstraint *betterHeightConstraint;
@property(nonatomic, strong) NSLayoutConstraint *EViewHeightConstraint;

// 在接口声明中添加一个标志位
@property(nonatomic, assign) BOOL hasRegisteredNotifications;
@end

@implementation JXRobotEvaluationView

- (instancetype)initWithSatisfyList:(NSArray *)satisfyList
                        optionItems:(NSArray *)optionItems
                           delegate:(id<JXRobotEvaluationViewDelegate>)delegate
                              frame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        if (!optionItems || optionItems.count == 0) {
            self.optionItems = @[@"已解决", @"未解决"];
        } else {
            self.optionItems = optionItems;
        }
        self.satisfyList = satisfyList;
        self.userInteractionEnabled = YES;
        [self setupSubviews];
        if (delegate) {
            self.delegate = delegate;
        }
    }
    return self;
}

- (void)setupSubviews {
    self.backgroundColor = [UIColor clearColor];
    
    [self addSubview:self.bgView];
    [self addSubview:self.EView];
    
    [self.EView addSubview:self.scrollView];


    [self.scrollView addSubview:self.etitleLabel];
    [self.scrollView addSubview:self.closeBtn];
    [self.scrollView addSubview:self.askLabel];
    [self.scrollView addSubview:self.askCollectionView];
    [self.scrollView addSubview:self.satifyLabel];
    [self.scrollView addSubview:self.evaluationCollectionView];

    [self.scrollView addSubview:self.betterLabel];
    [self.scrollView addSubview:self.betterCollectionView];
    [self.scrollView addSubview:self.opinionAskLabel];
    [self.scrollView addSubview:self.inputTextView];
   
    [self.EView addSubview:self.whiteView];
    [self.EView addSubview:self.sendBtn];
    
    self.satifyLabel.hidden = NO;
    self.evaluationCollectionView.hidden = NO;
    self.betterLabel.hidden = YES;
    self.betterCollectionView.hidden = YES;
    self.opinionAskLabel.hidden = YES;
    self.inputTextView.hidden = YES;
    
    [self setupConstraints];
    [self updateCollectionViewHeights];
    
    JXALogMsg(@"注册监听键盘");
    // 确保只注册一次通知
    if (!self.hasRegisteredNotifications) {
        // 监听键盘通知，处理输入框弹起时的页面适配
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(robotkeyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(robotkeyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
//        [[NSNotificationCenter defaultCenter] addObserver:self
//                                                 selector:@selector(robotkeyboardWillChangeFrame:)
//                                                     name:UIKeyboardWillChangeFrameNotification
//                                                   object:nil];
        self.hasRegisteredNotifications = YES;
    }
    // 监听应用状态变化通知（包括锁屏）
//      [[NSNotificationCenter defaultCenter] addObserver:self
//                                               selector:@selector(applicationWillResignActive:)
//                                                   name:UIApplicationWillResignActiveNotification
//                                                 object:nil];
      
      [[NSNotificationCenter defaultCenter] addObserver:self
                                               selector:@selector(applicationDidEnterBackground:)
                                                   name:UIApplicationDidEnterBackgroundNotification
                                                 object:nil];
}

- (void)setupConstraints {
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
    
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.EView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.EView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.EView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    
    CGFloat maxHeight = [UIScreen mainScreen].bounds.size.height * 1.0;
    self.EViewHeightConstraint = [NSLayoutConstraint constraintWithItem:self.EView
                                                              attribute:NSLayoutAttributeHeight
                                                              relatedBy:NSLayoutRelationEqual
                                                                 toItem:nil
                                                              attribute:NSLayoutAttributeNotAnAttribute
                                                             multiplier:1
                                                               constant:maxHeight];
    [self addConstraint:self.EViewHeightConstraint];
    

    
    
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:20]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:-20]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];
    
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:-20]];
    
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.scrollView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:0]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.scrollView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.scrollView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.sendBtn
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:-20]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.scrollView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.whiteView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.whiteView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
//    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.whiteView
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:40]];
    
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.whiteView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.EView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.whiteView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.scrollView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];

    self.etitleLabel.frame = CGRectMake(20, 12, self.bounds.size.width -20 -50, 25);

    self.closeBtn.frame = CGRectMake(self.bounds.size.width - 30 -15, 10, 30, 30);

    
    self.askLabel.frame = CGRectMake(20, CGRectGetMaxY(self.etitleLabel.frame)+10, self.bounds.size.width -20 -20, 20);
    self.askCollectionView.frame = CGRectMake(20, CGRectGetMaxY(self.askLabel.frame)+10, self.bounds.size.width -20 -20, 20);
    self.satifyLabel.frame = CGRectMake(20, CGRectGetMaxY(self.askCollectionView.frame)+25, self.bounds.size.width -20 -20, 20);
    self.evaluationCollectionView.frame = CGRectMake(20, CGRectGetMaxY(self.satifyLabel.frame)+12, self.bounds.size.width -20 -20, 20);
    self.betterLabel.frame = CGRectMake(20, CGRectGetMaxY(self.evaluationCollectionView.frame)+20, self.bounds.size.width -20 -20, 20);
    self.betterCollectionView.frame = CGRectMake(20, CGRectGetMaxY(self.betterLabel.frame)+10, self.bounds.size.width -20 -20, 20);
    self.opinionAskLabel.frame = CGRectMake(20, CGRectGetMaxY(self.betterCollectionView.frame)+14, self.bounds.size.width -20 -20, 20);
    self.inputTextView.frame = CGRectMake(20, CGRectGetMaxY(self.opinionAskLabel.frame)+10, self.bounds.size.width -20 -20, 80);
    

}

- (CGFloat)calculateCollectionViewHeightForItemCount:(NSInteger)count {
    if (count == 0) return 0;
    
    NSInteger rows = (count + 1) / 2;
    return rows * kItemHeight + (rows - 1) * kItemSpacing;
}

- (void)updateCollectionViewHeights {
    CGFloat askHeight = [self calculateCollectionViewHeightForItemCount:self.optionItems.count];
    self.askHeightConstraint.constant = askHeight;
    
    CGRect askCollectionViewFrame = self.askCollectionView.frame;
    askCollectionViewFrame.size.height = askHeight; // 新的高度
    self.askCollectionView.frame = askCollectionViewFrame;
    
    CGFloat evaluationHeight = [self calculateCollectionViewHeightForItemCount:self.satisfyList.count];
    self.evaluationHeightConstraint.constant = evaluationHeight;
    
    CGRect evaluationCollectionViewFrame = self.evaluationCollectionView.frame;
    evaluationCollectionViewFrame.size.height = evaluationHeight; // 新的高度
    self.evaluationCollectionView.frame = evaluationCollectionViewFrame;
    
    self.betterHeightConstraint.constant = 0;
    
    [self updateTotalHeightWithView:self.evaluationCollectionView];
}

- (void)updateBetterCollectionViewHeight {
    if (self.betterItems.count > 0) {
        
        self.betterLabel.frame = CGRectMake(20, CGRectGetMaxY(self.evaluationCollectionView.frame)+20, self.bounds.size.width -20 -20, 20);
          self.betterCollectionView.frame = CGRectMake(20, CGRectGetMaxY(self.betterLabel.frame)+10, self.bounds.size.width -20 -20, 20);
        
        CGFloat betterHeight = [self calculateCollectionViewHeightForItemCount:self.betterItems.count];
        self.betterHeightConstraint.constant = betterHeight;
        CGRect betterCollectionViewFrame = self.betterCollectionView.frame;
        betterCollectionViewFrame.size.height = betterHeight; // 新的高度
        self.betterCollectionView.frame = betterCollectionViewFrame;
        
    } else {
        self.betterHeightConstraint.constant = 0;
    }
    if (self.betterCollectionView.hidden == NO) {
        [self updateTotalHeightWithView:self.betterCollectionView];
    }else {
        [self updateTotalHeightWithView:self.evaluationCollectionView];
    }
}

- (void)updateTotalHeightWithView:(UIView *)view {
    [self layoutIfNeeded];
    
    CGFloat totalContentHeight = CGRectGetMaxY(view.frame) + 40 +20 + 20;
    CGFloat totalContentHeight1 = CGRectGetMaxY(view.frame);
    NSLog(@"totalContentHeight=%f",totalContentHeight);
//    totalContentHeight = 200;
    self.scrollView.contentSize = CGSizeMake(self.frame.size.width, totalContentHeight1);
//    self.scrollView.contentSize = CGSizeMake(self.frame.size.width, 1600); // 设置足够大的内容高度
    
    CGFloat maxHeight = [UIScreen mainScreen].bounds.size.height * 1.0;
    NSLog(@"maxHeight=%f",maxHeight);
    if (totalContentHeight > maxHeight) {
        self.scrollView.scrollEnabled = YES;
        self.EViewHeightConstraint.constant = maxHeight;
    } else {
        self.scrollView.scrollEnabled = YES;
        self.EViewHeightConstraint.constant = totalContentHeight;
    }
    
    [UIView animateWithDuration:0.1 animations:^{
        [self layoutIfNeeded];
    }];
}

#pragma mark - 初始化UI组件
- (UIView *)bgView {
    if (_bgView == nil) {
        _bgView = [[UIView alloc] init];
        _bgView.translatesAutoresizingMaskIntoConstraints = NO;
        _bgView.backgroundColor = [UIColor blackColor];
        _bgView.alpha = 0.5;
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(close)];
        [_bgView addGestureRecognizer:tap];
    }
    return _bgView;
}

- (UIView *)EView {
    if (_EView == nil) {
        _EView = [[UIView alloc] init];
        _EView.translatesAutoresizingMaskIntoConstraints = NO;
        _EView.backgroundColor = [UIColor whiteColor];
        _EView.layer.masksToBounds = YES;
        _EView.layer.cornerRadius = 10.0;
        _EView.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    }
    return _EView;
}

- (UIScrollView *)scrollView {
    if (!_scrollView) {
        _scrollView = [[UIScrollView alloc] init];
        _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
//        _scrollView.backgroundColor = [UIColor yellowColor];
//        _scrollView.showsVerticalScrollIndicator = YES;
//        _scrollView.showsHorizontalScrollIndicator = NO;
//        _scrollView.alwaysBounceVertical = YES;
//        _scrollView.userInteractionEnabled = YES;
    }
    return _scrollView;
}

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
//        _contentView.translatesAutoresizingMaskIntoConstraints = NO;
        _contentView.userInteractionEnabled = YES;
        _contentView.backgroundColor = [UIColor whiteColor];
    }
    return _contentView;
}

- (UILabel *)etitleLabel {
    if (!_etitleLabel) {
        _etitleLabel = [[UILabel alloc] init];
//        _etitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _etitleLabel.textColor = [UIColor hexColor:@"#202020"];
        _etitleLabel.font = [UIFont boldSystemFontOfSize:18];
        _etitleLabel.numberOfLines = 1;
        _etitleLabel.textAlignment = NSTextAlignmentLeft;
        _etitleLabel.text = @"智能客服小塔";
    }
    return _etitleLabel;
}

//- (UIButton *)closeBtn {
//    if (!_closeBtn) {
//        _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//        _closeBtn.translatesAutoresizingMaskIntoConstraints = NO;
//        [_closeBtn setTitle:@"×" forState:UIControlStateNormal];
//        [_closeBtn setTitleColor:[UIColor darkGrayColor] forState:UIControlStateNormal];
//        _closeBtn.titleLabel.font = [UIFont systemFontOfSize:24];
//        [_closeBtn addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];
//    }
//    return _closeBtn;
//}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//        _closeBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [_closeBtn setBackgroundImage:JXChatImage(@"quxiao") forState:UIControlStateNormal];
//        [_closeBtn setBackgroundImage:JXChatImage(@"cancel_selected") forState:UIControlStateHighlighted];
        _closeBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 0);
        [_closeBtn addTarget:self
                          action:@selector(close)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

- (UILabel *)askLabel {
    if (!_askLabel) {
        _askLabel = [[UILabel alloc] init];
//        _askLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _askLabel.textColor = [UIColor hexColor:@"#7C7C7C"];
        _askLabel.font = [UIFont systemFontOfSize:15];
        _askLabel.numberOfLines = 0;
        _askLabel.textAlignment = NSTextAlignmentLeft;
        _askLabel.text = @"本次服务是否解决了您的问题？";
    }
    return _askLabel;
}

//- (UICollectionView *)askCollectionView {
//    if (!_askCollectionView) {
//        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
//        CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
//        CGFloat itemWidth = (screenWidth - 60) / 2;
//        layout.itemSize = CGSizeMake(itemWidth, kItemHeight);
//        layout.minimumInteritemSpacing = kItemSpacing;
//        layout.minimumLineSpacing = kItemSpacing;
//        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
//
//        _askCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
//        _askCollectionView.delegate = self;
//        _askCollectionView.dataSource = self;
//        _askCollectionView.backgroundColor = [UIColor clearColor];
//        _askCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
//        _askCollectionView.scrollEnabled = NO;
//
//        [_askCollectionView registerClass:[JXEVCollectionViewCell class] forCellWithReuseIdentifier:@"AskCell"];
//    }
//    return _askCollectionView;
//}

- (UICollectionView *)askCollectionView {
    if (!_askCollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        CGFloat width = (window.bounds.size.width - (20+20+10) ) / 2;
        layout.itemSize = CGSizeMake(width, kItemHeight2);
        layout.minimumInteritemSpacing = 10;
        layout.minimumLineSpacing = 10;
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
//        layout.sectionInset = UIEdgeInsetsMake(10, kEndageSpaceX2, 10, kEndageSpaceX2);
        layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);
        _askCollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 10, self.jx_width, self.jx_height-10)
                                          collectionViewLayout:layout];
        _askCollectionView.delegate = self;
        _askCollectionView.dataSource = self;
        _askCollectionView.userInteractionEnabled = YES;
        _askCollectionView.backgroundColor = [UIColor clearColor];
        _askCollectionView.allowsSelection = YES;
        _askCollectionView.pagingEnabled = NO;
        _askCollectionView.showsHorizontalScrollIndicator = NO;
        _askCollectionView.showsVerticalScrollIndicator = NO;
//        _askCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
//        _askCollectionView.allowsMultipleSelection = NO;

        [_askCollectionView registerClass:[JXEVCollectionViewCell class]
                forCellWithReuseIdentifier:[[JXEVCollectionViewCell class] description]];
    }
    return _askCollectionView;
}

- (UILabel *)satifyLabel {
    if (!_satifyLabel) {
        _satifyLabel = [[UILabel alloc] init];
//        _satifyLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _satifyLabel.textColor = [UIColor hexColor:@"#7C7C7C"];
        _satifyLabel.font = [UIFont systemFontOfSize:15];
        _satifyLabel.numberOfLines = 0;
        _satifyLabel.textAlignment = NSTextAlignmentLeft;
        _satifyLabel.text = @"您对本次服务还满意吗？";
    }
    return _satifyLabel;
}

//- (UICollectionView *)evaluationCollectionView {
//    if (!_evaluationCollectionView) {
//        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
//        CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
//        CGFloat itemWidth = (screenWidth - 60) / 2;
//        layout.itemSize = CGSizeMake(itemWidth, kItemHeight);
//        layout.minimumInteritemSpacing = kItemSpacing;
//        layout.minimumLineSpacing = kItemSpacing;
//        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
//
//        _evaluationCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
//        _evaluationCollectionView.delegate = self;
//        _evaluationCollectionView.dataSource = self;
//        _evaluationCollectionView.backgroundColor = [UIColor clearColor];
//        _evaluationCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
//        _evaluationCollectionView.scrollEnabled = NO;
//
//        [_evaluationCollectionView registerClass:[JXEVCollectionViewCell class] forCellWithReuseIdentifier:@"EvaluationCell"];
//    }
//    return _evaluationCollectionView;
//}

- (UICollectionView *)evaluationCollectionView {
    if (!_evaluationCollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        CGFloat width = (window.bounds.size.width - (20+20+10) ) / 2;
        layout.itemSize = CGSizeMake(width, kItemHeight2);
//        layout.minimumInteritemSpacing = 10+2;
//        layout.minimumLineSpacing = 15-3;
        
        layout.minimumInteritemSpacing = 10;
        layout.minimumLineSpacing = 10;
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
//        layout.sectionInset = UIEdgeInsetsMake(10, kEndageSpaceX2, 10, kEndageSpaceX2);
        layout.sectionInset = UIEdgeInsetsMake(0, kEndageSpaceX2, 0, kEndageSpaceX2);
        layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);

        _evaluationCollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 10, self.jx_width, self.jx_height-10)
                                          collectionViewLayout:layout];
        _evaluationCollectionView.delegate = self;
        _evaluationCollectionView.dataSource = self;
        _evaluationCollectionView.userInteractionEnabled = YES;
        _evaluationCollectionView.allowsSelection = YES;
        _evaluationCollectionView.pagingEnabled = NO;
        _evaluationCollectionView.showsHorizontalScrollIndicator = NO;
        _evaluationCollectionView.showsVerticalScrollIndicator = NO;
//        _evaluationCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
//        _evaluationCollectionView.allowsMultipleSelection = NO;
        _evaluationCollectionView.backgroundColor = [UIColor whiteColor];


        [_evaluationCollectionView registerClass:[JXEVCollectionViewCell class]
                forCellWithReuseIdentifier:[[JXEVCollectionViewCell class] description]];
    }
    return _evaluationCollectionView;
}


- (UILabel *)betterLabel {
    if (!_betterLabel) {
        _betterLabel = [[UILabel alloc] init];
//        _betterLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _betterLabel.textColor = [UIColor hexColor:@"#7C7C7C"];
        _betterLabel.font = [UIFont systemFontOfSize:15];
        _betterLabel.numberOfLines = 0;
        _betterLabel.textAlignment = NSTextAlignmentLeft;
        _betterLabel.text = @"您觉得我在哪些方面可以做的更好呢？";
    }
    return _betterLabel;
}

//- (UICollectionView *)betterCollectionView {
//    if (!_betterCollectionView) {
//        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
//        CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
//        CGFloat itemWidth = (screenWidth - 60) / 2;
//        layout.itemSize = CGSizeMake(itemWidth, kItemHeight);
//        layout.minimumInteritemSpacing = kItemSpacing;
//        layout.minimumLineSpacing = kItemSpacing;
//        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
//
//        _betterCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
//        _betterCollectionView.delegate = self;
//        _betterCollectionView.dataSource = self;
//        _betterCollectionView.backgroundColor = [UIColor clearColor];
//        _betterCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
//        _betterCollectionView.scrollEnabled = NO;
//        _betterCollectionView.allowsMultipleSelection = YES;
//
//        [_betterCollectionView registerClass:[JXEVCollectionViewCell class] forCellWithReuseIdentifier:@"BetterCell"];
//    }
//    return _betterCollectionView;
//}

- (UICollectionView *)betterCollectionView {
    if (!_betterCollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        CGFloat width = (window.bounds.size.width - (20+20+10) ) / 2;
        layout.itemSize = CGSizeMake(width, kItemHeight2);
        layout.minimumInteritemSpacing = 10;
        layout.minimumLineSpacing = 10;
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
//        layout.sectionInset = UIEdgeInsetsMake(10, kEndageSpaceX2, 10, kEndageSpaceX2);
        layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);
        _betterCollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 10, self.jx_width, self.jx_height-10)
                                          collectionViewLayout:layout];
        _betterCollectionView.delegate = self;
        _betterCollectionView.dataSource = self;
        _betterCollectionView.userInteractionEnabled = YES;
        _betterCollectionView.backgroundColor = [UIColor clearColor];
        _betterCollectionView.allowsSelection = YES;
        _betterCollectionView.pagingEnabled = NO;
        _betterCollectionView.showsHorizontalScrollIndicator = NO;
        _betterCollectionView.showsVerticalScrollIndicator = NO;
//        _betterCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
        _betterCollectionView.allowsMultipleSelection = YES;

        [_betterCollectionView registerClass:[JXEVCollectionViewCell class]
                forCellWithReuseIdentifier:[[JXEVCollectionViewCell class] description]];
    }
    return _betterCollectionView;
}

- (UILabel *)opinionAskLabel {
    if (!_opinionAskLabel) {
        _opinionAskLabel = [[UILabel alloc] init];
//        _opinionAskLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _opinionAskLabel.textColor = [UIColor hexColor:@"#7C7C7C"];
        _opinionAskLabel.font = [UIFont systemFontOfSize:15];
        _opinionAskLabel.numberOfLines = 1;
        _opinionAskLabel.textAlignment = NSTextAlignmentLeft;
        _opinionAskLabel.text = @"意见反馈";
    }
    return _opinionAskLabel;
}

- (JXMessageTextView *)inputTextView {
    if (!_inputTextView) {
        _inputTextView = [[JXMessageTextView alloc] init];
        _inputTextView.scrollEnabled = YES;
        _inputTextView.returnKeyType = UIReturnKeyDone;
        _inputTextView.enablesReturnKeyAutomatically = YES;
        _inputTextView.font = [UIFont systemFontOfSize:15];
//        _inputTextView.placeHolder = @" 意见反馈，最大长度150字";
        _inputTextView.delegate = self;
        _inputTextView.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
        _inputTextView.layer.cornerRadius = 6.0f;
        _inputTextView.tintColor = [UIColor hexColor:@"#7C7C7C"];
//        _inputTextView.translatesAutoresizingMaskIntoConstraints = NO;
        _inputTextView.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
        // 如果上面的方法不行，尝试使用attributedText设置默认文本
               [self setupInputTextViewPlaceholder];
    }
    return _inputTextView;
}

// 设置输入框的占位符样式
- (void)setupInputTextViewPlaceholder {
    if (_inputTextView.text.length == 0) {
        NSAttributedString *attributedPlaceholder = [[NSAttributedString alloc]
            initWithString:@"意见反馈，最大长度150字"
                attributes:@{
                    NSFontAttributeName: [UIFont systemFontOfSize:15],
                    NSForegroundColorAttributeName: [UIColor hexColor:@"#7C7C7C"]
                }];
        
        // 如果JXMessageTextView支持attributedPlaceholder
        if ([_inputTextView respondsToSelector:@selector(setAttributedPlaceholder:)]) {
            [_inputTextView performSelector:@selector(setAttributedPlaceholder:)
                                 withObject:attributedPlaceholder];
        }
    }
}

- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _sendBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _sendBtn.layer.masksToBounds = YES;
        _sendBtn.layer.cornerRadius = 20;
        _sendBtn.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
        _sendBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
        _sendBtn.layer.borderWidth = 1.5;
        _sendBtn.layer.borderColor = [UIColor hexColor:@"#202020"].CGColor;
        [_sendBtn setTitle:@"提交评价" forState:UIControlStateNormal];
        [_sendBtn setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
        [_sendBtn addTarget:self action:@selector(send) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sendBtn;
}

- (UIView *)whiteView {
    if (_whiteView == nil) {
        _whiteView = [[UIView alloc] init];
        _whiteView.backgroundColor = [UIColor whiteColor];
        _whiteView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _whiteView;
}
- (NSMutableArray *)reasons {
    if (!_reasons) {
        _reasons = [NSMutableArray array];
    }
    return _reasons;
}

- (NSMutableArray *)evaluationCollectionViewCells {
    if (!_evaluationCollectionViewCells) {
        _evaluationCollectionViewCells = [NSMutableArray array];
    }
    return _evaluationCollectionViewCells;
}

- (NSMutableArray *)askCollectionViewCells {
    if (!_askCollectionViewCells) {
        _askCollectionViewCells = [NSMutableArray array];
    }
    return _askCollectionViewCells;
}

- (NSMutableArray *)betterCollectionViewCells {
    if (!_betterCollectionViewCells) {
        _betterCollectionViewCells = [NSMutableArray array];
    }
    return _betterCollectionViewCells;
}

#pragma mark - 显示方法
- (void)showInView:(UIView *)view {
    self.frame = view.bounds;
    [view addSubview:self];
    
    self.EView.transform = CGAffineTransformMakeTranslation(0, self.EView.bounds.size.height);
    
    [UIView animateWithDuration:0.3 animations:^{
        self.EView.transform = CGAffineTransformIdentity;
    }];
}

#pragma mark - 事件处理
- (void)close {
    [UIView animateWithDuration:0.3 animations:^{
        self.EView.transform = CGAffineTransformMakeTranslation(0, self.EView.bounds.size.height);
        self.alpha = 0;
        [self endEditing:YES];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

- (void)send {
    if (!self.hassolve) {
        [sJXHUD showMessage:@"请选择是否解决" duration:1 inView:self];
        return;
    }
    
    if (!self.comment) {
        [sJXHUD showMessage:@"请选择评价项" duration:1 inView:self];
        return;
    }
    
    if (!self.reasons.count && self.markNeed) {
        [sJXHUD showMessage:@"请选择标签项" duration:1 inView:self];
        return;
    }
    
    int solve = self.solve;
    int comment = self.comment;
    NSString *commentDetail = self.inputTextView.text ?: @"";
    NSString *reason = [self.reasons componentsJoinedByString:@","];
    
    if (self.delegate && [self.delegate respondsToSelector:@selector(didRobotfinishedCommandWithSolve:comment:commentDetail:reason:)]) {
        [self.delegate didRobotfinishedCommandWithSolve:solve comment:comment commentDetail:commentDetail reason:reason];
    }
    
    [self close];
}

#pragma mark - UICollectionViewDelegate & DataSource
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (collectionView == _askCollectionView) {
        return self.optionItems.count;
    } else if (collectionView == _evaluationCollectionView) {
        return self.satisfyList.count;
    } else {
        return self.betterItems.count;
    }
}

//- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
//    NSString *identifier = @"";
//    if (collectionView == _askCollectionView) {
//        identifier = @"AskCell";
//    } else if (collectionView == _evaluationCollectionView) {
//        identifier = @"EvaluationCell";
//    } else {
//        identifier = @"BetterCell";
//    }
//
//    JXEVCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:identifier forIndexPath:indexPath];
//
//    NSString *text = @"";
//    if (collectionView == _askCollectionView) {
//        if (indexPath.row < self.optionItems.count) {
//            text = self.optionItems[indexPath.row];
//        }
//    } else if (collectionView == _evaluationCollectionView) {
//        if (indexPath.row < self.satisfyList.count) {
//            NSDictionary *item = self.satisfyList[indexPath.row];
//            text = item[@"starLabel"] ?: @"";
//        }
//    } else {
//        if (indexPath.row < self.betterItems.count) {
//            NSDictionary *mark = self.betterItems[indexPath.row];
//            text = mark[@"mark"] ?: @"";
//            cell.button.selected = NO;
//        }
//    }
//
//    [cell.button setTitle:text forState:UIControlStateNormal];
//    [cell.button setTitle:text forState:UIControlStateSelected];
//
//    return cell;
//}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView
                  cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    if (collectionView == _evaluationCollectionView) {
        JXEVCollectionViewCell *cell = (JXEVCollectionViewCell *)[collectionView
                                                                  dequeueReusableCellWithReuseIdentifier:[[JXEVCollectionViewCell class] description]
                                                                  forIndexPath:indexPath];
        if ([self.satisfyList count] > indexPath.row) {
            NSDictionary *mcsEvaluationItem = self.satisfyList[indexPath.row];
            NSString *text = mcsEvaluationItem[@"starRemark"];
            [cell.button setTitle:text forState:UIControlStateNormal];
        }
        [self.evaluationCollectionViewCells addObject:cell];
        return cell;
        
    } else if (collectionView == _askCollectionView){
        JXEVCollectionViewCell *cell = (JXEVCollectionViewCell *)[collectionView
                                                                  dequeueReusableCellWithReuseIdentifier:[[JXEVCollectionViewCell class] description]
                                                                  forIndexPath:indexPath];
        if ([self.optionItems count] > indexPath.row) {
//            JXMcsEvaluationTagEntityItem *mcsEvaluationTagEntityItem = self.optionItems[indexPath.row];
//            NSString *text = mcsEvaluationTagEntityItem.desc;
            
            NSString *text = self.optionItems[indexPath.row];
            [cell.button setTitle:text forState:UIControlStateNormal];
        }
        [self.askCollectionViewCells addObject:cell];
        return cell;
    } else {
        JXEVCollectionViewCell *cell = (JXEVCollectionViewCell *)[collectionView
                                                                  dequeueReusableCellWithReuseIdentifier:[[JXEVCollectionViewCell class] description]
                                                                  forIndexPath:indexPath];
        if ([self.betterItems count] > indexPath.row) {
//            JXMcsEvaluationTagEntityItem *mcsEvaluationTagEntityItem = self.betterItems[indexPath.row];
//            NSString *text = mcsEvaluationTagEntityItem.desc;
            
           NSDictionary *mark = self.betterItems[indexPath.row];
            NSString *text = mark[@"mark"];
            [cell.button setTitle:text forState:UIControlStateNormal];
            cell.button.selected = NO;
        }
        [self.betterCollectionViewCells addObject:cell];
        return cell;
    }
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    JXEVCollectionViewCell *cell = (JXEVCollectionViewCell *)[collectionView cellForItemAtIndexPath:indexPath];
    if (cell) {
        cell.button.selected = YES;
    }
    
    if (collectionView == _askCollectionView) {
        self.satifyLabel.hidden = NO;
        self.evaluationCollectionView.hidden = NO;
        self.solve = (indexPath.row == 0) ? 1 : 0;
        self.hassolve = YES;
        
//        [self updateTotalHeightWithView:self.evaluationCollectionView];
        
    } else if (collectionView == _evaluationCollectionView) {
        if (_keyboradShow) {
            _keyboradShow = NO;
//            self.EView.transform = CGAffineTransformIdentity; // 恢复到原始变换
//            _scrollView.contentInset = UIEdgeInsetsZero;
//            _scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
//            [self endEditing:YES];
            [self reset];
        }
        
        NSDictionary *starDetail = self.satisfyList[indexPath.row];
        self.betterItems = starDetail[@"marks"];
        self.comment = [starDetail[@"star"] intValue];
        self.markNeed = [starDetail[@"markNeed"] boolValue];
        
        if (self.betterItems.count > 0) {
            self.betterLabel.hidden = NO;
            NSString *starLabel;
            starLabel = starDetail[@"starLabel"];
            if (starLabel.length == 0) {
                starLabel = @"您觉得我在哪些方面可以做的更好呢？";
            }
            self.betterLabel.text = starLabel;
            self.betterCollectionView.hidden = NO;
            [self.betterCollectionView reloadData];
            [self updateBetterCollectionViewHeight];
            self.opinionAskLabel.hidden = YES;
            self.inputTextView.hidden = YES;
            self.inputTextView.text = nil;
        } else {
            self.betterLabel.hidden = YES;
            self.betterCollectionView.hidden = YES;
            self.opinionAskLabel.hidden = YES;
            self.inputTextView.hidden = YES;
            self.inputTextView.text = nil;
        }
        
        [self.reasons removeAllObjects];
        if (self.betterCollectionView.hidden == NO) {
            [self updateTotalHeightWithView:self.betterCollectionView];
        } else {
            [self updateTotalHeightWithView:self.evaluationCollectionView];
        }
      
        
    } else {
        NSDictionary *mark = self.betterItems[indexPath.row];
        NSString *text = mark[@"mark"];
        if (![self.reasons containsObject:text]) {
            [self.reasons addObject:text];
        }
        
        BOOL isShowinputTextView = [mark[@"other"] boolValue];
        if (isShowinputTextView) {
            self.opinionAskLabel.hidden = NO;
            self.inputTextView.hidden = NO;
            
            self.opinionAskLabel.frame = CGRectMake(20, CGRectGetMaxY(self.betterCollectionView.frame)+14, self.bounds.size.width -20 -20, 20);
              self.inputTextView.frame = CGRectMake(20, CGRectGetMaxY(self.opinionAskLabel.frame)+10, self.bounds.size.width -20 -20, 80);
            
            [self updateTotalHeightWithView:self.inputTextView];
            if (_keyboradShow) {
                _keyboradShow = NO;
//                self.EView.transform = CGAffineTransformIdentity; // 恢复到原始变换
//                _scrollView.contentInset = UIEdgeInsetsZero;
//                _scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
//                [self endEditing:YES];
                [self reset];
            } else {
                self.inputTextView.text = nil;
                [self endEditing:YES];
            }
        }
    }
}
- (void)collectionView:(UICollectionView *)collectionView didDeselectItemAtIndexPath:(NSIndexPath *)indexPath {
    JXEVCollectionViewCell *cell = (JXEVCollectionViewCell *)[collectionView cellForItemAtIndexPath:indexPath];
    if (cell) {
        cell.button.selected = NO;
    }
    
    if (collectionView == _betterCollectionView) {
        NSDictionary *mark = self.betterItems[indexPath.row];
        NSString *text = mark[@"mark"];
        [self.reasons removeObject:text];
        
        [self checkInputTextViewVisibility];
    }
}

- (void)checkInputTextViewVisibility {
    BOOL shouldShowInput = NO;
    for (NSDictionary *mark in self.betterItems) {
        if ([mark[@"other"] boolValue] && [self.reasons containsObject:mark[@"mark"]]) {
            shouldShowInput = YES;
            break;
        }
    }
    
    if (self.opinionAskLabel.hidden != !shouldShowInput) {
        self.opinionAskLabel.hidden = !shouldShowInput;
        self.inputTextView.hidden = !shouldShowInput;
        if (self.inputTextView.hidden == NO) {
            [self updateTotalHeightWithView:self.inputTextView];
        } else {
            if (_keyboradShow) {
                _keyboradShow = NO;
//                self.EView.transform = CGAffineTransformIdentity; // 恢复到原始变换
//                _scrollView.contentInset = UIEdgeInsetsZero;
//                _scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
//                [self endEditing:YES];
                [self reset];
            }
            self.inputTextView.text = nil;
            [self updateTotalHeightWithView:self.betterCollectionView];
        }
        
    }
}

#pragma mark - UITextViewDelegate

- (BOOL)textViewShouldBeginEditing:(UITextView *)textView {
  
    return YES;
}

- (void)textViewDidBeginEditing:(UITextView *)textView {
    [textView becomeFirstResponder];

}

- (void)textViewDidEndEditing:(UITextView *)textView {
    [textView resignFirstResponder];
}

- (BOOL)textView:(UITextView *)textView
shouldChangeTextInRange:(NSRange)range
 replacementText:(NSString *)text {
//    NSString *newText = [textView.text stringByReplacingCharactersInRange:range withString:text];
//        NSUInteger newLength = newText.length;
//        if (newLength > 150) {
//            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//            [sJXHUD showMessage:@"请输入150字以内的评价内容" duration:1 inView:window];
//            return NO;
//        }
    if ([text isEqualToString:@"\n"]) {
        [textView resignFirstResponder];
        return NO;
    }
    return YES;
}

- (void)textViewDidChange:(UITextView *)textView {
//    if (self.inputTextView.text.length > 150) {
//        [sJXHUD showMessage:@"请输入150字以内的评价内容" duration:1 inView:self];
//        return;
//    }
    
    if (textView.text.length > 150) {
            dispatch_async(dispatch_get_main_queue(), ^{
                UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
                [sJXHUD showMessage:@"请输入150字以内的评价内容" duration:1 inView:window];
            });

            // 删除超出部分的文本
            textView.text = [textView.text substringToIndex:150];
        }
    JXALogMsg(@"%@",textView.text);
}

#pragma mark - 键盘通知处理
//- (void)keyboardWillShow:(NSNotification *)notification {
//    NSDictionary *userInfo = notification.userInfo;
//    CGRect keyboardRect = [[userInfo objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
//    CGFloat keyboardHeight = keyboardRect.size.height;
//    self.EView.transform = CGAffineTransformMakeTranslation(0, -keyboardHeight);
//
//    // 调整滚动视图的内边距，使输入框不被键盘遮挡
//    UIEdgeInsets contentInsets = UIEdgeInsetsMake(150, 0, 0, 0);//这个150待确定如何得出
//
//    _scrollView.contentInset = contentInsets;
//    _scrollView.scrollIndicatorInsets = contentInsets;
//
////    self.EView.transform = CGAffineTransformMakeTranslation(0, -keyboardHeight);
//}
//
//- (void)keyboardWillHide:(NSNotification *)notification {
//    self.EView.transform = CGAffineTransformIdentity; // 恢复到原始变换
//    _scrollView.contentInset = UIEdgeInsetsZero;
//    _scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
//}

#pragma mark - 键盘通知处理
- (void)robotkeyboardWillShow:(NSNotification *)notification {
//    if (_keyboradShow) {
//        return;
//    }
    _keyboradShow = YES;
    NSDictionary *userInfo = notification.userInfo;
    CGRect keyboardRect = [[userInfo objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    NSTimeInterval animationDuration = [[userInfo objectForKey:UIKeyboardAnimationDurationUserInfoKey] doubleValue];
//    CGFloat keyboardHeight  = keyboardRect.size.height;
    JXALogMsg(@"keyboardHeight0=%f", keyboardRect.size.height);
    CGRect keyboardRectConverted = [self convertRect:keyboardRect fromView:nil];
    // 计算实际可见的键盘高度
        CGFloat keyboardHeight = CGRectGetHeight(self.bounds) - CGRectGetMinY(keyboardRectConverted);
        
        JXALogMsg(@"keyboardHeight=%f", keyboardHeight);
        
        // 确保高度不为负
        keyboardHeight = MAX(0, keyboardHeight);
    
    if (keyboardHeight < 200) {
        //键盘的高度小于200，就不是正常的键盘弹窗直接忽略,灵动岛手机键盘弹出偶现会点一次键盘，给到2次调用，一次给的keyboardHeight时75，一次时366
        return;
    }
   
    
    JXALogMsg(@"keyboardHeight22=%f",keyboardHeight);
   
    // 获取状态栏高度
    CGFloat statusBarHeight = [self getStatusBarHeight];
    JXALogMsg(@"statusBarHeight=%f",statusBarHeight);
    // 计算需要上移的距离（键盘高度，但要确保不遮住状态栏）
    // 当前EView是从底部开始的，所以上移距离就是键盘高度
    CGFloat moveUpDistance = keyboardHeight;
    
    // 计算EView上移后的顶部位置
    CGFloat eViewCurrentTop = self.EView.frame.origin.y;
    CGFloat eViewNewTop = eViewCurrentTop - moveUpDistance;
    JXALogMsg(@"eViewNewTop=%f",eViewNewTop);
    
    // 确保上移后不会遮住状态栏
    if (eViewNewTop < statusBarHeight) {
        // 如果会遮住状态栏，调整上移距离
        moveUpDistance = eViewCurrentTop - statusBarHeight;
        //解决灵动岛问题
        if (moveUpDistance < 0) {
            moveUpDistance = 44;
        }
        JXALogMsg(@"eViewCurrentTop=%f",eViewCurrentTop);
        JXALogMsg(@"moveUpDistance1=%f",moveUpDistance);
    }
    
    
    [UIView animateWithDuration:animationDuration animations:^{
        //兼容不同键盘切换高度没关掉键盘
//                if (moveUpDistance < 0) {
//                    [self reset];
//                    
//                    return;
//                }
//        UIEdgeInsets contentInsets = UIEdgeInsetsMake(height, 0, 0, 0);//这个150待确定如何得出
        
        
        
        if (moveUpDistance != 0) {
            // 页面上移，但确保不遮住状态栏
            self.EView.transform = CGAffineTransformMakeTranslation(0, -moveUpDistance);
        }
        
        JXALogMsg(@"moveUpDistance=%f",-moveUpDistance);
        
//        CGFloat height;
//        switch (self.betterItems.count) {
//            case 1:
//                height = 110;
//                break;
//            case 2:
//                height = 110;
//                break;
//            case 3:
//                height = 150;//ok
//                break;
//            case 4:
//                height = 150;//ok
//                break;
//            case 5:
//                height = 200;
//                break;
//            case 6:
//                height = 200;
//                break;
//            case 7:
//                height = 250;
//                break;
//            case 8:
//                height = 250;
//                break;
//                
//            default:
//                height = 130;
//                break;
//        }
        CGFloat transformheight = keyboardHeight - moveUpDistance;
        if (moveUpDistance == 0) {
            //键盘弹出时切换输入法
            transformheight =keyboardHeight - self.lastKeybordHeight;
            transformheight = transformheight + self.lastTransformheight;
        }
        JXALogMsg(@"keyboardHeight23=%f",keyboardHeight);
        JXALogMsg(@"lastKeybordHeight=%lf",self.lastKeybordHeight);
        JXALogMsg(@"transformheight=%lf",transformheight);
        JXALogMsg(@"@sendBtny0=%lf",self.sendBtn.frame.origin.y);
        self.sendBtn.transform = CGAffineTransformMakeTranslation(0, -transformheight);
        self.whiteView.transform = CGAffineTransformMakeTranslation(0, -transformheight);
        JXALogMsg(@"@sendBtny=%lf",self.sendBtn.frame.origin.y);
        
            // 调整滚动视图的内边距，使输入框不被键盘遮挡
            UIEdgeInsets contentInsets = UIEdgeInsetsMake(0, 0, transformheight, 0);//这个150待确定如何得出
        
            self.scrollView.contentInset = contentInsets;
            self.scrollView.scrollIndicatorInsets = contentInsets;
        [self.scrollView scrollRectToVisible:self.inputTextView.frame animated:YES];
        
//        // 同时调整滚动视图的内容偏移，确保输入框可见
//        if ([self.inputTextView isFirstResponder]) {
//            // 计算输入框在scrollView中的位置
//            CGRect inputFrame = [self.inputTextView convertRect:self.inputTextView.bounds toView:self.scrollView];
//            CGFloat inputBottom = CGRectGetMaxY(inputFrame);
//
//            // 设置适当的内容偏移
//            CGFloat visibleHeight = self.scrollView.bounds.size.height - keyboardHeight;
//            if (inputBottom > visibleHeight) {
//                CGPoint contentOffset = self.scrollView.contentOffset;
//                contentOffset.y = inputBottom - visibleHeight + 10; // 加10pt的间距
//                self.scrollView.contentOffset = contentOffset;
//            }
//        }
        
        self.lastKeybordHeight = keyboardHeight;
        self.lastTransformheight = transformheight;
    }];
}

- (void)robotkeyboardWillHide:(NSNotification *)notification {
    self.lastKeybordHeight = 0;
    self.lastTransformheight = 0;
    _keyboradShow = NO;
    NSDictionary *userInfo = notification.userInfo;
    NSTimeInterval animationDuration = [[userInfo objectForKey:UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    
    [UIView animateWithDuration:animationDuration animations:^{
        // 恢复到原始位置
        self.EView.transform = CGAffineTransformIdentity;
        self.sendBtn.transform = CGAffineTransformIdentity;
        self.whiteView.transform = CGAffineTransformIdentity;
        
        // 可选：重置滚动视图的偏移
//         self.scrollView.contentOffset = CGPointZero;
            self.scrollView.contentInset = UIEdgeInsetsZero;
            self.scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
    }];
}

- (void)reset {
    [self endEditing:YES];
    [UIView animateWithDuration:0.01 animations:^{
        // 恢复到原始位置
        self.EView.transform = CGAffineTransformIdentity;
        self.sendBtn.transform = CGAffineTransformIdentity;
        self.whiteView.transform = CGAffineTransformIdentity;
        
        // 可选：重置滚动视图的偏移
//         self.scrollView.contentOffset = CGPointZero;
            self.scrollView.contentInset = UIEdgeInsetsZero;
            self.scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
    }];
}
// 获取状态栏高度
//- (CGFloat)getStatusBarHeight {
//    CGFloat statusBarHeight = 0;
//    if (@available(iOS 13.0, *)) {
//        UIStatusBarManager *statusBarManager = [UIApplication sharedApplication].windows.firstObject.windowScene.statusBarManager;
//        statusBarHeight = statusBarManager.statusBarFrame.size.height;
//    } else {
//        statusBarHeight = [UIApplication sharedApplication].statusBarFrame.size.height;
//    }
//    return statusBarHeight;
//}


- (CGFloat)getStatusBarHeight {
    CGFloat statusBarHeight = 0;
    
    if (@available(iOS 13.0, *)) {
        // 安全获取活跃的windowScene
        UIWindowScene *windowScene = nil;
        NSSet<UIScene *> *connectedScenes = [UIApplication sharedApplication].connectedScenes;
        
        for (UIScene *scene in connectedScenes) {
            if (scene.activationState == UISceneActivationStateForegroundActive &&
                [scene isKindOfClass:[UIWindowScene class]]) {
                windowScene = (UIWindowScene *)scene;
                break;
            }
        }
        
        if (windowScene) {
            statusBarHeight = windowScene.statusBarManager.statusBarFrame.size.height;
        }
    } else {
        statusBarHeight = [UIApplication sharedApplication].statusBarFrame.size.height;
    }
    
    // 如果通过statusBarManager获取失败，使用safeAreaInsets作为备用方案
    if (statusBarHeight <= 0) {
        statusBarHeight = [self getStatusBarHeightFromSafeArea];
    }
    
    // 最终保障：如果还是获取失败，使用设备类型判断返回默认值
    if (statusBarHeight <= 0) {
        statusBarHeight = 44;
    }
    
    return statusBarHeight;
}

- (CGFloat)getStatusBarHeightFromSafeArea {
    if (@available(iOS 11.0, *)) {
        UIWindow *keyWindow = [self getKeyWindow];
        if (keyWindow) {
            return keyWindow.safeAreaInsets.top;
        }
    }
    return 0;
}

- (UIWindow *)getKeyWindow {
    UIWindow *keyWindow = nil;
    
    if (@available(iOS 13.0, *)) {
        // 方式1：从delegate获取
        if ([UIApplication sharedApplication].delegate &&
            [[UIApplication sharedApplication].delegate respondsToSelector:@selector(window)]) {
            keyWindow = [[UIApplication sharedApplication].delegate window];
        }
        
        // 方式2：从活跃的windowScene获取
        if (!keyWindow) {
            NSSet<UIScene *> *connectedScenes = [UIApplication sharedApplication].connectedScenes;
            for (UIScene *scene in connectedScenes) {
                if (scene.activationState == UISceneActivationStateForegroundActive &&
                    [scene isKindOfClass:[UIWindowScene class]]) {
                    UIWindowScene *windowScene = (UIWindowScene *)scene;
                    for (UIWindow *window in windowScene.windows) {
                        if (window.isKeyWindow) {
                            keyWindow = window;
                            break;
                        }
                    }
                    if (keyWindow) break;
                }
            }
        }
        
        // 方式3：获取第一个window
        if (!keyWindow) {
            keyWindow = [UIApplication sharedApplication].windows.firstObject;
        }
    } else {
        // iOS 12及以下
        keyWindow = [UIApplication sharedApplication].keyWindow;
    }
    
    return keyWindow;
}

//- (CGFloat)getDefaultStatusBarHeightByDeviceType {
//    // 根据屏幕尺寸判断设备类型
//    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
//    
//    switch ((int)screenHeight) {
//        case 480:   // iPhone 4/4s
//        case 568:   // iPhone 5/5s/SE (1st)
//        case 667:   // iPhone 6/6s/7/8/SE (2nd/3rd)
//        case 736:   // iPhone 6+/6s+/7+/8+
//            return 20.0; // 传统非全面屏
//            
//        case 812:   // iPhone X/XS/11 Pro/12 mini/13 mini
//        case 844:   // iPhone 12/12 Pro/13/13 Pro/14
//        case 852:   // iPhone 14 Pro
//        case 896:   // iPhone XR/XS Max/11/11 Pro Max
//        case 926:   // iPhone 12 Pro Max/13 Pro Max/14 Plus
//        case 932:   // iPhone 14 Pro Max
//        case 852:   // iPhone 15/15 Pro
//        case 898:   // iPhone 15 Plus
//        case 932:   // iPhone 15 Pro Max
//            // 刘海屏/灵动岛设备
//            if (@available(iOS 11.0, *)) {
//                // 对于全面屏设备，优先使用safeAreaInsets
//                UIWindow *keyWindow = [self getKeyWindow];
//                if (keyWindow && keyWindow.safeAreaInsets.top > 0) {
//                    return keyWindow.safeAreaInsets.top;
//                }
//            }
//            // 备用值
//            return 47.0; // 大多数刘海屏/灵动岛设备的状态栏高度
//            
//        default:
//            // 未知设备，使用安全区域或默认值
//            if (@available(iOS 11.0, *)) {
//                UIWindow *keyWindow = [self getKeyWindow];
//                if (keyWindow) {
//                    return keyWindow.safeAreaInsets.top > 0 ? keyWindow.safeAreaInsets.top : 20.0;
//                }
//            }
//            return 20.0; // 默认传统状态栏高度
//    }
//}

// 判断是否为全面屏设备的便捷方法
- (BOOL)isFullScreenDevice {
    if (@available(iOS 11.0, *)) {
        UIWindow *keyWindow = [self getKeyWindow];
        return keyWindow && keyWindow.safeAreaInsets.bottom > 0;
    }
    return NO;
}

#pragma mark - 应用状态变化处理
// 应用即将进入非活动状态（包括锁屏、来电、退出到后台等）
- (void)applicationWillResignActive:(NSNotification *)notification {
    JXALogMsg(@"应用即将进入非活动状态，收起键盘");
    [self reset];
}

// 应用已经进入后台
- (void)applicationDidEnterBackground:(NSNotification *)notification {
    JXALogMsg(@"应用已经进入后台，收起键盘");
    [self reset];
}
@end
