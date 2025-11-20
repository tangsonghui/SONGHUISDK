//
//  JXBubbleView+ImageText.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+ImageText.h"
#import "JYTextView.h"

@implementation JXBubbleView (ImageText)
- (void)setupImageTextBubbleView {
    self.backgroundImageView.backgroundColor = [UIColor whiteColor];
    self.backgroundImageView.layer.cornerRadius = 8;
    self.backgroundImageView.layer.masksToBounds = YES;
    
    self.goodImageView = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 50, 50)];
//    self.goodImageView.contentMode =  UIViewContentModeCenter;
    self.goodImageView.clipsToBounds = YES;
    self.goodImageView.layer.cornerRadius = 10;
    self.goodImageView.layer.masksToBounds = YES;
    
    self.goodImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.goodImageView.userInteractionEnabled = YES;
    UITapGestureRecognizer *tapRecognizer =
    [[UITapGestureRecognizer alloc] initWithTarget:self
                                            action:@selector(imageViewTapAction:)];
    [self.goodImageView addGestureRecognizer:tapRecognizer];
    [self.backgroundImageView addSubview:self.goodImageView];
    
    self.imageTextLineLabel = [[UILabel alloc] init];
    self.imageTextLineLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.imageTextLineLabel.font = [UIFont systemFontOfSize:15];
    self.imageTextLineLabel.lineBreakMode = NSLineBreakByCharWrapping;
    self.imageTextLineLabel.numberOfLines = 1;
    self.imageTextLineLabel.backgroundColor = JXColorRGB(226, 226, 226);
    self.imageTextLineLabel.userInteractionEnabled = NO;
    [self.backgroundImageView addSubview:self.imageTextLineLabel];
    
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.font = [UIFont systemFontOfSize:15];
    self.titleLabel.lineBreakMode = NSLineBreakByCharWrapping;
    self.titleLabel.numberOfLines = 0;
    self.titleLabel.textColor = [UIColor hexColor:@"#202020"];
    self.titleLabel.userInteractionEnabled = YES;
    [self.backgroundImageView addSubview:self.titleLabel];
    UITapGestureRecognizer *titleLabeltapRecognizer =
    [[UITapGestureRecognizer alloc] initWithTarget:self
                                            action:@selector(imageTextMessageTapAction:)];
    [self.titleLabel addGestureRecognizer:titleLabeltapRecognizer];
    
    
    
    self.contentLabel = [[UILabel alloc] init];
    self.contentLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.contentLabel.font = [UIFont systemFontOfSize:15];
    self.contentLabel.lineBreakMode = NSLineBreakByCharWrapping;
    self.contentLabel.numberOfLines = 0;
    self.contentLabel.textColor = [UIColor hexColor:@"#202020"];
    self.contentLabel.userInteractionEnabled = YES;
    [self.backgroundImageView addSubview:self.contentLabel];
    
    self.contentLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    
    UITapGestureRecognizer *priceLabeltapRecognizer =
    [[UITapGestureRecognizer alloc] initWithTarget:self
                                            action:@selector(imageTextMessageTapAction:)];
    [self.contentLabel addGestureRecognizer:priceLabeltapRecognizer];
    
    self.timeLabel = [[UILabel alloc] init];
    self.timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.timeLabel.font = [UIFont systemFontOfSize:15.f];
    self.timeLabel.lineBreakMode = NSLineBreakByCharWrapping;
    self.timeLabel.numberOfLines = 0;
    self.timeLabel.textColor = [UIColor hexColor:@"#202020"];
    self.timeLabel.userInteractionEnabled = YES;
    [self.backgroundImageView addSubview:self.timeLabel];
    
    
    self.openBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.openBtn.translatesAutoresizingMaskIntoConstraints = NO;
    self.openBtn.backgroundColor = [UIColor clearColor];
    self.openBtn.titleLabel.font = [UIFont systemFontOfSize:15];
    [self.openBtn setTitle:@"展开" forState:UIControlStateNormal];
    [self.openBtn setTitle:@"收起" forState:UIControlStateSelected];
    [self.openBtn setTitleColor:JXColorRGB(50, 122, 239) forState:UIControlStateNormal];
    [self.openBtn addTarget:self
                     action:@selector(openOrClose)
           forControlEvents:UIControlEventTouchUpInside];
    [self.backgroundImageView addSubview:self.openBtn];
    
    if (self.isRobotEvaluate) {
        //需要点赞点踩
        self.lineLabel = [[UILabel alloc] init];
        self.lineLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.lineLabel.backgroundColor = JXColorRGB(226, 226, 226);
        self.lineLabel.numberOfLines = 0;
        [self.backgroundImageView addSubview:self.lineLabel];
        
        self.satisfiedLineLabel = [[UILabel alloc] init];
        self.satisfiedLineLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.satisfiedLineLabel.backgroundColor = JXColorRGB(226, 226, 226);
        self.satisfiedLineLabel.numberOfLines = 0;
        self.satisfiedLineLabel.hidden = YES;
        [self.backgroundImageView addSubview:self.satisfiedLineLabel];

        self.satisfiedBtn = [[UIButton alloc] initWithFrame:CGRectZero];
        self.satisfiedBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.satisfiedBtn.userInteractionEnabled = YES;
        [self.satisfiedBtn setBackgroundImage:JXChatImage(@"like02") forState:UIControlStateNormal];
        [self.satisfiedBtn setBackgroundImage:JXChatImage(@"like01") forState:UIControlStateSelected];
        
//        [self.satisfiedBtn setBackgroundImage:JXChatImage(@"Stepon02") forState:UIControlStateNormal];
//        [self.satisfiedBtn setBackgroundImage:JXChatImage(@"Stepon01") forState:UIControlStateSelected];
        
//        [self.satisfiedBtn setTitle:@"有用" forState:UIControlStateNormal];
//        [self.satisfiedBtn setTitleColor:JXColorRGB(132, 138, 146) forState:UIControlStateNormal];
//        [self.satisfiedBtn setTitleColor:JXColorRGB(41, 71, 120) forState:UIControlStateSelected];

        self.satisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [self.satisfiedBtn addTarget:self action:@selector(clickImageTextSatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

        [self.satisfiedBtn.layer setCornerRadius:4];
        self.satisfiedBtn.layer.masksToBounds = YES;
        [self.backgroundImageView addSubview:self.satisfiedBtn];

        self.unSatisfiedBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.unSatisfiedBtn = [[UIButton alloc] initWithFrame:CGRectZero];
        self.unSatisfiedBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.unSatisfiedBtn.userInteractionEnabled = YES;
        [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon02") forState:UIControlStateNormal];
        [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon01") forState:UIControlStateSelected];
        
//        [self.unSatisfiedBtn setImage:JXChatImage(@"like02") forState:UIControlStateNormal];
//        [self.unSatisfiedBtn setImage:JXChatImage(@"like01") forState:UIControlStateSelected];
//        [self.unSatisfiedBtn setTitle:@"没用" forState:UIControlStateNormal];
        [self.unSatisfiedBtn setTitleColor:JXColorRGB(132, 138, 146) forState:UIControlStateNormal];
        [self.unSatisfiedBtn setTitleColor:JXColorRGB(41, 71, 120) forState:UIControlStateSelected];

        self.unSatisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [self.unSatisfiedBtn addTarget:self action:@selector(clickImageTextUnsatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

        [self.unSatisfiedBtn.layer setCornerRadius:4];
        self.unSatisfiedBtn.layer.masksToBounds = YES;
        [self.backgroundImageView addSubview:self.unSatisfiedBtn];
        
        self.satisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
       self.unSatisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
        
        

       
    }
    
    [self _setupImageTextBubbleConstraints];
}

- (void)_setupImageTextBubbleConstraints {
    [self _setupImageTextBubbleMarginConstraints];
}

- (void)_setupImageTextBubbleMarginConstraints {
    [self.marginConstraints removeAllObjects];
    
    // goodImageView
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.goodImageView
//                                                                   attribute:NSLayoutAttributeTop
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:self.backgroundImageView
//                                                                   attribute:NSLayoutAttributeTop
//                                                                  multiplier:1.0
//                                                                    constant:(120-60)/2]];
    
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.goodImageView
//                                                                   attribute:NSLayoutAttributeBottom
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:self.backgroundImageView
//                                                                   attribute:NSLayoutAttributeBottom
//                                                                  multiplier:1.0
//                                                                    constant:-self.margin.top]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.goodImageView
                                            attribute:NSLayoutAttributeLeft
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.backgroundImageView
                                            attribute:NSLayoutAttributeLeft
                                           multiplier:1.0
                                             constant:12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.goodImageView
                                                                   attribute:NSLayoutAttributeWidth
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeNotAnAttribute
                                                                  multiplier:1.0
                                                                    constant:60]];
    
    
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.goodImageView
                                                                   attribute:NSLayoutAttributeHeight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeNotAnAttribute
                                                                  multiplier:1.0
                                                                    constant:60]];
    
    CGFloat goodimageheight = 0;
    if (self.isRobotEvaluate) {
        goodimageheight = -32;
    }
    
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.goodImageView
                                                                   attribute:NSLayoutAttributeCenterY
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeCenterY
                                                                  multiplier:1.0
                                                                    constant:goodimageheight]];
    
   
    
    // imageTextLineLabel
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:12]];
    
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.openBtn
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:0]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
                                            attribute:NSLayoutAttributeLeft
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.goodImageView
                                            attribute:NSLayoutAttributeRight
                                           multiplier:1.0
                                             constant:10]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
                                                                   attribute:NSLayoutAttributeWidth
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeWidth
                                                                  multiplier:1.0
                                                                    constant:1]];
    

    
    // titleLabel
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                            attribute:NSLayoutAttributeTop
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.backgroundImageView
                                            attribute:NSLayoutAttributeTop
                                           multiplier:1.0
                                             constant:12]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                            attribute:NSLayoutAttributeLeft
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.imageTextLineLabel
                                            attribute:NSLayoutAttributeRight
                                           multiplier:1.0
                                             constant:12]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.titleLabel
                                            attribute:NSLayoutAttributeRight
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.backgroundImageView
                                            attribute:NSLayoutAttributeRight
                                           multiplier:1.0
                                             constant:-10]];
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.titleLabel
//                                                                   attribute:NSLayoutAttributeHeight
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:nil
//                                                                   attribute:NSLayoutAttributeHeight
//                                                                  multiplier:1.0
//                                                                    constant:20]];
    
    
    // contentLabel
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.contentLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.titleLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:15]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.contentLabel
                                            attribute:NSLayoutAttributeLeft
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.titleLabel
                                            attribute:NSLayoutAttributeLeft
                                           multiplier:1.0
                                             constant:0]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.contentLabel
                                            attribute:NSLayoutAttributeRight
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.backgroundImageView
                                            attribute:NSLayoutAttributeRight
                                           multiplier:1.0
                                             constant:-12]];
    //高要计算一下
    CGFloat height = 40;
    if (!self.isZhankai) {
        height = 40;
    } else {
        CGFloat width = [UIScreen mainScreen].bounds.size.width;
        CGFloat bubbleMaxWidth = width - (45 + 10 + 20 +20);
        CGFloat bubbleMaxWidth1 = bubbleMaxWidth -(12+60+10+1+12+12);
        CGRect  rect = [self.imageTextContent
                                                   boundingRectWithSize:CGSizeMake(bubbleMaxWidth1, CGFLOAT_MAX)
                                                   options:
                                                       NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                                   attributes:@{
                                                                NSFontAttributeName : [UIFont systemFontOfSize:15]
                                                                }
                                                   context:NULL];
        height = (rect.size.height > 40 ? (rect.size.height +10) : 40);
    }
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.contentLabel
                                                                   attribute:NSLayoutAttributeHeight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeHeight
                                                                  multiplier:1.0
                                                                    constant:height]];
    
    // timeLabel
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:0]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                            attribute:NSLayoutAttributeLeft
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.contentLabel
                                            attribute:NSLayoutAttributeLeft
                                           multiplier:1.0
                                             constant:0]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                            attribute:NSLayoutAttributeRight
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.backgroundImageView
                                            attribute:NSLayoutAttributeRight
                                           multiplier:1.0
                                             constant:-12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                                   attribute:NSLayoutAttributeHeight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeHeight
                                                                  multiplier:1.0
                                                                    constant:20]];
    //    // openBtn
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.openBtn
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.timeLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:0]];
    
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.openBtn
                                            attribute:NSLayoutAttributeRight
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.backgroundImageView
                                            attribute:NSLayoutAttributeRight
                                           multiplier:1.0
                                             constant:-10]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.openBtn
                                                                   attribute:NSLayoutAttributeHeight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeHeight
                                                                  multiplier:1.0
                                                                    constant:20]];
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.openBtn
//                                                                   attribute:NSLayoutAttributeWidth
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:nil
//                                                                   attribute:NSLayoutAttributeWidth
//                                                                  multiplier:1.0
//                                                                    constant:40]];
    
//    // imageTextLineLabel
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
//                                                                   attribute:NSLayoutAttributeTop
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:self.backgroundImageView
//                                                                   attribute:NSLayoutAttributeTop
//                                                                  multiplier:1.0
//                                                                    constant:self.margin.top]];
//
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
//                                                                   attribute:NSLayoutAttributeBottom
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:self.openBtn
//                                                                   attribute:NSLayoutAttributeBottom
//                                                                  multiplier:1.0
//                                                                    constant:0]];
//    [self.marginConstraints
//     addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
//                                            attribute:NSLayoutAttributeLeft
//                                            relatedBy:NSLayoutRelationEqual
//                                               toItem:self.goodImageView
//                                            attribute:NSLayoutAttributeRight
//                                           multiplier:1.0
//                                             constant:10]];
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.imageTextLineLabel
//                                                                   attribute:NSLayoutAttributeWidth
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:nil
//                                                                   attribute:NSLayoutAttributeWidth
//                                                                  multiplier:1.0
//                                                                    constant:1]];
    
  
    
    if (self.isRobotEvaluate) {
        //需要点赞点踩
        NSLayoutConstraint *lineLabelTopConstraint =
        [NSLayoutConstraint constraintWithItem:self.lineLabel
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.openBtn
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
        
        NSLayoutConstraint *satisfiedLineLabelTopConstraint =
        [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.lineLabel
                                     attribute:NSLayoutAttributeBottom
                                    multiplier:1.0
                                      constant:0];
        NSLayoutConstraint *satisfiedLineLabelHeightConstraint =
        [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
                                     attribute:NSLayoutAttributeBottom
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.backgroundImageView
                                     attribute:NSLayoutAttributeBottom
                                    multiplier:1.0
                                      constant:0];
        NSLayoutConstraint *satisfiedLineLabelWidthConstraint =
        [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
                                     attribute:NSLayoutAttributeWidth
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:nil
                                     attribute:NSLayoutAttributeNotAnAttribute
                                    multiplier:1.0
                                      constant:1];
        NSLayoutConstraint *satisfiedLineLabelCenterConstraint =
        [NSLayoutConstraint constraintWithItem:self.satisfiedLineLabel
                                     attribute:NSLayoutAttributeCenterX
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.backgroundImageView
                                     attribute:NSLayoutAttributeCenterX
                                    multiplier:1.0
                                      constant:0];

        NSLayoutConstraint *unsatifiledTopConstraint =
        [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.lineLabel
                                     attribute:NSLayoutAttributeBottom
                                    multiplier:1.0
                                      constant:12];
        NSLayoutConstraint *unsatifiledLeftConstraint =
        [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
                                     attribute:NSLayoutAttributeRight
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.backgroundImageView
                                     attribute:NSLayoutAttributeRight
                                    multiplier:1.0
                                      constant:-10];
//        NSLayoutConstraint *unsatifiledWidthConstraint =
//        [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
//                                     attribute:NSLayoutAttributeWidth
//                                     relatedBy:NSLayoutRelationEqual
//                                        toItem:nil
//                                     attribute:NSLayoutAttributeNotAnAttribute
//                                    multiplier:1.0
//                                      constant:50];
//        NSLayoutConstraint *unsatifiledHeightConstraint =
//        [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
//                                     attribute:NSLayoutAttributeHeight
//                                     relatedBy:NSLayoutRelationEqual
//                                        toItem:nil
//                                     attribute:NSLayoutAttributeNotAnAttribute
//                                    multiplier:1.0
//                                      constant:50];
        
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
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.lineLabel
                                     attribute:NSLayoutAttributeBottom
                                    multiplier:1.0
                                      constant:12];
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

    
//        [self.marginConstraints removeAllObjects];
        [self.marginConstraints addObject:lineLabelTopConstraint];
        [self.marginConstraints addObject:lineLabelLeftConstraint];
        [self.marginConstraints addObject:lineLabelRightConstraint];
        [self.marginConstraints addObject:lineLabelHeightConstraint];
        
        [self.marginConstraints addObject:satisfiedLineLabelTopConstraint];
        [self.marginConstraints addObject:satisfiedLineLabelHeightConstraint];
        [self.marginConstraints addObject:satisfiedLineLabelWidthConstraint];
        [self.marginConstraints addObject:satisfiedLineLabelCenterConstraint];

        [self.marginConstraints addObject:satifiledTopConstraint];
        [self.marginConstraints addObject:satifiledLeftConstraint];
        [self.marginConstraints addObject:satifiledWidthConstraint];
        [self.marginConstraints addObject:satifiledHeightConstraint];

        [self.marginConstraints addObject:unsatifiledTopConstraint];
        [self.marginConstraints addObject:unsatifiledLeftConstraint];
        [self.marginConstraints addObject:unsatifiledWidthConstraint];
        [self.marginConstraints addObject:unsatifiledHeightConstraint];
    }
    
    [self addConstraints:self.marginConstraints];
}

- (void)updateImageTextMargin:(UIEdgeInsets)margin {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;
    
    [self removeConstraints:self.marginConstraints];
    [self _setupImageTextBubbleMarginConstraints];
}

- (void)sendLink {
    //    if (self.imageTextCellLinkBtnTapBlock) {
    //        self.imageTextCellLinkBtnTapBlock();
    //    }
}

- (void)openOrClose {
    self.isZhankai = !self.isZhankai;
    self.openBtn.selected = self.isZhankai;
    if (self.isZhankai) {
        //展开
        [self removeConstraints:self.marginConstraints];
        [self _setupImageTextBubbleConstraints];
        if ([self.delegate respondsToSelector:@selector(imageTextMessageZhankaiChangeHeight)]) {
            [self.delegate imageTextMessageZhankaiChangeHeight];
        }
    } else {
        //收起
        [self removeConstraints:self.marginConstraints];
        [self _setupImageTextBubbleConstraints];
        if ([self.delegate respondsToSelector:@selector(imageTextMessageCloseChangeHeight)]) {
            [self.delegate imageTextMessageCloseChangeHeight];
        }
    }
}

- (void)imageViewTapAction:(UITapGestureRecognizer *)tapRecognizer {
    JXALogMsg(@"imageViewTapAction");
    if (self.imageTextCellImageTapBlock) {
        self.imageTextCellImageTapBlock();
    }
}

- (void)imageTextMessageTapAction:(UITapGestureRecognizer *)tapRecognizer {
    JXALogMsg(@"goodsTapAction");
    if (self.imageTextCellgoodsTapBlock) {
        self.imageTextCellgoodsTapBlock();
    }
}

- (void)clickImageTextSatisfiedBtn {
    self.satisfiedBtn.selected = !self.satisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.satifieldBtnTapBlock) {
        self.satifieldBtnTapBlock();
    }
}

- (void)clickImageTextUnsatisfiedBtn {
    self.unSatisfiedBtn.selected = !self.unSatisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.unsatifieldBtnTapBlock) {
        self.unsatifieldBtnTapBlock();
    }
}
@end
