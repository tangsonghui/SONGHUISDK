/*
 *  Copyright 2014 The WebRTC Project Authors. All rights reserved.
 *
 *  Use of this source code is governed by a BSD-style license
 *  that can be found in the LICENSE file in the root of the source
 *  tree. An additional intellectual property rights grant can be found
 *  in the file PATENTS.  All contributing project authors may
 *  be found in the AUTHORS file in the root of the source tree.
 */

#import "ARDAppClient.h"
#ifndef UNDER_SIMULATOR

#import "RTCPeerConnection.h"


@class RTCPeerConnectionFactory;

@interface ARDAppClient () <RTCPeerConnectionDelegate>

// All properties should only be mutated from the main queue.
@property(nonatomic, strong) RTCPeerConnection *peerConnection;
@property(nonatomic, strong) RTCPeerConnectionFactory *factory;
@property(nonatomic, strong) NSMutableArray *remoteCandidates;
@property(nonatomic, strong) NSMutableArray *localCandidates;
@property(nonatomic, strong) RTCSessionDescription *localSdp;

@property(nonatomic, assign) BOOL hasReceivedSdp;
@property(nonatomic, assign) BOOL isInitiator;

@property(nonatomic, strong)
    RTCMediaConstraints *defaultPeerConnectionConstraints;

@end
#endif
