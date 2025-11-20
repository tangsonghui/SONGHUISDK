//
//  JXBubbleView+LeaveMessage.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/21.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+LeaveMessage.h"
#import <CoreText/CoreText.h>

@implementation JXBubbleView (LeaveMessage)
#pragma mark - private

- (void)_setupLeaveMessageBubbleMarginConstraintsWithIsSender:(BOOL)isSender {
    
    NSLayoutConstraint *marginTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeTop
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeTop
                                multiplier:1.0
                                  constant:12];
//    NSLayoutConstraint *marginBottomConstraint =
//    [NSLayoutConstraint constraintWithItem:self.textLabel
//                                 attribute:NSLayoutAttributeBottom
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.backgroundImageView
//                                 attribute:NSLayoutAttributeBottom
//                                multiplier:1.0
//                                  constant:-8 - 30];
    CGFloat rightWidth ;
    CGFloat leftWidth ;
    
    if (isSender) {
         rightWidth = -12;
        leftWidth = 12;
    } else {
        rightWidth = -12;
        leftWidth = 12;
    }
    NSLayoutConstraint *marginLeftConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeRight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeRight
                                multiplier:1.0
                                  constant:rightWidth];
    NSLayoutConstraint *marginRightConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeLeft
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeLeft
                                multiplier:1.0
                                  constant:leftWidth];
    
    
    //需要点赞点踩
    NSLayoutConstraint *lineLabelTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.lineLabel
                                 attribute:NSLayoutAttributeTop
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.textLabel
                                 attribute:NSLayoutAttributeBottom
                                multiplier:1.0
                                  constant:12];
    NSLayoutConstraint *lineLabelHeightConstraint =
    [NSLayoutConstraint constraintWithItem:self.lineLabel
                                 attribute:NSLayoutAttributeHeight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:1];
    NSLayoutConstraint *lineLabelLeftConstraint =
    [NSLayoutConstraint constraintWithItem:self.lineLabel
                                 attribute:NSLayoutAttributeLeft
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeLeft
                                multiplier:1.0
                                  constant:12];
    NSLayoutConstraint *lineLabelRightConstraint =
    [NSLayoutConstraint constraintWithItem:self.lineLabel
                                 attribute:NSLayoutAttributeRight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeRight
                                multiplier:1.0
                                  constant:-12];
    
   
    NSLayoutConstraint *leaveMessageBtnTopConstraint = [NSLayoutConstraint constraintWithItem:self.leaveMessageBtn
                                                                                    attribute:NSLayoutAttributeTop
                                                                                    relatedBy:NSLayoutRelationEqual
                                                                                       toItem:self.lineLabel
                                                                                    attribute:NSLayoutAttributeBottom
                                                                                   multiplier:1.0
                                                                                     constant:12];
    NSLayoutConstraint *leaveMessageBtnRightConstraint = [NSLayoutConstraint constraintWithItem:self.leaveMessageBtn
                                                                                      attribute:NSLayoutAttributeRight
                                                                                      relatedBy:NSLayoutRelationEqual
                                                                                         toItem:self.backgroundImageView
                                                                                      attribute:NSLayoutAttributeRight
                                                                                     multiplier:1.0
                                                                                       constant:-12];
    NSLayoutConstraint *leaveMessageBtnLeftConstraint = [NSLayoutConstraint constraintWithItem:self.leaveMessageBtn
                                                                                     attribute:NSLayoutAttributeLeft
                                                                                     relatedBy:NSLayoutRelationEqual
                                                                                        toItem:self.backgroundImageView
                                                                                     attribute:NSLayoutAttributeLeft
                                                                                    multiplier:1.0
                                                                                      constant:12];
    NSLayoutConstraint *leaveMessageBtnHeightConstraint = [NSLayoutConstraint constraintWithItem:self.leaveMessageBtn
                                                                                       attribute:NSLayoutAttributeHeight
                                                                                       relatedBy:NSLayoutRelationEqual
                                                                                          toItem:nil
                                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                                      multiplier:1.0
                                                                                        constant:20];

    [self.marginConstraints removeAllObjects];
    [self.marginConstraints addObject:marginTopConstraint];
//    [self.marginConstraints addObject:marginBottomConstraint];
    [self.marginConstraints addObject:marginLeftConstraint];
    [self.marginConstraints addObject:marginRightConstraint];
    
    [self.marginConstraints addObject:leaveMessageBtnTopConstraint];
    [self.marginConstraints addObject:leaveMessageBtnRightConstraint];
    [self.marginConstraints addObject:leaveMessageBtnLeftConstraint];
    [self.marginConstraints addObject:leaveMessageBtnHeightConstraint];
    
    [self.marginConstraints addObject:lineLabelTopConstraint];
    [self.marginConstraints addObject:lineLabelHeightConstraint];
    [self.marginConstraints addObject:lineLabelLeftConstraint];
    [self.marginConstraints addObject:lineLabelRightConstraint];


    [self addConstraints:self.marginConstraints];
    
    //leaveMessageBtn
    
}

- (void)_setupLeaveMessageBubbleConstraintsWithIsSender:(BOOL)isSender {
    [self _setupLeaveMessageBubbleMarginConstraintsWithIsSender:isSender];
}

#pragma mark - public

- (void)setupLeaveMessageBubbleViewWithIsSender:(BOOL)isSender {
    self.textLabel = [[UITextView alloc] init];
    // 非匹配内容文字颜色
    self.textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    //文本气泡高注释2
    self.textLabel.textContainer.lineFragmentPadding = 0;
    self.textLabel.layoutManager.allowsNonContiguousLayout = YES;
    
    self.textLabel.dataDetectorTypes = UIDataDetectorTypePhoneNumber|UIDataDetectorTypeLink;
    self.textLabel.backgroundColor = [UIColor clearColor];
    self.textLabel.layoutManager.allowsNonContiguousLayout=NO;
    [self.textLabel setSelectable: YES];
    [self.textLabel setEditable:NO];
    [self.textLabel setScrollEnabled:NO];
    self.textLabel.contentMode = UIViewContentModeScaleAspectFit;
    self.textLabel.textContainerInset = UIEdgeInsetsMake(1, 1, 1, 1);
    [self.textLabel setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
    [self.textLabel setTextAlignment:NSTextAlignmentLeft];
    [self.backgroundImageView addSubview:self.textLabel];
    

    self.lineLabel = [[UILabel alloc] init];
    self.lineLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.lineLabel.backgroundColor = JXColorRGB(226, 226, 226);
    self.lineLabel.numberOfLines = 0;
    [self.backgroundImageView addSubview:self.lineLabel];
    
    
    self.leaveMessageBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.leaveMessageBtn.translatesAutoresizingMaskIntoConstraints = NO;
    self.leaveMessageBtn.layer.masksToBounds = YES;
    self.leaveMessageBtn.layer.cornerRadius = 14.0;
    self.leaveMessageBtn.backgroundColor = [UIColor clearColor];
    self.leaveMessageBtn.titleLabel.font = [UIFont systemFontOfSize:15];
    [self.leaveMessageBtn setTitle:@"在线留言" forState:UIControlStateNormal];
//    [self.leaveMessageBtn setImage:JXChatImage(@"message_lsg") forState:UIControlStateNormal];
    [self.leaveMessageBtn setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
    [self.leaveMessageBtn addTarget:self
                      action:@selector(leaveMessage)
            forControlEvents:UIControlEventTouchUpInside];
    [self.backgroundImageView addSubview:self.leaveMessageBtn];
    CGFloat spacing = 12.0; // 设置文字和图片之间的间距
    self.leaveMessageBtn.imageEdgeInsets = UIEdgeInsetsMake(0, -spacing / 2, 0, spacing / 2);
//    self.leaveMessageBtn.titleEdgeInsets = UIEdgeInsetsMake(0, spacing / 2, 0, -spacing / 2);
    
    UIImage *originalImage = JXChatImage(@"message_lsg");
    UIImage *resizedImage = [self resizeImage:originalImage targetSize:CGSizeMake(18, 18)];
    [self.leaveMessageBtn setImage:resizedImage forState:UIControlStateNormal];

    [self _setupLeaveMessageBubbleConstraintsWithIsSender:isSender];
}

- (UIImage *)resizeImage:(UIImage *)image targetSize:(CGSize)targetSize {
    CGSize size = image.size;
    CGFloat widthRatio = targetSize.width / size.width;
    CGFloat heightRatio = targetSize.height / size.height;
    CGSize newSize;
    if (widthRatio > heightRatio) {
        newSize = CGSizeMake(size.width * heightRatio, size.height * heightRatio);
    } else {
        newSize = CGSizeMake(size.width * widthRatio, size.height * widthRatio);
    }
    UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0);
    [image drawInRect:CGRectMake(0, 0, newSize.width, newSize.height)];
    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return newImage;
}

- (void)updateLeaveMessageMargin:(UIEdgeInsets)margin WithIsSender:(BOOL)isSender {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupLeaveMessageBubbleMarginConstraintsWithIsSender:isSender];
}

+ (UIFont *)textLabelFont {
    return [UIFont systemFontOfSize:15];
}

+ (CGFloat)lineSpacing {
    return 0;
}

+ (NSLineBreakMode)textLabelLineBreakModel {
    return NSLineBreakByCharWrapping;
}

- (void)leaveMessage {
    if ([self.delegate respondsToSelector:@selector(LeaveMessageBtnSelcted)]) {
        [self.delegate LeaveMessageBtnSelcted];
    }
}
@end
