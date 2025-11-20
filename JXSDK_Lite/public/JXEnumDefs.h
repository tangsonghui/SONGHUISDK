//
//  JXEnumDefs.h
//  JXSDK
//
//  Copyright (c) jiaxincloud.com All rights reserved.
//

#ifndef JXSDK_JXEnumDefs_h
#define JXSDK_JXEnumDefs_h

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, JXMessageType) {
    JXMessageTypeEmpty = 0,
    JXMessageTypeText,//文本和富文本
    JXMessageTypeImage,//图片
    JXMessageTypeAudio,//语音
    JXMessageTypeVideo,//视频
    JXMessageTypeLocation,//位置
    JXMessageTypeVcard,//未使用
    JXMessageTypeFile,//文件
    // other
    JXMessageTypeRichText,//图文消息
    JXMessageTypePicText,//未使用
    JXMessageTypeVoiceCall,//语音通话
    JXMessageTypeVideoCall,//视频通话
    JXMessageTypeEvaluation,//满意度，在窗口显示，目前已经没有了
    JXMessageTypeForeseeComposing,//未使用
    JXMessageTypeForeseeRecording,//未使用
    JXMessageTypeTips,//手动插入的提示消息
    JXMessageTypeProduct,//商品消息
    JXMessageTypeRevoke,//撤回消息
    JXMessageTypeSatisfield,//机器人文本满意度
    
    //robot
    JXMessageTypeQuickCard,//快捷卡片
    JXMessageTypeHotQuession,//热点问题
    JXMessageTypeQuickEntrance,//快捷入口
    JXMessageTypeBranchSearch,//网点查询
    JXMessageTypeRobotAnswerEvaluate,//机器人答案满意度
    JXMessageTypeGuessYouAsk,//猜你想问
    JXMessageTypeLeaveMessage,//留言
    
    JXMessageTypeFlow,//流程
    JXMessageTypeThreeInOne,//三合一
    
    JXMessageTypeAfterSalesOrderRobot,//售后订单机器人回复
    JXMessageTypeAfterSalesOneOrder,//售后订单访客发送
    
    JXMessageTypePreSalesMallOrdersRobot,//售前商城订单机器人回复
    JXMessageTypePreSalesMallOneOrder,//售前商城订单访客发送
    JXMessageTypeLogistics //物流信息
    
    
    
    
};

//聊天类型
typedef NS_ENUM(NSInteger, JXChatType) {
    JXChatTypeChat = 1,
    JXChatTypeGroup,    //群聊
    JXChatTypeRoom,     //聊天室
    JXChatTypeCS,       //客服
};

//消息方向
typedef NS_ENUM(NSInteger, JXMessageDirection) {
    JXMessageDirectionSend = 1,    //发送
    JXMessageDirectionReceive,     //接收
};

//消息状态
typedef NS_ENUM(NSInteger, JXMessageStatus) {
    JXMessageStatusNone,
    JXMessageStatusSending,        //发送中
    JXMessageStatusSend,           //已达服务端
    JXMessageStatusDelivered,      //已达接收者
    JXMessageStatusRead,           //已读
    JXMessageStatusBurned,         //已毁
    JXMessageStatusNew,            //新消息
    JXMessageStatusDownloading,    //小附件自动下载中
    JXMessageStatusDownload,       //附件下载完成
    JXMessageStatusReject,         //拒绝下载
    JXMessageStatusFailure,        //发送失败
    JXMessageStatusError,          //消息错误
};

//群消息策略
typedef NS_ENUM(NSInteger, JXGroupPolicy) {
    //
    JXGroupPolicyReceiveAndNotice,    //接收并提醒
    JXGroupPolicyReceiveOnly,         //仅接收
    JXGroupPolicyReject               //不接收
};

typedef NS_ENUM(NSInteger, JXGroupRole) {
    //
    JXGroupRoleAdmin,     //群主
    JXGroupRoleMember,    //群成员
    JXGroupRoleBlock      //群黑名单成员
};

typedef NS_ENUM(NSInteger, JXErrorType) {
    //
    JXErrorTypeSuccess = 0,//成功
    JXErrorTypeOther = 9999,//未知错误

    //网络与SDK
    JXErrorTypeNetworkDisconnected = 1001,//网络掉线
    JXErrorTypeNetworkTimeout,//网络连接超时
    JXErrorTypeSDKInternal,//sdk内部错误
    JXErrorTypeLoginConflict,//在其他设备登录，同一个cid
    JXErrorTypeServerInternal,//服务端内部错误
    JXErrorTypePasswordModified,//密码已修改
    JXErrorTypeUserRemoved,//用户已被移除
    JXErrorTypeUsernameExist,//用户名已存在
    JXErrorTypeUsernameIllegalCharacter,//用户名错误
    JXErrorTypeUsernameLengthInvalid,//用户名太长
    JXErrorTypeRequestParameterInvalid,//参数错误
    JXErrorTypeNotRegisterSDK,//SDK未初始化
    JXErrorTypeRegisterSDKFailed,//SDK初始化失败
    JXErrorTypeAppnameInvalid,//APPKEY错误

    //登录
    JXErrorTypeLoginUserNameEmpty = 1100,//用户名为空
    JXErrorTypeLoginPasswordEmpty,//密码为空
    JXErrorTypeLoginUserNameNotExist,//用户名错误
    JXErrorTypeLoginPasswordError,//密码错误
    JXErrorTypeLoginInvalidUsernameOrPassword,//用户名或者密码错误
    JXErrorTypeLoginEmailEmpty,//用户邮箱为空
    JXErrorTypeAgentOnlineLimited,//坐席登录限制

    //联系人
    JXErrorTypeContactAddFriendConflict = 1200,//未使用
    JXErrorTypeContactNotYourFriend,//未使用
    JXErrorTypeBacklistConflict,//未使用
    JXErrorTypeContactInfoMissing,//未使用
    JXErrorTypeBlockContactFailed,//未使用

    //消息
    JXErrorTypeMessageTypeNotDefined = 1300,//未使用
    JXErrorTypeMessageChatTypeNotDefined,//未使用
    JXErrorTypeMessageChatTypeNotAllowed,//未使用
    JXErrorTypeMessageSendFailed,    // add 消息发送失败，//未使用
    JXErrorTypeMessageObjectMismatch,//未使用
    JXErrorTypeMessageTitleEmpty,//未使用
    JXErrorTypeMessageTextEmpty,//未使用
    JXErrorTypeMessageFileNotExist,//未使用
    JXErrorTypeMessageFileEmpty,//未使用
    JXErrorTypeMessageFileTypeMismatch,//未使用
    JXErrorTypeMessageFileSizeExceeded,//未使用
    JXErrorTypeMessageRecordDurationExceeded,//未使用
    JXErrorTypeMessageThumbNotExist,//未使用
    JXErrorTypeMessageThumbEmpty,//未使用
    JXErrorTypeMessagethumbFailed,//未使用
    JXErrorTypeConversationNotFound,//未使用
    JXErrorTypeMessageUploadFailed,//未使用
    JXErrorTypeMessageDownloadFailed,//未使用
    JXErrorTypeMessageReceiverRejected,//未使用
    JXErrorTypeMessageNotAllowed,//未使用

    //群聊
    JXErrorTypeGroupChatForbidden = 1400,//未使用
    JXErrorTypeGroupChatUserNotExistInRoom,//未使用
    JXErrorTypeGroupChatGetInfoFailed,    // add 获取群信息失败//未使用
    JXErrorTypeGroupChatSubjectIllegalCharacter,    // add 群成名包含非法字符//未使用
    JXErrorTypeGroupChatNicknameIllegalCharacter,    // add 群昵称包含非法字符//未使用
    JXErrorTypeGroupChatSubjectForbidden,    // add 禁止修改群名称//未使用
    JXErrorTypeGroupChatSameNickname,//未使用
    JXErrorTypeGroupChatSubjectNoChange,  // 群聊主题没有改变//未使用
    JXErrorTypeGroupChatPrivateGroupBanApply,//未使用
    JXErrorTypeGroupChatRoomNotExist,//未使用
    JXErrorTypeGroupChatBlockOperationFailed,//未使用
    JXErrorTypeGroupChatAccessPermissionOwner,//未使用
    JXErrorTypeGroupChatCreatFailed,//未使用
    JXErrorTypeGroupChatInviteBlockMember, // 邀请的成员为黑名单成员
    //通话
    JXErrorTypeCallCalleeOffline = 1600,//未使用
    JXErrorTypeCallCalleeBusy,//未使用
    JXErrorTypeCallCalleeDeclined = 1610,//未使用
    JXErrorTypeCallHangup,//未使用
    JXErrorTypeCallCallerCancel,//未使用
    JXErrorTypeCallTimeout,//未使用
    JXErrorTypeCallDisconnection,//未使用
    JXErrorTypeConfCreateFailed,//未使用

    //移动客服sdk
    JXErrorTypeMcsDestorySessionSuccess = 1700,//会话结束
    JXErrorTypeMcsCancelWait,//取消等待
    JXErrorTypeMcsNotInService,//没有进入服务
    JXErrorTypeMcsSkillsIdNotExist,//技能组不存在
    JXErrorTypeMcsHasEvaluation,//有满意度
    JXErrorTypeMcsAccountDisabled,//账号不生效

    JXErrorTypeMcsInvalidAccess = 1800,//无效的访问，未使用
    JXErrorTypeMcsLeaveQueue,//离开排队
    JXErrorTypeMcsRequestTimeout,//请求超时
    JXErrorTypeMcsEvaluateFailed,//未使用
    JXErrorTypeMcsFetchQuickQuestionFailed,
    JXErrorTypeMcsGetWorkgroupFailed,//获取技能组失败
    JXErrorTypeMcsSkillsIdEmpty,//未使用
    JXErrorTypeMcsUserOfflineCantRecall,//未使用
    JXErrorTypeMcsUserInitSuccess,//未使用
    JXErrorTypeMcsEnterGroupInOther,//未使用
    JXErrorTypeMcsRecallReject,//未使用
    JXErrorTypeMcsChatTimeout, // 访客或坐席会话超时
    JXErrorTypeMcsChatAutoClose, // 会话自动结束
    JXErrorTypeMcsSessionGrab, // 会话被抢接
    JXErrorTypeMcsSessionKick, // 多客服群聊被踢

    JXErrorTypeMcsCustmerInfoNil,//未使用
    JXErrorTypeMcsTransferFailedReasonOffline,//未使用
    JXErrorTypeMcsTransferFailedReasonUnknow,//未使用
    JXErrorTypeMcsTransferFailedReasonWorkGroupEmpty,//未使用
    JXErrorTypeMcsTransferFailedReasonWorkGroupBusy,//未使用

    JXErrorTypeMcsRecallFailedReasonOffline,//未使用
    JXErrorTypeMcsRecallFailedReasonBusy,//未使用
    JXErrorTypeMcsRecallFailedReasonBusyAndAnentOffline,//未使用
    JXErrorTypeMcsRecallFailedReasonUnknow,//未使用
    JXErrorTypeMcsRecallFailedReasonQueuing,//未使用

    JXErrorTypeMcsTransferFailedReasonBusy,//转接失败，坐席繁忙，未使用
    JXErrorTypeMcsTransferFailedReasonReject,//转接失败，坐席拒接。未使用

    JXErrorTypeMcsTagIsNil,//未使用
    JXErrorTypeMcsRemarkIsTooLong,//未使用

    JXErrorTypeMcsNotInServiceWithRobot = 1822,//无客服在线转机器人模式
    JXErrorTypeMcsOverOnlineCustomerService,//未使用
    JXErrorTypeMcsNotInServiceWithLeaveRobot,//未使用
    JXErrorTypeMcsAgentOffWork, // 客服已下班
    JXErrorTypeMcsJoinQueueForbidden, // 排队人数达上限

    JXErrorTypeChatroomForbidden = 1900,
    JXErrorTypeChatroomNotAllowed,//未使用

    JXErrorTypeMcsVistorMobileExist, // 保存访客信息时手机号码重复
};

//群消息策略
typedef NS_ENUM(NSInteger, JXGroupLeaveReason) {
    //
    JXGroupLeaveReasonBeRemoved,    //被群主移除，未使用
    JXGroupLeaveReasonLeave,        //用户主动退出群，未使用
    JXGroupLeaveReasonDestoryed     //群解散，未使用
};

//群成员变化类型
typedef NS_ENUM(NSInteger, JXGroupMemberChangeType) {
    //
    JXGroupMemberChangeTypeJoin,     //有人进群，未使用
    JXGroupMemberChangeTypeLeave,    //有人退群，未使用
    JXGroupMemberChangeTypeKick, //未使用
};

typedef NS_ENUM(NSInteger, JXConnectionType) {
    //
    JXConnectionTypeUnknown,    //未知网络
    JXConnectionTypeNone,       //没有网络
    JXConnectionTypeWWAN,       //蜂窝网络
    JXConnectionTypeWiFi        // Wifi
};

typedef NS_ENUM(NSInteger, JXCallType) {
    //
    JXCallTypeAudio,//语音通话，未使用
    JXCallTypeVideo,//视频通话，未使用
    JXCallTypeAudioConf,//语音会议，未使用
    JXCallTypeVideoConf,//视频会议，未使用
};

typedef NS_ENUM(NSInteger, JXMCSUserStatus) {
    //
    JXMCSUserStatusNone,
    JXMCSUserStatusPending,//准备
    JXMCSUserStatusInRobot,//机器人模式
    JXMCSUserStatusWaiting,//排队中
    JXMCSUserStatusAgentOffline, // 坐席离线
    JXMCSUserStatusInService,//服务中
    JXMCSUserStatusInRecall,//重呼
    JXMCSUserStatusEnd,//会话结束
    JXMCSUserStatusCloseForwardly, // 访客主动结束会话
};

#endif
