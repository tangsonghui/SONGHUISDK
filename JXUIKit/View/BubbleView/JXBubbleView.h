//
//  JXBubbleView.h
//

#import "JXSDKHelper.h"
#import <UIKit/UIKit.h>
#import "JXMessageTextView.h"
#import "JXMessage.h"
#import "CustomTextView.h"//张超 0416添加代码，修改长按气泡，出现系统框的bug
#import "JXSendBtn.h"
#import "JXProductOrderCell.h"
#import "JXProductPreSalesOrderCell.h"
#import "JXLogisticsCell.h"

//#import "JYTextView.h"
//#import "GZLabel.h"

extern CGFloat const JXMessageCellPadding;

extern NSString *const JXMessageCellIdentifierSendText;
extern NSString *const JXMessageCellIdentifierSendLocation;
extern NSString *const JXMessageCellIdentifierSendVoice;
extern NSString *const JXMessageCellIdentifierSendVideo;
extern NSString *const JXMessageCellIdentifierSendImage;
extern NSString *const JXMessageCellIdentifierSendFile;
extern NSString *const JXMessageCellIdentifierSendAudioCall;
extern NSString *const JXMessageCellIdentifierSendVideoCall;

extern NSString *const JXMessageCellIdentifierRecvText;
extern NSString *const JXMessageCellIdentifierRecvLocation;
extern NSString *const JXMessageCellIdentifierRecvVoice;
extern NSString *const JXMessageCellIdentifierRecvVideo;
extern NSString *const JXMessageCellIdentifierRecvImage;
extern NSString *const JXMessageCellIdentifierRecvFile;
extern NSString *const JXMessageCellIdentifierRecvAudioCall;
extern NSString *const JXMessageCellIdentifierRecvVideoCall;

typedef void (^JXRichCellImageTapBlock)(void);
typedef void (^JXRichCellLinkBtnTapBlock)(void);

typedef void (^JXSatifieldBtnTapBlock)(void);
typedef void (^JXUnsatifieldBtnTapBlock)(void);

@protocol JXBubbleViewDelegate<NSObject>

//热点问题
- (void)hotQuessionBtnSelctedChangeHeight:(CGFloat)height;
- (void)hotQuessionSelctedText:(NSString *)selectText;
- (void)guessYouAskShowGuessItems:(NSInteger)showGuessItems;
- (void)guessYouAskSelectGuessItemWithDic:(NSDictionary *)dic;

//网点查询
- (void)branchSearchBtnSelcted;

//留言按钮点击
- (void)LeaveMessageBtnSelcted;

//图文消息
- (void)imageTextMessageCloseChangeHeight;
- (void)imageTextMessageZhankaiChangeHeight;

//订单消息
- (void)consultMoreOrders:(JXMessage *)message;
- (void)sendOrder:(NSDictionary *)order;

- (void)consultMorePreSalesOrderOrders:(JXMessage *)message;
- (void)sendPreSalesOrder:(NSDictionary *)order;

//物流消息
- (void)logisticsMessageCloseChangeHeight;
- (void)logisticsMessageZhankaiChangeHeight;
- (void)copyExpressNum;
@end

@interface JXBubbleView : UIView<UITableViewDelegate, UITableViewDataSource,JXProductOrderCellDelegate,JXProductPreSalesOrderCellDelegate>
{
    UIEdgeInsets _margin;
}

@property(nonatomic) BOOL isSender;

@property(nonatomic, readonly) UIEdgeInsets margin;

@property(nonatomic) NSMutableArray *marginConstraints;

@property(nonatomic) UIImageView *backgroundImageView;

@property(nonatomic) CustomTextView *textLabel;//张超 0416添加代码，修改长按气泡，出现系统框的bug
//@property(nonatomic) UITextView *textLabel;
//@property(nonatomic) GZLabel *textLabel;
//@property(nonatomic) UILabel *textLabel;

@property(nonatomic) UIImageView *imageView;
@property(nonatomic, strong) UILabel *progressLabel;

@property(nonatomic) UIImageView *locationImageView;
@property(nonatomic) UILabel *placeNameLabel;
@property(nonatomic) UILabel *locationLabel;

@property(nonatomic) UIImageView *voiceImageView;
@property(nonatomic) UILabel *voiceDurationLabel;
@property(nonatomic) UIImageView *unReadView;

@property(nonatomic, copy) NSString *content;
@property(nonatomic, strong) NSArray *senderAnimationImages;
@property(nonatomic, strong) NSArray *recevierAnimationImages;

// RichTextMessageBubble
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) UIImageView *goodImageView;
@property(nonatomic, strong) UILabel *priceLabel;
@property(nonatomic, strong) UIButton *linkBtn;
@property(nonatomic, copy) JXRichCellImageTapBlock richCellImageTapBlock;
@property(nonatomic, copy) JXRichCellLinkBtnTapBlock richCellLinkBtnTapBlock;
@property(nonatomic, copy) JXRichCellLinkBtnTapBlock richCellgoodsTapBlock;

// FileMessageBubble
@property(nonatomic, strong) UILabel *fileNameLabel;
@property(nonatomic, strong) UILabel *fileSizeLabel;
@property(nonatomic, strong) UIImageView *fileIconView;
@property(nonatomic, strong) UIProgressView *fileProgressView;
@property(nonatomic, strong) UILabel *precentLabel;
@property(nonatomic, copy) void (^fileIconViewTapBlock)(void);

// VideoMeesageBubble
@property(nonatomic, strong) UIImageView *videoLogoView;
@property(nonatomic, strong) UILabel *videoSizeLabel;
@property(nonatomic, strong) UILabel *durationLabel;

//满意度点赞按钮
@property(nonatomic, strong) UIButton *satisfiedBtn;
@property(nonatomic, strong) UIButton *unSatisfiedBtn;
@property(nonatomic, strong) UILabel *thankSatisfiedLabel;
@property(nonatomic, strong) UILabel *lineLabel;
@property(nonatomic, strong) UILabel *satisfiedLineLabel;
@property(nonatomic, copy) JXSatifieldBtnTapBlock satifieldBtnTapBlock;
@property(nonatomic, copy) JXUnsatifieldBtnTapBlock unsatifieldBtnTapBlock;
/*!
 @class
 @brief 机器人消息是否需要点赞点踩
 */
@property(nonatomic, assign) BOOL isRobotEvaluate;

//热点问题
@property(nonatomic, strong) UIImageView *hotQuessionView;
@property(nonatomic, strong) UILabel *hotQuessionLabel;
@property(nonatomic, strong) UIImageView *changeView;
@property(nonatomic, strong) UIButton *changBtn;
@property(nonatomic, strong) UITableView *hotQuessionTableView;
@property(nonatomic, strong) NSArray *hotQuessions;
@property(nonatomic, strong) NSMutableArray *showHotQuessions;
@property(nonatomic, assign) NSInteger showHotQuessionsBatch;
@property(nonatomic, assign) NSInteger showHotQuessionsCount;
@property(nonatomic, assign) CGFloat JXMessageTypeHotQuessionHeight;
@property(nonatomic, assign) id<JXBubbleViewDelegate> delegate;

//订单
@property(nonatomic, strong) UILabel *ordersLabel;
@property(nonatomic, strong) UITableView *ordersTableView;
@property(nonatomic, strong) JXSendBtn *ConsultmoreBtn;
@property(nonatomic, strong) UITableView *oneOrderTableView;

//物流
//textlabel，复用前面的
@property(nonatomic, strong) UILabel *expressCompanyLabel;//快递公司
@property(nonatomic, strong) UILabel *expressNumLabel;//快递单号
@property(nonatomic, strong) UIButton *expressCopyNumBtn;//复制快递单号按钮
@property(nonatomic, strong) UIButton *expandAndCollapseBtn;//展开/收起完整物流按钮
@property(nonatomic, strong) UITableView *logisticsInfoTableView;//物流信息tableview
@property(nonatomic, strong) NSArray *logisticsInfos;


//网点查询
@property(nonatomic, strong) UILabel *branchSearchLabel;
@property(nonatomic, strong) UIButton *branchSearchBtn;


//不满意原因
@property(nonatomic, strong) UILabel *notSatisfyLabel;
@property(nonatomic, strong) NSArray *notSatisfyResons;

//留言
@property(nonatomic, strong) UIButton *leaveMessageBtn;

//图文消息
@property(nonatomic, strong) UILabel *contentLabel;
@property(nonatomic, strong) UILabel *timeLabel;
@property(nonatomic, strong) UIButton *openBtn;
@property(nonatomic, strong) UILabel *imageTextLineLabel;
@property(nonatomic, assign) BOOL isZhankai;
@property(nonatomic, copy) JXRichCellImageTapBlock imageTextCellImageTapBlock;
@property(nonatomic, copy) JXRichCellLinkBtnTapBlock imageTextCellLinkBtnTapBlock;
@property(nonatomic, copy) JXRichCellLinkBtnTapBlock imageTextCellgoodsTapBlock;
@property(nonatomic, copy) NSString *imageTextContent;

//流程消息
@property(nonatomic, strong) UILabel *flowtTitleLabel;
@property(nonatomic, strong) UIImageView *flowImageView;
@property(nonatomic, strong) UILabel *flowLineLabel;
@property(nonatomic, strong) UIButton *flowBtn;
@property(nonatomic, copy) JXRichCellImageTapBlock flowCellImageTapBlock;


//三合一消息
@property(nonatomic, strong) UITableView *threeInoneTableView;
@property(nonatomic, strong) UIImageView *threeInoneImageview;
//文本
//@property(nonatomic) UITextView *textLabel;
////猜你想问
//@property(nonatomic, strong) UIImageView *hotQuessionView;
//@property(nonatomic, strong) UILabel *hotQuessionLabel;
//@property(nonatomic, strong) UIImageView *changeView;
//@property(nonatomic, strong) UIButton *changBtn;
//@property(nonatomic, strong) UITableView *hotQuessionTableView;
//@property(nonatomic, strong) NSArray *hotQuessions;
//@property(nonatomic, strong) NSMutableArray *showHotQuessions;
//@property(nonatomic, assign) NSInteger showHotQuessionsBatch;
//@property(nonatomic, assign) NSInteger showHotQuessionsCount;
//@property(nonatomic, assign) CGFloat JXMessageTypeHotQuessionHeight;
//@property(nonatomic, assign) id<JXBubbleViewDelegate> delegate;

@property(nonatomic, strong) JXMessage *message;
////点赞点踩
//@property(nonatomic, assign) BOOL isRobotEvaluate;

- (instancetype)initWithMargin:(UIEdgeInsets)margin isSender:(BOOL)isSender;

@end
