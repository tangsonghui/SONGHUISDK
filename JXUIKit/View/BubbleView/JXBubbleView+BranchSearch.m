//
//  JXBubbleView+BranchSearch.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/11.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+BranchSearch.h"

@implementation JXBubbleView (BranchSearch)


- (void)_setupBranchSearchBubbleConstraints {
    //branchSearchLabel
    JXALogMsg(@"进入网点查询");
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchLabel
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:-10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchLabel
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:40]];
    
    //branchSearchBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchBtn
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.branchSearchLabel
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchBtn
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:-15]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchBtn
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.branchSearchBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:30]];
    
    
    if (self.isRobotEvaluate) {
        //需要点赞点踩
        NSLayoutConstraint *lineLabelTopConstraint =
        [NSLayoutConstraint constraintWithItem:self.lineLabel
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.branchSearchBtn
                                     attribute:NSLayoutAttributeBottom
                                    multiplier:1.0
                                      constant:10];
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
                                      constant:10];
        NSLayoutConstraint *lineLabelRightConstraint =
        [NSLayoutConstraint constraintWithItem:self.lineLabel
                                     attribute:NSLayoutAttributeRight
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.backgroundImageView
                                     attribute:NSLayoutAttributeRight
                                    multiplier:1.0
                                      constant:-10];
        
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
                                      constant:10];
        NSLayoutConstraint *unsatifiledLeftConstraint =
        [NSLayoutConstraint constraintWithItem:self.unSatisfiedBtn
                                     attribute:NSLayoutAttributeRight
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.backgroundImageView
                                     attribute:NSLayoutAttributeRight
                                    multiplier:1.0
                                      constant:-10];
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
                                      constant:10];
        NSLayoutConstraint *satifiledLeftConstraint =
        [NSLayoutConstraint constraintWithItem:self.satisfiedBtn
                                     attribute:NSLayoutAttributeRight
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.unSatisfiedBtn
                                     attribute:NSLayoutAttributeLeft
                                    multiplier:1.0
                                      constant:-10];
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

    
        [self.marginConstraints removeAllObjects];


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

        [self addConstraints:self.marginConstraints];
    }
    
    
}

#pragma mark - public

- (void)setupBranchSearchBubbleView {
    //网点查询
//    @property(nonatomic, strong) UILabel *branchSearchLabel;
//    @property(nonatomic, strong) UIButton *branchSearchBtn;
    


    self.branchSearchLabel = [[UILabel alloc] init];
    self.branchSearchLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.branchSearchLabel.numberOfLines = 2;
    self.branchSearchLabel.backgroundColor = [UIColor clearColor];
    [self.branchSearchLabel setTextColor:[UIColor blackColor]];
    self.branchSearchLabel.textAlignment = NSTextAlignmentLeft;
    self.branchSearchLabel.font = [UIFont systemFontOfSize:15];
    self.branchSearchLabel.userInteractionEnabled = NO;
    [self.backgroundImageView addSubview:self.branchSearchLabel];
    self.branchSearchLabel.text = @"您好，您可点击下方按钮查询附近的门店信息。";
   

    
    self.branchSearchBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.branchSearchBtn.translatesAutoresizingMaskIntoConstraints = NO;
    self.branchSearchBtn.layer.masksToBounds = YES;
    self.branchSearchBtn.layer.cornerRadius = 15.0;
    self.branchSearchBtn.backgroundColor = [UIColor clearColor];
    self.branchSearchBtn.titleLabel.font = [UIFont systemFontOfSize:15];
    [self.branchSearchBtn setTitle:@"网点查询" forState:UIControlStateNormal];
    [self.branchSearchBtn setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
    [self.branchSearchBtn addTarget:self
                      action:@selector(branchSearch)
            forControlEvents:UIControlEventTouchUpInside];
    [self.backgroundImageView addSubview:self.branchSearchBtn];
    //设置边框宽度
    self.branchSearchBtn.layer.borderWidth = 1.0;
    //设置边框颜色
    self.branchSearchBtn.layer.borderColor = [UIColor hexColor:@"#202020"].CGColor;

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
        [self.satisfiedBtn addTarget:self action:@selector(clickBranchSearchSatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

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
        [self.unSatisfiedBtn addTarget:self action:@selector(clickBranchSearchUnsatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

        [self.unSatisfiedBtn.layer setCornerRadius:4];
        self.unSatisfiedBtn.layer.masksToBounds = YES;
        [self.backgroundImageView addSubview:self.unSatisfiedBtn];
        
        self.satisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
       self.unSatisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;

       
    }
    [self _setupBranchSearchBubbleConstraints];
}

- (void)updateBranchSearchMargin:(UIEdgeInsets)margin {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupBranchSearchBubbleConstraints];
}


#pragma mark-btnclick
- (void)branchSearch {
    if ([self.delegate respondsToSelector:@selector(branchSearchBtnSelcted)]) {
        [self.delegate branchSearchBtnSelcted];
    }
}

- (void)clickBranchSearchSatisfiedBtn {
    self.satisfiedBtn.selected = !self.satisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.satifieldBtnTapBlock) {
        self.satifieldBtnTapBlock();
    }
}

- (void)clickBranchSearchUnsatisfiedBtn {
    self.unSatisfiedBtn.selected = !self.unSatisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.unsatifieldBtnTapBlock) {
        self.unsatifieldBtnTapBlock();
    }
}
@end
