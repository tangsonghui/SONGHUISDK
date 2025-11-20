//
//  JXCommonMessageCell.m
//

#import "JXCommonMessageCell.h"

@interface JXCommonMessageCell ()<CustomTextViewDelegate> //张超 0416添加代理，修改长按气泡，出现系统框的bug

@property(nonatomic) NSLayoutConstraint *avatarWidthConstraint;
@property(nonatomic) NSLayoutConstraint *nameHeightConstraint;

@property(nonatomic) NSLayoutConstraint *bubbleWithAvatarRightConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithoutAvatarRightConstraint;

@property(nonatomic) NSLayoutConstraint *bubbleWithNameTopConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithoutNameTopConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithImageConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithHotQuessionConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithBranchSearchConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithFlowConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithThreeInOneConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithRichTextConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithLeavemessageConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithAfterSalesOrderRobotConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithAfterSalesOneOrdersRobotConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithPreSalesOneOrdersRobotConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithPreSalesOrderRobotConstraint;
@property(nonatomic) NSLayoutConstraint *bubbleWithLogisticsConstraint;

@end

@implementation JXCommonMessageCell

+ (void)initialize {
    [super initialize];
    // UIAppearance Proxy Defaults
    JXCommonMessageCell *cell = [self appearance];
    cell.avatarSize = 45;
    cell.avatarCornerRadius = cell.avatarSize / 2.0;

    cell.messageNameColor = [UIColor grayColor];
    cell.messageNameFont = [UIFont systemFontOfSize:10];
    cell.messageNameHeight = 15;
    if ([UIDevice currentDevice].systemVersion.floatValue >= 8.0) {
        cell.messageNameIsHidden = YES;
    }
    //cell.bubbleMargin = UIEdgeInsetsMake(8, 15, 8, 10);
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier
                      message:(JXMessage *)message {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier message:message]) {
        JXCommonMessageCell *cell = [JXCommonMessageCell appearance];
        _avatarSize = cell.avatarSize;
        _avatarCornerRadius = cell.avatarCornerRadius;
        _messageNameColor = cell.messageNameColor;
        _messageNameFont = cell.messageNameFont;
        _messageNameHeight = cell.messageNameHeight;

        self.backgroundColor = [UIColor clearColor];
        self.nameLabel = [[UILabel alloc] init];
        self.nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.nameLabel.backgroundColor = [UIColor clearColor];
        self.nameLabel.font = _messageNameFont;
        self.nameLabel.textColor = _messageNameColor;
        [self.contentView addSubview:self.nameLabel];
        self.message = message;
        if(self.message.type == JXMessageTypeText || self.message.type == JXMessageTypeSatisfield){
            self.bubbleView.textLabel.tapDelegate = self; //张超 0416添加代码，修改长按气泡，出现系统框的bug
        }
        [self configureLayoutConstraintsWithModel:message];
        if (message.isSender) {
//            self.messageTextColor = JXColorWithRGB(255, 255, 255);
            self.messageTextColor = [UIColor hexColor:@"#F7F7F7"];
            JXALogMsg(@"访客发的消息，设置白色");
        } else {
//            self.messageTextColor = JXColorWithRGB(50, 50, 50);
            self.messageTextColor = [UIColor hexColor:@"#202020"];
            JXALogMsg(@"访客收的消息，设置黑色");
        }

        if ([UIDevice currentDevice].systemVersion.floatValue == 7.0) {
            self.messageNameHeight = 15;
        }
    }

    return self;
}

//张超  0416添加代码，修改长按气泡，出现系统框的bug
#pragma mark - NoMenuTextViewDelegate
- (void)textViewDidTap:(CustomTextView *)textView gesture:(UITapGestureRecognizer *)gesture{//张超0513
    if (self.onTapAction) {
        self.onTapAction(gesture); // 触发点击回调
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.message.type != JXMessageTypeImage && self.message.type != JXMessageTypeVideo && self.message.type != JXMessageTypeLocation && self.message.type != JXMessageTypeRichText && self.message.type != JXMessageTypeProduct) {
        self.bubbleView.backgroundImageView.image =
        self.message.isSender ? self.sendBubbleBackgroundImage : self.recvBubbleBackgroundImage;
    }
    
    if (self.message.type == JXMessageTypeAfterSalesOneOrder || self.message.type == JXMessageTypePreSalesMallOneOrder) {
        self.bubbleView.backgroundImageView.image = self.recvBubbleBackgroundImage;
    }

    switch (self.message.type) {
        case JXMessageTypeImage:
        case JXMessageTypeVideo:{
            CGSize retSize = self.message.thumbnailImageSize;
            JXALogMsg(@"retSize1.widht= %lf height=%lf",retSize.width,retSize.height);
            if (retSize.width == 0 || retSize.height == 0) {
                retSize.width = kJXMessageImageSizeWidth;
                retSize.height = kJXMessageImageSizeHeight;
                JXALogMsg(@"retSize2.widht= %lf height=%lf",retSize.width,retSize.height);
            } else if (retSize.width > retSize.height) {
                CGFloat height = kJXMessageImageSizeWidth / retSize.width * retSize.height;
                retSize.height = height;
                retSize.width = kJXMessageImageSizeWidth;
                JXALogMsg(@"retSize3.widht= %lf height=%lf",retSize.width,retSize.height);
            } else {
                CGFloat width = kJXMessageImageSizeHeight / retSize.height * retSize.width;
                retSize.width = width;
                retSize.height = kJXMessageImageSizeHeight;
                JXALogMsg(@"retSize4.widht= %lf height=%lf",retSize.width,retSize.height);
            }

            [self removeConstraint:self.bubbleWithImageConstraint];

            CGFloat margin = self.leftBubbleMargin.left +
            self.leftBubbleMargin.right;
            self.bubbleWithImageConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:retSize.width + margin];
            
//            self.bubbleWithImageConstraint =
//            [NSLayoutConstraint constraintWithItem:self.bubbleView
//                                         attribute:NSLayoutAttributeWidth
//                                         relatedBy:NSLayoutRelationEqual
//                                            toItem:nil
//                                         attribute:NSLayoutAttributeNotAnAttribute
//                                        multiplier:1.0
//                                          constant:120];
            [self addConstraint:self.bubbleWithImageConstraint];
//            [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
//                                                             attribute:NSLayoutAttributeHeight
//                                                             relatedBy:NSLayoutRelationEqual
//                                                                toItem:nil
//                                                             attribute:NSLayoutAttributeNotAnAttribute
//                                                            multiplier:1.0
//                                                              constant:retSize.height + margin]];

        } break;
        case JXMessageTypeLocation:{
            self.bubbleWithImageConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithImageConstraint];
        }break;
        case JXMessageTypeFile:{
            self.bubbleWithImageConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithImageConstraint];
        }break;
        case JXMessageTypeLeaveMessage:{
            self.bubbleWithLeavemessageConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithLeavemessageConstraint];
        }break;
        case JXMessageTypeSatisfield:{
            CGFloat bubbleMaxWidth = self.bubbleMaxWidth;
            bubbleMaxWidth -= (self.leftBubbleMargin.left + self.leftBubbleMargin.right +
                               self.rightBubbleMargin.left + self.rightBubbleMargin.right) /
            2;
            NSString *text = self.message.textToDisplay;
            if (text) {
                CGRect rect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
                                                 options:NSStringDrawingUsesLineFragmentOrigin
                                              attributes:@{
                                                           NSFontAttributeName : self.messageTextFont
                                                           }
                                                 context:nil];

                if (rect.size.width < self.bubbleMaxWidth) {
                    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
                                                                     attribute:NSLayoutAttributeWidth
                                                                     relatedBy:NSLayoutRelationEqual
                                                                        toItem:nil
                                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                                    multiplier:1.0
                                                                      constant:self.bubbleMaxWidth ]];
                    JXALogMsg(@"self.bubbleMaxWidth=%f",self.bubbleMaxWidth);
                }
            }
        }break;
        case JXMessageTypeText:{
            CGFloat bubbleMaxWidth = self.bubbleMaxWidth;
            bubbleMaxWidth -= (self.leftBubbleMargin.left + self.leftBubbleMargin.right +
                               self.rightBubbleMargin.left + self.rightBubbleMargin.right) /
            2;
            JXALogMsg(@"self.bubbleMaxWidth1=%f",bubbleMaxWidth);
            CGRect rect;
            NSMutableAttributedString *text = self.message.attributedText;
            if (text) {
                NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
                [text addAttribute:NSFontAttributeName
                             value:[UIFont systemFontOfSize:15]
                             range:NSMakeRange(0, [text.string length])];

                
                //文本气泡高将nil改为null匹配
                rect = [text boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
                                          options:options
                                          context:NULL];
            } else {
                rect = [self.message.textWithEmoji
                                       boundingRectWithSize:CGSizeMake(bubbleMaxWidth, CGFLOAT_MAX)
                                       options:
                                           NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                       attributes:@{
                                                    NSFontAttributeName : [UIFont systemFontOfSize:15]
                                                    }
                                       context:NULL];
            }
            //匹配的最大宽度为253.424125和253.015564，小于最大的宽bubbleMaxWidth（260），设置的最大宽是280
//            if (rect.size.width < self.bubbleMaxWidth - 6) {
//                [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
//                                                                 attribute:NSLayoutAttributeWidth
//                                                                 relatedBy:NSLayoutRelationEqual
//                                                                    toItem:nil
//                                                                 attribute:NSLayoutAttributeNotAnAttribute
//                                                                multiplier:1.0
//                                                                  constant:rect.size.width + 26 ]];
//                JXALogMsg(@"self.bubbleMaxWidth=%f",self.bubbleMaxWidth);
//            }
        }break;
        case JXMessageTypeAudio:
            [self setAudiomessageWidth];
            break;
        case JXMessageTypeHotQuession:{
            self.bubbleWithHotQuessionConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithHotQuessionConstraint];
        }break;
        case JXMessageTypeGuessYouAsk:{
            self.bubbleWithHotQuessionConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithHotQuessionConstraint];
        }break;
        case JXMessageTypeBranchSearch:{
            self.bubbleWithBranchSearchConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithBranchSearchConstraint];
        }break;
        case JXMessageTypeFlow:{
            self.bubbleWithFlowConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithFlowConstraint];
        } break;
        case JXMessageTypeAfterSalesOrderRobot:{
            self.bubbleWithAfterSalesOrderRobotConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithAfterSalesOrderRobotConstraint];
        } break;
        case JXMessageTypePreSalesMallOrdersRobot:{
            self.bubbleWithPreSalesOrderRobotConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithPreSalesOrderRobotConstraint];
        } break;
        case JXMessageTypeAfterSalesOneOrder:{
            self.bubbleWithAfterSalesOneOrdersRobotConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithAfterSalesOneOrdersRobotConstraint];
        } break;
        case JXMessageTypePreSalesMallOneOrder:{
            self.bubbleWithPreSalesOneOrdersRobotConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithPreSalesOneOrdersRobotConstraint];
        } break;
        case JXMessageTypeThreeInOne:{
            self.bubbleWithThreeInOneConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithThreeInOneConstraint];
        }break;
        case JXMessageTypeLogistics:{
            self.bubbleWithLogisticsConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithLogisticsConstraint];
        }break;
        case JXMessageTypeRichText:
        case JXMessageTypeProduct:{
            self.bubbleWithRichTextConstraint =
            [NSLayoutConstraint constraintWithItem:self.bubbleView
                                         attribute:NSLayoutAttributeWidth
                                         relatedBy:NSLayoutRelationEqual
                                            toItem:nil
                                         attribute:NSLayoutAttributeNotAnAttribute
                                        multiplier:1.0
                                          constant:self.bubbleMaxWidth];
            [self addConstraint:self.bubbleWithRichTextConstraint];
        }break;
        default:
            break;
    }
    
//    UIView *view = [[UIView alloc] init];
//    view.backgroundColor = [UIColor yellowColor];
//    [self.contentView addSubview:view];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:view
//                                                                   attribute:NSLayoutAttributeTop
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                    toItem:self.bubbleView
//                                                                   attribute:NSLayoutAttributeBottom
//                                                                  multiplier:1.0
//                                                                    constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:view
//                                                                   attribute:NSLayoutAttributeLeft
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                    toItem:self.bubbleView
//                                                                   attribute:NSLayoutAttributeLeft
//                                                                  multiplier:1.0
//                                                                    constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:view
//                                                                   attribute:NSLayoutAttributeRight
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                    toItem:self.bubbleView
//                                                                   attribute:NSLayoutAttributeRight
//                                                                  multiplier:1.0
//                                                                    constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:view
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1.0
//                                                      constant:35]];
}

- (void)setAudiomessageWidth {
    CGFloat width = 0.0;
    if (self.message.duration <3) {
//        width = 80;
        width = 130;
    } else {
        width = 130+ (self.message.duration-2) *(self.bubbleMaxWidth-60 - 80)/58;
//        width = 80 + (int)(self.message.duration-3)/3;
       
    }
    [self addConstraint: [NSLayoutConstraint constraintWithItem:self.bubbleView
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:width]];

}

- (NSInteger)calculateTotalLengthWithVoiceDuration:(NSInteger)duration {
    NSInteger totalLength = 0;
    if (duration < 20) {
        // 语音小于20秒，每秒添加一个单位长度
        for (NSInteger i = 0; i < duration; i++) {
            totalLength += 80 + 1;
        }
    } else if (duration <= 60 && duration >= 20) {
        // 语音大于等于20秒且小于60秒，每2秒添加一个单位长度
        // 先计算前20秒的长度
        for (int i = 0; i < 20; i++) {
            totalLength += 80 + 1;
        }
        NSInteger remainingDuration = duration - 20;
        for (NSInteger i = 0; i < remainingDuration; i += 2) {
            totalLength += 80 + 1;
        }
        // 处理剩余不足2秒的情况
        if (remainingDuration % 2 != 0) {
            totalLength += 80;
        }
    }
    return totalLength;
}

- (void)configureLayoutConstraintsWithModel:(JXMessage *)message {
    if (message.type == JXMessageTypeTips) return;
    if (message.isSender) {
        [self configureSendLayoutConstraints];
    } else {
        [self configureRecvLayoutConstraints];
    }
}

- (void)configureSendLayoutConstraints {
    // avatar view
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.avatarView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXMessageCellPadding]];


    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.avatarView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:-JXMessageCellPadding]];

    self.avatarWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.avatarView
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:self.avatarSize];
    [self addConstraint:self.avatarWidthConstraint];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.avatarView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.avatarView
                                                     attribute:NSLayoutAttributeWidth
                                                    multiplier:1.0
                                                      constant:0]];

    // name label
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.nameLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:0]];

    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.nameLabel
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.avatarView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:-JXMessageCellPadding]];

    self.nameHeightConstraint =
    [NSLayoutConstraint constraintWithItem:self.nameLabel
                                 attribute:NSLayoutAttributeHeight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:self.messageNameHeight];
    [self addConstraint:self.nameHeightConstraint];

    // bubble view
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:-JXMessageCellPadding*2]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.avatarView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:0]];

    // status button
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.statusButton
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bubbleView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:-(JXMessageCellPadding-2)]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.statusButton
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bubbleView
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1.0
                                                      constant:0]];


    // activtiy
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.activity
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bubbleView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:-JXMessageCellPadding]];

    // hasRead
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.hasRead
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bubbleView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:-JXMessageCellPadding]];
    
    self.avatarView.hidden = YES;
}

- (void)configureRecvLayoutConstraints {
    // avatar view
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.avatarView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXMessageCellPadding]];


    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.avatarView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:JXMessageCellPadding*2]];

    self.avatarWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.avatarView
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:self.avatarSize];
    [self addConstraint:self.avatarWidthConstraint];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.avatarView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.avatarView
                                                     attribute:NSLayoutAttributeWidth
                                                    multiplier:1.0
                                                      constant:0]];


    // name label
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.nameLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:0]];

    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.nameLabel
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.avatarView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:JXMessageCellPadding]];

    self.nameHeightConstraint =
    [NSLayoutConstraint constraintWithItem:self.nameLabel
                                 attribute:NSLayoutAttributeHeight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:self.messageNameHeight];
    [self addConstraint:self.nameHeightConstraint];

    // bubble view
    if (self.message.type == JXMessageTypeHotQuession || self.message.type == JXMessageTypeGuessYouAsk ) {
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
                                                         attribute:NSLayoutAttributeLeft
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self
                                                         attribute:NSLayoutAttributeLeft
                                                        multiplier:1.0
                                                          constant:20]];
    } else {
        [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
                                                         attribute:NSLayoutAttributeLeft
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:self.avatarView
                                                         attribute:NSLayoutAttributeRight
                                                        multiplier:1.0
                                                          constant:JXMessageCellPadding]];
    }
   
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bubbleView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.avatarView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:0]];

    // activtiy
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.activity
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.bubbleView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:JXMessageCellPadding]];
    self.nameLabel.hidden = YES;
    
    if (self.message.type == JXMessageTypeHotQuession || self.message.type == JXMessageTypeGuessYouAsk) {
        self.avatarView.hidden = YES;
    }
}

#pragma mark - Update Constraint

- (void)_updateAvatarViewWidthConstraint {
    if (self.avatarView) {
        [self removeConstraint:self.avatarWidthConstraint];

        self.avatarWidthConstraint =
        [NSLayoutConstraint constraintWithItem:self.avatarView
                                     attribute:NSLayoutAttributeWidth
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:nil
                                     attribute:NSLayoutAttributeNotAnAttribute
                                    multiplier:0
                                      constant:self.avatarSize];
        [self addConstraint:self.avatarWidthConstraint];
    }
}

- (void)_updateNameHeightConstraint {
    if (self.nameLabel) {
        [self removeConstraint:self.nameHeightConstraint];

        self.nameHeightConstraint =
        [NSLayoutConstraint constraintWithItem:self.nameLabel
                                     attribute:NSLayoutAttributeHeight
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:nil
                                     attribute:NSLayoutAttributeNotAnAttribute
                                    multiplier:1.0
                                      constant:self.messageNameHeight];
        [self addConstraint:self.nameHeightConstraint];
    }
}

#pragma mark - setter

- (void)updateMessageStatus {
    [super updateMessageStatus];
    JXALogMsg(@"updateMessageStatus");
    self.hasRead.hidden = YES;
    if (self.bubbleView.unReadView) { // 语音消息的未读提示
        self.bubbleView.unReadView.hidden = self.message.isRead;
    }
    //    if (self.message.showTouchThumb) {
    //        self.thumbsUpBtn.hidden = NO;
    //        self.thumbsDownBtn.hidden = NO;
    //    }

    switch (self.message.status) {
        case JXMessageStatusDownloading: {
            if (self.message.direction == JXMessageDirectionReceive) {
//                [self.activity setHidden:NO];
//                [self.activity startAnimating];
            }
        } break;
        case JXMessageStatusDownload: {
            if (self.message.type == JXMessageTypeImage || self.message.type == JXMessageTypeVideo) {
//                UIImage *image = [UIImage imageWithContentsOfFile:self.message.thumbUrlToDisplay];
//                if (image) self.bubbleView.imageView.image = image;
                [self setImageView];
            }

        } break;
        case JXMessageStatusSending: {
            self.statusButton.hidden = YES;
            //打开，测试效果 20250429 松辉
            [self.activity setHidden:NO];
            [self.activity startAnimating];
        } break;
        case JXMessageStatusRead:
            self.statusButton.hidden = YES;
            self.hasRead.text = JXUIString(@"read");
            self.hasRead.hidden = NO;
            break;
        case JXMessageStatusDelivered:
            self.statusButton.hidden = YES;
            self.hasRead.text = JXUIString(@"delivered");
            self.hasRead.hidden = NO;
            break;
        case JXMessageStatusSend: {
            self.hasRead.text = JXUIString(@"sent");
            self.statusButton.hidden = YES;
            
            [self.activity stopAnimating];
            [self.activity setHidden:YES];
            
//            self.hasRead.hidden = NO;
        } break;
        case JXMessageStatusFailure:
        case JXMessageStatusReject: {
            
            [self.activity stopAnimating];
            [self.activity setHidden:YES];
            
            self.statusButton.hidden = NO;
        } break;
        default:
            break;
    }
}

- (void)setImageView {
    NSData *imgData = [NSData dataWithContentsOfFile:self.message.localURL];
    if (!imgData) {
        imgData = [NSData dataWithContentsOfFile:self.message.thumbUrlToDisplay];
    }
    self.bubbleView.imageView.image = [UIImage animatedImageWithAnimatedGIFData:imgData];
    
}

- (void)setMessage:(JXMessage *)message {
    [super setMessage:message];
    self.avatarView.image = message.avatarImage;
    self.nameLabel.text = message.nickname;
    [self updateMessageStatus];
}

- (void)setMessageNameFont:(UIFont *)messageNameFont {
    _messageNameFont = messageNameFont;
    if (self.nameLabel) {
        self.nameLabel.font = _messageNameFont;
    }
}

- (void)setMessageNameColor:(UIColor *)messageNameColor {
    _messageNameColor = messageNameColor;
    if (self.nameLabel) {
        self.nameLabel.textColor = _messageNameColor;
    }
}

- (void)setMessageNameHeight:(CGFloat)messageNameHeight {
    _messageNameHeight = messageNameHeight;
    if (self.nameLabel) {
        [self _updateNameHeightConstraint];
    }
}

- (void)setAvatarSize:(CGFloat)avatarSize {
    _avatarSize = avatarSize;
    if (self.avatarView) {
        [self _updateAvatarViewWidthConstraint];
    }
}

- (void)setAvatarCornerRadius:(CGFloat)avatarCornerRadius {
    _avatarCornerRadius = avatarCornerRadius;
    if (self.avatarView) {
        self.avatarView.layer.cornerRadius = avatarCornerRadius;
    }
}

- (void)setMessageNameIsHidden:(BOOL)messageNameIsHidden {
    _messageNameIsHidden = messageNameIsHidden;
    if (self.nameLabel) {
        self.nameLabel.hidden = messageNameIsHidden;
    }
}

#pragma mark - public

+ (CGFloat)cellHeightForMessage:(JXMessage *)message {
    if (message.type == JXMessageTypeTips) return 30;
    JXCommonMessageCell *cell = [self appearance];

    CGFloat minHeight = cell.avatarSize + JXMessageCellPadding * 2;
    CGFloat height = cell.messageNameHeight;
    if ([UIDevice currentDevice].systemVersion.floatValue == 7.0) {
        height = 15;
    }
    height += -JXMessageCellPadding + [JXMessageCell cellHeightForMessage:message];
    if (message.type == JXMessageTypeLogistics) {
        JXALogMsg(@"存起来的高=%lf",height);
    }
   
    height = height > minHeight ? height : minHeight;

    return height;
}

@end
