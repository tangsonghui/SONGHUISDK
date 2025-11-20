//
//  JXBubbleView+Logistics.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/29.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+Logistics.h"

@implementation JXBubbleView (Logistics)
- (void)setupLogisticsBubbleView {
    self.backgroundImageView.backgroundColor = [UIColor whiteColor];
    self.backgroundImageView.layer.cornerRadius = 8;
    self.backgroundImageView.layer.masksToBounds = YES;
    
   /*//物流
    //textlabel，复用前面的
    @property(nonatomic, strong) UILabel *expressCompanyLabel;//快递公司
    @property(nonatomic, strong) UILabel *expressNumLabel;//快递单号
    @property(nonatomic, strong) UIButton *expressCopyNumBtn;//复制快递单号按钮
    @property(nonatomic, strong) UIButton *expandAndCollapseBtn;//展开/收起完整物流按钮
    @property(nonatomic, strong) UITableView *logisticsInfoTableView;//物流信息tableview*/
    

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
//    self.textLabel.backgroundColor = [UIColor yellowColor];
        
    if (self.message.orderLogisticDetailHisOutputVOS.count) {
        self.expressCompanyLabel = [[UILabel alloc] init];
        self.expressCompanyLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.expressCompanyLabel.font = [UIFont boldSystemFontOfSize:15.f];
        self.expressCompanyLabel.lineBreakMode = NSLineBreakByCharWrapping;
        self.expressCompanyLabel.numberOfLines = 1;
        self.expressCompanyLabel.textColor = [UIColor hexColor:@"#000000"];
        self.expressCompanyLabel.userInteractionEnabled = YES;
        [self.backgroundImageView addSubview:self.expressCompanyLabel];
        //    self.expressCompanyLabel.backgroundColor = [UIColor yellowColor];
        
        self.expressNumLabel = [[UILabel alloc] init];
        self.expressNumLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.expressNumLabel.font = [UIFont boldSystemFontOfSize:15.f];
        self.expressNumLabel.lineBreakMode = NSLineBreakByCharWrapping;
        self.expressNumLabel.numberOfLines = 1;
        self.expressNumLabel.textColor = [UIColor hexColor:@"#1C58F6"];
        self.expressNumLabel.userInteractionEnabled = YES;
        [self.backgroundImageView addSubview:self.expressNumLabel];
        //    self.expressNumLabel.backgroundColor = [UIColor yellowColor];
        // 创建点击手势识别器
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(labelTapped:)];
        tapGesture.numberOfTapsRequired = 1; // 设置点击次数为1（单击）
        tapGesture.numberOfTouchesRequired = 1; // 设置触摸点数为1
        
        // 将手势识别器添加到UILabel
        [self.expressNumLabel addGestureRecognizer:tapGesture];
        
        
        self.expressCopyNumBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.expressCopyNumBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.expressCopyNumBtn.backgroundColor = [UIColor clearColor];
        self.expressCopyNumBtn.titleLabel.font = [UIFont systemFontOfSize:10];
        [self.expressCopyNumBtn setImage:JXChatImage(@"ecopy") forState:UIControlStateNormal];
        [self.expressCopyNumBtn addTarget:self
                                   action:@selector(copyExpressNum)
                         forControlEvents:UIControlEventTouchUpInside];
        [self.backgroundImageView addSubview:self.expressCopyNumBtn];
        
        self.expandAndCollapseBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.expandAndCollapseBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.expandAndCollapseBtn.backgroundColor = [UIColor clearColor];
        self.expandAndCollapseBtn.titleLabel.font = [UIFont systemFontOfSize:10];
        [self.expandAndCollapseBtn setTitle:@"展开完整物流" forState:UIControlStateNormal];
        [self.expandAndCollapseBtn setTitle:@"收起完整物流" forState:UIControlStateSelected];
        [self.expandAndCollapseBtn setTitleColor:[UIColor hexColor:@"#7C7C7C"] forState:UIControlStateNormal];
        [self.expandAndCollapseBtn addTarget:self
                                      action:@selector(openOrCloseLo)
                            forControlEvents:UIControlEventTouchUpInside];
        [self.backgroundImageView addSubview:self.expandAndCollapseBtn];
        //    self.expandAndCollapseBtn.backgroundColor = [UIColor yellowColor];
        
        
        self.logisticsInfoTableView = [[UITableView alloc]
                                       initWithFrame:CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height)];
        self.logisticsInfoTableView.delegate = self;
        self.logisticsInfoTableView.dataSource = self;
        self.logisticsInfoTableView.showsVerticalScrollIndicator = NO;
        self.logisticsInfoTableView.showsHorizontalScrollIndicator = NO;
        self.logisticsInfoTableView.userInteractionEnabled = YES;
        self.logisticsInfoTableView.translatesAutoresizingMaskIntoConstraints = NO;
        self.logisticsInfoTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        self.logisticsInfoTableView.layer.cornerRadius = 10;
        self.logisticsInfoTableView.layer.masksToBounds = YES;
        self.logisticsInfoTableView.scrollEnabled = NO;//设置不让滚动
        self.logisticsInfoTableView.contentInset = UIEdgeInsetsMake(12, 0, 0, 0);
        self.logisticsInfoTableView.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
        [self.logisticsInfoTableView registerClass:[JXLogisticsCell class] forCellReuseIdentifier:@"JXLogisticsCell"];
        [self.backgroundImageView addSubview:self.logisticsInfoTableView];
    }
    
    [self _setupLogisticsBubbleConstraints];
}

- (void)_setupLogisticsBubbleConstraints {
    [self _setupLogisticsBubbleMarginConstraints];
}

- (void)_setupLogisticsBubbleMarginConstraints {
    [self.marginConstraints removeAllObjects];

    /*//物流
     //textlabel，复用前面的
     @property(nonatomic, strong) UILabel *expressCompanyLabel;//快递公司
     @property(nonatomic, strong) UILabel *expressNumLabel;//快递单号
     @property(nonatomic, strong) UIButton *expressCopyNumBtn;//复制快递单号按钮
     @property(nonatomic, strong) UIButton *expandAndCollapseBtn;//展开/收起完整物流按钮
     @property(nonatomic, strong) UITableView *logisticsInfoTableView;//物流信息tableview*/
    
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
    
    if (self.message.orderLogisticDetailHisOutputVOS.count) {
        //expressCompanyLabel;//快递公司
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCompanyLabel
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.textLabel
                                                                       attribute:NSLayoutAttributeBottom
                                                                      multiplier:1.0
                                                                        constant:12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCompanyLabel
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:12]];
        //    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCompanyLabel
        //                                                                   attribute:NSLayoutAttributeWidth
        //                                                                   relatedBy:NSLayoutRelationEqual
        //                                                                      toItem:nil
        //                                                                   attribute:NSLayoutAttributeNotAnAttribute
        //                                                                  multiplier:1
        //                                                                    constant:20]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCompanyLabel
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:16]];
        
        //expressNumLabel;//快递单号
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressNumLabel
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.textLabel
                                                                       attribute:NSLayoutAttributeBottom
                                                                      multiplier:1.0
                                                                        constant:12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressNumLabel
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.expressCompanyLabel
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:10]];
        //    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressNumLabel
        //                                                                   attribute:NSLayoutAttributeWidth
        //                                                                   relatedBy:NSLayoutRelationEqual
        //                                                                      toItem:nil
        //                                                                   attribute:NSLayoutAttributeNotAnAttribute
        //                                                                  multiplier:1
        //                                                                    constant:20]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressNumLabel
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:16]];
        
        //expressCopyNumBtn;//复制快递单号按钮
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCopyNumBtn
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.textLabel
                                                                       attribute:NSLayoutAttributeBottom
                                                                      multiplier:1.0
                                                                        constant:12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCopyNumBtn
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.expressNumLabel
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:0]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCopyNumBtn
                                                                       attribute:NSLayoutAttributeWidth
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:16]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expressCopyNumBtn
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:16]];
        
        //expandAndCollapseBtn;//展开/收起完整物流按钮
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expandAndCollapseBtn
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.expressNumLabel
                                                                       attribute:NSLayoutAttributeBottom
                                                                      multiplier:1.0
                                                                        constant:12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expandAndCollapseBtn
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expandAndCollapseBtn
                                                                       attribute:NSLayoutAttributeRight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:-12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.expandAndCollapseBtn
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:15]];
        //    
        //   
        //
        //    //logisticsInfoTableView
        if (self.message.isLogisticsZhankai) {
            [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.logisticsInfoTableView
                                                                           attribute:NSLayoutAttributeTop
                                                                           relatedBy:NSLayoutRelationEqual
                                                                              toItem:self.expandAndCollapseBtn
                                                                           attribute:NSLayoutAttributeBottom
                                                                          multiplier:1.0
                                                                            constant:12]];
            [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.logisticsInfoTableView
                                                                           attribute:NSLayoutAttributeRight
                                                                           relatedBy:NSLayoutRelationEqual
                                                                              toItem:self.backgroundImageView
                                                                           attribute:NSLayoutAttributeRight
                                                                          multiplier:1.0
                                                                            constant:-12]];
            [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.logisticsInfoTableView
                                                                           attribute:NSLayoutAttributeLeft
                                                                           relatedBy:NSLayoutRelationEqual
                                                                              toItem:self.backgroundImageView
                                                                           attribute:NSLayoutAttributeLeft
                                                                          multiplier:1.0
                                                                            constant:12]];
            [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.logisticsInfoTableView
                                                                           attribute:NSLayoutAttributeBottom
                                                                           relatedBy:NSLayoutRelationEqual
                                                                              toItem:self.backgroundImageView
                                                                           attribute:NSLayoutAttributeBottom
                                                                          multiplier:1.0
                                                                            constant:-12]];
        }
    }
    [self addConstraints:self.marginConstraints];
}

- (void)updateLogisticsMargin:(UIEdgeInsets)margin {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;
    
    [self removeConstraints:self.marginConstraints];
    [self _setupLogisticsBubbleMarginConstraints];
}



- (void)openOrCloseLo {
    self.isZhankai = !self.isZhankai;
    self.expandAndCollapseBtn.selected = self.isZhankai;
    self.message.isLogisticsZhankai = self.isZhankai;
    if (self.isZhankai) {
        //展开
        [self removeConstraints:self.marginConstraints];
        [self _setupLogisticsBubbleMarginConstraints];
        
        if ([self.delegate respondsToSelector:@selector(logisticsMessageZhankaiChangeHeight)]) {
            [self.delegate logisticsMessageZhankaiChangeHeight];
        }
    } else {
        //收起
        [self removeConstraints:self.marginConstraints];
        [self _setupLogisticsBubbleMarginConstraints];
        
        if ([self.delegate respondsToSelector:@selector(logisticsMessageCloseChangeHeight)]) {
            [self.delegate logisticsMessageCloseChangeHeight];
        }
    }
}

- (void)copyExpressNum {
    JXALogMsg(@"复制快递单号");
    if ([self.delegate respondsToSelector:@selector(copyExpressNum)]) {
        [self.delegate copyExpressNum];
    }
}

// 实现事件处理方法
- (void)labelTapped:(UITapGestureRecognizer *)gesture {
    UILabel *tappedLabel = (UILabel *)gesture.view;
    JXALogMsg(@"标签被点击: %@", tappedLabel.text);
    
    // 在这里添加点击后的处理逻辑
    // 例如改变标签文本、显示弹窗等
    [self copyExpressNum];
}
@end
