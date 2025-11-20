//
//  JXAudioCallView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXAudioCallView.h"
#import "JXSDKHelper.h"
#import "JXVideoView.h"
#import "RTCEAGLVideoView.h"
#import <MediaPlayer/MPVolumeView.h>
#import <MediaPlayer/MediaPlayer.h>
#import "CallApi.h"
#import "JXHUD.h"


@interface JXAudioCallView ()<CallApiDelegate>{
    SLCallType _callType;
    NSString *_remoteUser;//呼叫对象
    dispatch_source_t _sourceTimer;
    BOOL _isAccepted;
    BOOL _isOutgoing;
}
@property(nonatomic, strong) UIImageView *bgImageView; //头像
@property(nonatomic, strong) UILabel *agentNickNameLabel;//坐席昵称
@property(nonatomic, strong) UILabel *callstatusLabel;//呼叫状态

@property(nonatomic, strong) UILabel *timeLabel; //时间label
@property(nonatomic, strong) UIButton *muteBtn; //麦克风按钮
@property(nonatomic, strong) UIButton *hangupBtn; //挂断按钮
@property(nonatomic, strong) UIButton *speakBtn; //扬声器按钮
@property(nonatomic, strong) UIButton *smallBtn; //小屏按钮
@property(nonatomic, strong) UILabel *muteBtnLabel; //麦克风提示label
@property(nonatomic, strong) UILabel *speakBtnLabel; //扬声器提示label

@property (nonatomic, copy)NSString *callNumber;
@property (nonatomic, assign)BOOL isLaiDian;

@property(nonatomic, assign) JXCallStatus callStatus;
@property(nonatomic, strong) NSTimer *timer;    // 用于记录通话定时
@property(nonatomic, assign) int timeCount;
@property(nonatomic, assign) BOOL isVistorHundup;//是否访客挂机

@end

@implementation JXAudioCallView

- (instancetype)initWithRemoteUser:(NSString *)name andType:(SLCallType)type {
    if (self = [super init]) {
        _isAccepted = NO;
        _remoteUser = [name copy];
        _callType = type;
        [CallApi setDelegate:self];
        [self setup];
    }
    return self;
}

- (instancetype)initWithOutgoing:(NSString *)name andType:(SLCallType)type {
    self = [self initWithRemoteUser:name andType:type];
    _isOutgoing = YES;
    if (SLCallTypeVideo == type) {
        self.callStatus = JXCallStatusVideoCalling;
    } else if (SLCallTypeAudio == type) {
        self.callStatus = JXCallStatusAudioCalling;
    } else {
        JXDebugAssert(NO);
    }
    return self;
}

- (instancetype)initWithIncoming:(NSString *)name andType:(SLCallType)type {
    self = [self initWithRemoteUser:name andType:type];
    _isOutgoing = NO;
    if (SLCallTypeVideo == type) {
        self.callStatus = JXCallStatusRecieveVideoCall;
    } else if (SLCallTypeAudio == type) {
        self.callStatus = JXCallStatusRecieveAudioCall;
    } else {
        JXDebugAssert(NO);
    }
    _isAccepted = YES;
//    [sJXReminder playRepeatVoiceWithType:kSystemRemindVoiceTypeCalling];
    return self;
}

- (void)setAgentNickName:(NSString *)agentNickName {
    _agentNickName = agentNickName;
    _agentNickNameLabel.text = agentNickName;
}

- (void)setup {
    [self setupSubviews];
    self.backgroundColor = [UIColor blackColor];
}

- (void)setupSubviews {
    [self addSubview:self.bgImageView];
    [self addSubview:self.agentNickNameLabel];
    [self addSubview:self.callstatusLabel];
    
    [self addSubview:self.timeLabel];
    [self addSubview:self.muteBtn];
    [self addSubview:self.muteBtnLabel];
    
    [self addSubview:self.hangupBtn];
    [self addSubview:self.speakBtn];
    [self addSubview:self.speakBtnLabel];
    [self addSubview:self.smallBtn];
    self.smallBtn.hidden = YES;
    
    
    
    
  
    

    
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
//                                                          attribute:NSLayoutAttributeCenterX
//                                                          relatedBy:NSLayoutRelationEqual
//                                                             toItem:self
//                                                          attribute:NSLayoutAttributeCenterX
//                                                         multiplier:1
//                                                           constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
//                                                          attribute:NSLayoutAttributeCenterY
//                                                          relatedBy:NSLayoutRelationEqual
//                                                             toItem:self
//                                                          attribute:NSLayoutAttributeCenterY
//                                                         multiplier:1
//                                                           constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
//                                                     attribute:NSLayoutAttributeWidth
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:180]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:120]];
    // smallBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.smallBtn
                                                          attribute:NSLayoutAttributeRight
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeRight
                                                         multiplier:1
                                                           constant:-20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.smallBtn
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeTop
                                                         multiplier:1
                                                           constant:60]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.smallBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:33]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.smallBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:33]];

    // timeLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeTop
                                                         multiplier:1
                                                           constant:60]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                          attribute:NSLayoutAttributeWidth
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeWidth
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
    
    //bgimageview
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                              attribute:NSLayoutAttributeCenterX
                                                              relatedBy:NSLayoutRelationEqual
                                                                 toItem:self
                                                              attribute:NSLayoutAttributeCenterX
                                                             multiplier:1
                                                               constant:0]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                              attribute:NSLayoutAttributeTop
                                                              relatedBy:NSLayoutRelationEqual
                                                                 toItem:self.timeLabel
                                                              attribute:NSLayoutAttributeBottom
                                                             multiplier:1
                                                               constant:186]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                         attribute:NSLayoutAttributeWidth
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeNotAnAttribute
                                                        multiplier:1
                                                          constant:81]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgImageView
                                                         attribute:NSLayoutAttributeHeight
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeNotAnAttribute
                                                        multiplier:1
                                                          constant:81]];
    
    // agentNickNameLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.agentNickNameLabel
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.agentNickNameLabel
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self.bgImageView
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:12]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.agentNickNameLabel
                                                          attribute:NSLayoutAttributeWidth
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeWidth
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.agentNickNameLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:27]];
 
    // callstatusLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callstatusLabel
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callstatusLabel
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self.agentNickNameLabel
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:4]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callstatusLabel
                                                          attribute:NSLayoutAttributeWidth
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeWidth
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callstatusLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:18]];

    // muteBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtn
                                                          attribute:NSLayoutAttributeLeft
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeLeft
                                                         multiplier:1
                                                           constant:50]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtn
                                                          attribute:NSLayoutAttributeBottom
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:-100]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:54]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:54]];
    
    // muteBtnLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtnLabel
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                        toItem:self.muteBtn
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtnLabel
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self.muteBtn
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:5]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtnLabel
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:100]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtnLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
 

    // hangupBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                          attribute:NSLayoutAttributeCenterY
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self.muteBtn
                                                          attribute:NSLayoutAttributeCenterY
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:66]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:66]];
    // speakBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtn
                                                          attribute:NSLayoutAttributeRight
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeRight
                                                         multiplier:1
                                                           constant:-50]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtn
                                                          attribute:NSLayoutAttributeBottom
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:-100]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:54]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:54]];
    
    // speakBtnLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtnLabel
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                        toItem:self.speakBtn
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtnLabel
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                        toItem:self.speakBtn
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:5]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtnLabel
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:100]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtnLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];


}
#pragma mark - getter
- (UIImageView *)bgImageView {
    if (!_bgImageView) {
        _bgImageView = [[UIImageView alloc] initWithImage:JXChatImage(@"bgagenticon")];
        _bgImageView.backgroundColor = [UIColor blackColor];
        _bgImageView.contentMode =  UIViewContentModeScaleAspectFit;
        _bgImageView.clipsToBounds = YES;
        _bgImageView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _bgImageView;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.textAlignment = NSTextAlignmentCenter;
        _timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _timeLabel.textColor = [UIColor hexColor:@"#FFFFFF"];
        _timeLabel.font = [UIFont systemFontOfSize:15.f];
    }
    return _timeLabel;
}

- (UILabel *)agentNickNameLabel {
    if (!_agentNickNameLabel) {
        _agentNickNameLabel = [[UILabel alloc] init];
        _agentNickNameLabel.textAlignment = NSTextAlignmentCenter;
        _agentNickNameLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _agentNickNameLabel.textColor = [UIColor hexColor:@"#FFFFFF"];
        _agentNickNameLabel.text = self.agentNickName;
        _agentNickNameLabel.font = [UIFont systemFontOfSize:18.f];
    }
    return _agentNickNameLabel;
}

- (UILabel *)callstatusLabel {
    if (!_callstatusLabel) {
        _callstatusLabel = [[UILabel alloc] init];
        _callstatusLabel.textAlignment = NSTextAlignmentCenter;
        _callstatusLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _callstatusLabel.textColor = [UIColor hexColor:@"#7C7C7C"];
        _callstatusLabel.font = [UIFont systemFontOfSize:15.f];
        _callstatusLabel.text = @"语音接通中";
    }
    return _callstatusLabel;
}

//麦克风提示
- (UILabel *)muteBtnLabel {
    if (!_muteBtnLabel) {
        _muteBtnLabel = [[UILabel alloc] init];
        _muteBtnLabel.textAlignment = NSTextAlignmentCenter;
        _muteBtnLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _muteBtnLabel.textColor = [UIColor hexColor:@"#FFFFFF"];
        _muteBtnLabel.font = [UIFont systemFontOfSize:12.f];
        _muteBtnLabel.text = @"麦克风已开";
    }
    return _muteBtnLabel;
}

//扬声器提示
- (UILabel *)speakBtnLabel {
    if (!_speakBtnLabel) {
        _speakBtnLabel = [[UILabel alloc] init];
        _speakBtnLabel.textAlignment = NSTextAlignmentCenter;
        _speakBtnLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _speakBtnLabel.textColor = [UIColor hexColor:@"#FFFFFF"];
        _speakBtnLabel.font = [UIFont systemFontOfSize:12.f];
        _speakBtnLabel.text = @"扬声器已关";
    }
    return _speakBtnLabel;
}

//挂断
- (UIButton *)hangupBtn {
    if (!_hangupBtn) {
        _hangupBtn = [[UIButton alloc] init];
        _hangupBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [_hangupBtn setImage:JXChatImage(@"hang up01") forState:UIControlStateNormal];
        [_hangupBtn setImage:JXChatImage(@"hang up02") forState:UIControlStateSelected];
        _hangupBtn.layer.masksToBounds = YES;
        _hangupBtn.layer.cornerRadius = 20.0;
        [_hangupBtn addTarget:self
                          action:@selector(hangupBtnTouched:)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _hangupBtn;
}

//麦克风
- (UIButton *)muteBtn {
    if (!_muteBtn) {
        _muteBtn = [[UIButton alloc] init];
        _muteBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _muteBtn.layer.masksToBounds = YES;
        _muteBtn.layer.cornerRadius = 20.0;
        [_muteBtn setImage:JXChatImage(@"microphone01") forState:UIControlStateNormal];
        [_muteBtn setImage:JXChatImage(@"microphone02") forState:UIControlStateSelected];
        [_muteBtn addTarget:self
                          action:@selector(muteBtnTouched:)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _muteBtn;
}


//切换扬声器
- (UIButton *)speakBtn {
    if (!_speakBtn) {
        _speakBtn = [[UIButton alloc] init];
        [_speakBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        [_speakBtn setImage:JXChatImage(@"speaker02") forState:UIControlStateNormal];
        [_speakBtn setImage:JXChatImage(@"speaker01") forState:UIControlStateSelected];
        _speakBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _speakBtn.layer.masksToBounds = YES;
        _speakBtn.layer.cornerRadius = 20.0;
        [_speakBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_speakBtn addTarget:self
                      action:@selector(handsfreeBtnTouched:)
                    forControlEvents:UIControlEventTouchUpInside];
    }
    return _speakBtn;
}

- (UIButton *)smallBtn {
    if (!_smallBtn) {
        _smallBtn = [[UIButton alloc] init];
        _smallBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [_smallBtn setImage:JXChatImage(@"reduce01")
                           forState:UIControlStateNormal];
        [_smallBtn addTarget:self
                              action:@selector(smallBtnTouced:)
                    forControlEvents:UIControlEventTouchUpInside];
    }
    return _smallBtn;
}


#pragma mark - UI response method
- (void)muteBtnTouched:(id)sender {
    NSLog(@"静音按钮点击");
    UIButton *btn = (UIButton *)sender;
    [btn setSelected:!btn.isSelected];
    [CallApi setMuted:btn.isSelected];
    
    if (btn.selected) {
        self.muteBtnLabel.text = @"麦克风已关";
    } else {
        self.muteBtnLabel.text = @"麦克风已开";
    }
  
}

- (void)hangupBtnTouched:(id)sender {
    NSLog(@"点击挂断按钮");
    _isVistorHundup = YES;
    [CallApi terminateCall];
    [self popself];
}

// FIXME:免提打开扬声器
- (void)handsfreeBtnTouched:(id)sender {
    UIButton *btn = (UIButton *)sender;
    [btn setSelected:!btn.isSelected];
    [CallApi enableSpeaker:btn.selected];
    if (btn.selected) {
        self.speakBtnLabel.text = @"扬声器已开";
    } else {
        self.speakBtnLabel.text = @"扬声器已关";
    }
}

// FIXME:小屏按钮点击
- (void)smallBtnTouced:(id)sender {
    NSLog(@"小屏按钮点击");
    self.hidden = YES;
    if ([self.delegate respondsToSelector:@selector(smallBtnClickWithDuration:)]) {
        [self.delegate smallBtnClickWithDuration:self.timeCount];
    }
}





#pragma mark -jietong
- (void)makePhoneCall {
    NSLog(@"_remoteUser=%@", _remoteUser);
    if(!_remoteUser || _remoteUser.length <= 0){
        [sJXHUD showMessage:@"被叫为空" duration:1 inView:self];
        return;
    }
    else{
//        // 获取全局默认优先级队列（并发队列）
//            dispatch_queue_t globalQueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
//        dispatch_async(globalQueue, ^{
#if TARGET_OS_IPHONE
        [CallApi enableSpeaker:NO];
#endif
        [CallApi makeCall:_remoteUser];
//        });

    }
}

- (void)jietongPhoneCall {
    [CallApi acceptCall];
}



- (void)popself {
//    [sJXHUD hideHUD];
//    [[JXHUD sharedHUD] showMessage:@"通话已挂断成功" duration:0.8 inView:self];
    [CallApi removeDelegate:self];
    if ([self.delegate respondsToSelector:@selector(hangupWithDuration:withReason:)]) {
        if (_isVistorHundup) {
            [self.delegate hangupWithDuration:1 withReason:@"vistorHundup"];
        }
        [self.delegate hangupWithDuration:1 withReason:@""];
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self removeFromSuperview];
    });
}

- (void)willMoveToSuperview:(UIView *)newSuperview {
    [super willMoveToSuperview:newSuperview];
    
    _isVistorHundup = NO;
}

#pragma mark -timer
- (NSTimer *)timer {
    if (!_timer) {
        WEAKSELF;
        _timer = [NSTimer timerWithTimeInterval:1.0f repeats:YES block:^(NSTimer * _Nonnull timer) {
            [weakSelf updateTimeLabel];
        }];
        [[NSRunLoop currentRunLoop] addTimer:_timer forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

- (void)updateTimeLabel {
    self.timeCount++;
    self.timeLabel.text= [self timeFormatted:self.timeCount];
    if ([self.delegate respondsToSelector:@selector(audioCallConnectTimeUpdate:)]) {
        [self.delegate audioCallConnectTimeUpdate:self.timeLabel.text];
    }
    
}

//转换成时分秒
- (NSString *)timeFormatted:(int)totalSeconds {
    int seconds = totalSeconds % 60;
    int minutes = (totalSeconds / 60) % 60;
    int hours = totalSeconds / 3600;
    return [NSString stringWithFormat:@"%02d:%02d:%02d",hours, minutes, seconds];
}

#pragma mark -HYCalldalegate
/* 通知呼叫状态事件信息 */
-(void) onCallState:(CallInfo *)callInfo{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (callInfo.callStatus == CallStatus_Connected) {
            //呼叫接通
//            [sJXHUD showMessage:@"呼叫接通" duration:1 inView:self];
            _callstatusLabel.text = @"通话中";
            self.smallBtn.hidden = NO;
            [CallApi setMuted:NO];
            [CallApi enableSpeaker:NO];
            [self.timer fire];
        } else if (callInfo.callStatus == CallStatus_Disconnected || callInfo.callStatus == CallStatus_Failed) {
            //通话结束
            [self.timer invalidate];
            self.timeCount = 0;
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            
            if (callInfo.sipCode == 486) {//目前还有bug，给的是480 //访客打坐席，坐席拒接 //文案：对方拒绝了你的通话请求
                [sJXHUD showMessage:@"对方拒绝了你的通话请求" duration:2 inView:window];
            } else if (callInfo.sipCode == 487) {
                /*坐席打访客，没接通，坐席主动挂  487 Request Terminated 文案：对方已挂断视频通话
                 访客打坐席没接通挂断 487 Request Terminated （语音和视频都是）文案：您已挂断视频通话，结合是否ui上点击了
                 487 Request Terminated （坐席打访客，访客不接，语音和视频都是）文案：对方已挂断视频通话 收到cancel*/
                
                //是否访客主动挂来判断，
                if (_isVistorHundup) {
                        [sJXHUD showMessage:@"您已挂断语音通话 " duration:2 inView:window];
                } else {
                        [sJXHUD showMessage:@"对方已挂断语音通话 " duration:2 inView:window];
                }
            } else if (callInfo.sipCode == 200 || callInfo.sipCode == 408 ) {//已接通，正常结束，无法知道是坐席还是访客 语音和视频都是
                //是否访客主动挂来判断，
                if (_isVistorHundup) {
                        [sJXHUD showMessage:@"您已挂断语音通话 " duration:2 inView:window];
                } else {
                        [sJXHUD showMessage:@"对方已挂断语音通话 " duration:2 inView:window];
                }
            } else if (callInfo.sipCode == 480) {//480 Temporarily Unavailable （访客打坐席，坐席不接，语音和视频都是） //文案：对方未应答，已结束本次通话
                [sJXHUD showMessage:@"对方未应答，已结束本次通话" duration:2 inView:window];
            }else {
    //            [sJXHUD showMessage:@"通话结束" duration:2 inView:window];
            }
            
            if (callInfo.callStatus == CallStatus_Disconnected) {
                //是否访客主动挂来判断，
                if (_isVistorHundup) {
                        [sJXHUD showMessage:@"您已挂断语音通话 " duration:2 inView:window];
                } else {
                        [sJXHUD showMessage:@"对方已挂断语音通话 " duration:2 inView:window];
                }
            }
    //        [CallApi terminateCall];
            [self popself];
            
        } else {
            
        }
    });
 
    
}

/* 通知注册状态事件信息 */
- (void)onRegisterState:(RegInfo *)regInfo {
    
}

/* 呼叫接通后，通知当前通话的网络状态 */
- (void)onCallStatString:(NSString*)callStat {
    
}

/* 通知呼叫来电事件信息 */
- (void)onCallComing:(BOOL )isVideo callInfo:(CallInfo *)callInfo {
    
}

@end
