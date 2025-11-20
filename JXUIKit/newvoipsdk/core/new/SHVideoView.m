//
//  SHVideoView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/1/18.
//  Copyright © 2025 DY. All rights reserved.
//

#import "SHVideoView.h"
#import "RTCEAGLVideoView.h"
#import <MediaPlayer/MPVolumeView.h>
#import <MediaPlayer/MediaPlayer.h>
#import "CallApi.h"
#import "JXHUD.h"

@interface SHVideoView()<CallApiDelegate,RTCEAGLVideoViewDelegate>
@property(nonatomic, strong) UIButton *muteBtn; //麦克风按钮
@property(nonatomic, strong) UIButton *hangupBtn; //挂断按钮
@property(nonatomic, strong) RTCEAGLVideoView *videoView; //远程视频视图
@property(nonatomic, strong) RTCEAGLVideoView *localVideoView; //本地视频视图
@property(nonatomic, strong) UIButton *cutoverCameraBtn; //翻转摄像头按钮
@property(nonatomic, strong) UIButton *speakBtn; //扬声器按钮
@property(nonatomic, strong) UIButton *smallBtn; //小屏按钮

@property (nonatomic, copy)NSString *callNumber;
@property (nonatomic, assign)BOOL isLaiDian;

@end

@implementation SHVideoView

- (instancetype)initWithIncoming:(NSString *)name {
    if (self = [super init]) {
        self.callNumber = name;
//        [CallApi setDelegate:self];
        [self setupSubviews];
        [ CallApi setRemoteVideoView:self.videoView andLocal:self.localVideoView];
    }
    return self;
}


- (void)setupSubviews {
    [self addSubview:self.videoView];
    [self addSubview:self.localVideoView];
    
    [self bringSubviewToFront:self.videoView];
    [self bringSubviewToFront:self.localVideoView];
    
    
    [self addSubview:self.cutoverCameraBtn];
    [self addSubview:self.muteBtn];
    
    [self addSubview:self.hangupBtn];
    [self addSubview:self.speakBtn];
    
    // localVideoView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.localVideoView
                                                          attribute:NSLayoutAttributeLeft
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeLeft
                                                         multiplier:1
                                                           constant:30]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.localVideoView
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeTop
                                                         multiplier:1
                                                           constant:30]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.localVideoView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:100]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.localVideoView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:200]];
    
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
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
                                                          attribute:NSLayoutAttributeWidth
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeWidth
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
                                                          attribute:NSLayoutAttributeHeight
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeHeight
                                                         multiplier:1
                                                           constant:0]];
    
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
//                                                          attribute:NSLayoutAttributeCenterX
//                                                          relatedBy:NSLayoutRelationEqual
//                                                             toItem:self
//                                                          attribute:NSLayoutAttributeCenterX
//                                                         multiplier:1
//                                                           constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
//                                                          attribute:NSLayoutAttributeCenterY
//                                                          relatedBy:NSLayoutRelationEqual
//                                                             toItem:self
//                                                          attribute:NSLayoutAttributeCenterY
//                                                         multiplier:1
//                                                           constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
//                                                     attribute:NSLayoutAttributeWidth
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:100]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.videoView
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:100]];
    
    
    // cutoverCameraBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                          attribute:NSLayoutAttributeRight
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeRight
                                                         multiplier:1
                                                           constant:-30]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeTop
                                                         multiplier:1
                                                           constant:30]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cutoverCameraBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];
 

    // muteBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtn
                                                          attribute:NSLayoutAttributeLeft
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeLeft
                                                         multiplier:1
                                                           constant:30]];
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
                                                      constant:40]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.muteBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];
 

    // hangupBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                          attribute:NSLayoutAttributeCenterX
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeCenterX
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                          attribute:NSLayoutAttributeBottom
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:-100]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hangupBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];
    // speakBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtn
                                                          attribute:NSLayoutAttributeRight
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeRight
                                                         multiplier:1
                                                           constant:-30]];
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
                                                      constant:40]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.speakBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];


}
#pragma mark - getter
//挂断
- (UIButton *)hangupBtn {
    if (!_hangupBtn) {
        _hangupBtn = [[UIButton alloc] init];
        _hangupBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [_hangupBtn setTitle:@"挂断" forState:UIControlStateNormal];
        [_hangupBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        _hangupBtn.layer.masksToBounds = YES;
        _hangupBtn.layer.cornerRadius = 20.0;
        _hangupBtn.backgroundColor = [UIColor redColor];
        [_hangupBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_hangupBtn addTarget:self
                          action:@selector(hangupBtnTouched:)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _hangupBtn;
}

//静音
- (UIButton *)muteBtn {
    if (!_muteBtn) {
        _muteBtn = [[UIButton alloc] init];
        _muteBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [_muteBtn setTitle:@"静音" forState:UIControlStateNormal];
        [_muteBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        _muteBtn.layer.masksToBounds = YES;
        _muteBtn.layer.cornerRadius = 20.0;
        _muteBtn.backgroundColor = [UIColor redColor];
        [_muteBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_muteBtn addTarget:self
                          action:@selector(muteBtnTouched:)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _muteBtn;
}

//切换摄像头
- (UIButton *)cutoverCameraBtn {
    if (!_cutoverCameraBtn) {
        _cutoverCameraBtn = [[UIButton alloc] init];
        _cutoverCameraBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [_cutoverCameraBtn setTitle:@"翻转" forState:UIControlStateNormal];
        [_cutoverCameraBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        _cutoverCameraBtn.layer.masksToBounds = YES;
        _cutoverCameraBtn.layer.cornerRadius = 20.0;
        _cutoverCameraBtn.backgroundColor = [UIColor redColor];
        [_cutoverCameraBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_cutoverCameraBtn addTarget:self
                              action:@selector(cutoverCameraBtnTouced:)
                    forControlEvents:UIControlEventTouchUpInside];
    }
    return _cutoverCameraBtn;
}

//切换扬声器
- (UIButton *)speakBtn {
    if (!_speakBtn) {
        _speakBtn = [[UIButton alloc] init];
        _speakBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [_speakBtn setTitle:@"免提" forState:UIControlStateNormal];
        [_speakBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        _speakBtn.layer.masksToBounds = YES;
        _speakBtn.layer.cornerRadius = 20.0;
        _speakBtn.backgroundColor = [UIColor redColor];
        [_speakBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_speakBtn addTarget:self
                      action:@selector(handsfreeBtnTouched:)
                    forControlEvents:UIControlEventTouchUpInside];
    }
    return _speakBtn;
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
        _localVideoView.translatesAutoresizingMaskIntoConstraints = NO;
        _localVideoView.backgroundColor = [UIColor clearColor];
        _localVideoView.layer.masksToBounds = YES;
        _localVideoView.layer.cornerRadius = 5.0;
        _localVideoView.delegate = self;
        _localVideoView.userInteractionEnabled = YES;
        
    }
    return _localVideoView;
}


#pragma mark - UI response method
- (void)muteBtnTouched:(id)sender {
    NSLog(@"静音按钮点击");
    UIButton *btn = (UIButton *)sender;
    [CallApi setMuted:btn.isSelected];
    [btn setSelected:!btn.isSelected];
}

- (void)hangupBtnTouched:(id)sender {
    NSLog(@"挂断按钮");
//    [sJXReminder stopRepeatPlay];
//    [ICallManager hangup];
//    if (_callType == JXCallTypeVideo) {
//        [self setHiddenOptionBtn:NO];
//    }
    [CallApi terminateCall];
    [self popself];
    
}

// FIXME:免提打开扬声器
- (void)handsfreeBtnTouched:(id)sender {
    UIButton *btn = (UIButton *)sender;
    [CallApi enableSpeaker:btn.selected];
    [btn setSelected:!btn.isSelected];
}





- (void)cutoverCameraBtnTouced:(id)sender {
    NSLog(@"切换摄像头");
    UIButton *btn = (UIButton *)sender;
    [CallApi switchCamera];
    [btn setSelected:!btn.isSelected];
}




//#pragma mark -HYCalldalegate
///* 通知呼叫状态事件信息 */
//- (void)onCallState:(CallInfo *)callInfo {
//
//}
//
///* 通知注册状态事件信息 */
//- (void)onRegisterState:(RegInfo *)regInfo {
//
//}
//
///* 呼叫接通后，通知当前通话的网络状态 */
//- (void)onCallStatString:(NSString*)callStat {
//
//}
//
///* 通知呼叫来电事件信息 */
//- (void)onCallComing:(BOOL )isVideo callInfo:(CallInfo *)callInfo {
//
//}
//
                                                                   

#pragma mark -jietong
- (void)makePhoneCall {
    NSLog(@"%@", self.callNumber);
    if(!self.callNumber || self.callNumber.length <= 0){
    }
    else{
#if TARGET_OS_IPHONE
        [CallApi enableSpeaker:NO];
#endif
        [CallApi makeCall:self.callNumber];
    }
}

- (void)jietongPhoneCall {
    [CallApi acceptCall];
}

#pragma mark - JXVideoViewDelegate
- (void)videoView:(RTCEAGLVideoView*)videoView didChangeVideoSize:(CGSize)size {

}

- (void)popself {
    [sJXHUD hideHUD];
    [[JXHUD sharedHUD] showMessage:@"通话已挂断成功" duration:0.8 inView:self];
    self.hidden = YES;
//    [CallApi removeDelegate:self];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.9 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [self.navigati/*o*/nController popViewControllerAnimated:YES];
    });

}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end

