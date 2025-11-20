//
// JXVoiceRecordView.m
//

#import "JXSDKHelper.h"
#import "JXVoiceRecordView.h"
#import "JXVoiceMessageRecorder.h"
#import "JXMCSUserManager.h"

#define DefaultColor [UIColor colorWithWhite:0.88 alpha:1]
#define HighlightColor [UIColor colorWithWhite:0.9 alpha:1]

@interface JXRecordView ()

@property(nonatomic, strong) NSTimer *timer;
@property(nonatomic, strong) NSTimer *recordTimer;
@property(nonatomic, strong) UIView *bgView;
@property(nonatomic, strong) UIImageView *bgImageView;
@property(nonatomic, strong) UIImageView *recordAnimationView;
@property(nonatomic, strong) UILabel *textLabel;
@property(nonatomic, strong) UIImageView *yuanView;
@property(nonatomic, strong) UILabel *showLabel;
@property(nonatomic, strong) UIImageView *moveAreaView;
@property(nonatomic, strong) UIImageView *microPhoneView;



@property(nonatomic, strong) NSArray *animationImages;
@property(nonatomic, strong) UIView *timeToShortView;
@property(nonatomic, assign) NSInteger recordTime;

@end

@implementation JXRecordView

+ (void)initialize {
    // UIAppearance Proxy Defaults
    JXRecordView *recordView = [self appearance];
    recordView.voiceMessageAnimationImages = @[];
    recordView.upCancelText = JXUIString(@"move up to cancel");
    recordView.loosenCancelText = JXUIString(@"release to cancel");
}

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupSubViews];
    }
    return self;
}

- (void)dealloc {
    JXALogMsg(@"%s", __FUNCTION__);
}

#pragma mark - setter

- (void)setVoiceMessageAnimationImages:(NSArray *)voiceMessageAnimationImages {
    _voiceMessageAnimationImages = voiceMessageAnimationImages;
}

- (void)setUpCancelText:(NSString *)upCancelText {
    _upCancelText = upCancelText;
    _textLabel.text = _upCancelText;
}

- (void)setLoosenCancelText:(NSString *)loosenCancelText {
    _loosenCancelText = loosenCancelText;
}

#pragma mark - public

// 录音按钮按下
- (void)recordButtonTouchDown {
    [self startAnimating];
//    self.backgroundColor = HighlightColor;
    // 需要根据声音大小切换recordView动画
    _textLabel.text = _upCancelText;
    _textLabel.backgroundColor = [UIColor clearColor];
    WEAKSELF;
    _timer = [NSTimer scheduledTimerWithTimeInterval:0.05
                                               block:^{
//                                                   [weakSelf setupRecordImage];
                                               }
                                             repeats:YES];
    
    _recordTimer =  [NSTimer scheduledTimerWithTimeInterval:1
                                                      block:^{
        weakSelf.recordTime++;
        if (weakSelf.recordTime >= kIMMessageVoiceMaxRecordTime -5 && weakSelf.recordTime < kIMMessageVoiceMaxRecordTime) {
            weakSelf.showLabel.text = [NSString stringWithFormat:@"%zd秒后将停止录音",(NSInteger)(kIMMessageVoiceMaxRecordTime - weakSelf.recordTime)];
        }
        
        if (weakSelf.recordTime == kIMMessageVoiceMaxRecordTime) {
            weakSelf.recordTime = 0;
            weakSelf.showLabel.text = @"";
            [weakSelf.recordTimer invalidate];
            weakSelf.recordTimer = nil;
        }
                                                      }
                                                    repeats:YES];
}

// 手指在录音按钮内部时离开
- (void)recordButtonTouchUpInside {
//    self.backgroundColor = DefaultColor;
    [self.recordAnimationView stopAnimating];
    [_timer invalidate];
    _timer = nil;
    [_recordTimer invalidate];
    _recordTimer = nil;
    self.recordTime = 0;
    self.showLabel.text = nil;
    [self.bgImageView setImage:JXChatImage(@"bubble")];
    [self.yuanView setImage:JXChatImage(@"close01")];
    [_moveAreaView setImage:JXChatImage(@"arc01")];
    [JXMCSUserManager sharedInstance].isMovetoCancel = NO;
    
}

// 手指在录音按钮外部时离开
- (void)recordButtonTouchUpOutside {
    [_timer invalidate];
    _timer = nil;
    [_recordTimer invalidate];
    _recordTimer = nil;
    self.recordTime = 0;
    self.showLabel.text = nil;
    [self.bgImageView setImage:JXChatImage(@"bubble")];
    [self.yuanView setImage:JXChatImage(@"close01")];
    [_moveAreaView setImage:JXChatImage(@"arc01")];
    [JXMCSUserManager sharedInstance].isMovetoCancel = NO;
}

// 手指移动到录音按钮内部
- (void)recordButtonDragInside {
    _textLabel.text = _upCancelText;
    _textLabel.backgroundColor = [UIColor clearColor];
    JXALogMsg(@"手指移动到录音按钮内部");
//    [_microPhoneView setImage:JXChatImage(@"ic_mic")];
//    self.bgImageView.backgroundColor = JXColorRGB(22, 52, 110);;
    [self.bgImageView setImage:JXChatImage(@"bubble")];
    [self.yuanView setImage:JXChatImage(@"close01")];
    [_moveAreaView setImage:JXChatImage(@"arc01")];
    [JXMCSUserManager sharedInstance].isMovetoCancel = NO;
}

// 手指移动到录音按钮外部
- (void)recordButtonDragOutside {
    _textLabel.text = _loosenCancelText;
//    _textLabel.backgroundColor = [UIColor redColor];
    JXALogMsg(@"手指移动到录音按钮外部");
//    [_microPhoneView setImage:JXChatImage(@"cancel_mic")];
//    self.bgImageView.backgroundColor = [UIColor redColor];
//    self.yuanView.backgroundColor = [UIColor whiteColor];
    [self.bgImageView setImage:JXChatImage(@"bubblered")];
    [self.yuanView setImage:JXChatImage(@"close02")];
    [_moveAreaView setImage:JXChatImage(@"arc02")];
    [JXMCSUserManager sharedInstance].isMovetoCancel = YES;
    
}

// TODO:显示录音时间过短
- (void)showRecordTimeToShortImage {
    //    self.microPhoneView.image = JXChatImage(@"ic_recording_too_short_hint");
    //    self.recordAnimationView.hidden = YES;
    //    [self.recordAnimationView removeFromSuperview];
    self.timeToShortView.hidden = NO;
    self.timeToShortView.alpha = 1.0;
    [UIView animateWithDuration:1.0
                     animations:^{
                         self.timeToShortView.alpha = 0;
                         //        self.timeToShortView.hidden = YES;
                     }];
}

- (void)setupRecordImage {
    if ([self.delegate respondsToSelector:@selector(currentVolume)]) {
        double volume = [self.delegate currentVolume];
        if (volume < 0.2) {
            self.recordAnimationView.image = self.animationImages[0];
        } else if (volume < 0.4) {
            self.recordAnimationView.image = self.animationImages[1];
        } else if (volume < 0.6) {
            self.recordAnimationView.image = self.animationImages[2];
        } else if (volume < 0.8) {
            self.recordAnimationView.image = self.animationImages[3];
        } else {
            self.recordAnimationView.image = self.animationImages.lastObject;
        }
    }
}

#pragma mark - private

- (void)setupSubViews {
    [self addSubview:self.bgView];
    [self addSubview:self.bgImageView];
    [self.bgImageView addSubview:self.recordAnimationView];
    [self.bgImageView addSubview:self.showLabel];
    
    [self addSubview:self.yuanView];
    [self addSubview:self.textLabel];
    [self addSubview:self.moveAreaView];
//    [self addSubview:self.microPhoneView];
    
    [self addSubview:self.timeToShortView];
    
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
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeWidth
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeHeight
                                                    multiplier:1
                                                      constant:0]];
    
    //moveAreaView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];//-64-20
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:122]];//117
    
    //yuanView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    //    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
    //                                                     attribute:NSLayoutAttributeTop
    //                                                     relatedBy:NSLayoutRelationEqual
    //                                                        toItem:self.bgImageView
    //                                                     attribute:NSLayoutAttributeBottom
    //                                                    multiplier:1
    //                                                      constant:80]];
        //张超
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
                                                         attribute:NSLayoutAttributeBottom
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.moveAreaView
                                                         attribute:NSLayoutAttributeTop
                                                        multiplier:1
                                                          constant:-50]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:53]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:53]];
    
    //showLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.yuanView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:15]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:100]];
    
    //bgImageView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
//                                                     attribute:NSLayoutAttributeCenterY
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeCenterY
//                                                    multiplier:1
//                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.yuanView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:-83]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:99]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:140]];
    
    //recordAnimationView
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.recordAnimationView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bgImageView
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.recordAnimationView
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bgImageView
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1
                                                      constant:-5]];
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.recordAnimationView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:26+40]];
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.recordAnimationView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:66]];//53
    
    //textLabel
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.showLabel
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bgImageView
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.showLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                                    toItem:self.recordAnimationView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:-12]];
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.showLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
    [self.bgImageView addConstraint:[NSLayoutConstraint constraintWithItem:self.showLabel
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bgImageView
                                                     attribute:NSLayoutAttributeWidth
                                                    multiplier:1
                                                      constant:0]];
    
//    //yuanView
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
//                                                     attribute:NSLayoutAttributeCenterX
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeCenterX
//                                                    multiplier:1
//                                                      constant:0]];
//    //    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
//    //                                                     attribute:NSLayoutAttributeTop
//    //                                                     relatedBy:NSLayoutRelationEqual
//    //                                                        toItem:self.bgImageView
//    //                                                     attribute:NSLayoutAttributeBottom
//    //                                                    multiplier:1
//    //                                                      constant:80]];
//        //张超
//        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
//                                                         attribute:NSLayoutAttributeBottom
//                                                         relatedBy:NSLayoutRelationEqual
//                                                            toItem:self.moveAreaView
//                                                         attribute:NSLayoutAttributeTop
//                                                        multiplier:1
//                                                          constant:-50]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:53]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.yuanView
//                                                     attribute:NSLayoutAttributeWidth
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:53]];
//
//    //showLabel
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
//                                                     attribute:NSLayoutAttributeCenterX
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeCenterX
//                                                    multiplier:1
//                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
//                                                     attribute:NSLayoutAttributeTop
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.yuanView
//                                                     attribute:NSLayoutAttributeBottom
//                                                    multiplier:1
//                                                      constant:15]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:20]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.textLabel
//                                                     attribute:NSLayoutAttributeWidth
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:100]];
    
//    self.textLabel.hidden = YES;
    
//    //moveAreaView
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
//                                                     attribute:NSLayoutAttributeLeft
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeLeft
//                                                    multiplier:1
//                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
//                                                     attribute:NSLayoutAttributeRight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeRight
//                                                    multiplier:1
//                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
//                                                     attribute:NSLayoutAttributeBottom
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeBottom
//                                                    multiplier:1
//                                                      constant:0]];//-64-20
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.moveAreaView
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:122]];//117
    
    //microPhoneView
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.microPhoneView
//                                                     attribute:NSLayoutAttributeCenterX
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeCenterX
//                                                    multiplier:1
//                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.microPhoneView
//                                                     attribute:NSLayoutAttributeBottom
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeBottom
//                                                    multiplier:1
//                                                      constant:-80-50]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.microPhoneView
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:20]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.microPhoneView
//                                                     attribute:NSLayoutAttributeWidth
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:20]];

    
    //timeview
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeToShortView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeToShortView
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeToShortView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeWidth
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeToShortView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeHeight
                                                    multiplier:1
                                                      constant:0]];
    

//    NSDictionary *views = @{
//        @"bkview" : self.bkgView,
//        @"micview" : self.microPhoneView,
//        @"recordview" : self.recordAnimationView,
//        @"text" : self.textLabel,
//        @"timeView" : self.timeToShortView
//    };
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-0-[bkview]-0-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[bkview]-0-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//
//    [self ];
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-40-[micview]-40-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-40-[micview]-40-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-70-[recordview]-5-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-70-[recordview]-5-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:
//                                                     @"V:|-[text(15)]-0-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-0-[text]-0-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-0-[timeView]-0-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
//    [self addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timeView]-0-|"
//                                                                 options:0
//                                                                 metrics:nil
//                                                                   views:views]];
}

#pragma mark - getter
- (UIView *)bgView {
    if (_bgView == nil) {
        _bgView = [[UIView alloc] init];
        _bgView.translatesAutoresizingMaskIntoConstraints = NO;
        _bgView.backgroundColor = [UIColor hexColor:@"#202020"];
        _bgView.alpha = 0.5;
    }
    return _bgView;
}

- (UIImageView *)bgImageView {
    if (_bgImageView == nil) {
//        _bgImageView = [[UIImageView alloc] initWithImage:JXChatImage(@"revokebak")];
        _bgImageView = [[UIImageView alloc] init];
//        _bgImageView.backgroundColor = JXColorRGB(22, 52, 110);
        [_bgImageView setImage:JXChatImage(@"bubble")];
        _bgImageView.translatesAutoresizingMaskIntoConstraints = NO;
        _bgImageView.layer.cornerRadius = 10;
        _bgImageView.layer.masksToBounds = YES;
    }
    return _bgImageView;
}

- (UIImageView *)recordAnimationView {
    if (_recordAnimationView == nil) {
        _recordAnimationView = [[UIImageView alloc] init];
//         _recordAnimationView.image = self.animationImages.lastObject;
//        _recordAnimationView.image = JXChatImage(@"ic_mic");
        _recordAnimationView.contentMode = UIViewContentModeScaleAspectFit;
        _recordAnimationView.translatesAutoresizingMaskIntoConstraints = NO;
//        _recordAnimationView.backgroundColor = [UIColor yellowColor];
    }
    return _recordAnimationView;
}

- (void)startAnimating {
    [self playAnimation:@"audio_wave_10_lottie_000" imageCount:49];
}

- (void)stopAnimating {
    if ([self.recordAnimationView isAnimating]) {
           [self.recordAnimationView stopAnimating];
           JXALogMsg(@"动画已停止");
       } else {
           JXALogMsg(@"动画未在播放");
       }
   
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
        self.recordAnimationView.animationImages = imagesArray;
     
        // 3. 执行动画操作
         
        self.recordAnimationView.animationRepeatCount = 0; // 动画执行次数，若为0时循环执行将
        self.recordAnimationView.animationDuration = 2; // 设置动画执行时间
     
        [self.recordAnimationView startAnimating];
         
//    /**********************  执行指定动作动画一次 end   ******************************/
//
//        // 如果不是站立，在执行上面动画后，延时执行站立动画
//        if (![@"stand" isEqualToString:imageName]) {
//
//            [self performSelector:@selector(stand) withObject:nil afterDelay:self.imageview.animationDuration inModes:nil];
//
//        }
    }

- (UILabel *)showLabel {
    if (_showLabel == nil) {
        _showLabel = [[UILabel alloc] init];
        _showLabel.textAlignment = NSTextAlignmentCenter;
        _showLabel.backgroundColor = [UIColor clearColor];
        _showLabel.text = self.upCancelText;
        _showLabel.font = [UIFont systemFontOfSize:15];
        _showLabel.textColor = [UIColor whiteColor];
        _showLabel.layer.cornerRadius = 5;
        _showLabel.layer.borderColor = [[UIColor redColor] colorWithAlphaComponent:0.5].CGColor;
        _showLabel.layer.masksToBounds = YES;
        _showLabel.translatesAutoresizingMaskIntoConstraints = NO;
//        _showLabel.text = @"5秒后将停止录音";
    }
    return _showLabel;
}

- (UIImageView *)yuanView {
    if (_yuanView == nil) {
        _yuanView = [[UIImageView alloc] initWithImage:JXChatImage(@"close01")];
        _yuanView.translatesAutoresizingMaskIntoConstraints = NO;
//        _yuanView.backgroundColor = [UIColor blackColor];
        _yuanView.layer.cornerRadius = 20;
        _yuanView.layer.masksToBounds = YES;
    }
    return _yuanView;
}

- (UILabel *)textLabel {
    if (_textLabel == nil) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.textAlignment = NSTextAlignmentCenter;
        _textLabel.backgroundColor = [UIColor clearColor];
        _textLabel.text = self.upCancelText;
        _textLabel.font = [UIFont systemFontOfSize:12];
        _textLabel.textColor = [UIColor whiteColor];
        _textLabel.layer.cornerRadius = 5;
        _textLabel.layer.borderColor = [[UIColor redColor] colorWithAlphaComponent:0.5].CGColor;
        _textLabel.layer.masksToBounds = YES;
        _textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _textLabel;
}

- (UIImageView *)moveAreaView {
    if (_moveAreaView == nil) {
        _moveAreaView = [[UIImageView alloc] initWithImage:JXChatImage(@"arc01")];
        _moveAreaView.translatesAutoresizingMaskIntoConstraints = NO;
        _moveAreaView.layer.cornerRadius = 10;
        _moveAreaView.layer.masksToBounds = YES;
    }
    return _moveAreaView;
}

- (UIImageView *)microPhoneView {
    if (_microPhoneView == nil) {
        _microPhoneView = [[UIImageView alloc] initWithImage:JXChatImage(@"Music")];
        _microPhoneView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _microPhoneView;
}

- (UIView *)timeToShortView {
    if (_timeToShortView == nil) {
        _timeToShortView = [[UIView alloc] init];
        _timeToShortView.backgroundColor = [UIColor darkGrayColor];
        UIImageView *imageView =
                [[UIImageView alloc] initWithImage:JXChatImage(@"ic_recording_too_short_hint")];
        imageView.frame = _timeToShortView.bounds;
        [_timeToShortView addSubview:imageView];
        _timeToShortView.hidden = YES;
        _timeToShortView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _timeToShortView;
}

- (NSArray *)animationImages {
    if (_animationImages == nil) {
        NSMutableArray *tempArr = [NSMutableArray array];
        for (int i = 1; i < 5; ++i) {
            NSString *tempString = [NSString stringWithFormat:@"ic_voic_amplitude_%d", i];
            UIImage *image = JXChatImage(tempString);
            [tempArr addObject:image];
        }
        _animationImages = tempArr;
    }
    return _animationImages;
}

@end
