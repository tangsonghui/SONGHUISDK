//
//  JXMessageCell.m
//

#import "JXMessageCell.h"
#import "JXMessageTimeCell.h"
#import "JXBubbleView+File.h"
#import "JXBubbleView+Image.h"
#import "JXBubbleView+Location.h"
#import "JXBubbleView+RichText.h"
#import "JXBubbleView+Text.h"
#import "JXBubbleView+satisfield.h"
#import "JXBubbleView+Voice.h"
#import "JXBubbleView+Video.h"
#import "JXBubbleView+HotQuession.h"
#import "JXBubbleView+BranchSearch.h"
#import "JXBubbleView+LeaveMessage.h"
#import "JXBubbleView+ImageText.h"
#import "JXBubbleView+Flow.h"
#import "JXBubbleView+ThreeInOne.h"
#import "JXBubbleView+GuessYouAsk.h"
#import "JXBubbleView+orders.h"
#import "JXBubbleView+oneOrder.h"
#import "JXBubbleView+preSalesMallOrders.h"
#import "JXBubbleView+preSalesMallOneOrder.h"
#import "JXBubbleView+Logistics.h"
#import "JXEmotion.h"
#import "JXMessageFileDownloader.h"
#import "UIImageView+WebCache.h"
#import "JXLinkButton.h"
#import "JXMCSUserManager.h"



#define UnSuportMessageTypeText @"unsupported message"

CGFloat const JXMessageTipsCellPadding = 5;
CGFloat const JXMessageCellPadding = 10;
//CGFloat const JXMessageCellPadding = 12;

NSString *const JXMessageCellIdentifierRecvText = @"JXMessageCellRecvText";
NSString *const JXMessageCellIdentifierRecvSatifield = @"JXMessageCellRecvSatifield";
NSString *const JXMessageCellIdentifierRecvLocation = @"JXMessageCellRecvLocation";
NSString *const JXMessageCellIdentifierRecvVoice = @"JXMessageCellRecvVoice";
NSString *const JXMessageCellIdentifierRecvVideo = @"JXMessageCellRecvVideo";
NSString *const JXMessageCellIdentifierRecvImage = @"JXMessageCellRecvImage";
NSString *const JXMessageCellIdentifierRecvFile = @"JXMessageCellRecvFile";
NSString *const JXMessageCellIdentifierRecvAudioCall = @"JXMessageCellRecvAudioCall";
NSString *const JXMessageCellIdentifierRecvVideoCall = @"JXMessageCellRecvVideoCall";
NSString *const JXMessageCellIdentifierRecvRichText = @"JXMessageCellRecvRichText";

NSString *const JXMessageCellIdentifierSendText = @"JXMessageCellSendText";
NSString *const JXMessageCellIdentifierSendSatifield = @"JXMessageCellSendSatifield";
NSString *const JXMessageCellIdentifierSendLocation = @"JXMessageCellSendLocation";
NSString *const JXMessageCellIdentifierSendVoice = @"JXMessageCellSendVoice";
NSString *const JXMessageCellIdentifierSendVideo = @"JXMessageCellSendVideo";
NSString *const JXMessageCellIdentifierSendImage = @"JXMessageCellSendImage";
NSString *const JXMessageCellIdentifierSendFile = @"JXMessageCellSendFile";
NSString *const JXMessageCellIdentifierSendAudioCall = @"JXMessageCellSendAudioCall";
NSString *const JXMessageCellIdentifierSendVideoCall = @"JXMessageCellSendVideoCall";
NSString *const JXMessageCellIdentifierSendRichText = @"JXMessageCellSendRichText";

@interface JXMessageCell ()<JXBubbleViewDelegate>

@property(nonatomic) NSLayoutConstraint *statusWidthConstraint;
@property(nonatomic) NSLayoutConstraint *activtiyWidthConstraint;
@property(nonatomic) NSLayoutConstraint *hasReadWidthConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleMaxWidthConstraint;

@property(nonatomic, strong) UIColor *senderBackFillColor;
@property(nonatomic, strong) UIColor *recieveBackFillColor;



@end

@implementation JXMessageCell

+ (void)initialize {
    // UIAppearance Proxy Defaults
    JXMessageCell *cell = [self appearance];
    cell.statusSize = 21;
    cell.activitySize = 20;
    CGFloat width = [UIScreen mainScreen].bounds.size.width;
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    JXALogMsg(@"屏幕宽度=%f",width);
    JXALogMsg(@"屏幕宽度2=%f",window.safeAreaLayoutGuide.layoutFrame.size.width);
    cell.bubbleMaxWidth = width - (45 + 10 + 20 +20);
    JXALogMsg(@"cell.bubbleMaxWidth=%f",cell.bubbleMaxWidth);
    cell.leftBubbleMargin = UIEdgeInsetsMake(8, 10, 8, 10);
    cell.rightBubbleMargin = UIEdgeInsetsMake(8, 10, 8, 10);
//    cell.leftBubbleMargin = UIEdgeInsetsMake(8, 15, 8, 10);
//    cell.rightBubbleMargin = UIEdgeInsetsMake(8, 10, 8, 15);
    cell.bubbleMargin = UIEdgeInsetsMake(8, 0, 8, 0);

    cell.messageTextFont = [UIFont systemFontOfSize:15];
//    cell.messageTextColor = [UIColor blackColor];
    cell.messageTextColor = [UIColor yellowColor];

//    cell.messageLocationFont = [UIFont systemFontOfSize:15];
//    cell.messageLocationColor = [UIColor whiteColor];
//    cell.messageLocationColor = JXColorRGB(168, 168, 168);

    cell.messageVoiceDurationColor = [UIColor whiteColor];
    cell.messageVoiceDurationFont = [UIFont systemFontOfSize:15];

    cell.messageFileNameColor = [UIColor blackColor];
    cell.messageFileNameFont = [UIFont systemFontOfSize:15];
    cell.messageFileSizeColor = [UIColor grayColor];
    cell.messageFileSizeFont = [UIFont systemFontOfSize:15];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier
                      message:(JXMessage *)message {
    JXMessageCell *cell = [JXMessageCell appearance];
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        _statusSize = cell.statusSize;
        _activitySize = cell.activitySize;
        _bubbleMaxWidth = cell.bubbleMaxWidth;
        
        _leftBubbleMargin = cell.leftBubbleMargin;
        _rightBubbleMargin = cell.rightBubbleMargin;
        _bubbleMargin = cell.bubbleMargin;
        _messageTextFont = cell.messageTextFont;
        _messageTextColor = cell.messageTextColor;
//        _messageLocationFont = cell.messageLocationFont;
        _messageLocationColor = cell.messageLocationColor;
        _messageVoiceDurationColor = cell.messageVoiceDurationColor;
        _messageVoiceDurationFont = cell.messageVoiceDurationFont;
        _messageFileNameColor = cell.messageFileNameColor;
        _messageFileNameFont = cell.messageFileNameFont;
        _messageFileSizeColor = cell.messageFileSizeColor;
        _messageFileSizeFont = cell.messageFileSizeFont;

        if (message.type == JXMessageTypeTips) {
            [self _setupTipSubviewWithMessage:message];
        } else {
            [self _setupSubviewsWithMessage:message];
        }
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.isSelected) {
        // 删除掉选择状态的背景避免出现蓝色
        [self.selectedBackgroundView removeFromSuperview];
    }
   
}

- (BOOL)canBecomeFirstResponder {
    return YES;
}

#pragma mark - setup subviews

- (void)_setupTipSubviewWithMessage:(JXMessage *)message {
    JXMessageTimeCell *timeCell = [JXMessageTimeCell appearance];
    _titleLabel = [[UILabel alloc] init];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    //    _titleLabel.textAlignment = NSTextAlignmentCenter;
    _titleLabel.backgroundColor = [UIColor clearColor];
//    _titleLabel.textColor = timeCell.titleLabelColor;
    _titleLabel.textColor = [UIColor grayColor];
    _titleLabel.font = timeCell.titleLabelFont;
//    _titleLabel.backgroundColor = timeCell.titleLabelBkgColor;
    _titleLabel.backgroundColor = [UIColor clearColor];
    _titleLabel.layer.cornerRadius = timeCell.titleLabelCornerRadious;
    _titleLabel.clipsToBounds = YES;
    [self.contentView addSubview:_titleLabel];

    
    if (message.isEditMessage) {
        _editBtn = [[UIButton alloc] init];
        _editBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _editBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        _editBtn.titleLabel.font = timeCell.titleLabelFont;
        _editBtn.titleLabel.textAlignment = NSTextAlignmentLeft;
        [_editBtn setTitle:@"重新编辑" forState:UIControlStateNormal];
//        [_editBtn setTitleColor:JXColorWithRGB(19, 33, 67) forState:UIControlStateNormal];
        [_editBtn setTitleColor:[UIColor hexColor:@"#1C58F6"] forState:UIControlStateNormal];
        
        [_editBtn addTarget:self
                     action:@selector(edit:)
           forControlEvents:UIControlEventTouchUpInside];
//        [_editBtn sizeToFit];
        [self.contentView addSubview:_editBtn];
        [self _setupTitleLabelConstraintsWithEditBtn];
    } else {
        [self _setupTitleLabelConstraints];
    }

  
}

- (void)_setupTitleLabelConstraints {
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXMessageTipsCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:-JXMessageTipsCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1.0
                                                      constant:0]];
}

- (void)_setupTitleLabelConstraintsWithEditBtn {
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXMessageTipsCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:-JXMessageTipsCellPadding]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1.0
                                                      constant:-25]];

//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.titleLabel
//                                                     attribute:NSLayoutAttributeWidth
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeWidth
//                                                    multiplier:NSLayoutAttributeNotAnAttribute
//                                                      constant:200]];

        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.editBtn
                                                         attribute:NSLayoutAttributeTop
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.contentView
                                                         attribute:NSLayoutAttributeTop
                                                        multiplier:1.0
                                                          constant:JXMessageTipsCellPadding]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.editBtn
                                                         attribute:NSLayoutAttributeBottom
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.contentView
                                                         attribute:NSLayoutAttributeBottom
                                                        multiplier:1.0
                                                          constant:-JXMessageTipsCellPadding]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.editBtn
                                                         attribute:NSLayoutAttributeLeft
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.titleLabel
                                                         attribute:NSLayoutAttributeRight
                                                        multiplier:1.0
                                                          constant:0]];

        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.editBtn
                                                         attribute:NSLayoutAttributeWidth
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeWidth
                                                        multiplier:NSLayoutAttributeNotAnAttribute
                                                          constant:50 + 10+10]];

}

- (void)_setupSubviewsWithMessage:(JXMessage *)message {
    self.senderBackFillColor = JXColorWithRGB(196.0, 231.0, 251.0);
    self.recieveBackFillColor = JXPureColor(252.0);
    _statusButton = [[UIButton alloc] init];
    _statusButton.translatesAutoresizingMaskIntoConstraints = NO;
    _statusButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [_statusButton setBackgroundImage:JXChatImage(@"ms_failed") forState:UIControlStateNormal];
    [_statusButton addTarget:self
                      action:@selector(statusAction)
            forControlEvents:UIControlEventTouchUpInside];
    [_statusButton sizeToFit];
    _statusButton.hidden = YES;
    [self.contentView addSubview:_statusButton];

    _bubbleView = [[JXBubbleView alloc]
                   initWithMargin:(message.isSender ? _rightBubbleMargin : _leftBubbleMargin)
                   isSender:message.isSender];
    _bubbleView.isRobotEvaluate = message.isRobotEvaluate;
    _bubbleView.translatesAutoresizingMaskIntoConstraints = NO;
    _bubbleView.backgroundColor = [UIColor clearColor];
    if (message.type == JXMessageTypeHotQuession || message.type == JXMessageTypeBranchSearch ||message.type == JXMessageTypeGuessYouAsk || message.type == JXMessageTypeLeaveMessage ||message.type == JXMessageTypeRichText ||message.type == JXMessageTypeProduct||message.type == JXMessageTypeFlow ||message.type == JXMessageTypeThreeInOne ||message.type == JXMessageTypeAfterSalesOrderRobot ||message.type == JXMessageTypeAfterSalesOneOrder ||message.type ==  JXMessageTypePreSalesMallOneOrder ||message.type == JXMessageTypePreSalesMallOrdersRobot ||message.type == JXMessageTypeLogistics) {
        _bubbleView.delegate = self;
    }
    [self.contentView addSubview:_bubbleView];
    
    UIView *view = [[UIView alloc] init];
    view.backgroundColor = [UIColor yellowColor];
    self.heightView = view;
    [self.contentView addSubview:view];
    
  

    _avatarView = [[UIImageView alloc] init];
    _avatarView.translatesAutoresizingMaskIntoConstraints = NO;
    _avatarView.backgroundColor = [UIColor clearColor];
    _avatarView.clipsToBounds = YES;
    _avatarView.userInteractionEnabled = YES;
    [self.contentView addSubview:_avatarView];

    _hasRead = [[UILabel alloc] init];
    _hasRead.translatesAutoresizingMaskIntoConstraints = NO;
    _hasRead.text = @"sent";
    _hasRead.textAlignment = NSTextAlignmentRight;
    _hasRead.font = [UIFont systemFontOfSize:12];
    _hasRead.textColor = [UIColor grayColor];
    _hasRead.hidden = YES;
    [_hasRead sizeToFit];
    [self.contentView addSubview:_hasRead];

//    _activity = [[UIActivityIndicatorView alloc]
//                 initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
//    _activity.translatesAutoresizingMaskIntoConstraints = NO;
//    _activity.backgroundColor = [UIColor clearColor];
//    _activity.color = [UIColor grayColor];
//    _activity.hidesWhenStopped = YES;
//    _activity.hidden = YES;
    
    //20250429 松辉
    _activity = [[JXActivityIndicatorView alloc] init];
    _activity.hidden = YES;
    _activity.translatesAutoresizingMaskIntoConstraints = NO;
    _activity.backgroundColor = [UIColor clearColor];
    
    [self.contentView addSubview:_activity];


    _foreseeStatusView = [[UIImageView alloc] initWithImage:JXChatImage(@"pencil_icon")];
    _foreseeStatusView.translatesAutoresizingMaskIntoConstraints = NO;
    _foreseeStatusView.hidden = YES;
    [self.contentView addSubview:_foreseeStatusView];

    if ([self isCustomBubbleView:message]) {
        [self setupCustomBubbleView:message];
    } else {
        switch (message.type) {
            case JXMessageTypeForeseeComposing:
            case JXMessageTypeForeseeRecording:
            case JXMessageTypeVoiceCall:
            case JXMessageTypeVideoCall:
            case JXMessageTypeText: {
                [_bubbleView setupTextBubbleViewWithIsSender:message.isSender];
                if (message.isNotCheckPhone) {
                    _bubbleView.textLabel.dataDetectorTypes = UIDataDetectorTypeNone;
                }
//                if (!message.isSender) {
                //链接可以点击
                    [_bubbleView.textLabel setSelectable: YES];
//                }
                _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                _bubbleView.textLabel.textColor = _messageTextColor;
            } break;
            case JXMessageTypeLeaveMessage: {
                [_bubbleView setupLeaveMessageBubbleViewWithIsSender:message.isSender];
//                if (!message.isSender) {
                //链接可以点击
                    [_bubbleView.textLabel setSelectable: YES];
//                }
                _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                _bubbleView.textLabel.textColor = _messageTextColor;
            } break;
            case JXMessageTypeSatisfield: {
                WEAKSELF;
                [_bubbleView setupSatisfieldTextBubbleView];
//                _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                _bubbleView.textLabel.textColor = _messageTextColor;
               
                //判断是否点过赞和踩，是就不让点击了
                BOOL isTouchedSatidyOrunSatidy = NO;
                BOOL isTouchedSatidy = NO;
                BOOL isTouchedUnSatidy = NO;
                if (message.messageId) {
                  id istouch1 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidyOrunSatidy_%@",message.messageId]];
                    
                    id istouch2 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidy_%@",message.messageId]];
                    
                    id istouch3 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedunSatidy_%@",message.messageId]];
                    
                    if ([istouch1 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidyOrunSatidy = [istouch1 boolValue];
                    }
                    if ([istouch2 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidy = [istouch2 boolValue];
                    }
                    if ([istouch3 isKindOfClass:[NSNumber class]]) {
                        isTouchedUnSatidy = [istouch3 boolValue];
                    }
                }
                if (isTouchedSatidyOrunSatidy) {
                    _bubbleView.satisfiedBtn.userInteractionEnabled = NO;
                    _bubbleView.unSatisfiedBtn.userInteractionEnabled = NO;
                    
                    if (isTouchedSatidy && !isTouchedUnSatidy) {
                        _bubbleView.satisfiedBtn.selected = YES;
                        _bubbleView.unSatisfiedBtn.selected = NO;
                    }
                    
                    if (isTouchedUnSatidy && !isTouchedSatidy) {
                        _bubbleView.satisfiedBtn.selected = NO;
                        _bubbleView.unSatisfiedBtn.selected = YES;
                    }
                    
                }
                
                _bubbleView.satifieldBtnTapBlock  = ^{
                    if (weakSelf.delegate &&
                        [weakSelf.delegate
                         respondsToSelector:@selector(satifieldBtnSelcted:)]) {
                            [weakSelf.delegate satifieldBtnSelcted:weakSelf.message];
                        }
                };
                _bubbleView.unsatifieldBtnTapBlock  = ^{
                    if (weakSelf.delegate &&
                        [weakSelf.delegate
                         respondsToSelector:@selector(unsatifieldBtnSelcted:)]) {
                            [weakSelf.delegate unsatifieldBtnSelcted:weakSelf.message];
                        }
                };
            }break;
            case JXMessageTypeImage: {
                [_bubbleView setupImageBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypeLocation: {
                [_bubbleView setupLocationBubbleView];
                _bubbleView.locationImageView.image =
                [JXChatImage(@"chat_location_preview") stretchableImageWithLeftCapWidth:10
                                                                           topCapHeight:10];
                _bubbleView.locationLabel.font = [UIFont systemFontOfSize:13];
                _bubbleView.locationLabel.textColor = JXColorWithRGB(168, 168, 168);
                _bubbleView.placeNameLabel.font = [UIFont boldSystemFontOfSize:15];
                _bubbleView.placeNameLabel.textColor = [UIColor hexColor:@"#202020"];
//                if (!message.isSender) {
//                    _bubbleView.locationImageView.contentMode = UIViewContentModeScaleToFill;
//                    _bubbleView.locationImageView.contentMode = UIViewContentModeScaleToFill;
//                }
            } break;
            case JXMessageTypeAudio: {
                [_bubbleView setupVoiceBubbleView];
//                _bubbleView.voiceDurationLabel.textColor = _messageVoiceDurationColor;
                if (self.message.isSender) {
                    _bubbleView.voiceDurationLabel.textColor = [UIColor hexColor:@"#F7F7F7"];
                } else {
                    _bubbleView.voiceDurationLabel.textColor = [UIColor hexColor:@"#202020"];
                }
                _bubbleView.voiceDurationLabel.font = [UIFont systemFontOfSize:15];
            } break;
            case JXMessageTypeRichText: {
                WEAKSELF;
                if (message.isSender) {
                    //商品消息
                    [_bubbleView setupRichBubbleView];
                    _bubbleView.goodImageView.image = message.defaultImage;
                    _bubbleView.richCellImageTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                                [weakSelf.delegate richMessageCellSelected:message isImage:YES];
                            }
                    };
                    _bubbleView.richCellgoodsTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                            [weakSelf.delegate richMessageCellSelected:message isImage:NO];
                            }
                    };
                    _bubbleView.richCellLinkBtnTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                                [weakSelf.delegate richMessageCellSelected:message isImage:NO];
                            }
                    };
                }else{
                    //机器人图文消息
                    [_bubbleView setupImageTextBubbleView];
                    _activity.hidden = YES;
                    _bubbleView.goodImageView.image = message.defaultImage;
                    _bubbleView.imageTextCellImageTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                            [weakSelf.delegate richMessageCellSelected:message isImage:NO];
                            }
                    };
                    _bubbleView.imageTextCellgoodsTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                            [weakSelf.delegate richMessageCellSelected:message isImage:NO];
                            }
                    };
                    _bubbleView.imageTextCellLinkBtnTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                                [weakSelf.delegate richMessageCellSelected:message isImage:NO];
                            }
                    };
                    
                    //判断是否点过赞和踩，是就不让点击了
                    BOOL isTouchedSatidyOrunSatidy = NO;
                    BOOL isTouchedSatidy = NO;
                    BOOL isTouchedUnSatidy = NO;
                    if (message.messageId) {
                      id istouch1 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidyOrunSatidy_%@",message.messageId]];
                        
                        id istouch2 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidy_%@",message.messageId]];
                        
                        id istouch3 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedunSatidy_%@",message.messageId]];
                        
                        if ([istouch1 isKindOfClass:[NSNumber class]]) {
                            isTouchedSatidyOrunSatidy = [istouch1 boolValue];
                        }
                        if ([istouch2 isKindOfClass:[NSNumber class]]) {
                            isTouchedSatidy = [istouch2 boolValue];
                        }
                        if ([istouch3 isKindOfClass:[NSNumber class]]) {
                            isTouchedUnSatidy = [istouch3 boolValue];
                        }
                    }
                    if (isTouchedSatidyOrunSatidy) {
                        _bubbleView.satisfiedBtn.userInteractionEnabled = NO;
                        _bubbleView.unSatisfiedBtn.userInteractionEnabled = NO;
                        
                        if (isTouchedSatidy && !isTouchedUnSatidy) {
                            _bubbleView.satisfiedBtn.selected = YES;
                            _bubbleView.unSatisfiedBtn.selected = NO;
                        }
                        
                        if (isTouchedUnSatidy && !isTouchedSatidy) {
                            _bubbleView.satisfiedBtn.selected = NO;
                            _bubbleView.unSatisfiedBtn.selected = YES;
                        }
                        
                    }
                    
                    WEAKSELF;
                    _bubbleView.satifieldBtnTapBlock  = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(satifieldBtnSelcted:)]) {
                                [weakSelf.delegate satifieldBtnSelcted:weakSelf.message];
                            }
                    };
                    _bubbleView.unsatifieldBtnTapBlock  = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(unsatifieldBtnSelcted:)]) {
                                [weakSelf.delegate unsatifieldBtnSelcted:weakSelf.message];
                            }
                    };
                    
                }
               
               
            } break;
            case JXMessageTypeProduct: {
                WEAKSELF;
        
                    //商品消息
                    [_bubbleView setupRichBubbleView];
                    _bubbleView.goodImageView.image = message.defaultImage;
                    _bubbleView.richCellImageTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                                [weakSelf.delegate richMessageCellSelected:message isImage:YES];
                            }
                    };
                    _bubbleView.richCellgoodsTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                            [weakSelf.delegate richMessageCellSelected:message isImage:NO];
                            }
                    };
                    _bubbleView.richCellLinkBtnTapBlock = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(richMessageCellSelected:isImage:)]) {
                                [weakSelf.delegate richMessageCellSelected:message isImage:NO];
                            }
                    };
            
               
            } break;
            case JXMessageTypeFile: {
                [_bubbleView setupFileBubbleView];
            } break;
            case JXMessageTypeVideo: {
                [_bubbleView setupVideoBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypeHotQuession: {
                _bubbleView.hotQuessions = self.message.hotQuestionList;
                _bubbleView.message = message;
                [_bubbleView setupHotQuessionBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypeAfterSalesOrderRobot: {
//                _bubbleView.hotQuessions = self.message.hotQuestionList;
                _bubbleView.message = message;
                [_bubbleView setupOrdersBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypePreSalesMallOrdersRobot: {
//                _bubbleView.hotQuessions = self.message.hotQuestionList;
                _bubbleView.message = message;
                [_bubbleView setupPreSalesMallOrdersBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypeAfterSalesOneOrder: {
//                _bubbleView.hotQuessions = self.message.hotQuestionList;
                _bubbleView.message = message;
                [_bubbleView setupOneOrderBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypePreSalesMallOneOrder: {
//                _bubbleView.hotQuessions = self.message.hotQuestionList;
                _bubbleView.message = message;
                [_bubbleView setupPreSalesMallOneOrderBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypeGuessYouAsk: {
                _bubbleView.hotQuessions = self.message.guessItems;
                _bubbleView.message = message;
                [_bubbleView setupGuessYouAskBubbleView];
                _bubbleView.imageView.image = message.defaultImage;
            } break;
            case JXMessageTypeThreeInOne: {
//                dispatch_async(dispatch_get_main_queue(), ^{
                    //文本
                    _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                    _bubbleView.textLabel.textColor = _messageTextColor;
                    
                    //猜你想问
                    
                    _bubbleView.hotQuessions = self.message.guessItems;
                    _bubbleView.imageView.image = message.defaultImage;
                    
                    [_bubbleView setupThreeInOneBubbleView];
                
                    //点赞点踩
                //判断是否点过赞和踩，是就不让点击了
                BOOL isTouchedSatidyOrunSatidy = NO;
                BOOL isTouchedSatidy = NO;
                BOOL isTouchedUnSatidy = NO;
                if (message.messageId) {
                  id istouch1 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidyOrunSatidy_%@",message.messageId]];
                    
                    id istouch2 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidy_%@",message.messageId]];
                    
                    id istouch3 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedunSatidy_%@",message.messageId]];
                    
                    if ([istouch1 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidyOrunSatidy = [istouch1 boolValue];
                    }
                    if ([istouch2 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidy = [istouch2 boolValue];
                    }
                    if ([istouch3 isKindOfClass:[NSNumber class]]) {
                        isTouchedUnSatidy = [istouch3 boolValue];
                    }
                }
                if (isTouchedSatidyOrunSatidy) {
                    _bubbleView.satisfiedBtn.userInteractionEnabled = NO;
                    _bubbleView.unSatisfiedBtn.userInteractionEnabled = NO;
                    
                    if (isTouchedSatidy && !isTouchedUnSatidy) {
                        _bubbleView.satisfiedBtn.selected = YES;
                        _bubbleView.unSatisfiedBtn.selected = NO;
                    }
                    
                    if (isTouchedUnSatidy && !isTouchedSatidy) {
                        _bubbleView.satisfiedBtn.selected = NO;
                        _bubbleView.unSatisfiedBtn.selected = YES;
                    }
                    
                }
                
                    WEAKSELF;
                    _bubbleView.satifieldBtnTapBlock  = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(satifieldBtnSelcted:)]) {
                                [weakSelf.delegate satifieldBtnSelcted:weakSelf.message];
                            }
                    };
                    _bubbleView.unsatifieldBtnTapBlock  = ^{
                        if (weakSelf.delegate &&
                            [weakSelf.delegate
                             respondsToSelector:@selector(unsatifieldBtnSelcted:)]) {
                                [weakSelf.delegate unsatifieldBtnSelcted:weakSelf.message];
                            }
                    };
//                });
            } break;
            case JXMessageTypeLogistics: {

                    //文本
                    _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                    _bubbleView.textLabel.textColor = _messageTextColor;
                    _bubbleView.message = message;
                    
                    _bubbleView.imageView.image = message.defaultImage;
                    
                    [_bubbleView setupLogisticsBubbleView];
                
            
            
                
               

            } break;
            case JXMessageTypeBranchSearch: {
                [_bubbleView setupBranchSearchBubbleView];
                //判断是否点过赞和踩，是就不让点击了
                BOOL isTouchedSatidyOrunSatidy = NO;
                BOOL isTouchedSatidy = NO;
                BOOL isTouchedUnSatidy = NO;
                if (message.messageId) {
                  id istouch1 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidyOrunSatidy_%@",message.messageId]];
                    
                    id istouch2 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidy_%@",message.messageId]];
                    
                    id istouch3 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedunSatidy_%@",message.messageId]];
                    
                    if ([istouch1 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidyOrunSatidy = [istouch1 boolValue];
                    }
                    if ([istouch2 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidy = [istouch2 boolValue];
                    }
                    if ([istouch3 isKindOfClass:[NSNumber class]]) {
                        isTouchedUnSatidy = [istouch3 boolValue];
                    }
                }
                if (isTouchedSatidyOrunSatidy) {
                    _bubbleView.satisfiedBtn.userInteractionEnabled = NO;
                    _bubbleView.unSatisfiedBtn.userInteractionEnabled = NO;
                    
                    if (isTouchedSatidy && !isTouchedUnSatidy) {
                        _bubbleView.satisfiedBtn.selected = YES;
                        _bubbleView.unSatisfiedBtn.selected = NO;
                    }
                    
                    if (isTouchedUnSatidy && !isTouchedSatidy) {
                        _bubbleView.satisfiedBtn.selected = NO;
                        _bubbleView.unSatisfiedBtn.selected = YES;
                    }
                    
                }
                WEAKSELF;
                _bubbleView.satifieldBtnTapBlock  = ^{
                    if (weakSelf.delegate &&
                        [weakSelf.delegate
                         respondsToSelector:@selector(satifieldBtnSelcted:)]) {
                            [weakSelf.delegate satifieldBtnSelcted:weakSelf.message];
                        }
                };
                _bubbleView.unsatifieldBtnTapBlock  = ^{
                    if (weakSelf.delegate &&
                        [weakSelf.delegate
                         respondsToSelector:@selector(unsatifieldBtnSelcted:)]) {
                            [weakSelf.delegate unsatifieldBtnSelcted:weakSelf.message];
                        }
                };
            } break;
            case JXMessageTypeFlow: {
                [_bubbleView setupFlowBubbleView];
                WEAKSELF;
                _bubbleView.flowCellImageTapBlock = ^{
                    if (weakSelf.delegate &&
                        [weakSelf.delegate
                         respondsToSelector:@selector(flowMessageCellSelected:)]) {
                        [weakSelf.delegate flowMessageCellSelected:message];
                        }
                };
                //判断是否点过赞和踩，是就不让点击了
                BOOL isTouchedSatidyOrunSatidy = NO;
                BOOL isTouchedSatidy = NO;
                BOOL isTouchedUnSatidy = NO;
                if (message.messageId) {
                  id istouch1 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidyOrunSatidy_%@",message.messageId]];
                    
                    id istouch2 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedSatidy_%@",message.messageId]];
                    
                    id istouch3 =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isTouchedunSatidy_%@",message.messageId]];
                    
                    if ([istouch1 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidyOrunSatidy = [istouch1 boolValue];
                    }
                    if ([istouch2 isKindOfClass:[NSNumber class]]) {
                        isTouchedSatidy = [istouch2 boolValue];
                    }
                    if ([istouch3 isKindOfClass:[NSNumber class]]) {
                        isTouchedUnSatidy = [istouch3 boolValue];
                    }
                }
                if (isTouchedSatidyOrunSatidy) {
                    _bubbleView.satisfiedBtn.userInteractionEnabled = NO;
                    _bubbleView.unSatisfiedBtn.userInteractionEnabled = NO;
                    
                    if (isTouchedSatidy && !isTouchedUnSatidy) {
                        _bubbleView.satisfiedBtn.selected = YES;
                        _bubbleView.unSatisfiedBtn.selected = NO;
                    }
                    
                    if (isTouchedUnSatidy && !isTouchedSatidy) {
                        _bubbleView.satisfiedBtn.selected = NO;
                        _bubbleView.unSatisfiedBtn.selected = YES;
                    }
                    
                }
                _bubbleView.satifieldBtnTapBlock  = ^{
                    if (weakSelf.delegate &&
                        [weakSelf.delegate
                         respondsToSelector:@selector(satifieldBtnSelcted:)]) {
                            [weakSelf.delegate satifieldBtnSelcted:weakSelf.message];
                        }
                };
                _bubbleView.unsatifieldBtnTapBlock  = ^{
                    if (weakSelf.delegate &&
                        [weakSelf.delegate
                         respondsToSelector:@selector(unsatifieldBtnSelcted:)]) {
                            [weakSelf.delegate unsatifieldBtnSelcted:weakSelf.message];
                        }
                };
            } break;
            default:
                break;
        }
    }

    if (message.type == JXMessageTypeAudio && message.isTranslate) {
        _translateView = [[UITextView alloc] init];
        _translateView.translatesAutoresizingMaskIntoConstraints = NO;
        _translateView.dataDetectorTypes = UIDataDetectorTypeNone;
        _translateView.backgroundColor = [UIColor whiteColor];
        [_translateView setSelectable: YES];
        [_translateView setEditable:NO];
        [_translateView setScrollEnabled:NO];
        _translateView.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
        [_translateView setTextAlignment:NSTextAlignmentLeft];
        _translateView.font = [UIFont systemFontOfSize:15];
        _translateView.textColor = [UIColor blackColor];
        _translateView.layer.cornerRadius = 5;
        _translateView.clipsToBounds = YES;
        [self.contentView addSubview:_translateView];
        [self.contentView bringSubviewToFront:_translateView];

        
        JXALogMsg(@"创建翻译视图");
    }

    [self _setupConstraintsWithMessage:message];

    if (message.type != JXMessageTypeText && message.type != JXMessageTypeSatisfield && message.type  != JXMessageTypeHotQuession && message.type  != JXMessageTypeBranchSearch && message.type  != JXMessageTypeGuessYouAsk && message.type != JXMessageTypeLeaveMessage && message.type  != JXMessageTypeFlow && message.type  != JXMessageTypeThreeInOne && message.type  != JXMessageTypeAfterSalesOrderRobot && message.type  != JXMessageTypeAfterSalesOneOrder && message.type  != JXMessageTypePreSalesMallOneOrder && message.type  != JXMessageTypePreSalesMallOrdersRobot && message.type  != JXMessageTypeLogistics) {
        UITapGestureRecognizer *tapRecognizer =
        [[UITapGestureRecognizer alloc] initWithTarget:self
                                                action:@selector(bubbleViewTapAction:)];
        [_bubbleView addGestureRecognizer:tapRecognizer];
    }

    UITapGestureRecognizer *tapRecognizer2 =
    [[UITapGestureRecognizer alloc] initWithTarget:self
                                            action:@selector(avatarViewTapAction:)];
    [_avatarView addGestureRecognizer:tapRecognizer2];
}

#pragma mark - Setup Constraints

- (void)_setupConstraintsWithMessage:(JXMessage *)message {
    // bubble view
    if (message.type == JXMessageTypeAudio && message.isTranslate) {
        [NSLayoutConstraint constraintWithItem:self.bubbleView
                                     attribute:NSLayoutAttributeHeight
                                     relatedBy:NSLayoutRelationLessThanOrEqual
                                        toItem:nil
                                     attribute:NSLayoutAttributeNotAnAttribute
                                    multiplier:1.0
                                      constant:50];
    } else {
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
                                                         attribute:NSLayoutAttributeBottom
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.contentView
                                                         attribute:NSLayoutAttributeBottom
                                                        multiplier:1.0
                                                          constant:-JXMessageCellPadding]];
    }
 
    if (message.type == JXMessageTypeHotQuession ||message.type == JXMessageTypeGuessYouAsk) {
        JXALogMsg(@"self.bubbleMaxWidth11%f",self.bubbleMaxWidth);
    }
        self.bubbleMaxWidthConstraint =
        [NSLayoutConstraint constraintWithItem:self.bubbleView
                                     attribute:NSLayoutAttributeWidth
                                     relatedBy:NSLayoutRelationLessThanOrEqual
                                        toItem:nil
                                     attribute:NSLayoutAttributeNotAnAttribute
                                    multiplier:1.0
                                      constant:self.bubbleMaxWidth];
    
   
    [self addConstraint:self.bubbleMaxWidthConstraint];
    //    self.bubbleMaxWidthConstraint.active = YES;



    // status button
    if (self.statusSize) {
        self.statusWidthConstraint =
        [NSLayoutConstraint constraintWithItem:self.statusButton
                                     attribute:NSLayoutAttributeWidth
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:nil
                                     attribute:NSLayoutAttributeNotAnAttribute
                                    multiplier:1.0
                                      constant:self.statusSize];
        [self addConstraint:self.statusWidthConstraint];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.statusButton
                                                         attribute:NSLayoutAttributeHeight
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.statusButton
                                                         attribute:NSLayoutAttributeWidth
                                                        multiplier:1.0
                                                          constant:0]];
    }

    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.statusButton
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bubbleView
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1.0
                                                      constant:0]];

    // activtiy
    self.activtiyWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.activity
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:self.activitySize];
    [self addConstraint:self.activtiyWidthConstraint];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.activity
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.activity
                                                     attribute:NSLayoutAttributeWidth
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.activity
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1.0
                                                      constant:0]];

    [self _updateHasReadWidthConstraint];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hasRead
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hasRead
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.statusButton
                                                     attribute:NSLayoutAttributeWidth
                                                    multiplier:1.0
                                                      constant:0]];
    // foreseeStatusView
    if (_foreseeStatusView) {
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.foreseeStatusView
                                                         attribute:NSLayoutAttributeCenterY
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.contentView
                                                         attribute:NSLayoutAttributeCenterY
                                                        multiplier:1.0
                                                          constant:0]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.foreseeStatusView
                                                         attribute:NSLayoutAttributeLeading
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.bubbleView
                                                         attribute:NSLayoutAttributeTrailing
                                                        multiplier:1
                                                          constant:8]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.foreseeStatusView
                                                         attribute:NSLayoutAttributeWidth
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeNotAnAttribute
                                                        multiplier:1
                                                          constant:10]];
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.foreseeStatusView
                                                         attribute:NSLayoutAttributeHeight
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.foreseeStatusView
                                                         attribute:NSLayoutAttributeWidth
                                                        multiplier:1.0
                                                          constant:0]];
    }
    
    
    if (message.type == JXMessageTypeAudio && message.isTranslate) {
        JXALogMsg(@"翻译视图加约束");
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.translateView
                                                         attribute:NSLayoutAttributeTop
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.bubbleView
                                                         attribute:NSLayoutAttributeBottom
                                                        multiplier:1.0
                                                          constant:JXMessageCellPadding]];
        
        
       
        
        CGFloat bubbleMaxWidth = self.bubbleMaxWidth;
        if ([UIDevice currentDevice].systemVersion.floatValue == 7.0) {
            bubbleMaxWidth = 200;
        }
        bubbleMaxWidth -= (self.leftBubbleMargin.left + self.leftBubbleMargin.right +
                           self.rightBubbleMargin.left + self.rightBubbleMargin.right) /
        2;
   
        CGFloat height =   self.bubbleMargin.top + self.bubbleMargin.bottom;
        
        CGRect rect;
        [message setCellWidth:(self.bubbleMaxWidth - JXMessageCellPadding * 2)];
        NSMutableAttributedString *text = message.attributedText;
        
                    if (!text) {
                        JXALogMsg(@"给翻译视图设置高222");
                        text = [[NSMutableAttributedString alloc] initWithString:message.textToDisplay];
                    }
        
        if (text) {
            NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
            [text addAttribute:NSFontAttributeName
                         value:[UIFont systemFontOfSize:15]
                         range:NSMakeRange(0, [text.string length])];
            //文本气泡高将nil改为null匹配
            rect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth-20, CGFLOAT_MAX)
                                      options:options
                                      context:NULL];
            height += (rect.size.height > 20 ? rect.size.height : 20)+20;
        }
        CGFloat translateViewWidth =  self.bubbleMargin.left + self.bubbleMargin.right + rect.size.width + JXMessageCellPadding * 2 +20;
        
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.translateView
                                                         attribute:NSLayoutAttributeWidth
                                                         relatedBy:NSLayoutRelationLessThanOrEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeNotAnAttribute
                                                        multiplier:1.0
                                                          constant:translateViewWidth]];
        
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.translateView
                                                         attribute:NSLayoutAttributeHeight
                                                         relatedBy:NSLayoutRelationLessThanOrEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeNotAnAttribute
                                                        multiplier:1.0
                                                          constant:height]];

        if (message.isSender) {
            [self addConstraint:[NSLayoutConstraint constraintWithItem:self.translateView
                                                             attribute:NSLayoutAttributeRight
                                                             relatedBy:NSLayoutRelationEqual
                                                                toItem:self.bubbleView
                                                             attribute:NSLayoutAttributeRight
                                                            multiplier:1.0
                                                              constant:0]];
        } else {
            [self addConstraint:[NSLayoutConstraint constraintWithItem:self.translateView
                                                             attribute:NSLayoutAttributeLeft
                                                             relatedBy:NSLayoutRelationEqual
                                                                toItem:self.bubbleView
                                                             attribute:NSLayoutAttributeLeft
                                                            multiplier:1.0
                                                              constant:0]];
        }
    }
    

//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.heightView
//                                                                   attribute:NSLayoutAttributeBottom
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                                   attribute:NSLayoutAttributeBottom
//                                                                  multiplier:1.0
//                                                                    constant:-35]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.heightView
//                                                                   attribute:NSLayoutAttributeLeft
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                        toItem:self.contentView
//                                                                   attribute:NSLayoutAttributeLeft
//                                                                  multiplier:1.0
//                                                                    constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.heightView
//                                                                   attribute:NSLayoutAttributeRight
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                    toItem:self.contentView
//                                                                   attribute:NSLayoutAttributeRight
//                                                                  multiplier:1.0
//                                                                    constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.heightView
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1.0
//                                                      constant:35]];

}

#pragma mark - Update Constraint

- (void)_updateHasReadWidthConstraint {
    if (!_hasRead) return;
    [self removeConstraint:self.hasReadWidthConstraint];

    self.hasReadWidthConstraint =
    [NSLayoutConstraint constraintWithItem:_hasRead
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:0
                                  constant:40];
    [self addConstraint:self.hasReadWidthConstraint];
}

- (void)_updateStatusButtonWidthConstraint {
    if (!_statusButton) return;
    [self removeConstraint:self.statusWidthConstraint];

    self.statusWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.statusButton
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:0
                                  constant:self.statusSize];
    [self addConstraint:self.statusWidthConstraint];
}

- (void)_updateActivityWidthConstraint {
    if (!_activity) return;
    [self removeConstraint:self.activtiyWidthConstraint];

    self.statusWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.activity
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:0
                                  constant:self.activitySize];
    [self addConstraint:self.activtiyWidthConstraint];
}

- (void)_updateBubbleMaxWidthConstraint {
    if (!_bubbleView) return;
    [self removeConstraint:self.bubbleMaxWidthConstraint];

    self.bubbleMaxWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.bubbleView
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationLessThanOrEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:self.bubbleMaxWidth];
    [self addConstraint:self.bubbleMaxWidthConstraint];
    if (self.message.type == JXMessageTypeHotQuession ||self.message.type == JXMessageTypeGuessYouAsk) {
//           JXALogMsg(@"self.bubbleMaxWidth12%f",self.bubbleMaxWidth);
       }
   
}

- (NSMutableAttributedString *)attributedTextWithPhoneNumbersWithAttributedString:(NSMutableAttributedString *)attributedText {
    // 匹配 5 位及以上数字的电话号码
    NSString *text = attributedText.string;
    
    // 匹配 http 链接
           NSString *urlPattern = @"(http|https)://[^\\s]+";
           NSRegularExpression *urlRegex = [NSRegularExpression regularExpressionWithPattern:urlPattern options:0 error:nil];
           NSArray<NSTextCheckingResult *> *urlMatches = [urlRegex matchesInString:text options:0 range:NSMakeRange(0, text.length)];
           
           // 标记 http 链接范围
           NSMutableIndexSet *urlRanges = [NSMutableIndexSet indexSet];
           for (NSTextCheckingResult *urlMatch in urlMatches) {
               [urlRanges addIndexesInRange:urlMatch.range];
           }
           
           // 匹配 5 位及以上数字的电话号码
//           NSString *phonePattern = @"\\d{5,}";
//    NSString *phonePattern = @"(\\d{3,4}-\\d{5,})|(\\d{5,})";
//    NSString *phonePattern = @"(?<!\\d)\\d{5,14}(?!\\d)";
    NSString *phonePattern = @"(?<!\\d)(0\\d{2,3}-\\d{5,14}|\\d{5,14})(?!\\d)";
    
           NSRegularExpression *phoneRegex = [NSRegularExpression regularExpressionWithPattern:phonePattern options:0 error:nil];
           [phoneRegex enumerateMatchesInString:text options:0 range:NSMakeRange(0, text.length) usingBlock:^(NSTextCheckingResult * _Nullable result, NSMatchingFlags flags, BOOL * _Nonnull stop) {
               if (result) {
                   if (![urlRanges containsIndexesInRange:result.range]) {
                       NSString *phoneNumber = [text substringWithRange:result.range];
                       NSString *telURLString = [NSString stringWithFormat:@"tel:%@", phoneNumber];
                       NSURL *telURL = [NSURL URLWithString:telURLString];
                       [attributedText addAttribute:NSLinkAttributeName value:telURL range:result.range];
                   }
               }
           }];
           
//    @"(?<!\\d)\\d{5,14}(?!\\d)";

        // 匹配 5 位及以上数字的电话号码
//        NSString *phonePattern = @"\\b\\d{5,}\\b";
//    NSString *phonePattern = @"^(?!.*(http|https|ftp|mailto):)[0-9]{5,}$";
//    NSString *phonePattern = @"(?<!(?:http|https)://[^\\s]*)(\\d{5,})(?!(?:[^\\s]*\\.(?:jpg|jpeg|png|gif|bmp|webp))|(?:[^\\s]*[/\\?#]))";
//        NSRegularExpression *phoneRegex = [NSRegularExpression regularExpressionWithPattern:phonePattern options:0 error:nil];
//        [phoneRegex enumerateMatchesInString:text options:0 range:NSMakeRange(0, text.length) usingBlock:^(NSTextCheckingResult * _Nullable result, NSMatchingFlags flags, BOOL * _Nonnull stop) {
//            if (result) {
//                NSString *phoneNumber = [text substringWithRange:result.range];
//                NSString *telURLString = [NSString stringWithFormat:@"tel:%@", phoneNumber];
//                NSURL *telURL = [NSURL URLWithString:telURLString];
//                [attributedText addAttribute:NSLinkAttributeName value:telURL range:result.range];
//            }
//        }];
    
    //匹配工单，订单
    // 定义正则表达式
//        NSString *pattern = @"[a-zA-Z]{2}\\d{8,}";
    NSString *pattern = @"(?i)[a-z]{2}\\d{8,}";
   
        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:nil];

        // 进行匹配
        [regex enumerateMatchesInString:text options:0 range:NSMakeRange(0, text.length) usingBlock:^(NSTextCheckingResult * _Nullable result, NSMatchingFlags flags, BOOL * _Nonnull stop) {
            if (result) {
                NSRange range = result.range;
                // 设置点击事件
                [attributedText addAttribute:NSLinkAttributeName value:@"" range:range];
                // 设置文本颜色和去除下划线
                [attributedText addAttribute:NSForegroundColorAttributeName value:[UIColor blueColor] range:range];
                [attributedText addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleNone) range:range];
            }
        }];
    
    //去掉下划线
    [attributedText enumerateAttribute:NSLinkAttributeName inRange:NSMakeRange(0, attributedText.length) options:0 usingBlock:^(id  _Nullable value, NSRange range, BOOL * _Nonnull stop) {
            if (value) {
                [attributedText addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleNone) range:range];
            }
        }];
    
//找出 <strong> 标签的范围并加粗
    // 遍历属性字符串，找出 <strong> 标签的范围
           [attributedText enumerateAttribute:NSFontAttributeName inRange:NSMakeRange(0, attributedText.length) options:0 usingBlock:^(id  _Nullable value, NSRange range, BOOL * _Nonnull stop) {
               if ([value isKindOfClass:[UIFont class]]) {
                   UIFont *font = (UIFont *)value;
                   if ([font.fontName containsString:@"Bold"]) {
                       // 设置加粗样式
                       UIFont *boldFont = [UIFont boldSystemFontOfSize:font.pointSize];
                       [attributedText addAttribute:NSFontAttributeName value:boldFont range:range];
                   }
               }
           }];
    
    //匹配链接
    //NSDocumentTypeDocumentAttribute : NSHTMLTextDocumentType
//    [attributedText
//     addAttribute:NSDocumentTypeDocumentAttribute
//     value:NSHTMLTextDocumentType
//     range:NSMakeRange(0, [attributedText.string length])];
    return attributedText;
}

#pragma mark - setter

- (void)setMessage:(JXMessage *)message {
    _message = message;
    if ([self isCustomBubbleView:message]) {
        [self setCustomMessage:message];
    } else {
        switch (message.type) {
            case JXMessageTypeForeseeComposing:
            case JXMessageTypeText:
            case JXMessageTypeLeaveMessage:
            {
                
                    if (message.attributedText) {
                        
                        [message.attributedText
                         addAttribute:NSFontAttributeName
                         value:[UIFont systemFontOfSize:15]
                         range:NSMakeRange(0, [message.attributedText.string length])];
                        
                        if (message.isSender) {
                            UIColor *color = _messageTextColor;
                            [message.attributedText addAttribute:NSForegroundColorAttributeName
                                                           value:color
                                                range:NSMakeRange(0, [message.attributedText.string length])];
                        }
                       
                        
                        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                           paragraphStyle.lineSpacing = 4; // 设置行间距
                        [message.attributedText addAttribute:NSParagraphStyleAttributeName
                                                       value:paragraphStyle
                                            range:NSMakeRange(0, [message.attributedText.string length])];
                        
                        [message.attributedText addAttribute:NSDocumentTypeDocumentAttribute
                                                       value:NSHTMLTextDocumentType
                                            range:NSMakeRange(0, [message.attributedText.string length])];
                        if (message.isNotCheckPhone) {
                            JXALogMsg(@"不需要检测电话");
                            JXALogMsg(@"%@",message.textToDisplay);
                            [_bubbleView.textLabel setAttributedText:nil];
                            [_bubbleView.textLabel setAttributedText:message.attributedText];
                        } else {
//                            NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
//                            [_bubbleView.textLabel setAttributedText:nil];
//    //                        [_bubbleView.textLabel setAttributedText:message.attributedText];
//                                JXALogMsg(@"需要检测电话");
//                                JXALogMsg(@"%@",message.textToDisplay);
//                                [_bubbleView.textLabel setAttributedText:attributedText];
                            
                            dispatch_async(dispatch_get_main_queue(), ^{
                                NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
                             attributedText = [self setBlodFontWithMessage:message AttributedString:attributedText];
                                [_bubbleView.textLabel setAttributedText:nil];
                                [_bubbleView.textLabel setAttributedText:attributedText];
                            });
                        }
                        

               
                       
                        
                    } else {
                        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                           paragraphStyle.lineSpacing = 4; // 设置行间距
                        // 创建属性字符串
                            NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
                            [attributedText addAttribute:NSParagraphStyleAttributeName
                                                   value:paragraphStyle
                                                   range:NSMakeRange(0, message.textWithEmoji.length)];
                        [attributedText
                         addAttribute:NSFontAttributeName
                         value:[UIFont systemFontOfSize:15]
                         range:NSMakeRange(0, [attributedText.string length])];
                        UIColor *color = _messageTextColor;
                        [attributedText addAttribute:NSForegroundColorAttributeName
                                                       value:color
                                            range:NSMakeRange(0, [attributedText.string length])];
                        [attributedText addAttribute:NSDocumentTypeDocumentAttribute
                                                       value:NSHTMLTextDocumentType
                                            range:NSMakeRange(0, [attributedText.string length])];
                        if (!message.isNotCheckPhone) {
                            JXALogMsg(@"需要检测电话1");
                            JXALogMsg(@"%@",message.textToDisplay);
                            attributedText =  [self attributedTextWithPhoneNumbersWithAttributedString:attributedText];
                        }
                       
                        
                        [_bubbleView.textLabel setAttributedText:nil];
                        [_bubbleView.textLabel setAttributedText:attributedText];
                        
    //                    _bubbleView.textLabel.text = nil;
    //                    _bubbleView.textLabel.text = message.textWithEmoji;
    //                    _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                    }
                    
                    
                    
                    
                    
                    if (message.type == JXMessageTypeForeseeComposing) {
                        _foreseeStatusView.hidden = NO;
                    } else {
                        _foreseeStatusView.hidden = YES;
                    }
                
            } break;
            case JXMessageTypeHotQuession: {
                //热点消息
                _bubbleView.hotQuessions = self.message.hotQuestionList;
                JXALogMsg(@"_bubbleView.hotQuessions.count2=%zd",_bubbleView.hotQuessions.count);
                if (_bubbleView.showHotQuessions.count) {
                    [_bubbleView.hotQuessionTableView reloadData];
                } else {
                    if ( _bubbleView.hotQuessions.count <= 5) {
                        _bubbleView.showHotQuessions = [NSMutableArray arrayWithArray: _bubbleView.hotQuessions];
                    } else {
                        NSArray *array = [_bubbleView.hotQuessions subarrayWithRange:NSMakeRange(0, 5)];
                        _bubbleView.showHotQuessions = [NSMutableArray arrayWithArray:array];
                    }
                    [_bubbleView.hotQuessionTableView reloadData];
                }
                
            } break;
            case JXMessageTypeGuessYouAsk: {
                //猜你还想问消息
                _bubbleView.hotQuessions = self.message.guessItems;
////                _bubbleView.hotQuessionLabel.text = self.message.guessTitle;
                NSMutableAttributedString *guessTitleStr = [self.message attributedTextWithText:self.message.guessTitle];
                //加行间距
                [guessTitleStr addAttribute:NSFontAttributeName
                                 value:[UIFont systemFontOfSize:15]
                                 range:NSMakeRange(0, [guessTitleStr.string length])];
                NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                paragraphStyle.lineSpacing = 4; // 设置行间距
                [guessTitleStr addAttribute:NSParagraphStyleAttributeName
                                                   value:paragraphStyle
                                        range:NSMakeRange(0, [guessTitleStr.string length])];
                [guessTitleStr addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0, [guessTitleStr.string length])]; //张超0507 去掉下划线

                [_bubbleView.textLabel setAttributedText:guessTitleStr];//张超0507
                JXALogMsg(@"_bubbleView.hotQuessions.count2=%zd",_bubbleView.hotQuessions.count);
                
//                if (_bubbleView.showHotQuessions.count) {
//                    [_bubbleView.hotQuessionTableView reloadData];
//                } else {
//                    if ( _bubbleView.hotQuessions.count <= 5) {
                        _bubbleView.showHotQuessions = [NSMutableArray arrayWithArray: _bubbleView.hotQuessions];
//                    } else {
//                        NSArray *array = [_bubbleView.hotQuessions subarrayWithRange:NSMakeRange(0, 5)];
//                        _bubbleView.showHotQuessions = [NSMutableArray arrayWithArray:array];
//                    }
                    [_bubbleView.hotQuessionTableView reloadData];
//                }
                
            } break;
            case JXMessageTypeThreeInOne: {
                //文本
                if (message.attributedText) {
                    
                    [message.attributedText
                     addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [message.attributedText.string length])];
//                    UIColor *color = _messageTextColor;
//                    [message.attributedText addAttribute:NSForegroundColorAttributeName
//                                                   value:color
//                                        range:NSMakeRange(0, [message.attributedText.string length])];
                    
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                       paragraphStyle.lineSpacing = 4; // 设置行间距
                    [message.attributedText addAttribute:NSParagraphStyleAttributeName
                                                   value:paragraphStyle
                                        range:NSMakeRange(0, [message.attributedText.string length])];
                    
                    //a标签使其换行并向右偏移 10 个单位
                    [message.attributedText enumerateAttribute:NSLinkAttributeName inRange:NSMakeRange(0, message.attributedText.length) options:0 usingBlock:^(id  _Nullable value, NSRange range, BOOL * _Nonnull stop) {
                        if (value) {
                            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                            paragraphStyle.firstLineHeadIndent = 10;
                            paragraphStyle.headIndent = 10;
                            [message.attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:range];
                        }
                    }];
                        

                    NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
                    [_bubbleView.textLabel setAttributedText:nil];
                        [_bubbleView.textLabel setAttributedText:attributedText];
                    

                    
                } else {
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                       paragraphStyle.lineSpacing = 4; // 设置行间距
                    // 创建属性字符串
                        NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
                        [attributedText addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                               range:NSMakeRange(0, message.textWithEmoji.length)];
                    [attributedText
                     addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [attributedText.string length])];
//                    UIColor *color = _messageTextColor;
//                    [attributedText addAttribute:NSForegroundColorAttributeName
//                                                   value:color
//                                        range:NSMakeRange(0, [attributedText.string length])];
                    
                    //a标签使其换行并向右偏移 10 个单位
                    [message.attributedText enumerateAttribute:NSLinkAttributeName inRange:NSMakeRange(0, message.attributedText.length) options:0 usingBlock:^(id  _Nullable value, NSRange range, BOOL * _Nonnull stop) {
                        if (value) {
                            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                            paragraphStyle.firstLineHeadIndent = 10;
                            paragraphStyle.headIndent = 10;
                            [message.attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:range];
                        }
                    }];
                    
                    attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
                    [_bubbleView.textLabel setAttributedText:nil];
                    [_bubbleView.textLabel setAttributedText:attributedText];
                    
//                    _bubbleView.textLabel.text = nil;
//                    _bubbleView.textLabel.text = message.textWithEmoji;
//                    _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                }
                
                
                
                
                
                if (message.type == JXMessageTypeForeseeComposing) {
                    _foreseeStatusView.hidden = NO;
                } else {
                    _foreseeStatusView.hidden = YES;
                }
                
                // 解析链接并替换为自定义按钮
                   [self replaceLinksWithCustomButtons];
                
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                                          NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
                                                          attributedText = [self setBlodFontWithMessage:message AttributedString:attributedText];
                                                          [_bubbleView.textLabel setAttributedText:nil];
                                                              [_bubbleView.textLabel setAttributedText:attributedText];
                                                      });
                
                //猜你还想问消息
                _bubbleView.hotQuessions = self.message.guessItems;
//                _bubbleView.hotQuessionLabel.text = self.message.guessTitle;
                NSAttributedString *guessTitleStr = [self.message attributedTextWithText:self.message.guessTitle];
                _bubbleView.hotQuessionLabel.attributedText = guessTitleStr;
                [_bubbleView.hotQuessionView setImage:JXChatImage(@"hotspot")];
                JXALogMsg(@"_bubbleView.hotQuessions.count2=%zd",_bubbleView.hotQuessions.count);
                if (_bubbleView.showHotQuessions.count) {
                    [_bubbleView.hotQuessionTableView reloadData];
                } else {
                    if ( _bubbleView.hotQuessions.count <= 5) {
                        _bubbleView.showHotQuessions = [NSMutableArray arrayWithArray: _bubbleView.hotQuessions];
                    } else {
                        NSArray *array = [_bubbleView.hotQuessions subarrayWithRange:NSMakeRange(0, 5)];
                        _bubbleView.showHotQuessions = [NSMutableArray arrayWithArray:array];
                    }
                    [_bubbleView.hotQuessionTableView reloadData];
                }
                //点赞点踩
                
                
                
            } break;
            case JXMessageTypeLogistics: {
                if (message.attributedText) {
                    
                    [message.attributedText
                     addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [message.attributedText.string length])];
                    
                    if (message.isSender) {
                        UIColor *color = _messageTextColor;
                        [message.attributedText addAttribute:NSForegroundColorAttributeName
                                                       value:color
                                            range:NSMakeRange(0, [message.attributedText.string length])];
                    }
                   
                    
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                       paragraphStyle.lineSpacing = 4; // 设置行间距
                    [message.attributedText addAttribute:NSParagraphStyleAttributeName
                                                   value:paragraphStyle
                                        range:NSMakeRange(0, [message.attributedText.string length])];
                    
                    [message.attributedText addAttribute:NSDocumentTypeDocumentAttribute
                                                   value:NSHTMLTextDocumentType
                                        range:NSMakeRange(0, [message.attributedText.string length])];
                    if (message.isNotCheckPhone) {
                        JXALogMsg(@"不需要检测电话");
                        JXALogMsg(@"%@",message.textToDisplay);
                        [_bubbleView.textLabel setAttributedText:nil];
                        [_bubbleView.textLabel setAttributedText:message.attributedText];
                    } else {
//                            NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
//                            [_bubbleView.textLabel setAttributedText:nil];
//    //                        [_bubbleView.textLabel setAttributedText:message.attributedText];
//                                JXALogMsg(@"需要检测电话");
//                                JXALogMsg(@"%@",message.textToDisplay);
//                                [_bubbleView.textLabel setAttributedText:attributedText];
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
                         attributedText = [self setBlodFontWithMessage:message AttributedString:attributedText];
                            [_bubbleView.textLabel setAttributedText:nil];
                            [_bubbleView.textLabel setAttributedText:attributedText];
                        });
                    }
                    

           
                   
                    
                } else {
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                       paragraphStyle.lineSpacing = 4; // 设置行间距
                    // 创建属性字符串
                        NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
                        [attributedText addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                               range:NSMakeRange(0, message.textWithEmoji.length)];
                    [attributedText
                     addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [attributedText.string length])];
                    UIColor *color = _messageTextColor;
                    [attributedText addAttribute:NSForegroundColorAttributeName
                                                   value:color
                                        range:NSMakeRange(0, [attributedText.string length])];
                    [attributedText addAttribute:NSDocumentTypeDocumentAttribute
                                                   value:NSHTMLTextDocumentType
                                        range:NSMakeRange(0, [attributedText.string length])];
                    if (!message.isNotCheckPhone) {
                        JXALogMsg(@"需要检测电话1");
                        JXALogMsg(@"%@",message.textToDisplay);
                        attributedText =  [self attributedTextWithPhoneNumbersWithAttributedString:attributedText];
                    }
                   
                    
                    [_bubbleView.textLabel setAttributedText:nil];
                    [_bubbleView.textLabel setAttributedText:attributedText];
                    
//                    _bubbleView.textLabel.text = nil;
//                    _bubbleView.textLabel.text = message.textWithEmoji;
//                    _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                }
                
                
                
                
                
                if (message.type == JXMessageTypeForeseeComposing) {
                    _foreseeStatusView.hidden = NO;
                } else {
                    _foreseeStatusView.hidden = YES;
                }
                
                //快递公司
                _bubbleView.expressCompanyLabel.text = message.express;
                
                //快递单号
                _bubbleView.expressNumLabel.text = message.number;
                
                //物流信息数组
                _bubbleView.logisticsInfos = message.orderLogisticDetailHisOutputVOS;
                
            
                if (_bubbleView.logisticsInfos.count) {
                    [_bubbleView.logisticsInfoTableView reloadData];
                    CGFloat tableViewHeight = _bubbleView.logisticsInfoTableView.contentSize.height;
                    JXALogMsg(@"logisticsInfoTableViewH1=%lf",tableViewHeight);
                }
                //点赞点踩
                
                
                
            } break;
            case JXMessageTypeSatisfield: {
                if (message.attributedText) {
                    [message.attributedText
                     addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [message.attributedText.string length])];
                    
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                       paragraphStyle.lineSpacing = 4; // 设置行间距
                    [message.attributedText addAttribute:NSParagraphStyleAttributeName
                                                   value:paragraphStyle
                                        range:NSMakeRange(0, [message.attributedText.string length])];
                    
//                    [_bubbleView.textLabel setAttributedText:nil];
//                    [_bubbleView.textLabel setAttributedText:message.attributedText];
                    
//                    NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
//                    [_bubbleView.textLabel setAttributedText:nil];
//                        [_bubbleView.textLabel setAttributedText:attributedText];
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSMutableAttributedString *attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
                        attributedText = [self setBlodFontWithMessage:message AttributedString:attributedText];
                        [_bubbleView.textLabel setAttributedText:nil];
                            [_bubbleView.textLabel setAttributedText:attributedText];
                    });
                } else {
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                       paragraphStyle.lineSpacing = 4; // 设置行间距
                    // 创建属性字符串
                        NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
                        [attributedText addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                               range:NSMakeRange(0, message.textWithEmoji.length)];
                    [attributedText
                     addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [attributedText.string length])];
                    
//                    UIColor *color = _messageTextColor;
//                    [attributedText addAttribute:NSForegroundColorAttributeName
//                                                   value:color
//                                        range:NSMakeRange(0, [attributedText.string length])];
                    
                    attributedText = [self attributedTextWithPhoneNumbersWithAttributedString:message.attributedText];
                    [_bubbleView.textLabel setAttributedText:nil];
                    [_bubbleView.textLabel setAttributedText:attributedText];
                    
//                    _bubbleView.textLabel.text = nil;
//                    _bubbleView.textLabel.text = message.textWithEmoji;
//                    _bubbleView.textLabel.font = [UIFont systemFontOfSize:15];
                }
                if (message.type == JXMessageTypeForeseeComposing) {
                    _foreseeStatusView.hidden = NO;
                } else {
                    _foreseeStatusView.hidden = YES;
                }
                _bubbleView.thankSatisfiedLabel.text = message.evaluationResult;
                if (message.isSatisfy) {
                    JXALogMsg(@"isSatisfy");
                    _bubbleView.satisfiedBtn.hidden = YES;
                    _bubbleView.unSatisfiedBtn.hidden = YES;
                    _bubbleView.thankSatisfiedLabel.hidden = NO;
                } else {
                    JXALogMsg(@"eeeisSatisfy");
                    _bubbleView.satisfiedBtn.hidden = NO;
                    _bubbleView.unSatisfiedBtn.hidden = NO;
                    _bubbleView.thankSatisfiedLabel.hidden = YES;
                }
            } break;
            case JXMessageTypeImage: {
                dispatch_async(dispatch_get_main_queue(), ^{

                    if (message.isSender) {
                                            UIImage *image = [UIImage
                                                              imageWithContentsOfFile:_message.isSender ? _message.localURL
                                                              : _message.thumbUrlToDisplay];
                                            if (image) _bubbleView.imageView.image = image;
                    } else {
                        if ([message.fileName containsString:@"gif"]) {
                            [self setImageView];//显示普通图片和gif图片,但是没有占位图了，要看下
                        } else {
                            UIImage *image = [UIImage
                                              imageWithContentsOfFile:_message.isSender ? _message.localURL
                                              : _message.thumbUrlToDisplay];
                            if (image) _bubbleView.imageView.image = image;
                        }
                        
                    }
                   
                });
            } break;
            case JXMessageTypeLocation: {
                if ([_message.label containsString:@"|"]) {
                    NSRange range = [_message.label rangeOfString:@"|"];
                    NSString *placeName;
                    NSString *loction;
                    if (range.length) {
                        placeName =  [_message.label substringToIndex:range.location];
                        loction = [_message.label substringFromIndex:range.location + 1];
                    } else {
                        loction = _message.label;
                    }
                   
                    
//                    _bubbleView.placeNameLabel.text = placeName;
//                    _bubbleView.locationLabel.text = loction;
                    _bubbleView.placeNameLabel.text =
                    [NSString stringWithFormat:@"%@",placeName];
                    _bubbleView.locationLabel.text = [NSString stringWithFormat:@"%@",loction];
//                    _bubbleView.locationImageView.image = JXChatImage(@"LocationDefault");
                    if (message.isSender) {
                        //https://restapi.amap.com/v3/staticmap?location=%f,%f&zoom=10&size=750*300&markers=mid,,A:%f,%f&key=ee95e52bf08006f63fd29bcfbcf21df0
                        
                        NSString *jingtaiurl;
                        NSString *type;
                        NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
                      if (cachedType.length) {
                          type = cachedType;
                      } else {
                          type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
                      }
                        
                        if ([type isEqualToString:@"zhchangan"]) {
                            //https://api.map.baidu.com/staticimage/v2?ak=2zqnALtJMzG0czmzyF6KQsDWPT1us6Ig&width=600&height=300&center=113.35062595189,23.127035612733&zoom=16&markers=113.35062595189,23.127035612733
                            jingtaiurl = [NSString stringWithFormat:@"https://api.map.baidu.com/staticimage/v2?ak=2zqnALtJMzG0czmzyF6KQsDWPT1us6Ig&width=600&height=300&center=%f,%f&zoom=16&markers=%f,%f",_message.longitude,_message.latitude,_message.longitude,_message.latitude];
                        }else {
                            jingtaiurl = [NSString stringWithFormat:@"https://restapi.amap.com/v3/staticmap?location=%f,%f&zoom=16&size=600*300&markers=mid,,A:%f,%f&key=d994545ab3d9d1e0091170e27928ffd0",_message.longitude,_message.latitude,_message.longitude,_message.latitude];
                        }
                        
                                   
                                     jingtaiurl=  [jingtaiurl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
                                     
                                     JXALogMsg(@"jingtaiurl=%@",jingtaiurl);
                                     //PhotoDefaultIcon LocationDefault
                        [_bubbleView.locationImageView sd_setImageWithURL:[NSURL URLWithString:jingtaiurl] placeholderImage:JXChatImage(@"PhotoDefaultIcon") completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                            if (image) {
                            CGFloat ratio = image.size.width / image.size.height;
//
                                UIImage *originalImage = image;
                                // 目标宽度，设为与原始图像宽度相同
                                CGFloat targetWidth = self.bubbleMaxWidth;
                                // 获取原始图像的宽高比
                                CGFloat aspectRatio = originalImage.size.width / originalImage.size.height;
                                // 根据目标宽度和宽高比计算目标高度
                                CGFloat targetHeight = targetWidth / aspectRatio;

                                // 创建新的图形上下文
                                UIGraphicsBeginImageContextWithOptions(CGSizeMake(targetWidth, targetHeight), NO, 0.0);
                                // 在新的图形上下文中绘制原始图像
                                [originalImage drawInRect:CGRectMake(0, 0, targetWidth, targetHeight)];
                                // 从当前图形上下文获取新生成的图像
                                UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
                                // 结束图形上下文
                                UIGraphicsEndImageContext();
                                _bubbleView.locationImageView.image = newImage;
                            }
                        }];
                    } else {
                        NSString *dataString = message.remoteURL;
                        dataString = nil;//这样设置坐席发的就不会base64的数据
                        
                        // 提取 base64 编码部分，需要先找到 base64 数据的起始位置
                        NSRange base64Range = [dataString rangeOfString:@","];
                        if (dataString.length) {
                            if (base64Range.location != NSNotFound) {
                                NSString *base64EncodedData = [dataString substringFromIndex:base64Range.location + 1];
                                NSData *imageData = [[NSData alloc] initWithBase64EncodedString:base64EncodedData options:0];
                                UIImage *image = [UIImage imageWithData:imageData];
                                if (image) {
                                    UIImage *originalImage = image;
                                    // 目标宽度，设为与原始图像宽度相同
                                    CGFloat targetWidth = self.bubbleMaxWidth;
                                    // 获取原始图像的宽高比
                                    CGFloat aspectRatio = originalImage.size.width / originalImage.size.height;
                                    // 根据目标宽度和宽高比计算目标高度
                                    CGFloat targetHeight = targetWidth / aspectRatio;

                                    // 创建新的图形上下文
                                    UIGraphicsBeginImageContextWithOptions(CGSizeMake(targetWidth, targetHeight), NO, 0.0);
                                    // 在新的图形上下文中绘制原始图像
                                    [originalImage drawInRect:CGRectMake(0, 0, targetWidth, targetHeight)];
                                    // 从当前图形上下文获取新生成的图像
                                    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
                                    // 结束图形上下文
                                    UIGraphicsEndImageContext();
                                    _bubbleView.locationImageView.image = newImage;
    //                                _bubbleView.locationImageView.image = image;
                                }
                            }
                        } else {
                            NSString *jingtaiurl;
                            NSString *type;
                            NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
                          if (cachedType.length) {
                              type = cachedType;
                          } else {
                              type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
                          }
                            
                            if ([type isEqualToString:@"zhchangan"]) {
                                //https://api.map.baidu.com/staticimage/v2?ak=2zqnALtJMzG0czmzyF6KQsDWPT1us6Ig&width=600&height=300&center=113.35062595189,23.127035612733&zoom=16&markers=113.35062595189,23.127035612733
                                jingtaiurl = [NSString stringWithFormat:@"https://api.map.baidu.com/staticimage/v2?ak=2zqnALtJMzG0czmzyF6KQsDWPT1us6Ig&width=600&height=300&center=%f,%f&zoom=16&markers=%f,%f",_message.longitude,_message.latitude,_message.longitude,_message.latitude];
                            }else {
                                jingtaiurl = [NSString stringWithFormat:@"https://restapi.amap.com/v3/staticmap?location=%f,%f&zoom=16&size=600*300&markers=mid,,A:%f,%f&key=d994545ab3d9d1e0091170e27928ffd0",_message.longitude,_message.latitude,_message.longitude,_message.latitude];
                            }
                            
                                       
                                         jingtaiurl=  [jingtaiurl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
                                         
                                         JXALogMsg(@"jingtaiurl=%@",jingtaiurl);
                                         
                            [_bubbleView.locationImageView sd_setImageWithURL:[NSURL URLWithString:jingtaiurl] placeholderImage:JXChatImage(@"PhotoDefaultIcon") completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                if (image) {
                                CGFloat ratio = image.size.width / image.size.height;
    //
                                    UIImage *originalImage = image;
                                    // 目标宽度，设为与原始图像宽度相同
                                    CGFloat targetWidth = self.bubbleMaxWidth;
                                    // 获取原始图像的宽高比
                                    CGFloat aspectRatio = originalImage.size.width / originalImage.size.height;
                                    // 根据目标宽度和宽高比计算目标高度
                                    CGFloat targetHeight = targetWidth / aspectRatio;

                                    // 创建新的图形上下文
                                    UIGraphicsBeginImageContextWithOptions(CGSizeMake(targetWidth, targetHeight), NO, 0.0);
                                    // 在新的图形上下文中绘制原始图像
                                    [originalImage drawInRect:CGRectMake(0, 0, targetWidth, targetHeight)];
                                    // 从当前图形上下文获取新生成的图像
                                    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
                                    // 结束图形上下文
                                    UIGraphicsEndImageContext();
                                    _bubbleView.locationImageView.image = newImage;
                                }
                            }];
                        }
                        
                        
                    }
                } else {
                    _bubbleView.locationLabel.text = _message.label;
                    [_bubbleView.locationImageView sd_setImageWithURL:[NSURL URLWithString:_message.remoteURL] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
                }
            } break;
            case JXMessageTypeAudio: {
                if (_bubbleView.voiceImageView) {
                    self.bubbleView.voiceImageView.image =
//                    self.message.isSender ? JXChatImage(@"voiceMes_Send")
//                    : JXChatImage(@"voiceMes_Recieved");
                    self.message.isSender ? JXChatImage(@"Voice03")
                    : JXChatImage(@"Voice02");
                    _bubbleView.voiceImageView.contentMode = UIViewContentModeCenter;
                    _bubbleView.voiceImageView.animationImages =
                    _message.isSender ? self.sendMessageVoiceAnimationImages
                    : self.recvMessageVoiceAnimationImages;
                }
                if (!_message.isSender) {
                    _bubbleView.unReadView.hidden = _message.isRead;
                }

                if (_message.isMediaPlaying) {
                    [_bubbleView.voiceImageView startAnimating];
                } else {
                    [_bubbleView.voiceImageView stopAnimating];
                }

                _bubbleView.voiceDurationLabel.text = _message.durationDes;
                if (self.message.textToDisplay.length == 0) {
                    self.translateView.text = @"";
                }else {
                    self.translateView.text = self.message.textToDisplay;
                }
//                if (message.isTranslate) {
//                    self.translateView.text = @"你不是真正的快乐，你的心只是你给的保护色。突然好想你，你会在哪里，过的快乐或委屈！你不是真正的快乐，你的心只是你给的保护色。突然好想你，你会在哪里，过的快乐或委屈！";
//                }
                
            } break;
            case JXMessageTypeVoiceCall: {
                UIImage *image = message.isSender ? JXChatImage(@"MessageCallAudio")
                : JXChatImage(@"MessageCallAudioRecieve");
                _bubbleView.textLabel.attributedText =
                [self attributedStringWithText:message.textToDisplay image:image];

            } break;
            case JXMessageTypeVideoCall: {
                UIImage *image = message.isSender ? JXChatImage(@"MessageCallVideo")
                : JXChatImage(@"MessageCallVideoRecieve");
                _bubbleView.textLabel.attributedText =
                [self attributedStringWithText:message.textToDisplay image:image];
            } break;
            case JXMessageTypeFlow: {
                _bubbleView.flowtTitleLabel.text = message.flowTitle;
            } break;
            case JXMessageTypeAfterSalesOrderRobot: {
//                _bubbleView.flowtTitleLabel.text = message.flowTitle;
            } break;
            case JXMessageTypePreSalesMallOrdersRobot: {
//                _bubbleView.flowtTitleLabel.text = message.flowTitle;
            } break;
            case JXMessageTypeAfterSalesOneOrder: {
//                _bubbleView.flowtTitleLabel.text = message.flowTitle;
            } break;
            case JXMessageTypePreSalesMallOneOrder: {
//                _bubbleView.flowtTitleLabel.text = message.flowTitle;
            } break;
            case JXMessageTypeRichText: {
                if (message.isSender) {
                    //商品消息
                    _bubbleView.priceLabel.text = message.title;
                                   _bubbleView.titleLabel.text = message.content;
    //                               dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
    //                                   NSString *filePath = message.localURL;
    //                                   if (message.thumbUrlToDisplay.length > 0) {
    //                                       filePath = message.thumbUrlToDisplay;
    //                                   }
    //                                   NSData *data = [NSData dataWithContentsOfURL:[NSURL fileURLWithPath:filePath]];
    //                                   if (data) {
    //                                       dispatch_async(dispatch_get_main_queue(), ^{
    //                                           UIImage *image = [UIImage imageWithData:data];
    //                                           if (image) _bubbleView.goodImageView.image = image;
    //                                       });
    //                                   }
    //                               });
    //                _bubbleView.titleLabel.text = message.title;
    //                _bubbleView.priceLabel.text = message.content;
    //                UIImage *image = [UIImage
    //                                  imageWithContentsOfFile:_message.isSender ? _message.localURL
    //                                  : _message.thumbUrlToDisplay];
    //                //                UIImage *image = [UIImage imageWithContentsOfFile:message.thumbUrlToDisplay];
    //                if (image) _bubbleView.goodImageView.image = image;


                    if (message.remoteURL.length) {
                                       [_bubbleView.goodImageView sd_setImageWithURL:[NSURL URLWithString:message.remoteURL] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
                                   } else if (message.thumbUrlToDisplay.length) {
                                        [_bubbleView.goodImageView sd_setImageWithURL:[NSURL URLWithString:message.thumbUrlToDisplay] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
                                   } else {
                                       _bubbleView.goodImageView.image = JXChatImage(@"PhotoDefaultIcon");
                                   }
                }else {
                    //机器人图文消息
                    _bubbleView.titleLabel.text = message.title;
                    _bubbleView.contentLabel.text = message.content;
                    _bubbleView.imageTextContent = message.content;
                    
                    NSTimeInterval timeInterval = message.timestamp;
                  NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
                  NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                  formatter.dateFormat = @"yyyy-MM-dd";
                  NSString *dateString = [formatter stringFromDate:date];
                    _bubbleView.timeLabel.text = dateString;
                    
                    NSString *urlstr = [sClient.mcsManager mcsHostURLString];
                    NSString *replaceSrc = [NSString stringWithFormat:@"%@%@",urlstr,message.remoteURL];
                    if (message.remoteURL.length) {
                                       [_bubbleView.goodImageView sd_setImageWithURL:[NSURL URLWithString:replaceSrc] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
                                   }  else {
                                       _bubbleView.goodImageView.image = JXChatImage(@"PhotoDefaultIcon");
                                   }
                }

            } break;
            case JXMessageTypeProduct: {
                    //商品消息
//                    _bubbleView.priceLabel.text = message.title;
                _bubbleView.priceLabel.text = [NSString stringWithFormat:@"¥%@",message.content];
                                   _bubbleView.titleLabel.text = message.title;
                    if (message.remoteURL.length) {
                                       [_bubbleView.goodImageView sd_setImageWithURL:[NSURL URLWithString:message.remoteURL] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
                                   } else if (message.thumbUrlToDisplay.length) {
                                        [_bubbleView.goodImageView sd_setImageWithURL:[NSURL URLWithString:message.thumbUrlToDisplay] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
                                   } else {
                                       _bubbleView.goodImageView.image = JXChatImage(@"PhotoDefaultIcon");
                                   }
            } break;
            case JXMessageTypeFile: {
                NSData *data = [NSData dataWithContentsOfFile:message.localURL];
                
                NSString *fileImageName;
                if ([message.fileName hasSuffix:@".doc"] || [message.fileName hasSuffix:@".docx"]) {//word文件
                    fileImageName = @"Word";
                } else if ([message.fileName hasSuffix:@".xls"] || [message.fileName hasSuffix:@".xlsx"]) {//excel文件
                    fileImageName = @"Excel";
                } else if ([message.fileName hasSuffix:@".ppt"] || [message.fileName hasSuffix:@".pptx"]) {//ppt文件
                    fileImageName = @"PPT";
                } else if ([message.fileName hasSuffix:@".txt"]) {//txt文件
                    fileImageName = @"TXT";
                } else if ([message.fileName hasSuffix:@".mp3"] || [message.fileName hasSuffix:@".wav"] || [message.fileName hasSuffix:@".aac"] || [message.fileName hasSuffix:@".dts"] || [message.fileName hasSuffix:@".ra"]|| [message.fileName hasSuffix:@".wv"]) {//语音文件
                    fileImageName = @"Music";
                } else {//其他文件
                    fileImageName = @"file_icon";
                }
                
                
//                if ([data length] < [message fileSize]) {
                    self.bubbleView.fileIconView.image = JXChatImage(fileImageName);
//                }
//                else {
//                    self.bubbleView.fileIconView.image = JXChatImage(@"file_icon_finish");
//                }
                self.bubbleView.fileNameLabel.text = message.fileName;
                self.bubbleView.fileSizeLabel.text = message.fileSizeDes;
                WEAKSELF;
                self.bubbleView.fileIconViewTapBlock = ^() {
                    if ([weakSelf.delegate
                         respondsToSelector:@selector(messageCell:
                                                      fileMessageIconViewSelected:)]) {
                             [weakSelf.delegate messageCell:weakSelf
                                fileMessageIconViewSelected:message];
                         }
                };
            } break;
            case JXMessageTypeVideo: {
                dispatch_async(dispatch_get_main_queue(), ^{
                UIImage *image = [UIImage imageWithContentsOfFile: _message.thumbUrlToDisplay];
                JXALogMsg(@"_message.thumbUrlToDisplay=%@",_message.thumbUrlToDisplay);
//                UIImage *image = [UIImage imageWithContentsOfFile: _message.remoteURL];
                if (!image) {
//                    image = [UIImage imageWithColor:[UIColor grayColor]];
                    image = message.defaultImage;
                }
                if (image) _bubbleView.imageView.image = image;
                
               
                JXALogMsg(@"_message.remoteThumbURL=%@",_message.remoteThumbURL);
//                [_bubbleView.imageView sd_setImageWithURL:[NSURL URLWithString:message.remoteThumbURL] placeholderImage:JXChatImage(@"PhotoDefaultIcon")];
                _bubbleView.videoSizeLabel.text = message.fileSizeDes;
                _bubbleView.durationLabel.text = message.durationDes;
                // FIXME: 微信视频时长存在问题，暂时都不显示
                _bubbleView.durationLabel.hidden = YES;
                //  if (message.duration == 0) {
                //    _bubbleView.durationLabel.hidden = YES;
                //  } else {
                //    _bubbleView.durationLabel.hidden = NO;
                //  }
                   
                });
            } break;
            case JXMessageTypeTips: {
                self.titleLabel.text = [NSString stringWithFormat:@" %@ ", message.textToDisplay];
//                [self setTitleLabelWithMessage:message];
                
            } break;
            case JXMessageTypePicText: {
                // FIXME: 2.3.5图文消息类型
            }
            default: {
                _bubbleView.textLabel.text = UnSuportMessageTypeText;
            } break;
        }
    }
        
}

// 解析 UITextView 中的链接并替换为自定义按钮
- (void)replaceLinksWithCustomButtons {
    // 获取 UITextView 的文本范围
    NSRange textRange = NSMakeRange(0, _bubbleView.textLabel.attributedText.length);
    
    // 遍历文本中的链接
    [_bubbleView.textLabel.attributedText enumerateAttribute:NSLinkAttributeName
                                             inRange:textRange
                                             options:0
                                          usingBlock:^(id value, NSRange range, BOOL *stop) {
        if (value) {
            [self lalallalalWithRange:range];
            // 获取链接的 URL
            NSURL *url = (NSURL *)value;
            NSAttributedString *title = [_bubbleView.textLabel.attributedText attributedSubstringFromRange:range];
            
            // 获取链接的文本范围，这个不准，导致获取到的文字还是一样的位置
            UITextPosition *startPosition = [_bubbleView.textLabel positionFromPosition:_bubbleView.textLabel.beginningOfDocument offset:range.location];
            UITextPosition *endPosition = [_bubbleView.textLabel positionFromPosition:startPosition offset:range.length];
            UITextRange *textRange = [_bubbleView.textLabel textRangeFromPosition:startPosition toPosition:endPosition];
            
            // 获取链接的矩形框
            CGRect linkRect = [_bubbleView.textLabel firstRectForRange:textRange];
            
            JXALogMsg(@"linkRect22=%f %f %f %f",linkRect.origin.x,linkRect.origin.y,linkRect.size.width,linkRect.size.height);
            
//            CGRect rect = [_bubbleView.textLabel firstRectForRange:[_bubbleView.textLabel selectionRectsForRange:[_bubbleView.textLabel textRangeFromPosition:_bubbleView.textLabel.beginningOfDocument toPosition:_bubbleView.textLabel.beginningOfDocument]].firstObject];
//            JXALogMsg(@"linkRect33=%f %f %f %f",rect.origin.x,rect.origin.y,rect.size.width,rect.size.height);
            // 创建自定义按钮
            JXLinkButton *customButton = [[JXLinkButton alloc] init];
            customButton.frame = CGRectMake(10, linkRect.origin.y-4, self.bubbleMaxWidth -22*2, 40);
            customButton.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
            customButton.layer.cornerRadius = 20.0f;
            customButton.layer.masksToBounds = YES;
            customButton.clipsToBounds = YES;
            customButton.contentEdgeInsets = UIEdgeInsetsZero;
            
            customButton.layer.borderWidth = 1.0f;
            customButton.layer.borderColor = [UIColor hexColor:@"#202020"].CGColor;
            [customButton setTitle:title.string forState:UIControlStateNormal];
            [customButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            customButton.titleLabel.font = [UIFont systemFontOfSize:17];
            customButton.url = url;
            [customButton addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];
            
//             UIButton *customButton = [UIButton buttonWithType:UIButtonTypeCustom];
//            customButton.frame = CGRectMake(10, linkRect.origin.y, self.bubbleMaxWidth -22*2, 40);
//            customButton.layer.masksToBounds = YES;
//            customButton.layer.cornerRadius = 20;
//            customButton.backgroundColor = [UIColor hexColor:@"##F7F8F9"];
//            customButton.titleLabel.font = [UIFont boldSystemFontOfSize:16];
//            //设置边框宽度
//            customButton.layer.borderWidth = 1.5;
//            //设置边框颜色
//            customButton.layer.borderColor = [UIColor hexColor:@"#202020"].CGColor;
//            [customButton setTitle:@"提交评价" forState:UIControlStateNormal];
//            [customButton setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
//            [customButton addTarget:self
//                             action:@selector(buttonClicked:)
//                    forControlEvents:UIControlEventTouchUpInside];
            
            // 将按钮添加到 UITextView 上
            [_bubbleView.textLabel addSubview:customButton];
        }
    }];
}

- (NSMutableAttributedString *)setBlodFontWithMessage:(JXMessage *)message AttributedString:(NSMutableAttributedString *)attributedString{
    if (message.boldRanges.count) {
        // 为之前记录的加粗范围重新应用加粗样式
                for (NSValue *rangeValue in message.boldRanges) {
                    NSRange boldRange = [rangeValue rangeValue];
                    UIFont *boldFont = [UIFont boldSystemFontOfSize:15];
                    JXALogMsg(@"重新设置加粗字体");
                    [attributedString addAttribute:NSFontAttributeName
                                                    value:boldFont
                                                    range:boldRange];
                    // 截取指定范围的文字
                            NSAttributedString *subAttributedString = [attributedString attributedSubstringFromRange:boldRange];

                            // 输出截取的带有属性的文字
                            JXALogMsg(@"截取的带有属性的文字: %@", subAttributedString);

                            // 若只需要纯文本内容
                            NSString *subText = subAttributedString.string;
                            JXALogMsg(@"截取的纯文本内容: %@", subText);
                }
    }
    
    return attributedString;
}

- (void)ddd {
    // 获取文本存储
    NSTextStorage *textStorage = [_bubbleView.textLabel.textStorage copy];
    // 获取布局管理器
    NSLayoutManager *layoutManager = [_bubbleView.textLabel.layoutManager copy];
    // 获取文本容器
    NSTextContainer *textContainer = [[NSTextContainer alloc] initWithSize:_bubbleView.textLabel.bounds.size];
    [textContainer setLineFragmentPadding:0];
    [layoutManager addTextContainer:textContainer];
    [textStorage addLayoutManager:layoutManager];
    
    NSString *searchText = @"你要查找的文字";
    NSRange range = [textStorage.string rangeOfString:searchText];
    if (range.location != NSNotFound) {
        NSRange glyphRange;
        [layoutManager glyphRangeForCharacterRange:range actualCharacterRange:NULL];
        // 现在glyphRange包含了你要查找文本的字形范围
        if (glyphRange.length > 0) {
            NSUInteger startIndex = glyphRange.location;
            NSUInteger endIndex = NSMaxRange(glyphRange);
            CGRect rect;
            NSRange lineFragmentUsedRect = NSMakeRange(NSNotFound, 0);
            CGRect lineFragmentRect;
            BOOL isSoft = NO; // 是否是软换行
            CGRect tempRect;
            while (startIndex < endIndex) {
                [layoutManager lineFragmentRectForGlyphAtIndex:startIndex effectiveRange:&lineFragmentUsedRect];
                lineFragmentRect = [layoutManager boundingRectForGlyphRange:lineFragmentUsedRect inTextContainer:textContainer];
                tempRect = CGRectUnion(tempRect, lineFragmentRect); // 合并所有行片段的矩形区域
                startIndex = NSMaxRange(lineFragmentUsedRect);
            }
            // tempRect 现在包含了所有相关字形的区域
        }
    }
}

- (void)lalallalalWithRange:(NSRange)urlrange {
    // 假设 range 是你已经获取到的链接范围
    NSRange range = urlrange;

    // 获取 NSLayoutManager 和 NSTextContainer
    NSLayoutManager *layoutManager = _bubbleView.textLabel.layoutManager;
    NSTextContainer *textContainer = _bubbleView.textLabel.textContainer;

    // 计算文本范围
    NSRange glyphRange = [layoutManager glyphRangeForCharacterRange:range actualCharacterRange:NULL];
    CGRect linkRect = [layoutManager boundingRectForGlyphRange:glyphRange inTextContainer:textContainer];

    JXALogMsg(@"linkRect44=%f %f %f %f",linkRect.origin.x,linkRect.origin.y,linkRect.size.width,linkRect.size.height);
}

// 按钮点击事件
- (void)buttonClicked:(UIButton *)sender {
    JXLinkButton *button = (JXLinkButton *)sender;
    JXALogMsg(@"Custom Button Clicked!");
    JXALogMsg(@"Custom Button Clicked=%@",button.url.absoluteString);
    if ([JXMCSUserManager sharedInstance].deepalRoute) {
        //执行深蓝的链接代码
        [JXMCSUserManager sharedInstance].deepalRoute(1, button.url.absoluteString);
    } else {
        if ([[UIApplication sharedApplication] canOpenURL:button.url]) {
                [[UIApplication sharedApplication] openURL:button.url options:@{} completionHandler:nil];
            } else {
                JXALogMsg(@"无法打开该链接");
            }
    }
    
}

- (void)setImageView {
//    NSData *imgData = [NSData dataWithContentsOfFile:self.message.localURL];
//    if (!imgData) {
    NSData *imgData = [NSData dataWithContentsOfFile:_message.isSender ? self.message.localURL
                                                   : self.message.thumbUrlToDisplay];
//    }
    self.bubbleView.imageView.image = [UIImage animatedImageWithAnimatedGIFData:imgData];
}

//- (void)setTitleLabelWithMessage:(JXMessage *)message {
//    if ([message.textToDisplay isEqualToString:@"你撤回了一条消息 重新编辑"]) {
//        NSMutableAttributedString *leaveString =
//                [[NSMutableAttributedString alloc] initWithString:message.textToDisplay];
//
//        NSRange range = [message.textToDisplay rangeOfString:@"重新编辑"];
//
//        [leaveString addAttribute:NSForegroundColorAttributeName
//                             value:[UIColor grayColor]
//                             range:range];
//        self.textLabel.attributedText = leaveString;
//     } else {
//    self.titleLabel.text = [NSString stringWithFormat:@" %@ ", message.textToDisplay];
//    }
//
//}


- (void)switchVoicePlayingAnimation {
    if ([self.bubbleView.voiceImageView isAnimating]) {
        [self.bubbleView stopPlayAnimation];
    } else {
        [self.bubbleView startPlayVoiceAnimation];
    }
}

- (NSAttributedString *)attributedStringWithText:(NSString *)str image:(UIImage *)image {
    //新建文字附件来存放我们的图片
    NSString *text = [NSString stringWithFormat:@"a %@", str];
    NSMutableAttributedString *attributedString =
    [[NSMutableAttributedString alloc] initWithString:text];
    NSTextAttachment *textAttachment = [[NSTextAttachment alloc] init];
    //                    CGFloat n = 25/12;
    textAttachment.bounds =
    CGRectMake(textAttachment.bounds.origin.x, textAttachment.bounds.origin.y - 3, 16, 16);

    //给附件添加图片
    textAttachment.image = image;

    //把附件转换成可变字符串，用于替换掉源字符串中的表情文字
    NSAttributedString *imageStr =
    [NSAttributedString attributedStringWithAttachment:textAttachment];
    [attributedString replaceCharactersInRange:NSMakeRange(0, 1) withAttributedString:imageStr];
    return attributedString;
}

- (void)setStatusSize:(CGFloat)statusSize {
    _statusSize = statusSize;
    if (self.message.type != JXMessageTypeTips) {
        [self _updateStatusButtonWidthConstraint];
    }
}

- (void)setActivitySize:(CGFloat)activitySize {
    _activitySize = activitySize;
    if (self.message.type != JXMessageTypeTips) {
        [self _updateActivityWidthConstraint];
    }
}

- (void)setSendBubbleBackgroundImage:(UIImage *)sendBubbleBackgroundImage {
    _sendBubbleBackgroundImage = sendBubbleBackgroundImage;
}

- (void)setRecvBubbleBackgroundImage:(UIImage *)recvBubbleBackgroundImage {
    _recvBubbleBackgroundImage = recvBubbleBackgroundImage;
}

- (void)setBubbleMaxWidth:(CGFloat)bubbleMaxWidth {
    if (self.message.type == JXMessageTypeHotQuession ||self.message.type == JXMessageTypeGuessYouAsk) {
        CGFloat width = [UIScreen mainScreen].bounds.size.width;
        bubbleMaxWidth = width - 40;
        JXALogMsg(@"屏幕width=%f",width);
       }
    if (self.message.type == JXMessageTypeText) {
        CGFloat width = [UIScreen mainScreen].bounds.size.width;
        bubbleMaxWidth = width - (45 + 10 + 20 +20);
    }
    _bubbleMaxWidth = bubbleMaxWidth;
    if ([self isCustomBubbleView:_message]) {
        return;
    }
    [self _updateBubbleMaxWidthConstraint];
}

- (void)setRightBubbleMargin:(UIEdgeInsets)rightBubbleMargin {
    _rightBubbleMargin = rightBubbleMargin;
}

- (void)setLeftBubbleMargin:(UIEdgeInsets)leftBubbleMargin {
    _leftBubbleMargin = leftBubbleMargin;
}

- (void)setBubbleMargin:(UIEdgeInsets)bubbleMargin {
    _bubbleMargin = bubbleMargin;
    _bubbleMargin = _message.isSender ? _rightBubbleMargin : _leftBubbleMargin;
    if ([self isCustomBubbleView:_message]) {
        [self updateCustomBubbleViewMargin:_bubbleMargin message:_message];
    } else {
        if (_bubbleView) {
            switch (_message.type) {
                case JXMessageTypeText: {
                    [_bubbleView updateTextMargin:_bubbleMargin WithIsSender:_message.isSender];
                } break;
                case JXMessageTypeLeaveMessage: {
                    [_bubbleView updateLeaveMessageMargin:_bubbleMargin WithIsSender:_message.isSender];
                } break;
                case JXMessageTypeSatisfield: {
                    [_bubbleView updateSatisfieldTextMargin:_bubbleMargin];
                } break;
                case JXMessageTypeImage: {
                    [_bubbleView updateImageMargin:_bubbleMargin];
                } break;
                case JXMessageTypeLocation: {
                    [_bubbleView updateLocationMargin:_bubbleMargin];
                } break;
                case JXMessageTypeAudio: {
                    [_bubbleView updateVoiceMargin:_bubbleMargin];
                } break;
                case JXMessageTypeVoiceCall:
                case JXMessageTypeVideoCall: {
                    [_bubbleView updateTextMargin:_bubbleMargin WithIsSender:_message.isSender];
                } break;
                case JXMessageTypeRichText: {
                    if (_message.isSender) {
                        //商品消息
                        [_bubbleView updateRichMargin:_bubbleMargin];
                    }else {
                        //机器人图文消息
                        [_bubbleView updateImageTextMargin:_bubbleMargin];
                    }
                   
                } break;
                case JXMessageTypeProduct: {
                        //商品消息
                        [_bubbleView updateRichMargin:_bubbleMargin];
                    
                   
                } break;
                case JXMessageTypeFile: {
                    [_bubbleView updateFileMargin:_bubbleMargin];
                } break;
                case JXMessageTypeVideo: {
                    [_bubbleView updateVideoMargin:_bubbleMargin];
                }break;
                case JXMessageTypeHotQuession: {
                    _bubbleView.hotQuessions = self.message.hotQuestionList;
                    [_bubbleView updateHotQuessionMargin:_bubbleMargin];
                }break;
                case JXMessageTypeGuessYouAsk: {
                    _bubbleView.hotQuessions = self.message.guessItems;
                    [_bubbleView updateGuessYouAskMargin:_bubbleMargin];
                }break;
                case JXMessageTypeAfterSalesOrderRobot: {
//                    _bubbleView.hotQuessions = self.message.guessItems;
                    [_bubbleView updateOrdersMargin:_bubbleMargin];
                }break;
                case JXMessageTypePreSalesMallOrdersRobot: {
//                    _bubbleView.hotQuessions = self.message.guessItems;
                    [_bubbleView updatePreSalesMallOrdersMargin:_bubbleMargin];
                }break;
                case JXMessageTypeAfterSalesOneOrder: {
//                    _bubbleView.hotQuessions = self.message.guessItems;
                    [_bubbleView updateOneOrderMargin:_bubbleMargin];
                }break;
                case JXMessageTypePreSalesMallOneOrder: {
//                    _bubbleView.hotQuessions = self.message.guessItems;
                    [_bubbleView updatePreSalesMallOneOrderMargin:_bubbleMargin];
                }break;
                case JXMessageTypeBranchSearch: {
                    [_bubbleView updateBranchSearchMargin:_bubbleMargin];
                }break;
                case JXMessageTypeFlow: {
                    [_bubbleView updateFlowMargin:_bubbleMargin];
                }break;
                case JXMessageTypeThreeInOne: {
                    _bubbleView.hotQuessions = self.message.guessItems;
                    [_bubbleView updateThreeInOneMargin:_bubbleMargin];
                }break;
                case JXMessageTypeLogistics: {
                    _bubbleView.logisticsInfos = self.message.orderLogisticDetailHisOutputVOS;
                    [_bubbleView updateLogisticsMargin:_bubbleMargin];
                }break;
                default:
                    break;
            }
        }
    }
}

- (void)setMessageTextFont:(UIFont *)messageTextFont {
    _messageTextFont = messageTextFont;
    if (_bubbleView.textLabel) {
        _bubbleView.textLabel.font = messageTextFont;
    }
}

- (void)setMessageTextColor:(UIColor *)messageTextColor {
    _messageTextColor = messageTextColor;
    if (_bubbleView.textLabel) {
        _bubbleView.textLabel.textColor = _messageTextColor;
    }
}

- (void)setMessageLocationColor:(UIColor *)messageLocationColor {
    _messageLocationColor = messageLocationColor;
    if (_bubbleView.locationLabel) {
        _bubbleView.locationLabel.textColor = _messageLocationColor;
    }
}

- (void)setMessageLocationFont:(UIFont *)messageLocationFont {
    _messageLocationFont = messageLocationFont;
    if (_bubbleView.locationLabel) {
        _bubbleView.locationLabel.font = _messageLocationFont;
    }
}

- (void)setSendMessageVoiceAnimationImages:(NSArray *)sendMessageVoiceAnimationImages {
    _sendMessageVoiceAnimationImages = sendMessageVoiceAnimationImages;
}

- (void)setRecvMessageVoiceAnimationImages:(NSArray *)recvMessageVoiceAnimationImages {
    _recvMessageVoiceAnimationImages = recvMessageVoiceAnimationImages;
}

- (void)setMessageVoiceDurationColor:(UIColor *)messageVoiceDurationColor {
    _messageVoiceDurationColor = messageVoiceDurationColor;
    if (_bubbleView.voiceDurationLabel) {
        if (self.message.isSender) {
            _bubbleView.voiceDurationLabel.textColor = [UIColor hexColor:@"#F7F7F7"];
        } else {
            _bubbleView.voiceDurationLabel.textColor = [UIColor hexColor:@"#202020"];
        }
    }
}

- (void)setMessageVoiceDurationFont:(UIFont *)messageVoiceDurationFont {
    _messageVoiceDurationFont = messageVoiceDurationFont;
    if (_bubbleView.voiceDurationLabel) {
        _bubbleView.voiceDurationLabel.font = [UIFont systemFontOfSize:15];
    }
}

- (void)setMessageFileNameFont:(UIFont *)messageFileNameFont {
    _messageFileNameFont = messageFileNameFont;
    if (_bubbleView.fileNameLabel) {
        _bubbleView.fileNameLabel.font = messageFileNameFont;
    }
}

- (void)setMessageFileSizeFont:(UIFont *)messageFileSizeFont {
    _messageFileSizeFont = messageFileSizeFont;
    if (_bubbleView.fileSizeLabel) {
        _bubbleView.fileSizeLabel.font = messageFileSizeFont;
    }
}

- (void)setMessageFileNameColor:(UIColor *)messageFileNameColor {
    _messageFileNameColor = messageFileNameColor;
    if (_bubbleView.fileNameLabel) {
        _bubbleView.fileNameLabel.textColor = messageFileNameColor;
    }
}

- (void)setMessageFileSizeColor:(UIColor *)messageFileSizeColor {
    _messageFileSizeColor = messageFileSizeColor;
    if (_bubbleView.fileSizeLabel) {
        _bubbleView.fileSizeLabel.textColor = messageFileSizeColor;
    }
}

- (void)updateMessageStatus {
    if (self.message.progress > 0) {
        if (self.message.type == JXMessageTypeFile) {
            [self.bubbleView.fileProgressView setProgress:self.message.progress animated:NO];
            self.bubbleView.precentLabel.text =
            [NSString stringWithFormat:@"%.1f%%", self.message.progress * 100];
            self.bubbleView.fileIconView.hidden = YES;
            self.bubbleView.fileProgressView.hidden = NO;
            self.bubbleView.precentLabel.hidden = NO;
            if (self.message.progress >= 1) {
                self.bubbleView.fileProgressView.hidden = YES;
                self.bubbleView.precentLabel.hidden = YES;
                self.bubbleView.fileIconView.hidden = NO;
//                self.bubbleView.fileIconView.image = JXChatImage(@"file_icon_finish");
            }
            self.statusButton.hidden = YES;
        } else {
            [self.bubbleView.progressLabel setBackgroundColor:JXPureAlphaColor(211, 0.6)];
            self.bubbleView.progressLabel.text =
            [NSString stringWithFormat:@"%.1f%%", self.message.progress * 100];
            if (self.message.progress >= 1) {
                [self.bubbleView.progressLabel setBackgroundColor:[UIColor clearColor]];
                self.bubbleView.progressLabel.text = @"";
            }
//            self.statusButton.hidden = YES;
        }
    } else if (self.message.progress < 0) {    // 小于0说明下载失败
        if (self.message.type == JXMessageTypeFile) {
            self.bubbleView.precentLabel.hidden = YES;
            self.bubbleView.fileProgressView.hidden = YES;
            self.bubbleView.fileIconView.hidden = NO;
//            self.bubbleView.fileIconView.image = JXChatImage(@"file_icon_finish");
        }
    }
}

#pragma mark - action

- (void)bubbleViewTapAction:(UITapGestureRecognizer *)tapRecognizer {
    if (tapRecognizer.state == UIGestureRecognizerStateEnded) {
        if (self.message.type == JXMessageTypeAudio) {
            [self.bubbleView startPlayVoiceAnimation];
        }

        if (_delegate && [_delegate respondsToSelector:@selector(messageCellSelected:)]) {
            [_delegate messageCellSelected:_message];
        }
    }
}

- (void)avatarViewTapAction:(UITapGestureRecognizer *)tapRecognizer {
    if ([_delegate respondsToSelector:@selector(avatarViewSelcted:)]) {
        [_delegate avatarViewSelcted:_message];
    }
}

- (void)statusAction {
    if ([_delegate respondsToSelector:@selector(statusButtonSelcted:)]) {
        [_delegate statusButtonSelcted:_message];
    }
}

#pragma mark - customize

- (BOOL)isCustomBubbleView:(JXMessage *)message {
    return NO;
}

- (void)setCustomMessage:(JXMessage *)message {
}

- (void)setupCustomBubbleView:(JXMessage *)message {
}

- (void)updateCustomBubbleViewMargin:(UIEdgeInsets)bubbleMargin message:(JXMessage *)message {
}

#pragma mark - public

#define CELL_ID_FOR_MESSAGE(m, t) \
(m.isSender ? JXMessageCellIdentifierSend##t : JXMessageCellIdentifierRecv##t)
#define CELL_ID_FOR_TIPMESSAGE @"JXMessageCellIdentifierTips"
#define CELL_ID_FOR_REQUESTMESSAGE @"JXMessageCellIdentifierRequest"

+ (NSString *)cellIdentifierForMessage:(JXMessage *)message {
    NSString *cellIdentifier = nil;
    switch (message.type) {
        case JXMessageTypeText:
        case JXMessageTypeVoiceCall:
        case JXMessageTypeVideoCall:
        case JXMessageTypeForeseeComposing:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,CELL_ID_FOR_MESSAGE(message, Text)];
//                      cellIdentifier =  CELL_ID_FOR_MESSAGE(message, Text);
            break;

        case JXMessageTypeSatisfield:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,CELL_ID_FOR_MESSAGE(message, Satifield)];
//            cellIdentifier =  CELL_ID_FOR_MESSAGE(message, Satifield);
            break;
        case JXMessageTypeLeaveMessage:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeLeaveMessage"];
//            cellIdentifier =  CELL_ID_FOR_MESSAGE(message, Satifield);
            break;
        case JXMessageTypeImage:
            cellIdentifier =  [NSString stringWithFormat:@"%@%@",message.messageId,CELL_ID_FOR_MESSAGE(message, Image)];
//           cellIdentifier =  CELL_ID_FOR_MESSAGE(message, Image);
            break;
        case JXMessageTypeVideo:
            cellIdentifier =  [NSString stringWithFormat:@"%@%@",message.messageId,CELL_ID_FOR_MESSAGE(message, Video)];
//            cellIdentifier = CELL_ID_FOR_MESSAGE(message, Video);
            break;
        case JXMessageTypeLocation:
            cellIdentifier = CELL_ID_FOR_MESSAGE(message, Location);
            break;
        case JXMessageTypeAudio:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,CELL_ID_FOR_MESSAGE(message, Voice)];
//            cellIdentifier = CELL_ID_FOR_MESSAGE(message, Voice);
            break;
        case JXMessageTypeFile:
            cellIdentifier = CELL_ID_FOR_MESSAGE(message, File);
            break;
        case JXMessageTypeRichText:
            if (message.isSender) {
                //商品消息
                cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeRichText"];
            }else {
                //机器人图文消息
                cellIdentifier =   [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeImageText"];
            }
            break;
        case JXMessageTypeProduct:
                //商品消息
                cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeProduct"];
           
            break;
        case JXMessageTypeTips:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,CELL_ID_FOR_TIPMESSAGE];
            break;
        case JXMessageTypeHotQuession:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeHotQuession"];
            break;
        case JXMessageTypeGuessYouAsk:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeGuessYouAsk"];
            break;
        case JXMessageTypeThreeInOne:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeThreeInOne"];
            break;
        case JXMessageTypeLogistics:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeLogistics"];
            break;
        case JXMessageTypeBranchSearch:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeBranchSearch"];
            break;
        case JXMessageTypeFlow:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeFlow"];
            break;
        case JXMessageTypeAfterSalesOrderRobot:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeAfterSalesOrderRobot"];
            break;
        case JXMessageTypePreSalesMallOrdersRobot:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypePreSalesMallOrdersRobot"];
            break;
        case JXMessageTypeAfterSalesOneOrder:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypeAfterSalesOneOrder"];
            break;
        case JXMessageTypePreSalesMallOneOrder:
            cellIdentifier = [NSString stringWithFormat:@"%@%@",message.messageId,@"JXMessageTypePreSalesMallOneOrder"];
            break;
        default:
            break;
    }
    JXALogMsg(@"cellIdentifier=%@",cellIdentifier);
    return cellIdentifier;
}

+ (CGFloat)cellHeightForMessage:(JXMessage *)message {
    if (message.type == JXMessageTypeTips) return 0;
    //    if (message.cellHeight > 0) {
    //        return message.cellHeight;
    //    }

    JXMessageCell *cell = [self appearance];
    CGFloat bubbleMaxWidth = cell.bubbleMaxWidth;
    JXALogMsg(@"bubbleMaxWidth q=%f",bubbleMaxWidth);
    if ([UIDevice currentDevice].systemVersion.floatValue == 7.0) {
        bubbleMaxWidth = 200;
    }
    bubbleMaxWidth -= (cell.leftBubbleMargin.left + cell.leftBubbleMargin.right +
                       cell.rightBubbleMargin.left + cell.rightBubbleMargin.right) /
    2;
    JXALogMsg(@"bubbleMaxWidth qw=%f",bubbleMaxWidth);
//    CGFloat height = JXMessageCellPadding + cell.bubbleMargin.top + cell.bubbleMargin.bottom;
    CGFloat height =   cell.bubbleMargin.top + cell.bubbleMargin.bottom;

    switch (message.type) {
        case JXMessageTypeForeseeComposing:
        case JXMessageTypeEvaluation:
        case JXMessageTypeVoiceCall:
        case JXMessageTypeVideoCall:
        case JXMessageTypeText:
        {
            CGRect rect;
            [message setCellWidth:(cell.bubbleMaxWidth - (JXMessageCellPadding+2) * 2)];
            NSMutableAttributedString *text = message.attributedText;
            
            if (!text) {
               
                // 创建属性字符串
                    text = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
            }
            
            JXALogMsg(@"匹配bubbleMaxWidth=%f",bubbleMaxWidth);
            if (text) {
                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                [text addAttribute:NSFontAttributeName
                             value:[UIFont systemFontOfSize:15]
                             range:NSMakeRange(0, [text.string length])];
                NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                   paragraphStyle.lineSpacing = 4; // 设置行间距
                [text addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                    range:NSMakeRange(0, [text.string length])];
                //文本气泡高将nil改为null匹配
                rect = [text boundingRectWithSize:CGSizeMake((cell.bubbleMaxWidth - (JXMessageCellPadding+2) * 2), CGFLOAT_MAX)
                                          options:options
                                          context:NULL];
               
                JXALogMsg(@"匹配高1=%f",rect.size.height);
                JXALogMsg(@"匹配宽1=%f",rect.size.width);
                if (message.isSender) {
                    height += (rect.size.height > 20 ? rect.size.height : 20) + 11.5 +4;
                }else {
                    height += (rect.size.height > 20 ? rect.size.height : 20) + 11.5 +4 ;
                }
               
                JXALogMsg(@"text0=%@",message.attributedText.string);
            } else {

//                JXALogMsg(@"text1=%@",message.textWithEmoji);
//                rect = [message.textWithEmoji
//                                       boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//                                       options:
//                                           NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
//                                       attributes:@{
//                                                    NSFontAttributeName : [UIFont systemFontOfSize:15]
//                                                    }
//                                       context:NULL];
//                JXALogMsg(@"匹配高1=%f",rect.size.height);
//                JXALogMsg(@"匹配宽1=%f",rect.size.width);
//                height += (rect.size.height > 20 ? rect.size.height : 20) + 10 + 4;
              
            }


            
        } break;
        case JXMessageTypeSatisfield: {
            CGRect rect;
            [message setCellWidth:(cell.bubbleMaxWidth - 12 * 2)];
//            [message setCellWidth:bubbleMaxWidth];
            JXALogMsg(@"匹配满意度bubbleMaxWidth=%f",bubbleMaxWidth);
            NSMutableAttributedString *text = message.attributedText;
            if (!text) {
               
                // 创建属性字符串
                    text = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
            }
            if (text) {
                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                [text addAttribute:NSFontAttributeName
                             value:[UIFont systemFontOfSize:15]
                             range:NSMakeRange(0, [text.string length])];
                NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                   paragraphStyle.lineSpacing = 4; // 设置行间距
                [text addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                    range:NSMakeRange(0, [text.string length])];
                //文本气泡高将nil改为null匹配
                rect = [text boundingRectWithSize:CGSizeMake((cell.bubbleMaxWidth - 12 * 2), CGFLOAT_MAX)
                                          options:options
                                          context:NULL];
                height += (rect.size.height > 20 ? rect.size.height : 20) + 30 +10 + 40 ;
                JXALogMsg(@"text2=%@",message.attributedText.string);
            } else {

                
//                rect = [message.textWithEmoji
//                                       boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//                                       options:
//                                           NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
//                                       attributes:@{
//                                                    NSFontAttributeName : [UIFont systemFontOfSize:15]
//                                                    }
//                                       context:NULL];
//                height += (rect.size.height > 20 ? rect.size.height : 20) + 30 + 40 ;
//                JXALogMsg(@"text3=%@",message.textWithEmoji);
            }
        }break;
        case JXMessageTypeLeaveMessage:
        {
            CGRect rect;
            [message setCellWidth:(cell.bubbleMaxWidth - (JXMessageCellPadding+2) * 2)];
            NSMutableAttributedString *text = message.attributedText;
            
            if (!text) {
               
                // 创建属性字符串
                    text = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
            }
            
            JXALogMsg(@"匹配bubbleMaxWidth=%f",bubbleMaxWidth);
            if (text) {
                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                [text addAttribute:NSFontAttributeName
                             value:[UIFont systemFontOfSize:15]
                             range:NSMakeRange(0, [text.string length])];
                NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                   paragraphStyle.lineSpacing = 4; // 设置行间距
                [text addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                    range:NSMakeRange(0, [text.string length])];
                //文本气泡高将nil改为null匹配
                rect = [text boundingRectWithSize:CGSizeMake((cell.bubbleMaxWidth - (JXMessageCellPadding+2) * 2), CGFLOAT_MAX)
                                          options:options
                                          context:NULL];
               
                JXALogMsg(@"匹配高1=%f",rect.size.height);
                JXALogMsg(@"匹配宽1=%f",rect.size.width);
                if (message.isSender) {
                    height += (rect.size.height > 20 ? rect.size.height : 20) + 20 + 30 +10;
                }else {
                    height += (rect.size.height > 20 ? rect.size.height : 20) + 20 + 30 +10 ;
                }
               
                JXALogMsg(@"text0=%@",message.attributedText.string);
            }
            
//            CGRect rect;
//            [message setCellWidth:(cell.bubbleMaxWidth - (JXMessageCellPadding+2) * 2)];
//            NSMutableAttributedString *text = message.attributedText;
//            if (text) {
//                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
//                [text addAttribute:NSFontAttributeName
//                             value:[UIFont systemFontOfSize:15]
//                             range:NSMakeRange(0, [text.string length])];
//                //文本气泡高将nil改为null匹配
//                rect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//                                          options:options
//                                          context:NULL];
//                height += (rect.size.height > 20 ? rect.size.height : 20) + 20 + 30 + 10  ;
//            } else {
//
//                
//                rect = [message.textWithEmoji
//                                       boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//                                       options:
//                                           NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
//                                       attributes:@{
//                                                    NSFontAttributeName : [UIFont systemFontOfSize:15]
//                                                    }
//                                       context:NULL];
//                height += (rect.size.height > 20 ? rect.size.height : 20) + 20 + 30 +10;
//            }


            
        } break;
        case JXMessageTypeImage:
        case JXMessageTypeVideo: {
            CGSize retSize = message.thumbnailImageSize;
            JXALogMsg(@"retSize8.widht= %lf height=%lf",retSize.width,retSize.height);
            if (retSize.width == 0 || retSize.height == 0) {
                retSize.width = kJXMessageImageSizeWidth;
                retSize.height = kJXMessageImageSizeHeight;
                JXALogMsg(@"retSize5.widht= %lf height=%lf",retSize.width,retSize.height);
            }
            else if (retSize.width > retSize.height) {
                CGFloat height = kJXMessageImageSizeWidth / retSize.width * retSize.height;
                retSize.height = height;
                retSize.width = kJXMessageImageSizeWidth;
                JXALogMsg(@"retSize6.widht= %lf height=%lf",retSize.width,retSize.height);
            } else {
                CGFloat width = kJXMessageImageSizeHeight / retSize.height * retSize.width;
                retSize.width = width;
                retSize.height = kJXMessageImageSizeHeight;
                JXALogMsg(@"retSize7.widht= %lf height=%lf",retSize.width,retSize.height);
            }
            height += retSize.height;
            JXALogMsg(@"heightt= %lf",height);
            
//            height += 180;
        } break;
        case JXMessageTypeLocation: {
            height += kJXMessageLocationHeight;
        } break;
        case JXMessageTypeHotQuession: {
            NSInteger showHotQuessions = message.hotQuestionList.count;
            JXALogMsg(@"showHotQuessions222=%ld",showHotQuessions);
            if (showHotQuessions < 5) {
                height += showHotQuessions * 56 + 50 +10 +10 -8 +6+2 +2;
            } else {
                height += kJXMessageTypeHotQuessionHeight +2; //张超0424(解决435的bug +10
            }
        } break;
        case JXMessageTypeGuessYouAsk: {
            NSInteger showHotQuessions = message.guessItems.count;
            JXALogMsg(@"JXMessageTypeGuessYouAsk--showHotQuessions222=%ld",showHotQuessions);
//            if (showHotQuessions < 5) {
                height += showHotQuessions * 56 + 50 +10 +10 -8+6;
//            } else {
//                height += kJXMessageTypeHotQuessionHeight;
//            }
            CGRect rect;
            NSMutableAttributedString *text = [message attributedTextWithText:message.guessTitle];;
            if (text) {
                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                [text addAttribute:NSFontAttributeName
                             value:[UIFont systemFontOfSize:15]
                             range:NSMakeRange(0, [text.string length])];
                NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                   paragraphStyle.lineSpacing = 4; // 设置行间距
                [text addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                    range:NSMakeRange(0, [text.string length])];
                //文本气泡高将nil改为null匹配
                
                CGFloat maxwidth;
                CGFloat width = [UIScreen mainScreen].bounds.size.width;
//                if (message.guessItems.count <= 5) {//不需要显示换一换
                    maxwidth = width - (12+0+0+12) -40;
//                } else {
//                    maxwidth = width - (12+0+0+12 + 60 + 12) -40;
//                }
                JXALogMsg(@"JXMessageTypeGuessYouAskmaxwidth=%f",maxwidth);
                rect = [text boundingRectWithSize:CGSizeMake(maxwidth, CGFLOAT_MAX)
                                          options:options
                                          context:NULL];
               
                JXALogMsg(@"JXMessageTypeGuessYouAsk匹配高=%f",rect.size.height);
                JXALogMsg(@"JXMessageTypeGuessYouAsk匹配宽=%f",rect.size.width);
                    height += (rect.size.height > 20 ? rect.size.height : 20) -20-2;
            }
        } break;
        case JXMessageTypeThreeInOne: {
            //文本
            height = 0;
            CGFloat top = 12;
            CGFloat textviewNeibianjutop = 10;
            CGFloat textviewHeight = 0;
            CGFloat textviewNeibianjuDown = 10;
            CGFloat textviewAndGuessaskjianju = 20;
            CGFloat guessLabelHeight = 20;
            CGFloat guessLabelAndguesstableviewjianju = 12;
            CGFloat guesstableviewHeight = 0;
            CGFloat guesstableviewAndSatifyjianju= 0;//不一定要有，原来是20
            CGFloat down = 12;
     
            height += (top + textviewNeibianjutop + textviewHeight + textviewNeibianjuDown + textviewAndGuessaskjianju + guessLabelHeight +guessLabelAndguesstableviewjianju + guesstableviewHeight + guesstableviewAndSatifyjianju + down);
            
            JXALogMsg(@"threeinonetablveiwheight0=%f",height);
            NSString *string = message.textToDisplay;
                NSUInteger count = 0;
                NSRange searchRange = NSMakeRange(0, string.length);
                while (YES) {
                    NSRange foundRange = [string rangeOfString:@"<br/><br/>" options:0 range:searchRange];
                    if (foundRange.location == NSNotFound) {
                        break;
                    }
                    count++;
                    searchRange.location = foundRange.location + foundRange.length;
                    searchRange.length = string.length - searchRange.location;
                }
            JXALogMsg(@"包含string=%@",string);
            JXALogMsg(@"包含%zd个换行",count);
            
            CGRect rect;
            [message setCellWidth:(cell.bubbleMaxWidth - 12 * 2 -10 *2)];
            NSMutableAttributedString *text = message.attributedText;

            if (!text) {
               
                // 创建属性字符串
                    text = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
            }
            
            JXALogMsg(@"匹配bubbleMaxWidth=%f",bubbleMaxWidth);
            bubbleMaxWidth = bubbleMaxWidth - 12 * 2 -10 *2;
            if (text) {
                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                [text addAttribute:NSFontAttributeName
                             value:[UIFont systemFontOfSize:15]
                             range:NSMakeRange(0, [text.string length])];
                NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                   paragraphStyle.lineSpacing = 4; // 设置行间距
                [text addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                    range:NSMakeRange(0, [text.string length])];
                //文本气泡高将nil改为null匹配
                rect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
                                          options:options
                                          context:NULL];
               
                JXALogMsg(@"匹配高=%f",rect.size.height);
                JXALogMsg(@"匹配宽=%f",rect.size.width);
                if (message.isSender) {
                    height += (rect.size.height > 20 ? rect.size.height : 20);
                }else {
                    height += (rect.size.height > 20 ? rect.size.height : 20);
                }
               
                JXALogMsg(@"text0=%@",message.attributedText.string);
            }
            JXALogMsg(@"threeinonetablveiwheight122=%f",height);
            //猜你想问
            NSInteger showHotQuessions = message.guessItems.count;
            if (showHotQuessions) {
                if (showHotQuessions < 5) {
                    height += showHotQuessions * 24;
                } else {
                    height += kJXMessageTypeThreeInoneHeight;
                }
            }
            JXALogMsg(@"threeinonetablveiwheight1=%f",height);
            //点赞点踩
            if (message.isRobotEvaluate) {
//                height += (50+20);
                height += 50;
            } else {
                height += (50  -64 -16);
            }
            
           
//            NSString *string = text.string;
////            NSString *string = message.textToDisplay;
//                NSUInteger count = 0;
//                NSRange searchRange = NSMakeRange(0, string.length);
//                while (YES) {
//                    NSRange foundRange = [string rangeOfString:@"\n\n" options:0 range:searchRange];
//                    if (foundRange.location == NSNotFound) {
//                        break;
//                    }
//                    count++;
//                    searchRange.location = foundRange.location + foundRange.length;
//                    searchRange.length = string.length - searchRange.location;
//                }
//            JXALogMsg(@"包含string=%@",string);
//            JXALogMsg(@"包含%zd个换行",count);
            
            NSString *newText = [message.textToDisplay copy];
            BOOL has = [JXMessageCell hasOnlyATagsInAttributedString:newText];
            if (has) {
                height += count * 18;
                NSLog(@"count * 18=%zd",count * 18);
            }
            JXALogMsg(@"threeinonetablveiwheight101=%f",height);
           
                CGRect screenBounds = [[UIScreen mainScreen] bounds];
                CGFloat screenHeight = screenBounds.size.height;
                
            if (screenHeight <= 568) {
                height += 20;
                NSLog(@"加20");
            }
            JXALogMsg(@"threeinonetablveiwheight3=%f",height);
        } break;
        case JXMessageTypeLogistics: {
            if (message.orderLogisticDetailHisOutputVOS.count) {

            //文本
            height = 0;
            CGFloat top = 12;
            CGFloat textviewHeight = 0;
            CGFloat textviewAndKuaidiianju = 12;
            CGFloat kuaidiLabelHeight = 16;
            CGFloat kuaidiLabelAndopenBtnjianju = 12;
            CGFloat openbtnHeight = 15;
            CGFloat openbtnAndTableview = 0;
            if (message.isLogisticsZhankai) {
                openbtnAndTableview= 12;
            }
            CGFloat tableviewHeight= 0;
            CGFloat down = 12;
     
            height += (top +textviewHeight +textviewAndKuaidiianju +kuaidiLabelHeight + kuaidiLabelAndopenBtnjianju + openbtnHeight + openbtnAndTableview + tableviewHeight+ down);
//            height += 12 *2;
            JXALogMsg(@"threeinonetablveiwheight0=%f",height);
            NSString *string = message.textToDisplay;
                NSUInteger count = 0;
                NSRange searchRange = NSMakeRange(0, string.length);
                while (YES) {
                    NSRange foundRange = [string rangeOfString:@"<br/><br/>" options:0 range:searchRange];
                    if (foundRange.location == NSNotFound) {
                        break;
                    }
                    count++;
                    searchRange.location = foundRange.location + foundRange.length;
                    searchRange.length = string.length - searchRange.location;
                }
            JXALogMsg(@"包含string=%@",string);
            JXALogMsg(@"包含%zd个换行",count);
            
            CGRect rect;
            [message setCellWidth:(cell.bubbleMaxWidth - 12 * 2)];
            NSMutableAttributedString *text = message.attributedText;

            if (!text) {
               
                // 创建属性字符串
                    text = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
            }
            
            JXALogMsg(@"匹配bubbleMaxWidth=%f",bubbleMaxWidth);
           CGFloat textBubbleMaxWidth = cell.bubbleMaxWidth - 12 * 2;
            if (text) {
                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                [text addAttribute:NSFontAttributeName
                             value:[UIFont systemFontOfSize:15]
                             range:NSMakeRange(0, [text.string length])];
                NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                   paragraphStyle.lineSpacing = 4; // 设置行间距
                [text addAttribute:NSParagraphStyleAttributeName
                                               value:paragraphStyle
                                    range:NSMakeRange(0, [text.string length])];
                //文本气泡高将nil改为null匹配
                rect = [text boundingRectWithSize:CGSizeMake(textBubbleMaxWidth, CGFLOAT_MAX)
                                          options:options
                                          context:NULL];
               
                JXALogMsg(@"匹配高=%f",rect.size.height);
                JXALogMsg(@"匹配宽=%f",rect.size.width);
                if (message.isSender) {
                    height += (rect.size.height > 20 ? rect.size.height : 20);
                }else {
                    height += (rect.size.height > 20 ? rect.size.height : 20);
                }
               
                JXALogMsg(@"text0=%@",message.attributedText.string);
            }
      
            //tableview,先写死196
//            [cell.bubbleView.logisticsInfoTableView reloadData];
//            CGFloat tableViewHeight = cell.bubbleView.logisticsInfoTableView.contentSize.height;
//            JXALogMsg(@"logisticsInfoTableView=%lf",tableviewHeight);
//            height += 1100;
            
            JXALogMsg(@"除tableview外收起的高1=%lf",height);
//            手动计算高度
            if (message.isLogisticsZhankai) {
                NSArray *array = message.orderLogisticDetailHisOutputVOS;
                CGFloat wuliububbleMaxWidth = cell.bubbleMaxWidth - 12 * 2 -12 *2 -12 - 8;
                JXALogMsg(@"wuliububbleMaxWidth1=%lf",wuliububbleMaxWidth);
                for (NSDictionary *logistic in array) {
                    NSString *info = logistic[@"info"];
                    
                    
                    
                    // 创建属性字符串
                    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:info];
                    
                    
                    JXALogMsg(@"匹配bubbleMaxWidth=%f",bubbleMaxWidth);
                    
                    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                    [text addAttribute:NSFontAttributeName
                                 value:[UIFont systemFontOfSize:10]
                                 range:NSMakeRange(0, [text.string length])];
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 4; // 设置行间距
                    [text addAttribute:NSParagraphStyleAttributeName
                                 value:paragraphStyle
                                 range:NSMakeRange(0, [text.string length])];
                    //文本气泡高将nil改为null匹配
                    rect = [text boundingRectWithSize:CGSizeMake(wuliububbleMaxWidth, CGFLOAT_MAX)
                                              options:options
                                              context:NULL];
                    
                    JXALogMsg(@"匹配高wuliu1=%f",rect.size.height);
                    JXALogMsg(@"匹配宽wuliu1=%f",rect.size.width);
                    
                    height += (18 +rect.size.height + 7 -3);
                    
                }
                
                height +=5;//最后一个物流消息距离底部是12，前面都是7，少了5，要加上
                height +=12;//这是tablview的上边距的内边距
               
            }
            height +=4;//加上4的行间距
            JXALogMsg(@"加了tableview外收起的高1=%lf",height);
                
            } else {
                CGRect rect;
                [message setCellWidth:(cell.bubbleMaxWidth - 12 * 2)];
                NSMutableAttributedString *text = message.attributedText;
                
                if (!text) {
                   
                    // 创建属性字符串
                        text = [[NSMutableAttributedString alloc] initWithString:message.textWithEmoji];
                }
                
                JXALogMsg(@"匹配bubbleMaxWidth=%f",bubbleMaxWidth);
                if (text) {
                    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                    [text addAttribute:NSFontAttributeName
                                 value:[UIFont systemFontOfSize:15]
                                 range:NSMakeRange(0, [text.string length])];
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                       paragraphStyle.lineSpacing = 4; // 设置行间距
                    [text addAttribute:NSParagraphStyleAttributeName
                                                   value:paragraphStyle
                                        range:NSMakeRange(0, [text.string length])];
                    //文本气泡高将nil改为null匹配
                    rect = [text boundingRectWithSize:CGSizeMake((cell.bubbleMaxWidth - 12 * 2), CGFLOAT_MAX)
                                              options:options
                                              context:NULL];
                   
                    JXALogMsg(@"匹配高1=%f",rect.size.height);
                    JXALogMsg(@"匹配宽1=%f",rect.size.width);
                    if (message.isSender) {
                        height += (rect.size.height > 20 ? rect.size.height : 20) + 11.5 +4 ;
                    }else {
                        height += (rect.size.height > 20 ? rect.size.height : 20)+ 11.5 +4 ;
                    }
                   
                    JXALogMsg(@"text0=%@",message.attributedText.string);
                } else {

    //                JXALogMsg(@"text1=%@",message.textWithEmoji);
    //                rect = [message.textWithEmoji
    //                                       boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
    //                                       options:
    //                                           NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
    //                                       attributes:@{
    //                                                    NSFontAttributeName : [UIFont systemFontOfSize:15]
    //                                                    }
    //                                       context:NULL];
    //                JXALogMsg(@"匹配高1=%f",rect.size.height);
    //                JXALogMsg(@"匹配宽1=%f",rect.size.width);
    //                height += (rect.size.height > 20 ? rect.size.height : 20) + 10 + 4;
                  
                }

            }
          
        } break;
        case JXMessageTypeFlow: {
            if (!message.isRobotEvaluate) {
                height += 20;
            } else {
                height += 60;
            }
        } break;
        case JXMessageTypeAfterSalesOrderRobot: {
            height = 87;//除了tablview的高外其他的高相加的结果，一个cell是107
            if (message.afterSalesInfo.count <=3) {
                height = 60+4;//减去咨询更多按钮的高以及间距
            }
            NSInteger count = message.afterSalesInfo.count > 3 ? 3 : message.afterSalesInfo.count;
            height += 107* count;
        } break;
        case JXMessageTypePreSalesMallOrdersRobot: {
            height = 87;//除了tablview的高外其他的高相加的结果，一个cell是107
            if (message.orderItems.count <=3) {
                height = 60+4;//减去咨询更多按钮的高以及间距
            }
            NSInteger count = message.orderItems.count > 3 ? 3 : message.orderItems.count;
            height += 88*count;
        } break;
        case JXMessageTypeAfterSalesOneOrder: {
            height = 12*2 + 5;//除了tablview的高外其他的高相加的结果，一个cell是107
            height += 107;
        } break;
        case JXMessageTypePreSalesMallOneOrder: {
            height = 12*2 + 5;//除了tablview的高外其他的高相加的结果，一个cell是88
            height += 88;
        } break;
        case JXMessageTypeBranchSearch: {
            height += 100;
        } break;
        case JXMessageTypeAudio: {
            height = kJXMessageVoiceHeight;
            if (message.isTranslate) {
                JXALogMsg(@"给翻译视图设置高");
                CGRect rect;
                [message setCellWidth:(cell.bubbleMaxWidth - JXMessageCellPadding * 2)];
                NSMutableAttributedString *text = message.attributedText;
                
                            if (!text) {
                                JXALogMsg(@"给翻译视图设置高333");
                                text = [[NSMutableAttributedString alloc] initWithString:message.textToDisplay];
                            }
                
                if (text) {
                    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                    [text addAttribute:NSFontAttributeName
                                 value:[UIFont systemFontOfSize:15]
                                 range:NSMakeRange(0, [text.string length])];
                    //文本气泡高将nil改为null匹配
                    rect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth-20, CGFLOAT_MAX)
                                              options:options
                                              context:NULL];
                    height += (rect.size.height > 20 ? rect.size.height : 20) + 30 +10  +0;
                } else {

                    
                    rect = [message.textWithEmoji
                                           boundingRectWithSize:CGSizeMake(bubbleMaxWidth-20, CGFLOAT_MAX)
                                           options:
                                               NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                           attributes:@{
                                                        NSFontAttributeName : [UIFont systemFontOfSize:15]
                                                        }
                                           context:NULL];
                    height += (rect.size.height > 20 ? rect.size.height : 20) + 30 +0;
                }
            }
        } break;
        case JXMessageTypeFile: {
            
//            NSString *text = message.fileName;
//            UIFont *font = cell.messageFileNameFont;
//            CGRect nameRect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//                                                 options:NSStringDrawingUsesLineFragmentOrigin
//                                              attributes:@{
//                                                           NSFontAttributeName : font
//                                                           }
//                                                 context:nil];
//            height += (nameRect.size.height > 20 ? nameRect.size.height : 20);
//
//            text = message.fileSizeDes;
//            font = cell.messageFileSizeFont;
//            CGRect sizeRect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//                                                 options:NSStringDrawingUsesLineFragmentOrigin
//                                              attributes:@{
//                                                           NSFontAttributeName : font
//                                                           }
//                                                 context:nil];
//            height += (sizeRect.size.height > 15 ? sizeRect.size.height : 15);
            height = 100-20;
        } break;
        case JXMessageTypeRichText: {
            height = 300;
            if (message.isSender) {
                //商品消息
                height = 95;
            }else {
                //机器人图文消息
                if (message.isRobotEvaluate) {
                    return 146 + 50 + 2;
                }else{
                    return 146 + 50 +2 -64;
                }
                
            }
//            NSString *content = message.content;
//            UIFont *font = [UIFont systemFontOfSize:15.f];
//            //            CGRect contentRect = [content boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//            //                                                       options:NSStringDrawingUsesLineFragmentOrigin
//            //                                                    attributes:@{NSFontAttributeName : font}
//            //                                                       context:nil];
//            //            height = 140 + contentRect.size.height ;
//            height = 100;
        } break;
        case JXMessageTypeProduct: {
      
           
                //商品消息
                height = 95;
           
//            NSString *content = message.content;
//            UIFont *font = [UIFont systemFontOfSize:15.f];
//            //            CGRect contentRect = [content boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
//            //                                                       options:NSStringDrawingUsesLineFragmentOrigin
//            //                                                    attributes:@{NSFontAttributeName : font}
//            //                                                       context:nil];
//            //            height = 140 + contentRect.size.height ;
//            height = 100;
        } break;
        default:{
            CGRect rect = [UnSuportMessageTypeText
                           boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
                           options:NSStringDrawingTruncatesLastVisibleLine | NSStringDrawingUsesLineFragmentOrigin |
                           NSStringDrawingUsesFontLeading
                           attributes:@{
                                        NSFontAttributeName : cell.messageTextFont
                                        }
                           context:nil];
            [message setCellWidth:(cell.bubbleMaxWidth - JXMessageCellPadding * 2)];
            height += (rect.size.height > 20 ? rect.size.height : 20) + 10;
        } break;
    }

//    if (message.type != JXMessageTypeText) {
        height += JXMessageCellPadding;
//    }
    message.cellHeight = height;

    return height;
}

- (void)edit:(UIButton *)editbtn {
    
    JXALogMsg(@"editbtn");
    JXALogMsg(@"%@",self.message.revokeTextMessage);
    if ([self.delegate respondsToSelector:@selector(editBtnSelcted:)]) {
        [self.delegate editBtnSelcted:self.message];
    }
}

+ (BOOL)hasOnlyATagsInAttributedString:(NSString *)attributedString {

    if (attributedString) {
        // 去除所有 a 标签
        NSString *strippedString = [attributedString stringByReplacingOccurrencesOfString:@"<a[^>]*>(.*?)</a>" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, attributedString.length)];
        strippedString = [strippedString stringByReplacingOccurrencesOfString:@"<br/>" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, strippedString.length)];
        strippedString = [strippedString stringByReplacingOccurrencesOfString:@"\n" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, strippedString.length)];
        // 去除所有空白字符
        strippedString = [strippedString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        JXALogMsg(@"strippedString=%@",strippedString);
        return strippedString.length == 0;
    }
    return NO;
}




//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
//    if ([gestureRecognizer isKindOfClass:[UILongPressGestureRecognizer class]] && [NSStringFromClass([otherGestureRecognizer class]) isEqualToString:@"UITextTapRecognizer"]) {
//        return NO;
//    }
//    return YES;
//}
//
//- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
//    return NO;
//}

#pragma mark -JXBubbleViewDelegate
- (void)hotQuessionBtnSelctedChangeHeight:(CGFloat)height {
    JXALogMsg(@"点击切");
    if ([self.delegate respondsToSelector:@selector(hotQuessionBtnSelctedChangeHeight:message:)]) {
        [self.delegate hotQuessionBtnSelctedChangeHeight:height message:self.message];
    }
}

- (void)hotQuessionSelctedText:(NSString *)selectText {
    if ([self.delegate respondsToSelector:@selector(hotQuessionSelctedText:)]) {
        [self.delegate hotQuessionSelctedText:selectText];
    }
}

- (void)guessYouAskShowGuessItems:(NSInteger)showGuessItems {
    JXALogMsg(@"点击切l");
    self.message.showGuessItems = showGuessItems;
    if ([self.delegate respondsToSelector:@selector(guessYouAskShowGuessItems:message:)]) {
        [self.delegate guessYouAskShowGuessItems:showGuessItems message:self.message];
    }
}

- (void)guessYouAskSelectGuessItemWithDic:(NSDictionary *)dic {
    if ([self.delegate respondsToSelector:@selector(messagecellGuessYouAskSelectGuessItemWithWithDic:)]) {
        [self.delegate messagecellGuessYouAskSelectGuessItemWithWithDic:dic];
    }
}

- (void)branchSearchBtnSelcted {
    if ([self.delegate respondsToSelector:@selector(branchSearchBtnSelcted)]) {
        [self.delegate branchSearchBtnSelcted];
    }
}

- (void)LeaveMessageBtnSelcted {
    if ([self.delegate respondsToSelector:@selector(LeaveMessageBtnSelcted)]) {
        [self.delegate LeaveMessageBtnSelcted];
    }
}

- (void)consultMoreOrders:(JXMessage *)message {
    if ([self.delegate respondsToSelector:@selector(consultMoreOrders:)]) {
        [self.delegate consultMoreOrders:message];
    }
}

- (void)sendOrder:(NSDictionary *)order {
    NSMutableDictionary *orderDic = [NSMutableDictionary dictionaryWithDictionary:order];
    [orderDic setValue:self.message.messageId forKey:@"messageId"];
    if ([self.delegate respondsToSelector:@selector(sendOrder:)]) {
        [self.delegate sendOrder:orderDic];
    }
}

- (void)consultMorePreSalesOrderOrders:(JXMessage *)message {
    if ([self.delegate respondsToSelector:@selector(consultMorePreSalesOrderOrders:)]) {
        [self.delegate consultMorePreSalesOrderOrders:message];
    }
}

- (void)sendPreSalesOrder:(NSDictionary *)order {
    NSMutableDictionary *orderDic = [NSMutableDictionary dictionaryWithDictionary:order];
    [orderDic setValue:self.message.messageId forKey:@"messageId"];
    if ([self.delegate respondsToSelector:@selector(sendPreSalesOrder:)]) {
        [self.delegate sendPreSalesOrder:orderDic];
    }
}
//图文消息
- (void)imageTextMessageCloseChangeHeight {
    if ([self.delegate respondsToSelector:@selector(imageTextMessageChangeBtnSelctedChangeHeight:message:)]) {
        CGFloat height = 151;
        if (self.message.isRobotEvaluate) {
            height += 50;
        }else {
            height += (50-64);
        }
        [self.delegate imageTextMessageChangeBtnSelctedChangeHeight:height message:self.message];
        JXALogMsg(@"收起的高=%lf",height);
    }
}
- (void)imageTextMessageZhankaiChangeHeight {
    JXALogMsg(@"点击图文消息的展开");
    CGFloat bubbleMaxWidth = self.bubbleMaxWidth;
    JXALogMsg(@"bubbleMaxWidth=%f",bubbleMaxWidth);
    if ([UIDevice currentDevice].systemVersion.floatValue == 7.0) {
        bubbleMaxWidth = 200;
    }
//    bubbleMaxWidth -= 100;
//    JXALogMsg(@"1bubbleMaxWidth=%f",bubbleMaxWidth);
    CGFloat height1 =   self.bubbleMargin.top + self.bubbleMargin.bottom;
    
//    CGFloat bubbleMaxWidth1 = bubbleMaxWidth -(16+60+10+1+10+16);
    CGFloat bubbleMaxWidth1 = bubbleMaxWidth -(12+60+10+1+12+12);
    CGRect  rect = [self.message.content
                                               boundingRectWithSize:CGSizeMake(bubbleMaxWidth1, CGFLOAT_MAX)
                                               options:
                                                   NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                               attributes:@{
                                                            NSFontAttributeName : [UIFont systemFontOfSize:15]
                                                            }
                                               context:NULL];
    JXALogMsg(@"rect.size.height=%f",rect.size.height);
    height1 += (rect.size.height > 40 ? (rect.size.height+10) : 40) + 50 + 45;
//    height1 += (rect.size.height > 40 ? rect.size.height : 40) ;
    
    if (self.message.isRobotEvaluate) {
        height1 += 50;
    } else {
        height1 += (50-64);
    }
    if ([self.delegate respondsToSelector:@selector(imageTextMessageChangeBtnSelctedChangeHeight:message:)]) {
        [self.delegate imageTextMessageChangeBtnSelctedChangeHeight:height1 message:self.message];
    }
    JXALogMsg(@"展开的高=%lf",height1);
}

//物流消息
- (void)logisticsMessageCloseChangeHeight {
    //文本
    //文本
   CGFloat height = 0;
    CGFloat top = 12;
    CGFloat textviewHeight = 0;
    CGFloat textviewAndKuaidiianju = 12;
    CGFloat kuaidiLabelHeight = 16;
    CGFloat kuaidiLabelAndopenBtnjianju = 12;
    CGFloat openbtnHeight = 15;
    CGFloat openbtnAndTableview = 0;
    if (self.message.isLogisticsZhankai) {
        openbtnAndTableview = 12;
    }
    CGFloat tableviewHeight= 0;
    CGFloat down = 12;

    height += (top +textviewHeight +textviewAndKuaidiianju +kuaidiLabelHeight + kuaidiLabelAndopenBtnjianju + openbtnHeight + openbtnAndTableview + tableviewHeight+ down);
//            height += 12 *2;
    JXALogMsg(@"threeinonetablveiwheight0=%f",height);
    NSString *string = self.message.textToDisplay;
        NSUInteger count = 0;
        NSRange searchRange = NSMakeRange(0, string.length);
        while (YES) {
            NSRange foundRange = [string rangeOfString:@"<br/><br/>" options:0 range:searchRange];
            if (foundRange.location == NSNotFound) {
                break;
            }
            count++;
            searchRange.location = foundRange.location + foundRange.length;
            searchRange.length = string.length - searchRange.location;
        }
    JXALogMsg(@"包含string=%@",string);
    JXALogMsg(@"包含%zd个换行",count);
    
    CGRect rect;
    [self.message setCellWidth:(self.bubbleMaxWidth - 12 * 2)];
    NSMutableAttributedString *text = self.message.attributedText;

    if (!text) {
       
        // 创建属性字符串
            text = [[NSMutableAttributedString alloc] initWithString:self.message.textWithEmoji];
    }
    
   CGFloat textBubbleMaxWidth = self.bubbleMaxWidth - 12 * 2;
    if (text) {
        NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
        [text addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [text.string length])];
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
           paragraphStyle.lineSpacing = 4; // 设置行间距
        [text addAttribute:NSParagraphStyleAttributeName
                                       value:paragraphStyle
                            range:NSMakeRange(0, [text.string length])];
        //文本气泡高将nil改为null匹配
        rect = [text boundingRectWithSize:CGSizeMake(textBubbleMaxWidth, CGFLOAT_MAX)
                                  options:options
                                  context:NULL];
       
        JXALogMsg(@"匹配高=%f",rect.size.height);
        JXALogMsg(@"匹配宽=%f",rect.size.width);
        if (self.message.isSender) {
            height += (rect.size.height > 20 ? rect.size.height : 20);
        }else {
            height += (rect.size.height > 20 ? rect.size.height : 20);
        }
       
      
    }
    JXALogMsg(@"除tableview外收起的高=%lf",height);
    
   // 手动计算高度
            if (self.message.isLogisticsZhankai) {
                NSArray *array = self.message.orderLogisticDetailHisOutputVOS;
                CGFloat wuliububbleMaxWidth = self.bubbleMaxWidth - 12 * 2 -12 *2 -12 - 8;
                JXALogMsg(@"wuliububbleMaxWidth1=%lf",wuliububbleMaxWidth);
                for (NSDictionary *logistic in array) {
                    NSString *info = logistic[@"info"];
                    
                    
                    
                    // 创建属性字符串
                    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:info];
                    
                    
                  
                    
                    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                    [text addAttribute:NSFontAttributeName
                                 value:[UIFont systemFontOfSize:10]
                                 range:NSMakeRange(0, [text.string length])];
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 4; // 设置行间距
                    [text addAttribute:NSParagraphStyleAttributeName
                                 value:paragraphStyle
                                 range:NSMakeRange(0, [text.string length])];
                    //文本气泡高将nil改为null匹配
                    rect = [text boundingRectWithSize:CGSizeMake(wuliububbleMaxWidth, CGFLOAT_MAX)
                                              options:options
                                              context:NULL];
                    
                    JXALogMsg(@"匹配高wuliu1=%f",rect.size.height);
                    JXALogMsg(@"匹配宽wuliu1=%f",rect.size.width);
                    
                    height += (18 +rect.size.height + 7 -3);
                    
                }
                
                height +=5;//最后一个物流消息距离底部是12，前面都是7，少了5，要加上
                height +=12;//这是tablview的上边距的内边距
               
            }
            height +=4;//加上4的行间距
      
            height += 15;//cell的基础高
    
    JXALogMsg(@"收起的高=%lf",height);

    if ([self.delegate respondsToSelector:@selector(logisticsMessageChangeBtnSelctedChangeHeight:message:)]) {
        [self.delegate logisticsMessageChangeBtnSelctedChangeHeight:height message:self.message];
        JXALogMsg(@"收起的高=%lf",height);
    }
}

- (void)logisticsMessageZhankaiChangeHeight {
    //文本
   CGFloat height = 0;
    CGFloat top = 12;
    CGFloat textviewHeight = 0;
    CGFloat textviewAndKuaidiianju = 12;
    CGFloat kuaidiLabelHeight = 16;
    CGFloat kuaidiLabelAndopenBtnjianju = 12;
    CGFloat openbtnHeight = 15;
    CGFloat openbtnAndTableview = 12;
    CGFloat tableviewHeight= 0;
    CGFloat down = 12;

    height += (top +textviewHeight +textviewAndKuaidiianju +kuaidiLabelHeight + kuaidiLabelAndopenBtnjianju + openbtnHeight + openbtnAndTableview + tableviewHeight+ down);
//            height += 12 *2;
    JXALogMsg(@"threeinonetablveiwheight0=%f",height);
    NSString *string = self.message.textToDisplay;
        NSUInteger count = 0;
        NSRange searchRange = NSMakeRange(0, string.length);
        while (YES) {
            NSRange foundRange = [string rangeOfString:@"<br/><br/>" options:0 range:searchRange];
            if (foundRange.location == NSNotFound) {
                break;
            }
            count++;
            searchRange.location = foundRange.location + foundRange.length;
            searchRange.length = string.length - searchRange.location;
        }
    JXALogMsg(@"包含string=%@",string);
    JXALogMsg(@"包含%zd个换行",count);
    
    CGRect rect;
    [self.message setCellWidth:(self.bubbleMaxWidth - 12 * 2)];
    NSMutableAttributedString *text = self.message.attributedText;

    if (!text) {
       
        // 创建属性字符串
            text = [[NSMutableAttributedString alloc] initWithString:self.message.textWithEmoji];
    }
    
   CGFloat textBubbleMaxWidth = self.bubbleMaxWidth - 12 * 2;
    if (text) {
        NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
        [text addAttribute:NSFontAttributeName
                     value:[UIFont systemFontOfSize:15]
                     range:NSMakeRange(0, [text.string length])];
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
           paragraphStyle.lineSpacing = 4; // 设置行间距
        [text addAttribute:NSParagraphStyleAttributeName
                                       value:paragraphStyle
                            range:NSMakeRange(0, [text.string length])];
        //文本气泡高将nil改为null匹配
        rect = [text boundingRectWithSize:CGSizeMake(textBubbleMaxWidth, CGFLOAT_MAX)
                                  options:options
                                  context:NULL];
       
        JXALogMsg(@"匹配高=%f",rect.size.height);
        JXALogMsg(@"匹配宽=%f",rect.size.width);
        if (self.message.isSender) {
            height += (rect.size.height > 20 ? rect.size.height : 20);
        }else {
            height += (rect.size.height > 20 ? rect.size.height : 20);
        }
       
      
    }
    JXALogMsg(@"除tableview外展开的高=%lf",height);
    
   // 手动计算高度
            if (self.message.isLogisticsZhankai) {
                NSArray *array = self.message.orderLogisticDetailHisOutputVOS;
                CGFloat wuliububbleMaxWidth = self.bubbleMaxWidth - 12 * 2 -12 *2 -12 - 8;
                JXALogMsg(@"wuliububbleMaxWidth1=%lf",wuliububbleMaxWidth);
                for (NSDictionary *logistic in array) {
                    NSString *info = logistic[@"info"];
                    
                    
                    
                    // 创建属性字符串
                    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:info];
                    
                    
                  
                    
                    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                    [text addAttribute:NSFontAttributeName
                                 value:[UIFont systemFontOfSize:10]
                                 range:NSMakeRange(0, [text.string length])];
                    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 4; // 设置行间距
                    [text addAttribute:NSParagraphStyleAttributeName
                                 value:paragraphStyle
                                 range:NSMakeRange(0, [text.string length])];
                    //文本气泡高将nil改为null匹配
                    rect = [text boundingRectWithSize:CGSizeMake(wuliububbleMaxWidth, CGFLOAT_MAX)
                                              options:options
                                              context:NULL];
                    
                    JXALogMsg(@"匹配高wuliu1=%f",rect.size.height);
                    JXALogMsg(@"匹配宽wuliu1=%f",rect.size.width);
                    
                    height += (18 +rect.size.height + 7 -3);
                    
                }
                
                height +=5;//最后一个物流消息距离底部是12，前面都是7，少了5，要加上
                height +=12;//这是tablview的上边距的内边距
               
            }
            height +=4;//加上4的行间距
            height += 15;//cell的基础高
    JXALogMsg(@"展开的高=%lf",height);
    if ([self.delegate respondsToSelector:@selector(logisticsMessageChangeBtnSelctedChangeHeight:message:)]) {
     
        [self.delegate logisticsMessageChangeBtnSelctedChangeHeight:height message:self.message];
//        JXALogMsg(@"展开的高=%lf",height);
    }
}

- (void)copyExpressNum {
    if ([self.delegate respondsToSelector:@selector(copyExpressNumWithMessage:)]) {
        [self.delegate copyExpressNumWithMessage:self.message];
    }
}
@end
