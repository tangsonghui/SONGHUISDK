//
//  JXVideoCallView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/28.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXVideoCallView.h"
#import <MediaPlayer/MPVolumeView.h>
#import <MediaPlayer/MediaPlayer.h>
#import "CallApi.h"
#import "JXHUD.h"
#import "JXSDKHelper.h"

@interface JXVideoCallView()<CallApiDelegate,RTCEAGLVideoViewDelegate>{
    NSString *_remoteUser;//呼叫对象
    dispatch_source_t _sourceTimer;
    BOOL _isAccepted;
    BOOL _isOutgoing;
}
@property(nonatomic, strong) UIButton *muteBtn; //麦克风按钮
@property(nonatomic, strong) UIButton *hangupBtn; //挂断按钮
@property(nonatomic, strong) UIButton *cutoverCameraBtn; //翻转摄像头按钮
@property(nonatomic, strong) UIButton *speakBtn; //扬声器按钮
//@property(nonatomic, strong) UIButton *smallBtn; //小屏按钮
@property(nonatomic, strong) UILabel *muteBtnLabel; //麦克风提示label
@property(nonatomic, strong) UILabel *speakBtnLabel; //扬声器提示label
@property(nonatomic, strong) UILabel *cutoverCameraBtnLabel; //翻转摄像头按钮提示label

@property (nonatomic, copy)NSString *callNumber;


@property(nonatomic, weak) NSLayoutConstraint *videoViewConstraintsWidth;
@property(nonatomic, weak) NSLayoutConstraint *videoViewConstraintsHeight;
@property(nonatomic, weak) NSLayoutConstraint *localVideoViewConstraintWidth;
@property(nonatomic, weak) NSLayoutConstraint *localVideoViewConstraintHeight;
@property(nonatomic, assign) BOOL isVistorHundup;//是否访客挂机

@property (nonatomic, strong) NSLayoutConstraint *smallbtnleftConstraint;
@property (nonatomic, strong) NSLayoutConstraint *cutoverCameraBtnleftConstraint;

@end
@implementation JXVideoCallView
- (instancetype)initWithRemoteUser:(NSString *)name {
    if (self = [super init]) {
        _isAccepted = NO;
        _remoteUser = [name copy];
//        [CallApi setDelegate:self];
        [self setupSubviews];
        [ CallApi setRemoteVideoView:self.videoView andLocal:self.localVideoView];
    }
    return self;
}


- (instancetype)initWithName:(NSString *)name {
    self = [self initWithRemoteUser:name];
    return self;
}

//- (void)viewWillAppear {
//    // 在这里添加页面即将出现时需要执行的逻辑
//    NSLog(@"页面即将出现");
//    self.localVideoView.hidden = YES;
//}



- (void)setupSubviews {
    self.backgroundColor = [UIColor blackColor];
    [self addSubview:self.videoView];
    [self bringSubviewToFront:self.videoView];

    [self addSubview:self.cutoverCameraBtn];
    [self addSubview:self.muteBtn];
    [self addSubview:self.smallBtn];
    self.smallBtn.hidden = YES;
    
    [self addSubview:self.hangupBtn];
    [self addSubview:self.speakBtn];
    
    [self addSubview:self.timeLabel];
    [self addSubview:self.muteBtnLabel];
    [self addSubview:self.speakBtnLabel];
    [self addSubview:self.cutoverCameraBtnLabel];
    self.cutoverCameraBtnLabel.hidden = YES;
    self.videoView.hidden = YES;
    
    
    // videoView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
                                                          attribute:NSLayoutAttributeCenterY
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeCenterY
                                                         multiplier:1
                                                           constant:0]];
    self.videoViewConstraintsWidth =
            [NSLayoutConstraint constraintWithItem:self.videoView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1
                                          constant:self.jx_width];
    self.videoViewConstraintsHeight =
            [NSLayoutConstraint constraintWithItem:self.videoView
                                         attribute:NSLayoutAttributeHeight
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1
                                          constant:self.jx_height];
    [self addConstraint:self.videoViewConstraintsWidth];
    [self addConstraint:self.videoViewConstraintsHeight];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
//                                                          attribute:NSLayoutAttributeWidth
//                                                          relatedBy:NSLayoutRelationEqual
//                                                             toItem:self
//                                                          attribute:NSLayoutAttributeWidth
//                                                         multiplier:1
//                                                           constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
//                                                          attribute:NSLayoutAttributeHeight
//                                                          relatedBy:NSLayoutRelationEqual
//                                                             toItem:self
//                                                          attribute:NSLayoutAttributeHeight
//                                                         multiplier:1
//                                                           constant:0]];
    
    // smallBtn
    self.smallbtnleftConstraint = [NSLayoutConstraint constraintWithItem:self.smallBtn
                                                               attribute:NSLayoutAttributeLeft
                                                               relatedBy:NSLayoutRelationEqual
                                                                  toItem:self
                                                               attribute:NSLayoutAttributeLeft
                                                              multiplier:1
                                                                constant:20];
    [self addConstraint:self.smallbtnleftConstraint];
    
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
    
   
    
    
    // cutoverCameraBtn
    
    self.cutoverCameraBtnleftConstraint = [NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                               attribute:NSLayoutAttributeLeft
                                                               relatedBy:NSLayoutRelationEqual
                                                                  toItem:self
                                                               attribute:NSLayoutAttributeLeft
                                                              multiplier:1
                                                                constant:20];
    [self addConstraint:self.cutoverCameraBtnleftConstraint];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
//                                                          attribute:NSLayoutAttributeLeft
//                                                          relatedBy:NSLayoutRelationEqual
//                                                             toItem:self.smallBtn
//                                                          attribute:NSLayoutAttributeLeft
//                                                         multiplier:1
//                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self.smallBtn
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:13]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:33]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:33]];
    
    // cutoverCameraBtnLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtnLabel
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                        toItem:self.cutoverCameraBtn
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtnLabel
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self.cutoverCameraBtn
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtnLabel
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:100]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtnLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
    
   
 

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
    
    // localVideoView
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    self.localVideoView.frame = CGRectMake(window.bounds.size.width - 130, 80, 100, 200);
    [window addSubview:self.localVideoView];
    [window bringSubviewToFront:self.localVideoView];

}

- (void)reset {
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    self.localVideoView.frame = CGRectMake(window.bounds.size.width - 130, 80, 100, 200);
    self.muteBtnLabel.text = @"麦克风已开";
    self.speakBtnLabel.text = @"扬声器已关";
    [CallApi enableSpeaker:NO];
    [CallApi setMuted:NO];
    _cutoverCameraBtn.selected = NO;
    _speakBtn.selected = NO;
    _muteBtn.selected = NO;
    _hangupBtn.selected = NO;
    
    // 修改约束常量
    if (_isLaiDian) {
        self.smallbtnleftConstraint.constant = self.jx_width -20 -33;
        self.cutoverCameraBtnleftConstraint.constant = self.jx_width -20 -33;
    } else {
        self.smallbtnleftConstraint.constant = 20;
        self.cutoverCameraBtnleftConstraint.constant = 20;
    }
       
    // 更新布局
       [self layoutIfNeeded];
}

#pragma mark - getter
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

//翻转摄像头
- (UIButton *)cutoverCameraBtn {
    if (!_cutoverCameraBtn) {
        _cutoverCameraBtn = [[UIButton alloc] init];
        [_cutoverCameraBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        [_cutoverCameraBtn setImage:JXChatImage(@"Flip over01") forState:UIControlStateNormal];
        [_cutoverCameraBtn setImage:JXChatImage(@"Flip over02") forState:UIControlStateSelected];
        _cutoverCameraBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _cutoverCameraBtn.layer.masksToBounds = YES;
        _cutoverCameraBtn.layer.cornerRadius = 8;
        [_cutoverCameraBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_cutoverCameraBtn addTarget:self
                      action:@selector(cutoverCameraBtnTouced:)
                    forControlEvents:UIControlEventTouchUpInside];
    }
    return _cutoverCameraBtn;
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

- (RTCEAGLVideoView *)videoView {
    if (!_videoView) {
        _videoView = [[RTCEAGLVideoView alloc] init];
        _videoView.translatesAutoresizingMaskIntoConstraints = NO;
        _videoView.backgroundColor = [UIColor whiteColor];
        _videoView.delegate = self;
    }
    return _videoView;
}

- (RTCEAGLVideoView *)localVideoView {
    if (!_localVideoView) {
        _localVideoView = [[RTCEAGLVideoView alloc] init];
//        _localVideoView.translatesAutoresizingMaskIntoConstraints = NO;
        _localVideoView.backgroundColor = [UIColor clearColor];
        _localVideoView.layer.masksToBounds = YES;
        _localVideoView.layer.cornerRadius = 5.0;
        _localVideoView.delegate = self;
        _localVideoView.userInteractionEnabled = YES;
        
    }
    return _localVideoView;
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


//翻转摄像头提示
- (UILabel *)cutoverCameraBtnLabel {
    if (!_cutoverCameraBtnLabel) {
        _cutoverCameraBtnLabel = [[UILabel alloc] init];
        _cutoverCameraBtnLabel.textAlignment = NSTextAlignmentCenter;
        _cutoverCameraBtnLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _cutoverCameraBtnLabel.textColor = [UIColor whiteColor];
        _cutoverCameraBtnLabel.font = [UIFont systemFontOfSize:15.f];
        _cutoverCameraBtnLabel.text = @"翻转";
    }
    return _cutoverCameraBtnLabel;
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
    NSLog(@"点击挂断视频按钮");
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
    if ([self.delegate respondsToSelector:@selector(smallBtnClick)]) {
        [self.delegate smallBtnClick];
    }
}


- (void)cutoverCameraBtnTouced:(id)sender {
    NSLog(@"切换摄像头");
    UIButton *btn = (UIButton *)sender;
    [CallApi switchCamera];
    [btn setSelected:!btn.isSelected];
}




#pragma mark -HYCalldalegate
/* 通知呼叫状态事件信息 */
-(void) onCallState:(CallInfo *)callInfo{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (callInfo.callStatus == CallStatus_Connected) {
            //呼叫接通
            [sJXHUD showMessage:@"呼叫接通" duration:1 inView:self];
            self.smallBtn.hidden = NO;
            [CallApi setMuted:NO];
            [CallApi enableSpeaker:NO];
            [self.timer fire];
        } else if (callInfo.callStatus == CallStatus_Disconnected || callInfo.callStatus == CallStatus_Failed) {
            _isLaiDian = NO;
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
                        [sJXHUD showMessage:@"您已挂断视频通话 " duration:2 inView:window];
                } else {
                        [sJXHUD showMessage:@"对方已挂断视频通话 " duration:2 inView:window];
                }
            } else if (callInfo.sipCode == 200 || callInfo.sipCode == 408) {//已接通，正常结束，无法知道是坐席还是访客 语音和视频都是
                //是否访客主动挂来判断，
                if (_isVistorHundup) {
                        [sJXHUD showMessage:@"您已挂断视频通话 " duration:2 inView:window];
                } else {
                        [sJXHUD showMessage:@"对方已挂断视频通话 " duration:2 inView:window];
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
                                                                   

#pragma mark -jietong
- (void)makePhoneCall {
    NSLog(@"_remoteUser=%@", _remoteUser);
    if(!_remoteUser || _remoteUser.length <= 0){
        [sJXHUD showMessage:@"被叫为空" duration:1 inView:self];
        return;
    }
    else{
#if TARGET_OS_IPHONE
        [CallApi enableSpeaker:NO];
#endif
        [CallApi makeVideoCall:_remoteUser];
    }
}

- (void)jietongPhoneCall {
    [CallApi acceptCall];
}

- (void)timerfire {
    [self.timer fire];
}

- (void)timerinvalidate {
    [self.timer invalidate];
    self.timeCount = 0;
}

#pragma mark - JXVideoViewDelegate
- (void)videoView:(RTCEAGLVideoView*)videoView didChangeVideoSize:(CGSize)size {
    CGFloat width = size.width;
    CGFloat height = size.height;
    NSLog(@"size=%@", NSStringFromCGSize(size));
    if (videoView == _videoView) {
//        if (_isLaiDian) {
//            self.videoViewConstraintsWidth.constant = self.jx_width*0.8;
//            self.videoViewConstraintsHeight.constant = self.jx_height * (width / height)*0.8;
//        } else {
//            self.videoViewConstraintsHeight.constant = self.jx_height;
//            self.videoViewConstraintsWidth.constant = self.jx_height * (width / height);
//        }
        self.videoViewConstraintsHeight.constant = self.jx_height * 0.6;
        self.videoViewConstraintsWidth.constant = self.jx_height * (width / height) * 0.6;
        [self updateConstraints];
    } else {
//        self.localVideoViewConstraintWidth.constant = 100.f;
//        self.localVideoViewConstraintHeight.constant = 100.f * (height / width);
//        [self updateConstraints];
        CGRect frame = self.localVideoView.frame;
        frame.size.width = 100;
        frame.size.height = 100.f * (height / width);
        self.localVideoView.frame = frame;
    }

}

- (void)popself {
//    [sJXHUD hideHUD];
//    [[JXHUD sharedHUD] showMessage:@"通话已挂断成功" duration:0.8 inView:self];
    if ([self.delegate respondsToSelector:@selector(videoHangupWithDuration:withReason:)]) {
        if (_isVistorHundup) {
            [self.delegate videoHangupWithDuration:1 withReason:@"vistorHundup"];
        } else {
            [self.delegate videoHangupWithDuration:1 withReason:@""];
        }
    }
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.9 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [self removeFromSuperview];
//    });
}

- (void)willMoveToSuperview:(UIView *)newSuperview {
    [super willMoveToSuperview:newSuperview];
    
    _isVistorHundup = NO;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
 
*/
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
    NSLog(@"self.timeLabel.text=%@",self.timeLabel.text);
}

//转换成时分秒
- (NSString *)timeFormatted:(int)totalSeconds {
    int seconds = totalSeconds % 60;
    int minutes = (totalSeconds / 60) % 60;
    int hours = totalSeconds / 3600;
    return [NSString stringWithFormat:@"%02d:%02d:%02d",hours, minutes, seconds];
}

@end
