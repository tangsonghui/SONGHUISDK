//
//  JXVideoCallView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/28.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "RTCEAGLVideoView.h"
NS_ASSUME_NONNULL_BEGIN
@protocol JXVideoCallViewDelegate<NSObject>

- (void)videoHangupWithDuration:(int)duration withReason:(NSString *)reason;

- (void)smallBtnClick;


@end

@interface JXVideoCallView : UIView

@property(nonatomic, strong) RTCEAGLVideoView *videoView; //远程视频视图
@property(nonatomic, strong) RTCEAGLVideoView *localVideoView; //本地视频视图
@property(nonatomic, strong) UILabel *timeLabel; //时间label
@property(nonatomic, strong) UIButton *smallBtn; //小屏按钮

@property(nonatomic, strong) NSTimer *timer;    // 用于记录通话定时
@property(nonatomic, assign) int timeCount;
@property (nonatomic, assign)BOOL isLaiDian;

@property(nonatomic, weak) id<JXVideoCallViewDelegate> delegate;

- (instancetype)initWithName:(NSString *)name;

- (void)makePhoneCall;

- (void)jietongPhoneCall;

- (void)reset;

- (void)timerfire;

- (void)timerinvalidate;
@end

NS_ASSUME_NONNULL_END
