//
//  JXMessageCell.h
//

#import <UIKit/UIKit.h>

#import "JXBubbleView.h"
#import "JXMessage+Extends.h"
#import "JXActivityIndicatorView.h"

#define kJXMessageImageSizeWidth 120
#define kJXMessageImageSizeHeight 180
#define kJXMessageLocationHeight 168
#define kJXMessageVoiceHeight 37
#define kJXMessageTypeHotQuessionHeight 56*5 + 50 +10 +10 -8+6+2
#define kJXMessageTypeThreeInoneHeight 24*5 

extern CGFloat const JXMessageCellPadding;

typedef NS_ENUM(NSInteger, JXMessageCellTapEvent) {
    kJXMessageCellEventImageBubbleTap,
    kJXMessageCellEventLocationBubbleTap,
    kJXMessageCellEventAudioBubbleTap,
    kJXMessageCellEventVideoBubbleTap,
    kJXMessageCellEventFileBubbleTap,
    kJXMessageCellEventCustomBubbleTap,
};

typedef NS_ENUM(NSUInteger, MessageCellActiveType) {
    kMessageActiveTypeCopy,
    kMessageActiveTypeForward,
    kMessageActiveTypeCollect,
    kMessageActiveTypeMore,
    kMessageActiveTypeDelete,
    kMessageActiveTypeMutipleSelect
};

typedef NS_ENUM(NSInteger, JXMessageTextCellSelectedType) {
    kJXMessageTextCellEventPhoneTap = 1,
    kJXMessageTextCellEventUrlTap,
};

typedef void (^IMMessageCellEditActiveBlock)(MessageCellActiveType activeType);
@class JXMessageCell;

@protocol JXMessageCellDelegate<NSObject>

@optional

- (void)messageCellSelected:(JXMessage *)message;

- (void)textMessageCellSelectedLink:(NSTextCheckingResult *)result isPhoneNum:(BOOL)isPhoneNum;

- (void)statusButtonSelcted:(JXMessage *)message;

- (void)satifieldBtnSelcted:(JXMessage *)message;

- (void)unsatifieldBtnSelcted:(JXMessage *)message;

- (void)avatarViewSelcted:(JXMessage *)message;

- (void)editBtnSelcted:(JXMessage *)message;

- (void)messageCellLongPress:(JXMessage *)message;

- (void)richMessageCellSelected:(JXMessage *)message isImage:(BOOL)isImage;

- (void)messageCell:(JXMessageCell *)cell fileMessageIconViewSelected:(JXMessage *)message;

- (void)hotQuessionBtnSelctedChangeHeight:(CGFloat)height message:(JXMessage *)message;

- (void)hotQuessionSelctedText:(NSString *)selectText;

- (void)guessYouAskShowGuessItems:(NSInteger)showGuessItems message:(JXMessage *)message;

- (void)messagecellGuessYouAskSelectGuessItemWithWithDic:(NSDictionary *)dic;

//网点查询
- (void)branchSearchBtnSelcted;

//留言按钮点击
- (void)LeaveMessageBtnSelcted;

//咨询更多订单消息
- (void)consultMoreOrders:(JXMessage *)message;
- (void)sendOrder:(NSDictionary *)order;
- (void)consultMorePreSalesOrderOrders:(JXMessage *)message;
- (void)sendPreSalesOrder:(NSDictionary *)order;

//图文消息
- (void)imageTextMessageChangeBtnSelctedChangeHeight:(CGFloat)height message:(JXMessage *)message;

//流程消息
- (void)flowMessageCellSelected:(JXMessage *)message;

//物流消息
- (void)logisticsMessageChangeBtnSelctedChangeHeight:(CGFloat)height message:(JXMessage *)message;

//复制物流快递单号
- (void)copyExpressNumWithMessage:(JXMessage *)message;

@end

@interface JXMessageCell : UITableViewCell
@property (nonatomic, copy) void (^onTapAction)(UITapGestureRecognizer *gesture);// 张超点击回调// 张超点击回调  张超0513
@property(nonatomic, weak) id<JXMessageCellDelegate> delegate;

//@property(nonatomic) UIActivityIndicatorView *activity;
@property(nonatomic) JXActivityIndicatorView *activity;

@property(nonatomic) UIImageView *avatarView;

@property(nonatomic) UILabel *nameLabel;

@property(nonatomic) UILabel *titleLabel;

@property(nonatomic) UIButton *editBtn;

@property(nonatomic) UIButton *statusButton;

@property(nonatomic) UILabel *hasRead;

@property(nonatomic) JXBubbleView *bubbleView;

@property(nonatomic) UIView *heightView;

@property(nonatomic) UITextView *translateView;

@property (nonatomic, strong) UIImageView *foreseeStatusView;

@property(nonatomic) JXMessage *message;

@property(nonatomic) CGFloat statusSize UI_APPEARANCE_SELECTOR;

@property(nonatomic) CGFloat activitySize UI_APPEARANCE_SELECTOR;

@property(nonatomic) CGFloat bubbleMaxWidth UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIEdgeInsets bubbleMargin UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIEdgeInsets leftBubbleMargin UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIEdgeInsets rightBubbleMargin UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIImage *sendBubbleBackgroundImage UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIImage *recvBubbleBackgroundImage UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIFont *messageTextFont UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIColor *messageTextColor UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIFont *messageLocationFont UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIColor *messageLocationColor UI_APPEARANCE_SELECTOR;

@property(nonatomic) NSArray *sendMessageVoiceAnimationImages UI_APPEARANCE_SELECTOR;

@property(nonatomic) NSArray *recvMessageVoiceAnimationImages UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIColor *messageVoiceDurationColor UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIFont *messageVoiceDurationFont UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIFont *messageFileNameFont UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIColor *messageFileNameColor UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIFont *messageFileSizeFont UI_APPEARANCE_SELECTOR;

@property(nonatomic) UIColor *messageFileSizeColor UI_APPEARANCE_SELECTOR;

- (void)updateMessageStatus;

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier
                      message:(JXMessage *)message;

+ (NSString *)cellIdentifierForMessage:(JXMessage *)message;

+ (CGFloat)cellHeightForMessage:(JXMessage *)message;


#pragma mark - customize

- (BOOL)isCustomBubbleView:(JXMessage *)message;

- (void)setCustomMessage:(JXMessage *)message;

- (void)setupCustomBubbleView:(JXMessage *)message;

- (void)updateCustomBubbleViewMargin:(UIEdgeInsets)bubbleMargin message:(JXMessage *)message;



@end
