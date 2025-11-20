/*
 *  Copyright 2014 The WebRTC Project Authors. All rights reserved.
 *
 *  Use of this source code is governed by a BSD-style license
 *  that can be found in the LICENSE file in the root of the source
 *  tree. An additional intellectual property rights grant can be found
 *  in the file PATENTS.  All contributing project authors may
 *  be found in the AUTHORS file in the root of the source tree.
 */

#import "TargetConditionals.h"

#undef UNDER_SIMULATOR
#undef UNDER_SIMULATOR_x86_64
#if (TARGET_IPHONE_SIMULATOR)
#   define UNDER_SIMULATOR
#   if (defined(__amd64__) || defined(__amd64) || \
defined(__x86_64__) || defined(__x86_64))
#       define UNDER_SIMULATOR_x86_64
#   endif
#endif

#ifndef UNDER_SIMULATOR
#import <Foundation/Foundation.h>

@interface NSDictionary (ARDUtilites)

// Creates a dictionary with the keys and values in the JSON object.
+ (NSDictionary *)dictionaryWithJSONString:(NSString *)jsonString;
+ (NSDictionary *)dictionaryWithJSONData:(NSData *)jsonData;

@end

NSInteger ARDGetCpuUsagePercentage();
#endif
