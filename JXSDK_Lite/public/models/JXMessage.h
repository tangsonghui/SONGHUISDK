//
//  JXMessage.h
//  JXSDK
//
//  Copyright (c) jiaxincloud.com All rights reserved.
//

#import "JXBaseModel.h"
#import "JXEnumDefs.h"
#import "UIKit/UIKit.h"

@class JXConversation;

@interface JXMessage : JXBaseModel

/*!
 @class
 @brief 发送方
 */
@property(nonatomic, copy) NSString *sender;

/*!
 @class
 @brief 接收方
 */
@property(nonatomic, readonly) NSString *receiver;

/*!
 @class
 @brief 消息ID (消息的唯一标识)
 */
@property(nonatomic, readonly) NSString *messageId;

/*!
 @class
 @brief 消息回执ID 
 */
@property(nonatomic, copy) NSString *receiptId;

/*!
 @class
 @brief 群聊/聊天室时，获取群聊/聊天室名称
 */
@property(nonatomic, readonly) NSString *conversationChatter;

/*!
 @class
 @brief 消息类型 （文本，语音，图片，位置。。。。）
 */
@property(nonatomic, readonly) JXMessageType type;

/*!
 @class
 @brief 聊天类型 （单聊，群聊，聊天室。。。）
 */
@property(nonatomic, readonly) JXChatType chatType;

/*!
 @class
 @brief 消息的方向 （发送或者接收）
 */
@property(nonatomic, assign) JXMessageDirection direction;

/*!
 @class
 @brief 是否是撤回的历史消息
 */
@property(nonatomic, assign) BOOL isRevokeHistoryMessage;

/*!
 @class
 @brief 消息的状态
 */
@property(nonatomic, readonly) JXMessageStatus status;

/*!
 @class
 @brief 创建消息的时间戳
 */
@property(nonatomic, assign) NSTimeInterval timestamp;

/*!
 @class
 @brief 文本消息的内容
 */
@property(nonatomic, copy) NSString *textToDisplay;

/*!
 @class
 @brief 文本消息的内容
 */
@property(nonatomic, copy) NSDictionary *guide;

/*!
 @class
 @brief 文件消息的本地URL字符串
 */
@property(nonatomic, readonly) NSString *localURL;

/*!
@class
@brief 文件消息的远程URL字符串
*/
@property(nonatomic, copy) NSString *remoteURL;

/*!
@class
@brief 文件消息的远程URL缩略图
*/
@property(nonatomic, copy) NSString *remoteThumbURL;

/*!
 @class
 @brief 文件消息的文件名
 */
@property(nonatomic, readonly) NSString *fileName;

/*!
 @class
 @brief 文件消息的大小
 */
@property(nonatomic, readonly) NSInteger fileSize;

/*!
 @class
 @brief 文件消息的过期时间
 */
@property(nonatomic, readonly) NSTimeInterval expiredTime;

/*!
 @class
 @brief 消息的时长
 */
@property(nonatomic, readonly) NSInteger duration;


/*!
 @class
 @brief 扩展消息的数据
 */
@property(nonatomic, readonly) NSMutableDictionary *extData;

/*!
 @class
 @brief 图片和视频的宽
 */
@property (nonatomic, assign) CGFloat width;

/*!
 @class
 @brief 图片和视频的高
 */
@property (nonatomic, assign) CGFloat height;

/*!
 @class
 @brief 是否已读  （yes 为已读， no 为未读）
 */
@property(nonatomic, assign) BOOL isRead;

/*!
 @class
 @brief 是否临时消息 (if yes, sdk 不会存储该消息)
 */
@property(nonatomic, assign) BOOL isRobot;

/*!
 @class
 @brief 位置消息的地址描述
 */
@property(nonatomic, copy) NSString *label;

/*!
 @class
 @brief 位置消息的纬度
 */
@property(nonatomic, assign) double latitude;

/*!
 @class
 @brief 位置消息的经度
 */
@property(nonatomic, assign) double longitude;

/*!
 @class
 @brief 富文本(图文)消息的链接
 */
@property(nonatomic, copy) NSString *linkURL;

/*!
 @class
 @brief 富文本(图文)消息的标题
 */
@property(nonatomic, copy) NSString *title;

/*!
 @class
 @brief 富文本(图文)消息的内容
 */
@property(nonatomic, copy) NSString *content;


/*!
 @class
 @brief 图文消息创建时间
 */
@property (nonatomic, copy) NSString *date;

/*!
 @class
 @brief 是否显示转人工
 */
@property (nonatomic, assign) BOOL showTurnAgent;

/*!
 @class
 @brief 是否自动转人工
 */
@property (nonatomic, assign) BOOL autoTurnAgent;

/*!
 @class
 @brief 机器人消息的uid
 */
@property (nonatomic, copy) NSString *uid;

/*!
 @class
 @brief 机器人消息的aid
 */
@property (nonatomic, copy) NSString *aid;

/*!
 @class
 @brief 机器人消息的question
 */
@property (nonatomic, copy) NSString *question;

/*!
 @class
 @brief 是否评价过满意度
 */
@property(nonatomic, assign) BOOL isSatisfy;

/*!
 @class
 @brief 满意度评价结果反馈
 */
@property (nonatomic, copy) NSString *evaluationResult;

/*!
 @class
 @brief 是否新消息
 */
@property(nonatomic, assign) BOOL isNewMessage;

/*!
 @class
 @brief 是否留言消息
 */
@property(nonatomic, assign) BOOL isLeaveMessage;

/*!
 @class
 @brief 撤回消息是否需要编辑
 */
@property(nonatomic, assign) BOOL isEditMessage;


/*!
 @class
 @brief 撤回消息是否需要编辑
 */
@property(nonatomic, copy) NSString *revokeTextMessage;

/*!
 @class
 @brief 是否关闭留言消息
 */
@property(nonatomic, assign) BOOL isCloseLeaveMessage;

/*!
 @class
 @brief 是否是需要重发的消息
 */
@property(nonatomic, assign) BOOL isResendMessage;

/*!
 @class
 @brief 发送方的jid
 */
@property(nonatomic, readonly) NSString *from;

/*!
 @class
 @brief 快捷入口消息的数组
 */
@property(nonatomic, strong) NSArray *quickEntranceItems;

/*!
 @class
 @brief 热点问题消息的高
 */
@property(nonatomic, assign) CGFloat JXMessageTypeHotQuessionHeight;

/*!
 @class
 @brief 热点问题消息的数组
 */
@property(nonatomic, strong) NSArray *hotQuestionList;

/*!
 @class
 @brief 快捷卡片消息的数组
 */
@property(nonatomic, strong) NSArray *quickCardItems;

/*!
 @class
 @brief 机器人消息是否需要点赞点踩
 */
@property(nonatomic, assign) BOOL isRobotEvaluate;


/*!
 @class
 @brief 是否显示语音消息的翻译文本
 */
@property (nonatomic, assign) BOOL isTranslate;

/*!
 @class
 @brief 是否需要校验电话号码
 */
@property (nonatomic, assign) BOOL isNotCheckPhone;


/*!
 @class
 @brief 知识库答案的答案id
 */
@property(nonatomic, readonly) NSString *answerMessageId;


/*!
 @class
 @brief 知识库答案的yxQuestions
 */
@property(nonatomic, readonly)NSDictionary *yxQuestions;


/*!
 @class
 @brief 猜您还想问答案的标题
 */
@property(nonatomic, copy)NSString *guessTitle;

/*!
 @class
 @brief 猜您还想问答案的数组
 */
@property(nonatomic, strong) NSArray *guessItems;

/*!
 @class
 @brief 猜您还想问答点击换一换后显示的数量
 */
@property(nonatomic, assign) NSInteger showGuessItems;

/*!
 @class
 @brief 富文本消息的图片数组
 */
@property(nonatomic, strong) NSArray *imageUrlStrings;

/*!
 @class
 @brief 是否替换过html链接
 */
@property (nonatomic, assign) BOOL fixRobotSrcHTMLlink;

/*!
 @class
 @brief 流程模版消息的标题
 */
@property (nonatomic, copy) NSString * flowTitle;

/*!
 @class
 @brief 流程模版消息的数组
 */
@property(nonatomic, strong) NSArray *flowItems;


/*!
 @class
 @brief 富文本消息里加粗字体的范围数组
 */
@property(nonatomic, strong)NSMutableArray<NSValue *> *boldRanges;

/*!
 @class
 @brief 猜您想问，折叠卡片里的
 */
@property(nonatomic, strong)NSDictionary *cbData;

/*!
 @class
 @brief 猜您想问，折叠卡片里的
 */
@property(nonatomic, strong)NSArray *options;

//是否gif图片
@property(nonatomic, assign) BOOL isGif;


//是否gif图片
@property(nonatomic, assign) BOOL isAgentLeavePush;

/*!
 @class
 @brief 图文消息图片的链接
 */
//@property (nonatomic, copy) NSString *picUrl;


/*!
 @class
 @brief 商品消息的商品id
 */
@property (nonatomic, copy) NSString *productId;

/*!
 @class
 @brief 是否系统消息
 */
@property (nonatomic, assign) BOOL isSystemMessage;

/*!
 @class
 @brief 售后订单消息数组
 */
@property(nonatomic, strong) NSArray *afterSalesInfo;

/*!
 @class
 @brief 售前订单消息数组
 */
@property(nonatomic, strong) NSArray *orderItems;


/*!
 @class
 @brief 物流消息数组
 */
@property(nonatomic, strong) NSArray *orderLogisticDetailHisOutputVOS;

/*!
 @class
 @brief 物流消息的快递公司
 */
@property (nonatomic, copy) NSString *express;

/*!
 @class
 @brief 物流消息的快递单号
 */
@property (nonatomic, copy) NSString *number;

/*!
 @class
 @brief 物流消息是否展开
 */
@property (nonatomic, assign) BOOL isLogisticsZhankai;

/*!
 @class
 @brief 订单消息是否置灰
 */
@property (nonatomic, assign) BOOL isOrderGrayed;


/*!
 @method
 @brief 通过接收方和聊天类型初始化一个消息对象
 @param to    消息接收方
 @param chatType    消息类型
 @discussion
 @result instancetype  消息对象本身
 */
- (instancetype)initWithReceiver:(NSString *)to andType:(JXChatType)chatType channel:(NSString *)channelNo;

/*!
 @method
 @brief 通过会话初始化一个消息对象
 @param conversation    消息接收方
 @discussion
 @result instancetype  消息对象本身
 */
- (instancetype)initWithConversation:(JXConversation *)conversation;

/*!
 @method
 @brief 通过会话初始化一个消息对象
 @param conversation    消息发送方
 @discussion
 @result instancetype  消息对象本身
 */
- (instancetype)initWithSender:(NSString *)from andType:(JXChatType)chatType;

/*!
 @method
 @brief 自定义消息类型
 */
- (void)setCustomMessageType:(NSInteger)type;

/*!
 @method
 @brief  设置文本消息的文本内容
 @param content    文本内容
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setTextContent:(NSString *)content;

/*!
 @method
 @brief  设置留言消息的文本内容
 @param content    文本内容
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setLeaveMessageContent:(NSString *)content;

//设置满意度消息的内容
- (BOOL)setRobotAnswerSatifyMessageTextContent:(NSString *)content isSatify:(BOOL)isSatify;

//设置机器人快捷入口发送action
- (BOOL)setRobotActtionWithDic:(NSDictionary *)dic;

//设置机器人猜你想问发送action
- (BOOL)setGuessActtionWithDic:(NSDictionary *)dic;

/*!
 @method
 @brief  设置文件消息的内容
 @param filePath    文件内容
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setFileContent:(NSData *)filePath;

/*!
 @method
 @brief 设置图片消息的内容
 @param imageData    图片data
 @param compressionRate    压缩比率
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
//- (BOOL)setImageContent:(UIImage *)image isOriginal:(BOOL)isOriginal;
- (BOOL)setImageContent:(NSData *)imageData compressionRate:(CGFloat)rate;


/**
 设置图片

 @param imageUrl
 @return 
 */
- (BOOL)setImageUrl:(NSString *)imageUrl ;

/*!
 @method
 @brief 设置音频消息的内容
 @param filePath    文件路径
 @param duration    时长
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setAudioContent:(NSString *)filePath duration:(NSInteger)duration;

/*!
 @method
 @brief 设置视频消息的内容
 @param filePath    文件路径
 @param thumbPath   文件的首路径 （文件名）
 @param duration    时长
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setVideoContent:(NSString *)filePath thumbPath:(NSString *)thumbPath duration:(NSInteger)duration;

/*!
 @method
 @brief 设置位置消息的内容
 @param label    位置消息的地址
 @param latitude    纬度
 @param longitude   经度
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setLocContent:(NSString *)label latitude:(double)latitude longitude:(double)longitude;

- (BOOL)setLocContent:(NSString *)label latitude:(double)latitude longitude:(double)longitude image:(UIImage *)image;

/*!
 @method
 @brief 设置富文本消息的内容
 @param content  文本内容
 @param title    文本标题
 @param url      附带链接
 @param imageData  附带图片
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setRichTextContent:(NSString *)content
                     title:(NSString *)title
                   linkURL:(NSString *)url
                     image:(NSData *)imageData;
/*!
 @method
 @brief 设置富文本消息的内容
 @param content  文本内容
 @param title    文本标题
 @param url      附带链接
 @param imageURL  附带图片地址
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setRichTextContent:(NSString *)content
                      title:(NSString *)title
                    linkURL:(NSString *)url
                   imageURL:(NSString *)imageURL;

//发送订单消息
- (BOOL)setOrderContentWithOrder:(NSDictionary *)order;

- (BOOL)setPreSalesMallOrderContentWithOrder:(NSDictionary *)order;



/**
 设置图文消息的内容

 @param content 文本内容
 @param title 文本标题
 @param picUrl 图片链接
 @param linkUrl 跳转链接
 @param date 创建时间
 @return yes为成功 no为失败
 */
- (BOOL)setPicTextContent:(NSString *)content
                    title:(NSString *)title
                   picUrl:(NSString *)picUrl
                  linkUrl:(NSString *)linkUrl
                     date:(NSString *)date;

/*!
 @method
 @brief 设置提示消息的内容
 @param tips    提示内容
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setTipsContent:(NSString *)tips;

/*!
 @method
 @brief 设置预知消息的内容
 @param content    消息内容
 @param type       消息类型
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setForeseeContent:(NSString *)content andType:(JXMessageType)type;

/*!
 @method
 @brief 设置撤回消息的内容
 @param type    消息类型
 @discussion receiptId  撤回消息的id
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setRevokeWithType:(JXMessageType)type receiptId:(NSString *)receiptId;

/*!
 @method
 @brief 设置坐席发送消息会话的渠道
 @param channelNo    渠道号
 @discussion
 @result BOOL  yes 为设置成功，no 为设置失败
 */
- (BOOL)setAgentSessionChannelNo:(NSString *)channelNo;

/*!
 @method
 @brief 获得URL的首路径 （文件名）
 @discussion
 @result NSString  显示的URL字符串
 */
- (NSString *)thumbUrlToDisplay;


@end
