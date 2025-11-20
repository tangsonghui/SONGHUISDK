/*
 *  Copyright 2015 The WebRTC Project Authors. All rights reserved.
 *
 *  Use of this source code is governed by a BSD-style license
 *  that can be found in the LICENSE file in the root of the source
 *  tree. An additional intellectual property rights grant can be found
 *  in the file PATENTS.  All contributing project authors may
 *  be found in the AUTHORS file in the root of the source tree.
 */

#import "ARDSDPUtils.h"
#ifndef UNDER_SIMULATOR

#import "RTCLogging.h"
#import "RTCSessionDescription.h"
#import "RTCICECandidate.h"
#import <arpa/inet.h>

@implementation ARDSDPUtils

+(BOOL)isMatchedByRegex:(NSString*)ori andRegex:(NSString *)regex {
    NSRegularExpression *regexObject = [NSRegularExpression regularExpressionWithPattern:regex
                                                                                 options:0
                                                                                   error:nil];
    NSUInteger numberOfMatches = [regexObject numberOfMatchesInString:ori
                                                              options:0
                                                                range:NSMakeRange(0, [ori length])];
    return (numberOfMatches > 0);
}


+(NSString*)stringByReplacingOccurrencesOfRegex:(NSString*)ori
                                       andRegex:(NSString *)regex
                                     withString:(NSString *)replacement {
    NSString* newStr = [NSString stringWithString:ori];
    NSRegularExpression *regexObject = [NSRegularExpression regularExpressionWithPattern:regex
                                                                                 options:0
                                                                                   error:nil];
    newStr = [regexObject stringByReplacingMatchesInString:ori
                                                   options:0
                                                     range:NSMakeRange(0, [ori length])
                                              withTemplate:replacement];
    return newStr;
}


+ (RTCSessionDescription *)descriptionForDescription:(RTCSessionDescription *)description
                                 preferredVideoCodec:(NSString *)codec {
    NSString *sdpString = description.sdp;
    NSString *lineSeparator = @"\n";
    NSString *mLineSeparator = @" ";
    // Copied from PeerConnectionClient.java.
    // TODO(tkchin): Move this to a shared C++ file.
    NSMutableArray *lines =
    [NSMutableArray arrayWithArray:
     [sdpString componentsSeparatedByString:lineSeparator]];
    NSInteger mLineIndex = -1;
    NSString *codecRtpMap = nil;
    // a=rtpmap:<payload type> <encoding name>/<clock rate>
    // [/<encoding parameters>]
    NSString *pattern =
    [NSString stringWithFormat:@"^a=rtpmap:(\\d+) %@(/\\d+)+[\r]?$", codec];
    NSRegularExpression *regex =
    [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:nil];
    for (NSInteger i = 0; (i < lines.count) && (mLineIndex == -1 || !codecRtpMap);
         ++i) {
        NSString *line = lines[i];
        if ([line hasPrefix:@"m=video"]) {
            NSLog(@"有video");
            mLineIndex = i;
            continue;
        }
        NSTextCheckingResult *codecMatches =
        [regex firstMatchInString:line
                          options:0
                            range:NSMakeRange(0, line.length)];
        if (codecMatches) {
            codecRtpMap =
            [line substringWithRange:[codecMatches rangeAtIndex:1]];
            continue;
        }
    }
    if (mLineIndex == -1) {
        RTCLog(@"No m=video line, so can't prefer %@", codec);
        NSLog(@"No m=video line, so can't prefer %@", codec);
        return description;
    }
    if (!codecRtpMap) {
        RTCLog(@"No rtpmap for %@", codec);
        NSLog(@"No rtpmap for %@", codec);
        return description;
    }
    NSArray *origMLineParts =
    [lines[mLineIndex] componentsSeparatedByString:mLineSeparator];
    if (origMLineParts.count > 3) {
        NSMutableArray *newMLineParts =
        [NSMutableArray arrayWithCapacity:origMLineParts.count];
        NSInteger origPartIndex = 0;
        // Format is: m=<media> <port> <proto> <fmt> ...
        [newMLineParts addObject:origMLineParts[origPartIndex++]];
        [newMLineParts addObject:origMLineParts[origPartIndex++]];
        [newMLineParts addObject:origMLineParts[origPartIndex++]];
        [newMLineParts addObject:codecRtpMap];
        for (; origPartIndex < origMLineParts.count; ++origPartIndex) {
            if (![codecRtpMap isEqualToString:origMLineParts[origPartIndex]]) {
                [newMLineParts addObject:origMLineParts[origPartIndex]];
            }
        }
        NSString *newMLine =
        [newMLineParts componentsJoinedByString:mLineSeparator];
        [lines replaceObjectAtIndex:mLineIndex
                         withObject:newMLine];
    } else {
        RTCLogWarning(@"Wrong SDP media description format: %@", lines[mLineIndex]);
        NSLog(@"Wrong SDP media description format: %@", lines[mLineIndex]);
    }
    NSString *mangledSdpString = [lines componentsJoinedByString:lineSeparator];
    return [[RTCSessionDescription alloc] initWithType:description.type
                                                   sdp:mangledSdpString];
}

+(RTCSessionDescription *)preferCodec:(NSString *)codec
                            andOriSdp:(RTCSessionDescription *)oriSdp
                           andIsAudio:(BOOL) isAudio {
    NSString* newSdp = @"";
    NSString* codecRtpMap = @"";
    NSString* mediaDescription = @"m=video";
    NSString* newMLine = @"";

    NSArray* ar = [oriSdp.sdp componentsSeparatedByString:@"\r\n"];
    int mLineIndex = -1;

    NSString* regex = [NSString stringWithFormat:@"^a=rtpmap:(\\d+) %@(/\\d+)+[\r]?$", codec.lowercaseString];
    NSRegularExpression *regexObject = [NSRegularExpression regularExpressionWithPattern:regex options:0 error:nil];

    if(isAudio){
        mediaDescription = @"m=audio";
    }
    for (int i = 0; (i < [ar count]) && (-1 == mLineIndex || codecRtpMap.length == 0) ; i++) {
        NSString* line = [ar objectAtIndex:i];
        if([line hasPrefix:mediaDescription]){
            mLineIndex = i;
            continue;
        }

        NSTextCheckingResult* match = [regexObject firstMatchInString:line.lowercaseString
                                                              options:0
                                                                range:NSMakeRange(0, [line length])];
        if(match){
            codecRtpMap = [line substringWithRange:[match rangeAtIndex:1]];
            continue;
        }
    }

    if(-1 == mLineIndex){
        return oriSdp;
    }

    if(codecRtpMap.length == 0){
        return oriSdp;
    }

    NSMutableArray* mLine = [[NSMutableArray alloc] initWithArray:ar];
    NSArray* oriMLineParts = [[ar objectAtIndex:mLineIndex] componentsSeparatedByString:@" "];

    if([oriMLineParts count] > 3){
        int oriPartIndex = 0;
        newMLine = [newMLine stringByAppendingFormat:@"%@ ", [oriMLineParts objectAtIndex:oriPartIndex++]];
        newMLine = [newMLine stringByAppendingFormat:@"%@ ", [oriMLineParts objectAtIndex:oriPartIndex++]];
        newMLine = [newMLine stringByAppendingFormat:@"%@ ", [oriMLineParts objectAtIndex:oriPartIndex++]];
        newMLine = [newMLine stringByAppendingString:codecRtpMap];
        for(; oriPartIndex < [oriMLineParts count]; oriPartIndex++){
            if(![[oriMLineParts objectAtIndex:oriPartIndex] isEqualToString:codecRtpMap]){
                newMLine = [newMLine stringByAppendingFormat:@" %@", [oriMLineParts objectAtIndex:oriPartIndex]];
            }
        }

        [mLine replaceObjectAtIndex:mLineIndex withObject:newMLine];
    }

    for (NSString* line in mLine) {
        if(line.length > 0){
            newSdp = [newSdp stringByAppendingFormat:@"%@\r\n", line];
        }
    }
    return [[RTCSessionDescription alloc] initWithType:oriSdp.type sdp:newSdp];
}



+ (RTCSessionDescription *)skipCodecsForSdp:(RTCSessionDescription *)oriSdp codecs:(NSArray *)skipCodecs {
    if(!skipCodecs || [skipCodecs count] <= 0 || !oriSdp)
        return oriSdp;

    int indexM = -1;
    NSString *newSdp = @"";
    NSString *skipCodecId = @"";

    NSArray *ar = [oriSdp.sdp componentsSeparatedByString:@"\r\n"];
    NSMutableDictionary *array_m = [[NSMutableDictionary alloc] init];
    NSMutableArray *array_sdps = [[NSMutableArray alloc] init];

    for( int index = 0; index < [ar count]; index++ ){
        NSString* line = [ar objectAtIndex:index];
        if([line length] <= 0)
            continue;
        if([line hasPrefix:@"m="]){
            indexM ++;
            NSMutableArray* media_ok = [[NSMutableArray alloc] initWithArray:[[line substringFromIndex:2]
                                                                              componentsSeparatedByString:@" "]];
            [array_m setObject: media_ok forKey:[NSString stringWithFormat:@"array_mline_%d", indexM]];
            [array_sdps addObject:@""];
            continue;
        }
        else if([self isMatchedByRegex:line andRegex:@"^a=(rtpmap:|fmtp:).+$"]){
            NSString *attriValues = [line substringFromIndex:[line rangeOfString:@":"].location + 1];
            NSArray *toks = [attriValues componentsSeparatedByString:@" "];
            NSString *codecId = [toks objectAtIndex:0];
            NSArray *codecs = [[toks objectAtIndex:1] componentsSeparatedByString:@"/"];
            NSString *codecStr = [codecs objectAtIndex:0];

            if( [[toks objectAtIndex:1] rangeOfString:@"/"].location != NSNotFound){
                NSArray *fmtps = [[toks objectAtIndex:1] componentsSeparatedByString:@"/"];
                [array_m setObject:[fmtps objectAtIndex:0] forKey:codecId];
            } else {
                codecStr = [array_m objectForKey:codecId];
            }

            NSMutableArray *media_ok = [array_m objectForKey:[NSString stringWithFormat:@"array_mline_%d",indexM]];
            if([skipCodecs containsObject:[codecStr uppercaseString]]){
                skipCodecId = codecId;
                int skipIndex = -1;
                for (int i = 0; i < [media_ok count]; i++) {
                    if (i > 2 && [codecId isEqualToString:[media_ok objectAtIndex:i]]) {
                        skipIndex = i;
                        break;
                    }
                }
                if (skipIndex != -1){
                    [media_ok removeObjectAtIndex:skipIndex];
                }

                continue;
            } else if (skipCodecId && [skipCodecId length] > 0 &&
                      [line hasPrefix:[NSString stringWithFormat:@"a=rtcp-fb:%@", skipCodecId]] ) {
                continue;
            }
        }

        if (indexM < 0) {
            newSdp =[newSdp stringByAppendingFormat:@"%@\r\n",line];
        } else {
            NSString *sdpi =[array_sdps objectAtIndex:indexM];
            sdpi = [sdpi stringByAppendingFormat:@"%@\r\n",line];
            [array_sdps replaceObjectAtIndex:indexM withObject:sdpi];
        }
    }
    for(int i = 0; i <= indexM ;i++){
        NSMutableArray *arr = [array_m objectForKey:[NSString stringWithFormat:@"array_mline_%d",i]];
        NSString *mline = @"m=";
        for(NSString *tok in arr){
            if([tok length] <= 0)
                continue;
            mline = [mline stringByAppendingFormat:@"%@ ", tok];
        }
        NSCharacterSet *whitespaceSet = [NSCharacterSet whitespaceCharacterSet];
        mline = [mline stringByTrimmingCharactersInSet:whitespaceSet];
        newSdp = [newSdp stringByAppendingFormat:@"%@\r\n%@", mline, [array_sdps objectAtIndex:i]];
    }

    return [[RTCSessionDescription alloc] initWithType:oriSdp.type sdp:newSdp];
}

+ (RTCSessionDescription *)liteMode:(RTCSessionDescription *)description isRemote:(BOOL) isRemote fakeIPv6Array:(NSDictionary*) fakeIPv6Array {
    if(!description || description.sdp.length <= 0)
        return nil;
    NSArray *ar = [description.sdp componentsSeparatedByString:@"\r\n"];

    BOOL hasCandidates = NO;
    BOOL hasSsrc = NO;
    BOOL hasICE = NO;
    int indexM = -1;
    NSString *port = @"";
    NSString *ip = @"";
    NSString *newSdp = @"";

    for( int index = 0; index < [ar count]; index++ ){
        NSString* line = [ar objectAtIndex:index];
        if([self isMatchedByRegex:line andRegex:@"^a=(group|rtcp|mid|msid).+$"]){
            continue;
        }
        else if([line hasPrefix:@"m="]){
            NSArray *arM = [[line substringFromIndex:2] componentsSeparatedByString:@" "];
            port = [arM objectAtIndex:1];
            indexM++;
            line = [line stringByReplacingOccurrencesOfString:@"AVPF" withString:@"AVP"];
            hasSsrc = NO;
            hasCandidates = NO;
        }
        else if([line hasPrefix:@"c="]){
            NSRange lastSP = [line rangeOfString:@" " options:NSBackwardsSearch];
            ip = [line substringFromIndex:lastSP.location + 1];
        }
        else if([line hasPrefix:@"a=ssrc-"]){
            continue;
        }
        else if ([line hasPrefix:@"a=ssrc:"]){
            if(!hasSsrc && [self isMatchedByRegex:line andRegex:@"\\S.+ (msid|cname).+$"]){
                if([self isMatchedByRegex:line andRegex:@"\\S.+ msid.+$"])
                    hasSsrc = YES;
            }
            else
                continue;
        }
        else if(isRemote && [line hasPrefix:@"a=candidate"]){
            continue;
        }
        else if([line hasPrefix:@"a=ice"]){
            hasICE = YES;
        }

        if(isRemote && indexM >= 0 && [line hasPrefix:@"a="]){
            if(!hasCandidates) {
                if(fakeIPv6Array && [fakeIPv6Array count] > 0)
                {
                    NSString *strIPv6 = [fakeIPv6Array objectForKey:ip];
                    if(strIPv6 && strIPv6.length > 0)
                        ip = strIPv6;
                }
                if([port length] > 0 && [port intValue] > 1000 && ![ip isEqualToString:@"127.0.0.1"]) {
                    NSString *fakeCandidate = [NSString stringWithFormat:
                                               @"candidate:123 1 udp 1234567890 %@ %@ typ host generation 0",
                                               ip, port];
//                    NSString *rtcpCandidate = [NSString stringWithFormat:
//                                               @"candidate:123 2 udp 1234567890 %@ %d typ host generation 0",
//                                               ip, [port intValue]+ 1 ];
//                    newSdp = [newSdp stringByAppendingFormat:@"a=%@\r\na=%@\r\n", fakeCandidate, rtcpCandidate];
                    newSdp = [newSdp stringByAppendingFormat:@"a=%@\r\n", fakeCandidate];
                }
                hasCandidates = YES;
            }
            if ([self isMatchedByRegex:line andRegex:@"^a=(fmtp:.+ mode=.+$|silenceSupp.+$|ptime.+$)"]) {
                NSLog(@"remote sdp skip line:%@" ,line);
                continue;
            }
        }
        if([line length] > 0)
            newSdp = [newSdp stringByAppendingFormat:@"%@\r\n",line];
    }
    if(!hasICE){
        newSdp = [newSdp stringByAppendingString:@"a=ice-ufrag:T8SVIOTV+i3Y1abg\r\na=ice-pwd:aGRB1OFzgcngpeoNFBhZwyrs\r\n"];
//        newSdp = [newSdp stringByAppendingString:@"a=crypto:0 AES_CM_128_HMAC_SHA1_32 inline:bR6EcW5swuUHSUEo/2K+01t/YhkSoWCFDN3JzbRN\r\n"];
//        newSdp = [newSdp stringByAppendingString:@"a=crypto:1 AES_CM_128_HMAC_SHA1_80 inline:mwWSYHC06MZeJ+HpzLfinSDBCtslC+Dt7sNPEmBO\r\n"];
    }
    if(!hasSsrc){
        NSString *strFakeSsrc1 = @"a=ssrc:3507586947 cname:AxLmtHfQ1BBdjfjk";
        NSString *strFakeSsrc2 = @"a=ssrc:3507586947 msid:PCMS PCMSa0";
        newSdp = [newSdp stringByAppendingFormat:@"%@\r\n%@\r\n",strFakeSsrc1,strFakeSsrc2];
    }
    newSdp = [newSdp stringByAppendingString:@"a=rtcp-mux\r\n"];
    return [[RTCSessionDescription alloc] initWithType:description.type sdp:newSdp];
}

+ (RTCSessionDescription *)descriptionFor:(RTCSessionDescription *)description
                           withCandidates:(NSArray *)candidates {
    if(!candidates || [candidates count] <= 0 || !description || description.sdp.length <= 0)
        return [[RTCSessionDescription alloc] initWithType:description.type sdp:description.sdp];

    int indexM = -1;
    NSString *newSdp = @"";
    BOOL hasCandidate = NO;
    NSString *mLine = @"";
    NSString *cLine = @"";
    NSString *localIP = @"";
    NSArray *ar = [description.sdp componentsSeparatedByString:@"\r\n"];

    for(NSString *line in ar){
        if([line hasPrefix:@"m="]){
            indexM++;
            hasCandidate = NO;
            mLine = line;
            continue;
        }else if ([line hasPrefix:@"c="]){
            cLine = line;
            continue;
        }
        if(!hasCandidate && indexM >= 0 && [line hasPrefix:@"a="]){
            BOOL hasMediaPort = NO;
            for(RTCIceCandidate *ic in candidates){
                if([ic sdpMLineIndex] == indexM){
                    NSArray *icToks = [ic.sdp componentsSeparatedByString:@" "];
                    if([localIP length] <= 0){
                        localIP = [icToks objectAtIndex:4];
                        struct in_addr sin_addr;
                        int iRet = inet_pton(AF_INET, [localIP UTF8String], &sin_addr);
                        if(iRet != 1){
                            localIP = @"";
                            continue;
                        }
                    }
                    if(!hasMediaPort && [[icToks objectAtIndex:1] isEqual:@"1"]){
                        NSArray *mToks = [mLine componentsSeparatedByString:@" "];
                        for (int i = 0; i< [mToks count]; i++) {
                            if(1 == i){
                                newSdp = [newSdp stringByAppendingString:[icToks objectAtIndex:5]];
                                hasMediaPort = YES;
                            }else{
                                newSdp = [newSdp stringByAppendingString:[mToks objectAtIndex:i]];
                            }
                            if( i < mToks.count - 1)
                                newSdp = [newSdp stringByAppendingString:@" "];
                        }
                        newSdp = [newSdp stringByAppendingFormat:@"\r\n%@\r\n", cLine];
                    }
                    newSdp = [newSdp stringByAppendingFormat:@"a=%@\r\n", ic.sdp];
                }
            }
            hasCandidate = true;
        }
        if([line length] > 0)
            newSdp = [newSdp stringByAppendingFormat:@"%@\r\n", line];
    }
 
    NSString *sdpWithLocalIP = [newSdp stringByReplacingOccurrencesOfString:@"0.0.0.0" withString:localIP];
    return [[RTCSessionDescription alloc] initWithType:description.type sdp:sdpWithLocalIP];
}

+ (RTCSessionDescription *)descriptionFor:(RTCSessionDescription *)description
                               setBitrate:(int)kbps
                                 forCodec:(NSString *)codec
                                  isVideo:(BOOL)isVideo {
    if(!description || description.sdp.length <=0)
        return nil;
    NSString* newSdp = @"";
    NSArray* ar = [description.sdp componentsSeparatedByString:@"\r\n"];
    NSMutableArray* mLine = [[NSMutableArray alloc] initWithArray:ar];

    int rtpmapLineIndex = -1;
    BOOL sdpFormatUpdated = NO;
    NSString* codecRtpMap = @"";

    NSString* regex = [NSString stringWithFormat:@"^a=rtpmap:(\\d+) %@(/\\d+)+[\r]?$", codec];
    NSRegularExpression *regexObject = [NSRegularExpression regularExpressionWithPattern:regex options:0 error:nil];

    for(int i = 0; i < [ar count]; i++){
        NSString* line = [ar objectAtIndex:i];
        NSTextCheckingResult* match = [regexObject firstMatchInString:line options:0 range:NSMakeRange(0, [line length])];
        if(match){
            codecRtpMap = [line substringWithRange:[match rangeAtIndex:1]];
            rtpmapLineIndex = i;
            break;
        }
    }

    if(codecRtpMap.length == 0){
        return [[RTCSessionDescription alloc] initWithType:description.type sdp:description.sdp];
    }

    regex = [NSString stringWithFormat:@"^a=fmtp:%@ \\w+=\\d+.*[\r]?$", codecRtpMap];
    regexObject = [NSRegularExpression regularExpressionWithPattern:regex options:0 error:nil];

    for (int i = 0; i < [ar count]; i++) {
        NSString* line = [ar objectAtIndex:i];
        NSTextCheckingResult* match = [regexObject firstMatchInString:line options:0 range:NSMakeRange(0, [line length])];
        if(match){
            NSString* newLine = @"";
            if(isVideo){
                newLine = [line stringByAppendingFormat:@"; %@=%d", @"x-google-max-bitrate", kbps];
            }
            else{
                newLine = [line stringByAppendingFormat:@"; %@=%d; maxplaybackrate=8000", @"maxaveragebitrate" ,kbps * 1000];
            }
            [mLine replaceObjectAtIndex:i withObject:newLine];
            sdpFormatUpdated = YES;
            break;
        }
    }

    for (int i = 0; i < [mLine count]; i++) {
        NSString* line = [mLine objectAtIndex:i];
        if(line.length > 0){
            newSdp = [newSdp stringByAppendingFormat:@"%@\r\n", line];
            if(!sdpFormatUpdated && rtpmapLineIndex == i){
                NSString *bitrateSet = @"";
                if(isVideo){
                    bitrateSet = [NSString stringWithFormat:@"a=fmtp:%@ %@=%d",codecRtpMap, @"x-google-max-bitrate", kbps];
                }
                else{
                    bitrateSet = [NSString stringWithFormat:@"a=fmtp:%@ %@=%d",codecRtpMap, @"maxaveragebitrate", kbps * 1000];
                }
                newSdp = [newSdp stringByAppendingFormat:@"%@\r\n", bitrateSet];
            }
        }
    }

    return [[RTCSessionDescription alloc] initWithType:description.type sdp:newSdp];
}

@end
#endif
