/*
 *  Copyright 2014 The WebRTC Project Authors. All rights reserved.
 *
 *  Use of this source code is governed by a BSD-style license
 *  that can be found in the LICENSE file in the root of the source
 *  tree. An additional intellectual property rights grant can be found
 *  in the file PATENTS.  All contributing project authors may
 *  be found in the AUTHORS file in the root of the source tree.
 */

#import "ARDUtilities.h"

#ifndef UNDER_SIMULATOR
#import <Foundation/Foundation.h>

#import "RTCPeerConnection.h"
#import "RTCVideoTrack.h"
#import "RTCSessionDescription.h"
#import "RTCIceCandidate.h"
#import "RTCPeerConnection.h"

@class ARDAppClient;
// The delegate is informed of pertinent events and will be called on the
// main queue.
@protocol ARDAppClientDelegate <NSObject>

- (void)appClient:(ARDAppClient *)client
    didChangeConnectionState:(RTCIceConnectionState)state;

- (void)appClient:(ARDAppClient *)client
    didCreateLocalOffer:(RTCSessionDescription *)offer;

- (void)appClientDidSetRemoteOffer:(ARDAppClient *)client;

- (void)appClient:(ARDAppClient *)client
    didCreateIceCandidate:(RTCIceCandidate *)candidate;

- (void)appClient:(ARDAppClient *)client
    didReceiveLocalVideoTrack:(RTCVideoTrack *)localVideoTrack;

- (void)appClient:(ARDAppClient *)client
    didReceiveRemoteVideoTrack:(RTCVideoTrack *)remoteVideoTrack;

- (void)appClient:(ARDAppClient *)client
         didError:(NSError *)error;

- (void)appClient:(ARDAppClient *)client
      didGetStats:(NSArray *)stats;

- (void)appClientDidClosed:(ARDAppClient *)client;

@end

@interface PCParameters : NSObject

@property(nonatomic, assign) BOOL enableVideo;
@property(nonatomic, assign) BOOL disableEncryption;
@property(nonatomic, assign) BOOL recvOnly;
@property(nonatomic, assign) BOOL liteMode;
@property(nonatomic, assign) int videoWidth;
@property(nonatomic, assign) int videoHeight;
@property(nonatomic, assign) int videoFps;
@property(nonatomic, assign) int videoMaxBitrate;
@property(nonatomic, assign) int audioBitrate;
@property(nonatomic, copy) NSString *videoCodec;
@property(nonatomic, copy) NSString *audioCodec;
@property(nonatomic, strong) NSMutableArray *preferAudioCodecs;
@property(nonatomic, strong) NSMutableArray *preferVideoCodecs;
@property(nonatomic, assign) BOOL useIPv6;
@property(nonatomic, strong) NSMutableDictionary *fakeIPv6Domians;

+(PCParameters*) defaultClientParameters;
+(NSArray*) getAllSkipCodecs:(PCParameters*) param;
@end

@interface ARDAppClient : NSObject

// If |shouldGetStats| is true, stats will be reported in 1s intervals
@property(nonatomic, assign) BOOL shouldGetStats;
@property(nonatomic, weak) id<ARDAppClientDelegate> delegate;

- (instancetype)initWithDelegate:(id<ARDAppClientDelegate>)delegate;

- (void)openWithConfig:(PCParameters *)config iceServers:(NSArray *)servers;

- (void)close;

- (void)createOffer;

- (void)createAnswer;

- (void)setRemoteOffer:(RTCSessionDescription *)remoteOffer;

- (void)addRemoteCandidate:(RTCIceCandidate *)candidate;

- (void)sendDTMF:(NSString *)tone;

- (void)enableAudioSource:(BOOL)enabe;

- (void)enableVideo:(BOOL)enable;

@end

#endif
