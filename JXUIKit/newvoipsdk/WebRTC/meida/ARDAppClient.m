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

#import "ARDAppClient+Internal.h"

#import "RTCAVFoundationVideoSource.h"
#import "RTCFileLogger.h"
#import "RTCICEServer.h"
#import "RTCLogging.h"
#import "RTCMediaConstraints.h"
#import "RTCMediaStream.h"
#import "RTCPeerConnectionFactory.h"
#import "RTCRtpSender.h"
//#import "RTCPair.h"
#import "RTCPeerConnection.h"
#import "RTCVideoCapturer.h"
#import "RTCAudioTrack.h"
#import "RTCDtmfSender.h"
#import "RTCConfiguration.h"
#import "RTCSSLAdapter.h"
#import "ARDSDPUtils.h"
#import <AVFoundation/AVCaptureSession.h>

static NSString * const kARDAppClientErrorDomain = @"ARDAppClient";
static NSInteger const kARDAppClientErrorCreateSDP = -1;
static NSInteger const kARDAppClientErrorSetSDP = -2;

#define WEAKSELF typeof(self) __weak weakSelf = self;
// We need a proxy to NSTimer because it causes a strong retain cycle. When
// using the proxy, |invalidate| must be called before it properly deallocs.
@interface ARDTimerProxy : NSObject

- (instancetype)initWithInterval:(NSTimeInterval)interval
                         repeats:(BOOL)repeats
                    timerHandler:(void (^)(void))timerHandler;
- (void)invalidate;

@end

@implementation ARDTimerProxy {
    NSTimer *_timer;
    void (^_timerHandler)(void);
}

- (instancetype)initWithInterval:(NSTimeInterval)interval
                         repeats:(BOOL)repeats
                    timerHandler:(void (^)(void))timerHandler {
    NSParameterAssert(timerHandler);
    if (self = [super init]) {
        _timerHandler = timerHandler;
        _timer = [NSTimer scheduledTimerWithTimeInterval:interval
                                                  target:self
                                                selector:@selector(timerDidFire:)
                                                userInfo:nil
                                                 repeats:repeats];
    }
    return self;
}

- (void)invalidate {
    [_timer invalidate];
}

- (void)timerDidFire:(NSTimer *)timer {
    _timerHandler();
}

@end

@implementation PCParameters

+ (PCParameters *)defaultClientParameters {
    PCParameters *ret = [[PCParameters alloc] init];
    ret.enableVideo = NO;
//    ret.enableVideo = YES;
    ret.disableEncryption = NO;
    ret.recvOnly = NO;
    ret.liteMode = NO;
    ret.videoWidth = 320;
    ret.videoHeight = 240;
    ret.videoFps = 15;
    ret.videoMaxBitrate = 0;
    ret.audioBitrate = 0;
    ret.videoCodec = @"VP8";
    ret.audioCodec = @"opus";
    ret.useIPv6 = NO;

    ret.preferAudioCodecs = [[NSMutableArray alloc] init];
    [ret.preferAudioCodecs addObject:[ret.audioCodec uppercaseString]];
    ret.preferVideoCodecs = [[NSMutableArray alloc] init];
    ret.fakeIPv6Domians = [[NSMutableDictionary alloc] init];

    return ret;
}

+(NSArray*) getAllSkipCodecs:(PCParameters*) param{
    NSMutableArray *skipCodecs = [[NSMutableArray alloc] init];
    [skipCodecs addObject:@"RED"];
    [skipCodecs addObject:@"RTX"];
    [skipCodecs addObject:@"ULPFEC"];
    [skipCodecs addObject:@"G722"];
    [skipCodecs addObject:@"CN"];
    [skipCodecs addObject:@"ISAC"];
    [skipCodecs addObject:@"OPUS"];
    [skipCodecs addObject:@"PCMU"];
    [skipCodecs addObject:@"PCMA"];
    [skipCodecs addObject:@"ILBC"];
    if(param.enableVideo){
        [skipCodecs addObject:@"H264"];
        [skipCodecs addObject:@"VP8"];
    }
    for(NSString *codec in param.preferAudioCodecs){
        [skipCodecs removeObject:codec.uppercaseString];
    }
    return skipCodecs;
}

@end

@implementation ARDAppClient {
    PCParameters *_clientConfig;
    NSArray *_iceServers;
    RTCFileLogger *_fileLogger;
    ARDTimerProxy *_statsTimer;
    BOOL _isClosed;
    RTCAudioTrack *_localAudioTrack;
    RTCVideoTrack *_localVideoTrack;
    RTCDtmfSender *_dtmfSender;
}

static BOOL _sslInitialized = NO;

- (instancetype)initWithDelegate:(id<ARDAppClientDelegate>)delegate {
    if (self = [super init]) {
        if (!_sslInitialized) {
            RTCInitializeSSL();
            _sslInitialized = YES;
            RTCSetMinDebugLogLevel(RTCLoggingSeverityError);
        }
        _delegate = delegate;
        _fileLogger = [[RTCFileLogger alloc] init];
        [_fileLogger start];

        _localCandidates = [NSMutableArray array];
        _clientConfig = [PCParameters defaultClientParameters];
    }
    return self;
}

- (void)setShouldGetStats:(BOOL)shouldGetStats {
  if (_shouldGetStats == shouldGetStats) {
    return;
  }
  if (shouldGetStats) {
    __weak ARDAppClient *weakSelf = self;
    _statsTimer = [[ARDTimerProxy alloc] initWithInterval:1
                                                  repeats:YES
                                             timerHandler:^{
      ARDAppClient *strongSelf = weakSelf;
      [strongSelf.peerConnection statsForTrack:nil
                              statsOutputLevel:RTCStatsOutputLevelDebug
                             completionHandler:^(NSArray *stats) {
        dispatch_async(dispatch_get_main_queue(), ^{
          ARDAppClient *strongSelf = weakSelf;
          [strongSelf.delegate appClient:strongSelf didGetStats:stats];
        });
      }];
    }];
  } else {
    [_statsTimer invalidate];
    _statsTimer = nil;
  }
  _shouldGetStats = shouldGetStats;
}

- (void)openWithConfig:(PCParameters *)config
            iceServers:(NSArray*) servers {
    if (config) {
        _clientConfig = config;
    }
    if (servers) {
        _iceServers = [servers copy];
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        _isClosed = NO;
    });
}

- (void)close {
    WEAKSELF;
    dispatch_async(dispatch_get_main_queue(), ^{
        weakSelf.shouldGetStats = NO;
        weakSelf.isInitiator = NO;
        weakSelf.hasReceivedSdp = NO;
        weakSelf.remoteCandidates = nil;
        weakSelf.localCandidates = [NSMutableArray array];
        _localAudioTrack = nil;
        _localVideoTrack = nil;
        _dtmfSender = nil;

        if (!_isClosed) {
            [weakSelf.delegate appClientDidClosed:self];
        }
        _isClosed = YES;
        weakSelf.peerConnection = nil;
        weakSelf.factory = nil;
    });
}

- (void)enableVideo:(BOOL)enable {
    _clientConfig.enableVideo = enable;
}
- (void)createOffer {
//    dispatch_async(dispatch_get_main_queue(), ^{
    
    _isInitiator = YES;
    [self createPeerConnection];
    // Create media stream and add it to the peer connection.
    if (!_clientConfig.recvOnly) {
        RTCMediaStream *localStream = [self createLocalMediaStream];
        [_peerConnection addStream:localStream];
    }
    __weak ARDAppClient *weakSelf = self;
    [_peerConnection offerForConstraints:[self defaultOfferConstraints]
                       completionHandler:^(RTCSessionDescription *sdp,
                                           NSError *error) {
                           ARDAppClient *strongSelf = weakSelf;
                           [strongSelf peerConnection:strongSelf.peerConnection
                          didCreateSessionDescription:sdp
                                                error:error];
                       }];
//    });
}

- (void)createAnswer {
    WEAKSELF;
    dispatch_async(dispatch_get_main_queue(), ^{
        _isInitiator = NO;
        // Create media stream and add it to the peer connection.
//        if (!_clientConfig.recvOnly) {
            RTCMediaStream *localStream = [self createLocalMediaStream];
            [_peerConnection addStream:localStream];
//        }
        RTCMediaConstraints *constraints = [self defaultAnswerConstraints];
        __weak ARDAppClient *weakSelf = self;
        [_peerConnection answerForConstraints:constraints
                            completionHandler:^(RTCSessionDescription *sdp,
                                                NSError *error) {
                                ARDAppClient *strongSelf = weakSelf;
                                [strongSelf peerConnection:strongSelf.peerConnection
                               didCreateSessionDescription:sdp
                                                     error:error];
                            }];
        //        [_peerConnection createAnswerWithDelegate:self
        //                                      constraints:[self defaultAnswerConstraints]];
    });
}

- (void)setRemoteOffer:(RTCSessionDescription *)remoteOffer {
    dispatch_async(dispatch_get_main_queue(), ^{
        RTCSessionDescription *sdp = remoteOffer;
        if ([_clientConfig.videoCodec isEqualToString:@"H264"]) {
            sdp = [ARDSDPUtils descriptionForDescription:remoteOffer
                                     preferredVideoCodec:@"H264"];
        }
        if (_clientConfig.audioBitrate > 0) {
            sdp = [ARDSDPUtils descriptionFor:sdp
                                   setBitrate:_clientConfig.audioBitrate
                                     forCodec:@"opus"
                                      isVideo:NO];
        }
        if (_clientConfig.enableVideo && _clientConfig.videoMaxBitrate > 0) {
            sdp = [ARDSDPUtils descriptionFor:sdp
                                   setBitrate:_clientConfig.videoMaxBitrate
                                     forCodec:@"VP8"
                                      isVideo:YES];
            sdp = [ARDSDPUtils descriptionFor:sdp
                                   setBitrate:_clientConfig.videoMaxBitrate
                                     forCodec:@"H264"
                                      isVideo:YES];
        }

        //sdp = [ARDSDPUtils skipCodecsForSdp:sdp codecs:  [PCParameters getAllSkipCodecs: _clientConfig]];
        if (_clientConfig.liteMode) {
            sdp = [ARDSDPUtils liteMode:sdp isRemote:YES fakeIPv6Array:_clientConfig.fakeIPv6Domians];
        }
        [self createPeerConnection];
        __weak ARDAppClient *weakSelf = self;
        [_peerConnection setRemoteDescription:sdp
                            completionHandler:^(NSError *error) {
                                ARDAppClient *strongSelf = weakSelf;
                                [strongSelf peerConnection:strongSelf.peerConnection
                         didSetSessionDescriptionWithError:error];
                            }];
    });
}

- (void)addRemoteCandidate:(RTCIceCandidate *)candidate {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!_peerConnection || !candidate)
            return;

        if (_remoteCandidates) {
            [_remoteCandidates addObject:candidate];
        } else {
//            [_peerConnection addICECandidate:candidate];
        }
    });
}

- (void)enableAudioSource:(BOOL)enable {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!_peerConnection || !_localAudioTrack)
            return;
        [_localAudioTrack setIsEnabled:enable];
    });
}

- (void)sendDTMF:(NSString *)tone {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!_peerConnection || ![tone length] || !_localAudioTrack)
            return;
        if (!_dtmfSender) {
            _dtmfSender = [_peerConnection
                           createDtmfSenderWithAudioTrack:_localAudioTrack];
        }
        [_dtmfSender sendTones:tone];
    });
}

#pragma mark - Private

- (void)createPeerConnection {
    if (!_factory) {
        _factory = [[RTCPeerConnectionFactory alloc] init];
        RTCOptions *options = [[RTCOptions alloc] init];
        if (_clientConfig.disableEncryption) {
            options.disableEncryption = YES;
        }
        options.networkIgnoreMask = 0;
        [_factory setOptions:options];
    }
    if (_peerConnection) {
        return;
    }
    NSLog(@"把ice服务器加入connection");
    RTCMediaConstraints *constraints = [self defaultPeerConnectionConstraints];
    RTCConfiguration *config = [[RTCConfiguration alloc] init];
    
    config.iceServers = _iceServers;
    config.tcpCandidatePolicy = RTCTcpCandidatePolicyDisabled;
    config.bundlePolicy = RTCBundlePolicyBalanced;
    config.iceTransportPolicy = RTCIceTransportPolicyRelay;
    _peerConnection = [_factory peerConnectionWithConfiguration:config
                                                    constraints:constraints
                                                       delegate:self];
}

- (void)drainCandidatesIfReady {
    if (!_peerConnection || !_hasReceivedSdp) {
        return;
    }
    for (RTCIceCandidate *candidate in _remoteCandidates) {
        [_peerConnection addIceCandidate:candidate];
    }
    _remoteCandidates = nil;
}

- (RTCMediaStream *)createLocalMediaStream {
    RTCMediaStream* localStream = [_factory mediaStreamWithStreamId:@"PCMS"];
    if (_clientConfig.enableVideo) {
        RTCVideoTrack* localVideoTrack = [self createLocalVideoTrack];
        if (localVideoTrack) {
            [localStream addVideoTrack:localVideoTrack];
            [_delegate appClient:self didReceiveLocalVideoTrack:localVideoTrack];
            _localVideoTrack = localVideoTrack;
        }
    }
    _localAudioTrack = [_factory audioTrackWithTrackId:@"PCMSa0"];
    [localStream addAudioTrack:_localAudioTrack];
    return localStream;
}

- (RTCVideoTrack *)createLocalVideoTrack {
    RTCVideoTrack* localVideoTrack = nil;
    // The iOS simulator doesn't provide any sort of camera capture
    // support or emulation (http://goo.gl/rHAnC1) so don't bother
    // trying to open a local stream.
    // TODO(tkchin): local video capture for OSX. See
    // https://code.google.com/p/webrtc/issues/detail?id=3417.
//#if !UNDER_SIMULATOR && TARGET_OS_IPHONE && HAVE_WEBRTC_VIDEO
    RTCMediaConstraints *mediaConstraints = [self defaultMediaStreamConstraints];

    RTCAVFoundationVideoSource *source =
    [_factory avFoundationVideoSourceWithConstraints:mediaConstraints];
    localVideoTrack =
    [_factory videoTrackWithSource:source
                           trackId:@"PCMSv0"];
//#endif
    return localVideoTrack;
}

#pragma mark - RTCPeerConnectionDelegate
// Callbacks for this delegate occur on non-main thread and need to be
// dispatched back to main queue as needed.

- (void)peerConnection:(RTCPeerConnection *)peerConnection
    didChangeSignalingState:(RTCSignalingState)stateChanged {
    RTCLog(@"Signaling state changed: %ld", (long)stateChanged);
    NSLog(@"Signaling state changed: %ld", (long)stateChanged);
}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
          didAddStream:(RTCMediaStream *)stream {
  dispatch_async(dispatch_get_main_queue(), ^{
      RTCLog(@"Received %lu video tracks and %lu audio tracks",
        (unsigned long)stream.videoTracks.count,
        (unsigned long)stream.audioTracks.count);
      NSLog(@"Received %lu video tracks and %lu audio tracks",
            (unsigned long)stream.videoTracks.count,
            (unsigned long)stream.audioTracks.count);
      
    if (stream.videoTracks.count) {
      RTCVideoTrack *videoTrack = stream.videoTracks[0];
      [_delegate appClient:self didReceiveRemoteVideoTrack:videoTrack];
    }
  });
}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
       didRemoveStream:(RTCMediaStream *)stream {
    RTCLog(@"Stream was removed.");
    NSLog(@"Stream was removed.");
}

- (void)peerConnectionShouldNegotiate:(RTCPeerConnection *)peerConnection {
    RTCLog(@"WARNING: Renegotiation needed but unimplemented.");
    NSLog(@"WARNING: Renegotiation needed but unimplemented.");
}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
    didChangeIceConnectionState:(RTCIceConnectionState)newState {
    NSDate *currentDate = [NSDate date];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    NSString *dateString = [formatter stringFromDate:currentDate];
    RTCLog(@"[RTCIceConnectionState] ICE State Changed: %ld", (long)newState);
    NSLog(@"%@ [RTCIceConnectionState] ICE State Changed: %ld", dateString,(long)newState);
    if (newState == RTCIceConnectionStateConnected) {
        NSLog(@"RTCIceConnectionStateConnected");
    } else if (newState == RTCIceConnectionStateChecking) {
        NSLog(@"RTCIceConnectionStateChecking");
    }else if (newState == RTCIceConnectionStateNew) {
        NSLog(@"RTCIceConnectionStateNew");
    }else if (newState == RTCIceConnectionStateCompleted) {
        NSLog(@"RTCIceConnectionStateCompleted");
    }else if (newState == RTCIceConnectionStateFailed) {
        NSLog(@"RTCIceConnectionStateFailed");
    }else if (newState == RTCIceConnectionStateDisconnected) {
        NSLog(@"RTCIceConnectionStateDisconnected");
    }else if (newState == RTCIceConnectionStateClosed) {
        NSLog(@"RTCIceConnectionStateClosed");
    }
    WEAKSELF;
    //  dispatch_async(dispatch_get_main_queue(), ^{//20250422,取消异步 松辉
        if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(appClient:didChangeConnectionState:)]) {
            [weakSelf.delegate appClient:self didChangeConnectionState:newState];
        }
    //    [weakSelf.delegate appClient:self didChangeConnectionState:newState];
    //  });
}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
    didChangeIceGatheringState:(RTCIceGatheringState)newState {
    NSDate *currentDate = [NSDate date];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    NSString *dateString = [formatter stringFromDate:currentDate];
    RTCLog(@"[RTCIceGatheringState] ICE State Changed: %ld", (long)newState);
    NSLog(@"%@ [RTCIceGatheringState] ICE State Changed: %ld",dateString, (long)newState);
    if (newState == RTCIceGatheringStateNew) {
        NSLog(@"RTCIceGatheringStateNew");
    } else if (newState == RTCIceGatheringStateGathering) {
        NSLog(@"RTCIceGatheringStateGathering");
    }else if (newState == RTCIceGatheringStateComplete) {
        NSLog(@"RTCIceGatheringStateComplete");
    }

//    if (newState == RTCIceGatheringStateComplete) {//暂时注释20241210松辉
//    if (_localCandidates.count) {
////        _localSdp = [ARDSDPUtils descriptionFor:_localSdp
////                                 withCandidates:_localCandidates];
//        NSLog(@"sdp.sdp6=%@",_localSdp.sdp);
//        //if (_clientConfig.liteMode) {
////            [_delegate appClient:self didCreateLocalOffer:_localSdp];
//        //}
////    }
//    }
//
}

//- (void)peerConnection:(RTCPeerConnection *)peerConnection
//       didGenerateIceCandidate:(RTCIceCandidate *)candidate {
//    dispatch_async(dispatch_get_main_queue(), ^{
//        [_localCandidates addObject:candidate];
//        [_delegate appClient:self didCreateIceCandidate:candidate];
//    });
//}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
       didGenerateIceCandidate:(RTCIceCandidate *)candidate {
    WEAKSELF;
    dispatch_async(dispatch_get_main_queue(), ^{
        NSArray *words2 = [candidate.sdp componentsSeparatedByString:@" "];
        NSString *ip = (NSString *)[words2 objectAtIndex:4];
        NSString *relay = (NSString *)[words2 objectAtIndex:7];
        NSLog(@"ip = %@",ip);
        NSLog(@"relay = %@",relay);
        if ([ip containsString:@":"]) {
            //是ipv6的
            NSLog(@"是ipv6的");
        } else if ([ip containsString:@"."] && [relay containsString:@"relay"]) {
            //是ipv4的
            NSLog(@"是ipv4的");
            NSLog(@"是relay的");
            
            [weakSelf.localCandidates addObject:candidate];
            [weakSelf.delegate appClient:self didCreateIceCandidate:candidate];
            
        }
          
            
//
            NSLog(@"candidate.description=%@,sdpMid=%@,sdp=%@,serverUrl=%@,sdpMLineIndex=%d",candidate.description,candidate.sdpMid,candidate.sdp,candidate.serverUrl,candidate.sdpMLineIndex);
        
        
        //有一个视频的candidate和一个语音的candidate就可以进行视频通话。有一个语音的candidate就可以进行语音通话
        BOOL hasVideoCandidate = false;
        BOOL hasAudioCandidate = false;
        for (RTCIceCandidate *localCandidate in weakSelf.localCandidates) {
            if (localCandidate.sdpMLineIndex == 1) {
                hasVideoCandidate = YES;
            }else if (localCandidate.sdpMLineIndex == 0) {
                hasAudioCandidate = YES;
            }
        }
        
        if (hasAudioCandidate && hasVideoCandidate && _clientConfig.enableVideo == YES) {
            //视频通话
            weakSelf.localSdp = [ARDSDPUtils descriptionFor:weakSelf.localSdp
                                     withCandidates:weakSelf.localCandidates];
            NSLog(@"sdp.sdp7=%@",weakSelf.localSdp.sdp);
                [weakSelf.delegate appClient:weakSelf didCreateLocalOffer:weakSelf.localSdp];
            hasVideoCandidate = NO;
            hasAudioCandidate = NO;
            return;
        }
        
        if (hasAudioCandidate && !hasVideoCandidate && _clientConfig.enableVideo == NO) {
            //语音通话
            weakSelf.localSdp = [ARDSDPUtils descriptionFor:weakSelf.localSdp
                                     withCandidates:weakSelf.localCandidates];
            NSLog(@"sdp.sdp8=%@",_localSdp.sdp);
                [weakSelf.delegate appClient:weakSelf didCreateLocalOffer:weakSelf.localSdp];
            hasVideoCandidate = NO;
            hasAudioCandidate = NO;
            return;
        }
    

    });
}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
    didRemoveIceCandidates:(NSArray<RTCIceCandidate *> *)candidates {
}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
    didOpenDataChannel:(RTCDataChannel *)dataChannel {
}

#pragma mark - RTCSessionDescriptionDelegate
// Callbacks for this delegate occur on non-main thread and need to be
// dispatched back to main queue as needed.

- (void)peerConnection:(RTCPeerConnection *)peerConnection
didCreateSessionDescription:(RTCSessionDescription *)sdp
                 error:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSLog(@"sdp.sdp=%@",sdp.sdp);
        if (error) {
            RTCLogError(@"Failed to create session description. Error: %@", error);
            NSLog(@"Failed to create session description. Error: %@", error);
            [self close];
            NSDictionary *userInfo =
                @{NSLocalizedDescriptionKey: @"Failed to create session description."};
            NSError *sdpError =
            [[NSError alloc] initWithDomain:kARDAppClientErrorDomain
                                       code:kARDAppClientErrorCreateSDP
                                   userInfo:userInfo];
            [_delegate appClient:self didError:sdpError];
            return;
        }
        // Prefer H264 if available.
        if ([_clientConfig.videoCodec isEqualToString:@"H264"]) {
            _localSdp = [ARDSDPUtils descriptionForDescription:sdp
                                           preferredVideoCodec:@"H264"];
            NSLog(@"sdp2.sdp=%@",_localSdp.sdp);
        }

        if(_clientConfig.liteMode) {
            _localSdp = [ARDSDPUtils liteMode:sdp isRemote:NO fakeIPv6Array:nil];
            NSLog(@"sdp3.sdp=%@",_localSdp.sdp);
        } else {
            _localSdp = sdp;
            NSLog(@"sdp4.sdp=%@",_localSdp.sdp);
        }
//        _localSdp = [ARDSDPUtils skipCodecsForSdp:_localSdp codecs: [PCParameters getAllSkipCodecs: _clientConfig]];

//        if([_clientConfig.preferAudioCodecs count] > 1)
//            for(NSString *codec in _clientConfig.preferAudioCodecs)
//                [ARDSDPUtils preferCodec:codec andOriSdp:_localSdp andIsAudio:YES];
//        if(_clientConfig.enableVideo && [_clientConfig.preferVideoCodecs count] > 1){
//            for(NSString *codec in _clientConfig.preferVideoCodecs)
//                [ARDSDPUtils preferCodec:codec andOriSdp:_localSdp andIsAudio:NO];
//        }

        __weak ARDAppClient *weakSelf = self;
        [_peerConnection setLocalDescription:_localSdp
                           completionHandler:^(NSError *error) {
                               ARDAppClient *strongSelf = weakSelf;
                               [strongSelf peerConnection:strongSelf.peerConnection
                        didSetSessionDescriptionWithError:error];
                           }];
    });
}

- (void)peerConnection:(RTCPeerConnection *)peerConnection
didSetSessionDescriptionWithError:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (error) {
            RTCLogError(@"Failed to set session description. Error: %@", error);
            NSLog(@"Failed to set session description. Error: %@", error);
            [self close];
            NSDictionary *userInfo =
                @{NSLocalizedDescriptionKey: @"Failed to set session description."};
            NSError *sdpError =
            [[NSError alloc] initWithDomain:kARDAppClientErrorDomain
                                       code:kARDAppClientErrorSetSDP
                                   userInfo:userInfo];
            [_delegate appClient:self didError:sdpError];
            return;
        }
        if (!_peerConnection) {
            return;
        }

        if (_isInitiator) {
            if (_peerConnection.remoteDescription) {
                [self drainCandidatesIfReady];
            } else if (!_clientConfig.liteMode) {
                // [_delegate appClient:self didCreateLocalOffer:_localSdp];
            }
        } else {
            if (_peerConnection.localDescription) {
                if (!_clientConfig.liteMode) {
                    //[_delegate appClient:self didCreateLocalOffer:_localSdp];
                }
                [self drainCandidatesIfReady];
            } else {
                [_delegate appClientDidSetRemoteOffer:self];
                RTCLogInfo(@"Remote SDP set OK!");
                NSLog(@"Remote SDP set OK!");
            }
        }
    });
}

#pragma mark - Defaults

- (RTCMediaConstraints *)defaultMediaStreamConstraints {
    NSDictionary *videoConstraints = nil;
    RTCMediaConstraints* constraints =
    [[RTCMediaConstraints alloc]
     initWithMandatoryConstraints:videoConstraints
     optionalConstraints:nil];
    return constraints;
}

- (RTCMediaConstraints *)defaultAnswerConstraints {
    return [self defaultOfferConstraints];
}

- (RTCMediaConstraints *)defaultOfferConstraints {
    NSDictionary *mandatoryConstraints =
    @{
      @"VoiceActivityDetection" :@"true",
      @"googUseRtpMUX":(_clientConfig.liteMode ? @"false":@"true"),
      @"OfferToReceiveAudio" :@"true",
      @"OfferToReceiveVideo": (_clientConfig.enableVideo ? @"true":@"false")
      };
    RTCMediaConstraints* constraints =
    [[RTCMediaConstraints alloc]
     initWithMandatoryConstraints:mandatoryConstraints
     optionalConstraints:nil];
    return constraints;
}

- (RTCMediaConstraints *)defaultPeerConnectionConstraints {
    if (_defaultPeerConnectionConstraints) {
        return _defaultPeerConnectionConstraints;
    }
    NSDictionary *optionalConstraints =
    @{
      @"DtlsSrtpKeyAgreement" :@"true",
      @"googIPV6" :@"false",
      @"RtpDataChannels" :@"false"
      };
    RTCMediaConstraints* constraints =
    [[RTCMediaConstraints alloc]
     initWithMandatoryConstraints:nil
     optionalConstraints:optionalConstraints];
    return constraints;
}

@end

#endif
