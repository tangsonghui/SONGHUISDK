//
//  IMCSManager.h
//  JXSDK
//
//  Copyright (c) jiaxincloud.com All rights reserved.
//

#import "IBaseManager.h"
#import "JXMcsEvaluation.h"
#import "JXWorkgroup.h"

@protocol IMCSManager<IBaseManager>

/**
 更新访客信息
 */
- (void)updateVisitorInfo:(NSDictionary *)info;

/**
 当前技能组
 */
- (JXWorkgroup *)activeService;

- (void)setHistoryNotEndSessionActiveService:(JXWorkgroup *)activeService;

/**
 视频录制最大时长
 */
- (NSUInteger)videoDuration;

/**
 查询快速提问问题（同步）
 */
- (NSArray *)fetchQuickQuestionsSync;
/**
 查询快速提问问题
 */
- (void)fetchQuickQuestionsWithCallback:(void (^)(id responseObject, JXError *error))callback;


/**
 查询常见问题（同步）
 */
- (NSArray *)fetchCommonQuestionsSync;
/**
 查找常见问题（异步）

 @param callback
 */
- (void)fetchCommonQuestionsWithCallback:(void (^)(id res, JXError *error))callback;

/**
 获取敏感词（同步）
 */
- (NSArray *)fetchSensitiveWordsSync;
/**
 查找敏感词（异步）

 @param callback
 */
- (void)fetchSensitiveWordsWithCallback:(void (^)(id res, JXError *error))callback;


/**
 获取机器人不满意原因（同步）
 */
- (NSArray *)fetchRobotNotSatisfyReasonSync;
/**
 查找机器人不满意原因（异步）

 @param callback
 */
- (void)fetchRobotNotSatisfyReasonWithCallback:(void (^)(id res, JXError *error))callback;

/**
 获取留言设置信息

 @param callback
 */
- (void)fetchLeavemessagesWithCallback:(void (^)(id res, JXError *error))callback;


/**
 机器人联想问题查询
 @param question  查询的问题
 */
- (void)sendRobotAssociationQuestion:(NSString *)question WithCallback:(void (^)(id responseObject, JXError *error))callback;

/**
 机器人消息满意度点评
 @param message  消息
 @param useful  是否满意
 */
- (void)sendRobotSatisfieldMessage:(JXMessage *)message useful:(BOOL)useful reason:(NSString *)reason WithCallback:(void (^)(id responseObject, JXError *error))callback;

/**
 机器人流程问题查询答案
 @param fid  流程id
 @param originalQuestion  原始问题
 */
- (void)getRobotFlowAnswerWithFid:(NSString *)fid originalQuestion:(NSString *)originalQuestion  WithCallback:(void (^)(id responseObject, NSError *error))callback;

- (void)getMcsRobotFlowAnswerWithFid:(NSString *)fid originalQuestion:(NSString *)originalQuestion  WithCallback:(void (^)(id responseObject, NSError *error))callback;
/**
机器人消息满意度点评
 @param sentence  触发敏感词的语句
 @param sensitiveWords    "敏感词1","敏感词2" 敏感词数组
 @param userType  userType取0是客服，1是访客
 @param callback  回调
*/
- (void)sendSwordtxtInterceptRecordWithSentence:(NSString *)sentence sensitiveWords:(NSArray *)sensitiveWords userType:(NSInteger )userType WithCallback:(void (^)(id, JXError *))callback;

/**
 按渠道查找技能组列表
 */
- (void)fetchCustomServicesWithCallback:(void (^)(id responseObject, JXError *error))callback;

- (void)fetchAllCustomServicesWithCallback:(void (^)(id responseObject, JXError *error))callback;

//获取活跃的技能组
- (void)fetchActiveServiceWithCallback:(void (^)(id responseObject, JXError *error))callback;

/**
 查找技能组列表（同步）
 */
- (NSArray *)fetchCustomServicesSync;


/**
 查找满意度评价配置

 @param callback
 */
- (void)fetchEvaluationConfigWithCallback:(void (^)(id res, JXError *error))callback;
- (JXMcsEvaluation *)fetchEvaluationConfigSync;

/**
 查找历史回话消息

 @param conversation 当前绘画对象
 @param limit 消息条数
 @param message 最后一条消息
 @param callBack
 */
- (void)fetchChatLogForConversation:(JXConversation *)conversation
                          withLimit:(NSInteger)limit
                        fromMessage:(JXMessage *)message
                        withWorkgroup:(JXWorkgroup *)workgroup
                       withCallBack:(void (^)(NSArray *historyMessages, JXError *error))callBack;

/**
 请求服务

 @param service 技能组
 */
- (void)requestCustomerService:(JXWorkgroup *)service;
- (void)requestCustomerService:(JXWorkgroup *)service andExtendData:(NSString *)extendData;
- (void)requestCustomerService:(JXWorkgroup *)service andAgentJID:(NSString *)agentJID;
- (void)requestCustomerService:(JXWorkgroup *)service pageTitle:(NSString *)pageTitle andPageUrl:(NSString *)pageUrl;


/**
 转人工客服
 */
- (void)transferCustomerService;
- (void)transferCustomerServiceWithExtendData:(NSString *)extendData;
- (void)transferCustomerServiceWithAgentJID:(NSString *)agentJID;
- (void)transferCustomerService:(JXWorkgroup *)service andAgentJID:(NSString *)agentJID withMessage:(JXMessage *)message;
- (void)transferCustomerServiceWithPageTitle:(NSString *)pageTitle andPageUrl:(NSString *)pageUrl;


/**
 取消等待
 */
- (void)cancelWait;

/**
 转机器人
 */
- (void)transferRobot;
/**
 退去会话
 */
- (void)leaveService;

/**
获取发送位置URL

@return
*/
- (NSURL *)sendLocationURL;

/**
 去掉当前技能组
 */
- (void)deleteCurrentWorkgroup;
/**
 评价服务

 @param service 技能组
 @param score 分数
 @param callback
 */
- (void)evaluateService:(JXWorkgroup *)service
               andScore:(NSInteger)score
            andCallback:(void (^)(JXError *error))callback;

- (void)evaluateService:(JXWorkgroup *)service
               andScore:(NSInteger)satisfyOptionId
       evaluateFeedback:(NSString *)evaluateFeedback
     serviceResultTagId:(NSString *)serviceResultTagId
            andCallback:(void (^)(JXError *error))callback;

- (void)robotEvaluateSolve:(int)solve
                   comment:(int)comment
             commentDetail:(NSString *)commentDetail
                    reason:(NSString *)reason
               andCallback:(void (^)(id responseObject, JXError *error))callback;

/**
 获取线上下单URL
 @param workgroup 技能组
 @return
 */
- (NSURL *)createOrderURL:(JXWorkgroup *)workgroup;


/**
 获取离线消息URL

 @param workgroup 技能组
 @return
 */
- (NSURL *)leaveMessageURL:(JXWorkgroup *)workgroup;

/**
 富文本消息图片的url

 @param 
 @return
 */
- (NSString *)mcsHostURLString;

/**
 会话id

 @param
 @return
 */
- (NSString *)sessionId;
/**
 获取专属客服所登录的技能组

 @param agentMail 坐席邮箱
 */
- (void)getExclusiveAgentOnServiceWithAgentMail:(NSString *)agentMail;

/**
 获取渠道的IM智能路由

 @param suborgId 组织id
 @param channelNo 渠道号
 @param hasExclusive  是否有专属客服

 */
- (void)getIMRoutesWithSuborgId:(NSString *)suborgId channelNo:(NSString *)channelNo hasExclusive:(BOOL)hasExclusive;

/**
 获取viop的用户密码
 */
- (void)getCurrentCountVoip;

//changan
@property(nonatomic, copy ,readonly) NSString *ccClientNumber;
@property(nonatomic, copy, readonly) NSString *ccClientPWD;

@end
