//
//  JXMCSManagerDelegate.h
//  JXSDK
//
//  Copyright (c) jiaxincloud.com All rights reserved.
//

#import "JXBaseDelegate.h"
#import "JXWorkgroup.h"
#import "JXMcsEvaluation.h"

@protocol JXMCSManagerDelegate<JXBaseDelegate>

@optional

- (void)didServiceStatusUpdated:(JXWorkgroup *)workgroup;

- (void)didService:(JXWorkgroup *)workgroup positionChanged:(NSInteger)position queueMsgChanged:(NSString *)queueMsg;

- (void)didServiceEnd:(JXWorkgroup *)workgroup withError:(JXError *)error;

- (void)didReceiveEvaluationRequest:(JXWorkgroup *)workgroup;

- (void)didReceiveAgentLeaveMessage:(NSDictionary *)info;

- (void)didGetExclusiveAgentInfo:(NSDictionary *)info;

- (void)didGetIMRoutesInfo:(NSDictionary *)info;

- (void)didGetExclusiveIMRoutesInfo:(NSDictionary *)info;

- (void)didAutoTurnAgent;

/**
 *  访客接收到预知消息
 *
 *  @param message 为空时表示访客取消输入
 */
- (void)didUserReciveForeSeeMessage:(JXMessage *)message;

@end
