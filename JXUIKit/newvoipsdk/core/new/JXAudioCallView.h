//
//  JXAudioCallView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, JXCallStatus) {
    JXCallStatusRecieveAudioCall,    ///<收到音频呼叫
    JXCallStatusAudioConnecting,     ///<正在音频通话
    JXCallStatusAudioCalling,        ///<发出音频呼叫

    JXCallStatusRecieveVideoCall,    ///<收到视频呼叫
    JXCallStatusVideoConnecting,     ///<视屏通话中
    JXCallStatusVideoCalling,        ///<正在视屏呼叫
};

typedef NS_ENUM(NSInteger, SLCallType) {
    //
    SLCallTypeAudio,
    SLCallTypeVideo,
    SLCallTypeAudioConf,
    SLCallTypeVideoConf,
};

@protocol JXAudioCallViewDelegate<NSObject>

- (void)hangupWithDuration:(int)duration withReason:(NSString *)reason;

- (void)smallBtnClickWithDuration:(int)duration;

- (void)audioCallConnectTimeUpdate:(NSString *)time;

@end
@interface JXAudioCallView : UIView

@property(nonatomic, strong) UIView *localVideocallView;
@property(nonatomic, weak) id<JXAudioCallViewDelegate> delegate;
@property(nonatomic, copy) NSString *agentNickName;

- (instancetype)initWithOutgoing:(NSString *)name andType:(SLCallType)type;

- (instancetype)initWithIncoming:(NSString *)name andType:(SLCallType)type;

- (void)setup;

- (void)makePhoneCall;

@end

NS_ASSUME_NONNULL_END
