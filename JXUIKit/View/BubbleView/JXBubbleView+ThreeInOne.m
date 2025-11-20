//
//  JXBubbleView+ThreeInOne.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/3/12.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+ThreeInOne.h"
#import <CoreText/CoreText.h>
#import "JXThreeInOneCell.h"

@implementation JXBubbleView (ThreeInOne)

- (void)_setupThreeInOneBubbleMarginConstraints {
    [self.marginConstraints removeAllObjects];
    
    //文本
    NSLayoutConstraint *textMarginTopConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeTop
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeTop
                                multiplier:1.0
                                  constant:12];
//    NSLayoutConstraint *textMarginBottomConstraint =
//    [NSLayoutConstraint constraintWithItem:self.textLabel
//                                 attribute:NSLayoutAttributeBottom
//                                 relatedBy:NSLayoutRelationEqual
//                                    toItem:self.backgroundImageView
//                                 attribute:NSLayoutAttributeBottom
//                                multiplier:1.0
//                                  constant:-8];
    NSLayoutConstraint *textMarginLeftConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeRight
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeRight
                                multiplier:1.0
                                  constant:-12];
    NSLayoutConstraint *textMarginRightConstraint =
    [NSLayoutConstraint constraintWithItem:self.textLabel
                                 attribute:NSLayoutAttributeLeft
                                 relatedBy:NSLayoutRelationEqual
                                    toItem:self.backgroundImageView
                                 attribute:NSLayoutAttributeLeft
                                multiplier:1.0
                                  constant:12];
    
    [self.marginConstraints addObject:textMarginTopConstraint];
//    [self.marginConstraints addObject:textMarginBottomConstraint];
    [self.marginConstraints addObject:textMarginLeftConstraint];
    [self.marginConstraints addObject:textMarginRightConstraint];
    
    //猜您想问
    if (self.hotQuessions.count) {
        //hotQuessionView
        JXALogMsg(@"布局hotQuessionView");
        //30
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.textLabel
                                                                       attribute:NSLayoutAttributeBottom
                                                                      multiplier:1.0
                                                                        constant:20]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeWidth
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:20]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:20]];
        //threeInoneImageview
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneImageview
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeTop
                                                                      multiplier:1.0
                                                                        constant:5]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneImageview
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.textLabel
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneImageview
                                                                       attribute:NSLayoutAttributeWidth
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:105]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneImageview
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:20]];
        
        //hotQuessionLabel
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionLabel
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeTop
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionLabel
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.textLabel
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionLabel
                                                                       attribute:NSLayoutAttributeWidth
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:160]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionLabel
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:20]];
        

        
        //changBtn
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeTop
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                                       attribute:NSLayoutAttributeRight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:-12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                                       attribute:NSLayoutAttributeWidth
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:45]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:20]];
        //changeView
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changeView
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.hotQuessionView
                                                                       attribute:NSLayoutAttributeTop
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changeView
                                                                       attribute:NSLayoutAttributeRight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.changBtn
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changeView
                                                                       attribute:NSLayoutAttributeWidth
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:20]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changeView
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:20]];
        
        //threeInoneTableView
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneTableView
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.hotQuessionLabel
                                                                       attribute:NSLayoutAttributeBottom
                                                                      multiplier:1.0
                                                                        constant:10+2]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneTableView
                                                                       attribute:NSLayoutAttributeRight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneTableView
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:0]];
        CGFloat height = 24*5;
        //原来32，改为24
        if (self.showHotQuessionsCount > 0 && self.showHotQuessionsCount < 5) {
            height = self.showHotQuessionsCount * 24;
        }
        
        if (self.hotQuessions.count < 5) {
            self.showHotQuessionsCount = self.hotQuessions.count;
        }
        JXALogMsg(@"threeinonetablveiwheight=%f",height);
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.threeInoneTableView
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:height]];
        if (self.hotQuessions.count <= 5) {
            self.changBtn.hidden = YES;
            self.changeView.hidden = YES;
        } else {
            self.changBtn.hidden = NO;
            self.changeView.hidden = YES;
        }
    }
    
    //点赞点踩
    if (self.isRobotEvaluate) {
    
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
                                      constant:-12+2];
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
                                        toItem:self.unSatisfiedBtn
                                     attribute:NSLayoutAttributeTop
                                    multiplier:1.0
                                      constant:0];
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

      

        [self.marginConstraints addObject:satifiledTopConstraint];
        [self.marginConstraints addObject:satifiledLeftConstraint];
        [self.marginConstraints addObject:satifiledWidthConstraint];
        [self.marginConstraints addObject:satifiledHeightConstraint];

        [self.marginConstraints addObject:unsatifiledTopConstraint];
        [self.marginConstraints addObject:unsatifiledLeftConstraint];
        [self.marginConstraints addObject:unsatifiledWidthConstraint];
        [self.marginConstraints addObject:unsatifiledHeightConstraint];
    
    [self.marginConstraints addObject:lineLabelTopConstraint];
    [self.marginConstraints addObject:lineLabelLeftConstraint];
    [self.marginConstraints addObject:lineLabelRightConstraint];
    [self.marginConstraints addObject:lineLabelHeightConstraint];
    
    [self.marginConstraints addObject:satisfiedLineLabelTopConstraint];
    [self.marginConstraints addObject:satisfiedLineLabelHeightConstraint];
    [self.marginConstraints addObject:satisfiedLineLabelWidthConstraint];
    [self.marginConstraints addObject:satisfiedLineLabelCenterConstraint];

    }
    

    [self addConstraints:self.marginConstraints];
}

- (void)_setupThreeInOneBubbleConstraints {
    [self _setupThreeInOneBubbleMarginConstraints];
}

#pragma mark - public

- (void)setupThreeInOneBubbleView {
    JXALogMsg(@"创建setupThreeInOneBubbleView");
    //文本
    self.textLabel = [[CustomTextView alloc] init];
    self.textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.textLabel.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
    [self.textLabel setEditable:NO];
    [self.textLabel setScrollEnabled:NO];
    self.textLabel.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 7);
    self.textLabel.tintColor = [UIColor hexColor:@"#1C58F6"];
    // 设置文本容器的缩进为 0
    self.textLabel.textContainer.lineFragmentPadding = 0;
    [self.textLabel setTextAlignment:NSTextAlignmentLeft];
    self.textLabel.layer.cornerRadius = 8;
    self.textLabel.layer.masksToBounds = YES;
    [self.backgroundImageView addSubview:self.textLabel];
    self.textLabel.adjustsFontForContentSizeCategory = NO;//禁止字体缩放


    //猜你想问
//    if (self.hotQuessions.count) {
        JXALogMsg(@"创建猜你想问");
        self.hotQuessionView = [[UIImageView alloc] init];
        self.hotQuessionView.translatesAutoresizingMaskIntoConstraints = NO;
        self.hotQuessionView.backgroundColor = [UIColor clearColor];
        [self.backgroundImageView addSubview:self.hotQuessionView];
        self.hotQuessionView.layer.cornerRadius = 10;
        self.hotQuessionView.layer.masksToBounds = YES;
        [self.hotQuessionView setImage:JXChatImage(@"hotspot")];
    self.hotQuessionView.hidden = YES;
    
    self.threeInoneImageview = [[UIImageView alloc] init];
    self.threeInoneImageview.translatesAutoresizingMaskIntoConstraints = NO;
    self.threeInoneImageview.backgroundColor = [UIColor clearColor];
    [self.backgroundImageView addSubview:self.threeInoneImageview];
//    self.threeInoneImageview.layer.cornerRadius = 4;
//    self.threeInoneImageview.layer.masksToBounds = YES;
    [self.threeInoneImageview setImage:JXChatImage(@"Gradient")];
        
        self.hotQuessionLabel = [[UILabel alloc] init];
        self.hotQuessionLabel.translatesAutoresizingMaskIntoConstraints = NO;
       [self.hotQuessionLabel setTextColor:[UIColor hexColor:@"#202020"]];
        self.hotQuessionLabel.textAlignment = NSTextAlignmentLeft;
        self.hotQuessionLabel.font = [UIFont boldSystemFontOfSize:15];
        self.hotQuessionLabel.userInteractionEnabled = NO;
        [self.backgroundImageView addSubview:self.hotQuessionLabel];
        self.hotQuessionLabel.text = @"热门问题";
    
        
        self.changeView = [[UIImageView alloc] init];
        self.changeView.translatesAutoresizingMaskIntoConstraints = NO;
        self.changeView.backgroundColor = [UIColor clearColor];
        [self.backgroundImageView addSubview:self.changeView];
        self.changeView.layer.cornerRadius = 10;
        self.changeView.layer.masksToBounds = YES;
        [self.changeView setImage:JXChatImage(@"Toggle")];
        self.changeView.hidden = YES;
        
        self.changBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.changBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.changBtn.layer.masksToBounds = YES;
        self.changBtn.layer.cornerRadius = 4.0;
        self.changBtn.backgroundColor = [UIColor clearColor];
        self.changBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
        [self.changBtn setTitle:@"换一换" forState:UIControlStateNormal];
        [self.changBtn setTitleColor:JXColorRGB(107, 107, 107) forState:UIControlStateNormal];
        [self.changBtn addTarget:self
                          action:@selector(changeThreeInOneABatch)
                forControlEvents:UIControlEventTouchUpInside];
        [self.backgroundImageView addSubview:self.changBtn];
        
        self.threeInoneTableView = [[UITableView alloc]
                                     initWithFrame:CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height)];
        self.threeInoneTableView.delegate = self;
        self.threeInoneTableView.dataSource = self;
        self.threeInoneTableView.showsVerticalScrollIndicator = NO;
        self.threeInoneTableView.showsHorizontalScrollIndicator = NO;
        [self.backgroundImageView addSubview:self.threeInoneTableView];
        self.threeInoneTableView.userInteractionEnabled = YES;
        self.threeInoneTableView.translatesAutoresizingMaskIntoConstraints = NO;
        self.threeInoneTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        self.threeInoneTableView.layer.cornerRadius = 10;
        self.threeInoneTableView.layer.masksToBounds = YES;
    self.threeInoneTableView.backgroundColor = [UIColor clearColor];
//    }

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
        self.satisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
        [self.satisfiedBtn setBackgroundImage:JXChatImage(@"like02") forState:UIControlStateNormal];
        [self.satisfiedBtn setBackgroundImage:JXChatImage(@"like01") forState:UIControlStateSelected];


        self.satisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [self.satisfiedBtn addTarget:self action:@selector(clickThreeInOneSatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

        [self.satisfiedBtn.layer setCornerRadius:4];
        self.satisfiedBtn.layer.masksToBounds = YES;
        [self.backgroundImageView addSubview:self.satisfiedBtn];

        self.unSatisfiedBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.unSatisfiedBtn = [[UIButton alloc] initWithFrame:CGRectZero];
        self.unSatisfiedBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.unSatisfiedBtn.userInteractionEnabled = YES;
        self.unSatisfiedBtn.imageView.contentMode = UIViewContentModeScaleToFill;
        [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon02") forState:UIControlStateNormal];
        [self.unSatisfiedBtn setBackgroundImage:JXChatImage(@"Stepon01") forState:UIControlStateSelected];


        self.unSatisfiedBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [self.unSatisfiedBtn addTarget:self action:@selector(clickThreeInOneUnsatisfiedBtn) forControlEvents:UIControlEventTouchUpInside];

        [self.unSatisfiedBtn.layer setCornerRadius:4];
        self.unSatisfiedBtn.layer.masksToBounds = YES;
        [self.backgroundImageView addSubview:self.unSatisfiedBtn];

       
    }
    [self _setupThreeInOneBubbleConstraints];
}

- (void)updateThreeInOneMargin:(UIEdgeInsets)margin {
//    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
//        _margin.left == margin.left && _margin.right == margin.right) {
//        return;
//    }
//    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupThreeInOneBubbleMarginConstraints];
}



- (void)clickThreeInOneSatisfiedBtn {
    self.satisfiedBtn.selected = !self.satisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.satifieldBtnTapBlock) {
        self.satifieldBtnTapBlock();
    }
}

- (void)clickThreeInOneUnsatisfiedBtn {
    self.unSatisfiedBtn.selected = !self.unSatisfiedBtn.selected;
    self.satisfiedBtn.userInteractionEnabled = NO;
    self.unSatisfiedBtn.userInteractionEnabled = NO;
    if (self.unsatifieldBtnTapBlock) {
        self.unsatifieldBtnTapBlock();
    }
}


- (void)changeThreeInOneABatch {
    NSInteger batchs = (self.hotQuessions.count) % 5;
    NSInteger totalBatchs;
    if (batchs == 0) {
        totalBatchs = (self.hotQuessions.count) / 5;
    } else {
        totalBatchs = (int)((self.hotQuessions.count) / 5) + 1;
    }
    self.showHotQuessionsBatch++;

    //如果showHotQuessionsBatch小于总批次totalBatchs
    //如果showHotQuessionsBatch大于等于总批次totalBatchs，先要把showHotQuessionsBatch清零
    if (self.showHotQuessionsBatch ==  totalBatchs) {
        self.showHotQuessionsBatch = 0;
    }
    [self.showHotQuessions removeAllObjects];
    NSInteger subCount = 5;
    if (self.showHotQuessionsBatch ==  totalBatchs - 1 && batchs > 0) {
        subCount = batchs;
    }
    NSArray *array = [self.hotQuessions subarrayWithRange:NSMakeRange(self.showHotQuessionsBatch * 5, subCount)];
    self.showHotQuessions = [NSMutableArray arrayWithArray:array];
    [self.threeInoneTableView reloadData];
    CGFloat height = subCount * 32;
    self.showHotQuessionsCount = subCount;
   
    [self removeConstraints:self.marginConstraints];
    [self _setupThreeInOneBubbleConstraints];
    if ([self.delegate respondsToSelector:@selector(hotQuessionBtnSelctedChangeHeight:)]) {
        [self.delegate hotQuessionBtnSelctedChangeHeight: height + 80];
    }
}

- (void)getShowHotQuessionsCount {
    if (self.hotQuessions.count < 5) {
        self.showHotQuessionsCount = self.hotQuessions.count;
    }
}

#pragma mark - UITableViewDataSource
/*
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.showHotQuessions.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"JXThreeInOneCell";
    JXThreeInOneCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[JXThreeInOneCell alloc] initWithStyle:UITableViewCellStyleDefault
                                      reuseIdentifier:cellId];
    }
   
    NSString *text = [self.showHotQuessions objectAtIndex:indexPath.row];
    cell.threeInOnenameLabel.text = text;
    cell.threeInOnenameLabel.numberOfLines = 1;
    cell.threeInOnenameLabel.font = [UIFont systemFontOfSize:15];
    cell.threeInOnenameLabel.textColor = [UIColor hexColor:@"#202020"];
    cell.threeInOnenameLabel.textAlignment = NSTextAlignmentLeft;
    cell.backgroundColor = [UIColor clearColor];
    return cell;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSString *text = [self.showHotQuessions objectAtIndex:indexPath.row];
    JXALogMsg(@"text=%@",text);

    if ([self.delegate respondsToSelector:@selector(hotQuessionSelctedText:)]) {
        [self.delegate hotQuessionSelctedText:text];
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 32;
}
*/
@end
