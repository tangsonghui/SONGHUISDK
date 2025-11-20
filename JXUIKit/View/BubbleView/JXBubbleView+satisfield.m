//
//  JXBubbleView+satisfield.m
//  JXUIKit
//
//  Created by tangsonghui on 2018/12/26.
//  Copyright © 2018年 DY. All rights reserved.
//

#import "JXBubbleView+satisfield.h"
#import <CoreText/CoreText.h>

@implementation JXBubbleView (satisfield)

#pragma mark - private

- (void)_setupSatisfieldTextBubbleMarginConstraints {
    NSLayoutConstraint *marginTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeTop
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeTop
                                multiplier:1.0
                                  constant:12];
    NSLayoutConstraint *marginBottomConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeBottom
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeBottom
                                multiplier:1.0
                                  constant:-self.margin.bottom - 50];
    //    NSLayoutConstraint *marginLeftConstraint =
    //    [NSLayoutConstraint constraintWithItem:self.textLabel
    //                                 attribute:NSLayoutAttributeWidth
    //                                 relatedBy:NSLayoutRelationEqual
    //                                    toItem:nil
    //                                 attribute:NSLayoutAttributeNotAnAttribute
    //                                multiplier:1.0
    //                                  constant:180];
    NSLayoutConstraint *marginLeftConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeRight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeRight
                                multiplier:1.0
                                  constant:-12];
    NSLayoutConstraint *marginRightConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeLeft
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeLeft
                                multiplier:1.0
                                  constant:12];

//    NSLayoutConstraint *lineLabelTopConstraint =
//    [NSLayoutConstraint constraintWithItem:self.lineLabel
//                                 attribute:NSLayoutAttributeTop
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.textLabel
//                                 attribute:NSLayoutAttributeBottom
//                                multiplier:1.0
//                                  constant:5];
//    NSLayoutConstraint *lineLabelHeightConstraint =
//    [NSLayoutConstraint constraintWithItem:self.lineLabel
//                                 attribute:NSLayoutAttributeHeight
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:nil
//                                 attribute:NSLayoutAttributeNotAnAttribute
//                                multiplier:1.0
//                                  constant:1];
//    NSLayoutConstraint *lineLabelLeftConstraint =
//    [NSLayoutConstraint constraintWithItem:self.lineLabel
//                                 attribute:NSLayoutAttributeLeft
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.textLabel
//                                 attribute:NSLayoutAttributeLeft
//                                multiplier:1.0
//                                  constant:0];
//    NSLayoutConstraint *lineLabelRightConstraint =
//    [NSLayoutConstraint constraintWithItem:self.lineLabel
//                                 attribute:NSLayoutAttributeRight
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.textLabel
//                                 attribute:NSLayoutAttributeRight
//                                multiplier:1.0
//                                  constant:5];
    
//    NSLayoutConstraint *satisfiedLineLabelTopConstraint =
//    [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
//                                 attribute:NSLayoutAttributeTop
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.lineLabel
//                                 attribute:NSLayoutAttributeBottom
//                                multiplier:1.0
//                                  constant:0];
//    NSLayoutConstraint *satisfiedLineLabelHeightConstraint =
//    [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
//                                 attribute:NSLayoutAttributeBottom
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.backgroundImageView
//                                 attribute:NSLayoutAttributeBottom
//                                multiplier:1.0
//                                  constant:0];
//    NSLayoutConstraint *satisfiedLineLabelWidthConstraint =
//    [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
//                                 attribute:NSLayoutAttributeWidth
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:nil
//                                 attribute:NSLayoutAttributeNotAnAttribute
//                                multiplier:1.0
//                                  constant:1];
//    NSLayoutConstraint *satisfiedLineLabelCenterConstraint =
//    [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
//                                 attribute:NSLayoutAttributeCenterX
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.textLabel
//                                 attribute:NSLayoutAttributeCenterX
//                                multiplier:1.0
//                                  constant:0];


    NSLayoutConstraint *unsatifiledTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
                                 attribute:NSLayoutAttributeBottom
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeBottom
                                multiplier:1.0
                                  constant:-12];
    NSLayoutConstraint *unsatifiledLeftConstraint =
    [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
                                 attribute:NSLayoutAttributeRight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeRight
                                multiplier:1.0
                                  constant:-12];
    NSLayoutConstraint *unsatifiledWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:40];
    NSLayoutConstraint *unsatifiledHeightConstraint =
    [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
                                 attribute:NSLayoutAttributeHeight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:40];

    NSLayoutConstraint *satifiledTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.satisfiedBtn
                                 attribute:NSLayoutAttributeBottom
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeBottom
                                multiplier:1.0
                                  constant:-12];
    NSLayoutConstraint *satifiledLeftConstraint =
    [NSLayoutConstraint constraintWithItem:self.satisfiedBtn
                                 attribute:NSLayoutAttributeRight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.unSatisfiedBtn
                                 attribute:NSLayoutAttributeLeft
                                multiplier:1.0
                                  constant:-12];
    NSLayoutConstraint *satifiledWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.satisfiedBtn
                                 attribute:NSLayoutAttributeWidth
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:40];
    NSLayoutConstraint *satifiledHeightConstraint =
    [NSLayoutConstraint constraintWithItem:self.satisfiedBtn
                                 attribute:NSLayoutAttributeHeight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:40];
    
    NSLayoutConstraint *lineLabelTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.lineLabel
                                 attribute:NSLayoutAttributeBottom
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.satisfiedBtn
                                 attribute:NSLayoutAttributeTop
                                multiplier:1.0
                                  constant:-12];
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



    NSLayoutConstraint *thankSatisfiedTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.thankSatisfiedLabel
                                 attribute:NSLayoutAttributeTop
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.textLabel
                                 attribute:NSLayoutAttributeBottom
                                multiplier:1.0
                                  constant:12];
    NSLayoutConstraint *thankSatisfiedLeftConstraint =
    [NSLayoutConstraint constraintWithItem:self.thankSatisfiedLabel
                                 attribute:NSLayoutAttributeLeft
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeLeft
                                multiplier:1.0
                                  constant:12];
    NSLayoutConstraint *thankSatisfiedWidthConstraint =
    [NSLayoutConstraint constraintWithItem:self.thankSatisfiedLabel
                                 attribute:NSLayoutAttributeRight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeRight
                                multiplier:1.0
                                  constant:-12];
    NSLayoutConstraint *thankSatisfiedHeightConstraint =
    [NSLayoutConstraint constraintWithItem:self.thankSatisfiedLabel
                                 attribute:NSLayoutAttributeHeight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:nil
                                 attribute:NSLayoutAttributeNotAnAttribute
                                multiplier:1.0
                                  constant:40];



    [self.marginConstraints removeAllObjects];
    [self.marginConstraints addObject:marginTopConstraint];
    [self.marginConstraints addObject:marginBottomConstraint];
    [self.marginConstraints addObject:marginLeftConstraint];
    [self.marginConstraints addObject:marginRightConstraint];

    [self.marginConstraints addObject:lineLabelTopConstraint];
    [self.marginConstraints addObject:lineLabelLeftConstraint];
    [self.marginConstraints addObject:lineLabelRightConstraint];
    [self.marginConstraints addObject:lineLabelHeightConstraint];
    
//    [self.marginConstraints addObject:satisfiedLineLabelTopConstraint];
//    [self.marginConstraints addObject:satisfiedLineLabelHeightConstraint];
//    [self.marginConstraints addObject:satisfiedLineLabelWidthConstraint];
//    [self.marginConstraints addObject:satisfiedLineLabelCenterConstraint];

    [self.marginConstraints addObject:satifiledTopConstraint];
    [self.marginConstraints addObject:satifiledLeftConstraint];
    [self.marginConstraints addObject:satifiledWidthConstraint];
    [self.marginConstraints addObject:satifiledHeightConstraint];

    [self.marginConstraints addObject:unsatifiledTopConstraint];
    [self.marginConstraints addObject:unsatifiledLeftConstraint];
    [self.marginConstraints addObject:unsatifiledWidthConstraint];
    [self.marginConstraints addObject:unsatifiledHeightConstraint];

    [self.marginConstraints addObject:thankSatisfiedTopConstraint];
    [self.marginConstraints addObject:thankSatisfiedLeftConstraint];
    [self.marginConstraints addObject:thankSatisfiedWidthConstraint];
    [self.marginConstraints addObject:thankSatisfiedHeightConstraint];

    [self addConstraints:self.marginConstraints];
}


- (void)_setupSatisfieldTextBubbleConstraints {
    [self _setupSatisfieldTextBubbleMarginConstraints];
}

#pragma mark - public

- (void)setupSatisfieldTextBubbleView {
    self.textLabel = [[CustomTextView alloc] init];
    self.textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.textLabel.backgroundColor = [UIColor clearColor];
    //文本气泡高注释3
    self.textLabel.textContainer.lineFragmentPadding = 0;
    
    self.textLabel.layoutManager.allowsNonContiguousLayout = NO;
//    self.textLabel.dataDetectorTypes = UIDataDetectorTypeAll;
    self.textLabel.dataDetectorTypes = UIDataDetectorTypePhoneNumber|UIDataDetectorTypeLink;
    [self.textLabel setSelectable: YES];
    [self.textLabel setEditable:NO];
    [self.textLabel setScrollEnabled:NO];
    self.textLabel.contentMode = UIViewContentModeScaleAspectFit;
//    self.textLabel.tintColor = [UIColor hexColor:@"#202020"];
    [self.textLabel setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
    self.textLabel.textContainerInset = UIEdgeInsetsZero;
    self.textLabel.tintColor = [UIColor hexColor:@"#1C58F6"];
//    self.textLabel.backgroundColor = [UIColor redColor];
    
    [self.textLabel setTextAlignment:NSTextAlignmentLeft];
    [self.backgroundImageView addSubview:self.textLabel];
    
    self.textLabel.adjustsFontForContentSizeCategory = NO;//禁止字体缩放

    self.lineLabel = [[UILabel alloc] init];
    self.lineLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.lineLabel.backgroundColor = JXColorRGB(226, 226, 226);
    self.lineLabel.numberOfLines = 0;
    [self.backgroundImageView addSubview:self.lineLabel];
    
//    self.satisfiedLineLabel = [[UILabel alloc] init];
//    self.satisfiedLineLabel.translatesAutoresizingMaskIntoConstraints = NO;
//    self.satisfiedLineLabel.backgroundColor = JXColorRGB(226, 226, 226);
//    self.satisfiedLineLabel.numberOfLines = 0;
//    [self.backgroundImageView addSubview:self.satisfiedLineLabel];
//    self.satisfiedLineLabel.hidden = YES;

    self.satisfiedBtn = [[UIButton alloc] initWithFrame:CGRectZero];
    self.satisfiedBtn.translatesAutoresizingMaskIntoConstraints = NO;
    self.satisfiedBtn.userInteractionEnabled = YES;
    [self.satisfiedBtn setBackgroundImage:JXChatImage(@"like02") forState:UIControlStateNormal];
    [self.satisfiedBtn setBackgroundImage:JXChatImage(@"like01") forState:UIControlStateSelected];
    self.satisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
//    [self.satisfiedBtn setTitle:@"有用" forState:UIControlStateNormal];
//    [self.satisfiedBtn setTitleColor:JXColorRGB(132, 138, 146) forState:UIControlStateNormal];
//    [self.satisfiedBtn setTitleColor:JXColorRGB(41, 71, 120) forState:UIControlStateSelected];
    self.satisfiedBtn.backgroundColor = [UIColor clearColor];

    self.satisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    [self.satisfiedBtn addTarget:self action:@selector(clickSatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

    [self.satisfiedBtn.layer setCornerRadius:4];
    self.satisfiedBtn.layer.masksToBounds = YES;
//    [self.satisfiedBtn.layer setBorderColor:JXColorRGB(255, 101, 112).CGColor];
//    [self.satisfiedBtn.layer setBorderWidth:1.0];
    [self.backgroundImageView addSubview:self.satisfiedBtn];

    self.unSatisfiedBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.unSatisfiedBtn = [[UIButton alloc] initWithFrame:CGRectZero];
    self.unSatisfiedBtn.translatesAutoresizingMaskIntoConstraints = NO;
    self.unSatisfiedBtn.userInteractionEnabled = YES;
    [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon02") forState:UIControlStateNormal];
    [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon01") forState:UIControlStateSelected];
//    [self.unSatisfiedBtn setTitle:@"没用" forState:UIControlStateNormal];
//    [self.unSatisfiedBtn setTitleColor:JXColorRGB(132, 138, 146) forState:UIControlStateNormal];
//    [self.unSatisfiedBtn setTitleColor:JXColorRGB(41, 71, 120) forState:UIControlStateSelected];
    self.unSatisfiedBtn.backgroundColor = [UIColor clearColor];
    self.unSatisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
    self.unSatisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    [self.unSatisfiedBtn addTarget:self action:@selector(clickUnsatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

    [self.unSatisfiedBtn.layer setCornerRadius:4];
    self.unSatisfiedBtn.layer.masksToBounds = YES;
//    [self.unSatisfiedBtn.layer setBorderColor:JXColorRGB(180, 180, 180).CGColor];
//    [self.unSatisfiedBtn.layer setBorderWidth:1.0];
    [self.backgroundImageView addSubview:self.unSatisfiedBtn];

    self.thankSatisfiedLabel = [[UILabel alloc] init];
    self.thankSatisfiedLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.thankSatisfiedLabel.backgroundColor = [UIColor clearColor];;
    self.thankSatisfiedLabel.numberOfLines = 0;
    self.thankSatisfiedLabel.font = [UIFont systemFontOfSize:15];
    self.thankSatisfiedLabel.textColor = JXColorRGB(180, 180, 180);
    //    self.thankSatisfiedLabel.backgroundColor = [UIColor blueColor];
    [self.backgroundImageView addSubview:self.thankSatisfiedLabel];

    [self _setupSatisfieldTextBubbleConstraints];

}

- (void)updateSatisfieldTextMargin:(UIEdgeInsets)margin {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupSatisfieldTextBubbleConstraints];
}

+ (UIFont *)textLabelFont {
    return [UIFont systemFontOfSize:16];
}

+ (CGFloat)lineSpacing {
    return 0;
}

+ (NSLineBreakMode)textLabelLineBreakModel {
    return NSLineBreakByCharWrapping;
}

- (void)clickSatisfiedBtn {
    self.satisfiedBtn.selected = !self.satisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.satifieldBtnTapBlock) {
        self.satifieldBtnTapBlock();
    }
}

- (void)clickUnsatisfiedBtn {
    self.unSatisfiedBtn.selected = !self.unSatisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.unsatifieldBtnTapBlock) {
        self.unsatifieldBtnTapBlock();
    }
}

@end


