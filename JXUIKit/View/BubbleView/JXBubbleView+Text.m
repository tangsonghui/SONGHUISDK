//
//  JXBubbleView+Text.m
//

#import "JXBubbleView+Text.h"
#import <CoreText/CoreText.h>
//#import "UITextView+HDUtil.h"


@implementation JXBubbleView (Text)

#pragma mark - private

- (void)_setupTextBubbleMarginConstraintsWithIsSender:(BOOL)isSender {
//    NSLayoutConstraint *marginTopConstraint =
//    [NSLayoutConstraint constraintWithItem:self.textLabel
//                                 attribute:NSLayoutAttributeTop
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.backgroundImageView
//                                 attribute:NSLayoutAttributeTop
//                                multiplier:1.0
//                                  constant:self.margin.top];
//    NSLayoutConstraint *marginBottomConstraint =
//    [NSLayoutConstraint constraintWithItem:self.textLabel
//                                 attribute:NSLayoutAttributeBottom
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.backgroundImageView
//                                 attribute:NSLayoutAttributeBottom
//                                multiplier:1.0
//                                  constant:-self.margin.bottom];
//    NSLayoutConstraint *marginLeftConstraint =
//    [NSLayoutConstraint constraintWithItem:self.textLabel
//                                 attribute:NSLayoutAttributeRight
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.backgroundImageView
//                                 attribute:NSLayoutAttributeRight
//                                multiplier:1.0
//                                  constant:-self.margin.right];
//    NSLayoutConstraint *marginRightConstraint =
//    [NSLayoutConstraint constraintWithItem:self.textLabel
//                                 attribute:NSLayoutAttributeLeft
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.backgroundImageView
//                                 attribute:NSLayoutAttributeLeft
//                                multiplier:1.0
//                                  constant:self.margin.left];
    
    NSLayoutConstraint *marginTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeTop
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeTop
                                multiplier:1.0
                                  constant:10 +2+1 ];
    NSLayoutConstraint *marginBottomConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeBottom
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeBottom
                                multiplier:1.0
                                  constant:10+2];
    CGFloat rightWidth ;
    CGFloat leftWidth ;
    
    if (isSender) {
         rightWidth = -12;
        leftWidth = 12;
    } else {
        rightWidth = -12;
        leftWidth = 12;
    }
//    if (isSender) {
//         rightWidth = -15;
//        leftWidth = 10;
//    } else {
//        rightWidth = -10;
//        leftWidth = 15;
//    }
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
    

    

   
    JXALogMsg(@"self.margin.right = %f %f",self.margin.right,self.margin.left);



    [self.marginConstraints removeAllObjects];
    [self.marginConstraints addObject:marginTopConstraint];
    [self.marginConstraints addObject:marginBottomConstraint];
    [self.marginConstraints addObject:marginLeftConstraint];
    [self.marginConstraints addObject:marginRightConstraint];

    [self addConstraints:self.marginConstraints];
}

- (void)_setupTextBubbleConstraintsWithIsSender:(BOOL)isSender {
    [self _setupTextBubbleMarginConstraintsWithIsSender:isSender];
}

#pragma mark - public

- (void)setupTextBubbleViewWithIsSender:(BOOL)isSender {
//    self.textLabel = [[UITextView alloc] init];
    self.textLabel = [[CustomTextView alloc] init]; //张超 0416添加代码，修改长按气泡，出现系统框的bug
    
    // 非匹配内容文字颜色
//    self.textLabel.GZLabelNormalColor = JXColorWithRGB(50, 50, 50);
//    
//
//    
//    [self.textLabel setHightLightLabelColor:[UIColor colorWithRed:1.0/255 green:16.0/255 blue:213.0/255 alpha:1] forGZLabelStyle:GZLabelStyleLink];
//
//
//     [self.textLabel setHightLightLabelColor:[UIColor colorWithRed:9.0/255 green:160.0/255 blue:213.0/255 alpha:1] forGZLabelStyle:GZLabelStylePhoneNumber];
    

    self.textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    //文本气泡高注释2
    self.textLabel.textContainer.lineFragmentPadding = 0;
//    self.textLabel.layoutManager.allowsNonContiguousLayout = NO;
    self.textLabel.layoutManager.allowsNonContiguousLayout = YES;
    
//    self.textLabel.dataDetectorTypes = UIDataDetectorTypeAll;
    self.textLabel.dataDetectorTypes = UIDataDetectorTypePhoneNumber|UIDataDetectorTypeLink;
    self.textLabel.backgroundColor = [UIColor clearColor];
//    self.textLabel.backgroundColor = [UIColor yellowColor];
    self.textLabel.layoutManager.allowsNonContiguousLayout=NO;
    [self.textLabel setSelectable: YES];
    [self.textLabel setEditable:NO];
    [self.textLabel setScrollEnabled:NO];
    self.textLabel.contentMode = UIViewContentModeScaleAspectFit;
    self.textLabel.textContainerInset = UIEdgeInsetsMake(0, 0, 0, 0);
    [self.textLabel setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
//    self.textLabel.textContainer.lineFragmentPadding = 0;  确保没有额外的内边距影响对齐
//    self.textLabel.textContainerInset = UIEdgeInsetsZero; // 确保没有额外的内边距
    self.textLabel.adjustsFontForContentSizeCategory = NO;//禁止字体缩放
    
    
    [self.textLabel setTextAlignment:NSTextAlignmentLeft];
    [self.backgroundImageView addSubview:self.textLabel];
    if (isSender) {
        self.textLabel.tintColor = [UIColor hexColor:@"#acc0f6"];
    } else {
        self.textLabel.tintColor = [UIColor hexColor:@"#1C58F6"];
    }
   
    
    
//    self.textLabel.backgroundColor = [UIColor redColor];
    [self _setupTextBubbleConstraintsWithIsSender:isSender];
}

- (void)updateTextMargin:(UIEdgeInsets)margin WithIsSender:(BOOL)isSender {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupTextBubbleMarginConstraintsWithIsSender:isSender];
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

@end
