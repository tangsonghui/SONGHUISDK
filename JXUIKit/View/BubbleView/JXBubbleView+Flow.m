//
//  JXBubbleView+Flow.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+Flow.h"

@implementation JXBubbleView (Flow)
- (void)setupFlowBubbleView {
    self.backgroundImageView.backgroundColor = [UIColor whiteColor];
    self.backgroundImageView.layer.cornerRadius = 8;
    self.backgroundImageView.layer.masksToBounds = YES;
    
    self.flowImageView = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 50, 50)];
    self.flowImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.flowImageView.userInteractionEnabled = YES;
    [self.flowImageView setImage:JXChatImage(@"file")];
    [self.backgroundImageView addSubview:self.flowImageView];
    
    UITapGestureRecognizer *tapRecognizer =
    [[UITapGestureRecognizer alloc] initWithTarget:self
                                            action:@selector(flowViewTapAction:)];
    [self.backgroundImageView addGestureRecognizer:tapRecognizer];
    
    self.flowLineLabel = [[UILabel alloc] init];
    self.flowLineLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.flowLineLabel.font = [UIFont systemFontOfSize:15];
    self.flowLineLabel.lineBreakMode = NSLineBreakByCharWrapping;
    self.flowLineLabel.numberOfLines = 1;
    self.flowLineLabel.backgroundColor = JXColorRGB(226, 226, 226);
    self.flowLineLabel.userInteractionEnabled = YES;
    [self.backgroundImageView addSubview:self.flowLineLabel];
    
    self.flowtTitleLabel = [[UILabel alloc] init];
    self.flowtTitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.flowtTitleLabel.font = [UIFont systemFontOfSize:15.f];
    self.flowtTitleLabel.lineBreakMode = NSLineBreakByCharWrapping;
    self.flowtTitleLabel.numberOfLines = 0;
    self.flowtTitleLabel.textColor = [UIColor blackColor];
    self.flowtTitleLabel.userInteractionEnabled = YES;
    [self.backgroundImageView addSubview:self.flowtTitleLabel];


    self.flowBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.flowBtn.translatesAutoresizingMaskIntoConstraints = NO;
    self.flowBtn.backgroundColor = [UIColor clearColor];
    [self.flowBtn setBackgroundImage:JXChatImage(@"arr03") forState:UIControlStateNormal];
    [self.backgroundImageView addSubview:self.flowBtn];

   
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
//        [self.satisfiedBtn setTitle:@"有用" forState:UIControlStateNormal];
//        [self.satisfiedBtn setTitleColor:JXColorRGB(132, 138, 146) forState:UIControlStateNormal];
//        [self.satisfiedBtn setTitleColor:JXColorRGB(41, 71, 120) forState:UIControlStateSelected];

        self.satisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [self.satisfiedBtn addTarget:self action:@selector(clickFlowSatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

        [self.satisfiedBtn.layer setCornerRadius:4];
        self.satisfiedBtn.layer.masksToBounds = YES;
        [self.backgroundImageView addSubview:self.satisfiedBtn];

        self.unSatisfiedBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.unSatisfiedBtn = [[UIButton alloc] initWithFrame:CGRectZero];
        self.unSatisfiedBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.unSatisfiedBtn.userInteractionEnabled = YES;
        [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon02") forState:UIControlStateNormal];
        [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon01") forState:UIControlStateSelected];
//        [self.unSatisfiedBtn setTitle:@"没用" forState:UIControlStateNormal];
//        [self.unSatisfiedBtn setTitleColor:JXColorRGB(132, 138, 146) forState:UIControlStateNormal];
//        [self.unSatisfiedBtn setTitleColor:JXColorRGB(41, 71, 120) forState:UIControlStateSelected];

        self.unSatisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [self.unSatisfiedBtn addTarget:self action:@selector(clickFlowUnsatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

        [self.unSatisfiedBtn.layer setCornerRadius:4];
        self.unSatisfiedBtn.layer.masksToBounds = YES;
        [self.backgroundImageView addSubview:self.unSatisfiedBtn];
        
        self.satisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
       self.unSatisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;

       
    }

    [self _setupFlowBubbleConstraints];
}

- (void)_setupFlowBubbleConstraints {
    [self _setupFlowBubbleMarginConstraints];
}

- (void)_setupFlowBubbleMarginConstraints {
    [self.marginConstraints removeAllObjects];
    
    // flowImageView
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:18]];
    [self.marginConstraints
            addObject:[NSLayoutConstraint constraintWithItem:self.flowImageView
                                                   attribute:NSLayoutAttributeLeft
                                                   relatedBy:NSLayoutRelationEqual
                                                      toItem:self.backgroundImageView
                                                   attribute:NSLayoutAttributeLeft
                                                  multiplier:1.0
                                                    constant:16]];
    //50*50
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowImageView
                                                                   attribute:NSLayoutAttributeWidth
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeWidth
                                                                  multiplier:1.0
                                                                    constant:36]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowImageView
                                                                   attribute:NSLayoutAttributeHeight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeHeight
                                                                  multiplier:1.0
                                                                    constant:36]];
    
    // flowLineLabel
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowLineLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:16]];
    
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowLineLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.flowImageView
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:0]];
    [self.marginConstraints
     addObject:[NSLayoutConstraint constraintWithItem:self.flowLineLabel
                                            attribute:NSLayoutAttributeLeft
                                            relatedBy:NSLayoutRelationEqual
                                               toItem:self.flowImageView
                                            attribute:NSLayoutAttributeRight
                                           multiplier:1.0
                                             constant:12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowLineLabel
                                                                   attribute:NSLayoutAttributeWidth
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeWidth
                                                                  multiplier:1.0
                                                                    constant:1]];

    // flowtTitleLabel
    [self.marginConstraints
            addObject:[NSLayoutConstraint constraintWithItem:self.flowtTitleLabel
                                                   attribute:NSLayoutAttributeTop
                                                   relatedBy:NSLayoutRelationEqual
                                                      toItem:self.backgroundImageView
                                                   attribute:NSLayoutAttributeTop
                                                  multiplier:1.0
                                                    constant:16+8+2]];
    [self.marginConstraints
            addObject:[NSLayoutConstraint constraintWithItem:self.flowtTitleLabel
                                                   attribute:NSLayoutAttributeLeft
                                                   relatedBy:NSLayoutRelationEqual
                                                      toItem:self.flowLineLabel
                                                   attribute:NSLayoutAttributeRight
                                                  multiplier:1.0
                                                    constant:12]];
    [self.marginConstraints
            addObject:[NSLayoutConstraint constraintWithItem:self.flowtTitleLabel
                                                   attribute:NSLayoutAttributeRight
                                                   relatedBy:NSLayoutRelationEqual
                                                      toItem:self.backgroundImageView
                                                   attribute:NSLayoutAttributeRight
                                                  multiplier:1.0
                                                    constant:-30]];
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowtTitleLabel
//                                                                   attribute:NSLayoutAttributeHeight
//                                                                   relatedBy:NSLayoutRelationEqual
//                                                                      toItem:nil
//                                                                   attribute:NSLayoutAttributeHeight
//                                                                  multiplier:1.0
//                                                                    constant:40]];

    // flowBtn
    [self.marginConstraints
            addObject:[NSLayoutConstraint constraintWithItem:self.flowBtn
                                                   attribute:NSLayoutAttributeTop
                                                   relatedBy:NSLayoutRelationEqual
                                                      toItem:self.backgroundImageView
                                                   attribute:NSLayoutAttributeTop
                                                  multiplier:1.0
                                                    constant:16+8]];
    [self.marginConstraints
            addObject:[NSLayoutConstraint constraintWithItem:self.flowBtn
                                                   attribute:NSLayoutAttributeRight
                                                   relatedBy:NSLayoutRelationEqual
                                                      toItem:self.backgroundImageView
                                                   attribute:NSLayoutAttributeRight
                                                  multiplier:1.0
                                                    constant:-16+2+2]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowBtn
                                                                   attribute:NSLayoutAttributeHeight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeHeight
                                                                  multiplier:1.0
                                                                    constant:25]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.flowBtn
                                                                   attribute:NSLayoutAttributeWidth
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:nil
                                                                   attribute:NSLayoutAttributeWidth
                                                                  multiplier:1.0
                                                                    constant:25]];
    
    if (self.isRobotEvaluate) {
        //需要点赞点踩
        NSLayoutConstraint *lineLabelTopConstraint =
        [NSLayoutConstraint constraintWithItem:self.lineLabel
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.flowImageView
                                     attribute:NSLayoutAttributeBottom
                                    multiplier:1.0
                                      constant:16+2];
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

- (void)updateFlowMargin:(UIEdgeInsets)margin {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupFlowBubbleMarginConstraints];
}



- (void)flowViewTapAction:(UITapGestureRecognizer *)tapRecognizer {
    JXALogMsg(@"imageViewTapAction");
    if (self.flowCellImageTapBlock) {
        self.flowCellImageTapBlock();
    }
}


- (void)clickFlowSatisfiedBtn {
    self.satisfiedBtn.selected = !self.satisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.satifieldBtnTapBlock) {
        self.satifieldBtnTapBlock();
    }
}

- (void)clickFlowUnsatisfiedBtn {
    self.unSatisfiedBtn.selected = !self.unSatisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.unsatifieldBtnTapBlock) {
        self.unsatifieldBtnTapBlock();
    }
}
@end
