//
//  JXBubbleView+GuessYouAsk.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/3/22.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+GuessYouAsk.h"
#import "JXHotquestionCell.h"


@implementation JXBubbleView (GuessYouAsk)
- (void)_setupGuessYouAskBubbleMarginConstraints {
    [self.marginConstraints removeAllObjects];
    //hotQuessionView
    if (self.hotQuessionView == nil) {
        JXALogMsg(@"进到热点问题");
        return;
    }
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionView
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:18]];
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
                                                      constant:24]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:24]];
    
    //changBtn
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:20]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-6]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:60]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
    
    //hotQuessionLabel
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.textLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:10]];//张超0507 原来是20
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.textLabel
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:12]];
    
//    if ( self.hotQuessions.count <= 5) {//不用显示换一换
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.textLabel
                                                                       attribute:NSLayoutAttributeRight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:-12]];
//    } else {//需要显示换一换
//        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionLabel
//                                                                       attribute:NSLayoutAttributeRight
//                                                                       relatedBy:NSLayoutRelationEqual
//                                                                          toItem:self.changBtn
//                                                                       attribute:NSLayoutAttributeLeft
//                                                                      multiplier:1.0
//                                                                        constant:-12]];
//    }
   
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionLabel
//                                                     attribute:NSLayoutAttributeWidth
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:180]];
    
//    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionLabel
//                                                     attribute:NSLayoutAttributeHeight
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:nil
//                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                    multiplier:1
//                                                      constant:20]];
    

    //changeView
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changeView
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:15]];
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
                                                      constant:40]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.changeView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:16]];
    
    //hotQuessionTableView
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionTableView
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.textLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:10]];//张超0507 原来是20
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionTableView
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionTableView
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:12]];
//    CGFloat height = 56*5 +8;
    
    CGFloat height = 56*(self.hotQuessions.count) +8;
//    if (self.showHotQuessionsCount > 0 && self.showHotQuessionsCount < 5) {
//        JXALogMsg(@"进来吧");
//        height = self.showHotQuessionsCount * 56 + 8;
//    }
//    
//    if (self.hotQuessions.count < 5) {
//        self.showHotQuessionsCount = self.hotQuessions.count;
//    }
    JXALogMsg(@"hotQuessions=%zd,showHotQuessionsCount=%zd",self.hotQuessions.count,self.showHotQuessionsCount);
    JXALogMsg(@"hotQuessionTableViewheight=%f",height);
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.hotQuessionTableView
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
        self.changBtn.hidden = YES;
        self.changeView.hidden = YES;
    }
    
    [self addConstraints:self.marginConstraints];
}

- (void)_setupGuessYouAskBubbleConstraints {
    [self getShowHotQuessionsCount];
    [self _setupGuessYouAskBubbleMarginConstraints];
}

#pragma mark - public

- (void)setupGuessYouAskBubbleView {
    self.hotQuessionView = [[UIImageView alloc] init];
    self.hotQuessionView.translatesAutoresizingMaskIntoConstraints = NO;
    self.hotQuessionView.backgroundColor = [UIColor clearColor];
    [self.backgroundImageView addSubview:self.hotQuessionView];
    self.hotQuessionView.layer.cornerRadius = 10;
    self.hotQuessionView.layer.masksToBounds = YES;
//    [self.hotQuessionView setImage:JXChatImage(@"problem")];
    [self.hotQuessionView setImage:JXChatImage(@"hotspot")];
    self.hotQuessionView.hidden = YES;
    

//    self.hotQuessionLabel = [[UILabel alloc] init];
//    self.hotQuessionLabel.translatesAutoresizingMaskIntoConstraints = NO;
////    [self.hotQuessionLabel setBackgroundColor:[UIColor yellowColor]];
//    [self.hotQuessionLabel setTextColor:[UIColor hexColor:@"#202020"]];
//    self.hotQuessionLabel.textAlignment = NSTextAlignmentLeft;
//    self.hotQuessionLabel.font = [UIFont boldSystemFontOfSize:15];
//    self.hotQuessionLabel.userInteractionEnabled = NO;
//    [self.backgroundImageView addSubview:self.hotQuessionLabel];
//    self.hotQuessionLabel.numberOfLines = 0;
//    self.hotQuessionLabel.text = @"";
//    self.hotQuessionLabel.textContainerInset = UIEdgeInsetsZero;
    
    //文本 张超0507 下面换成textview
    self.textLabel = [[CustomTextView alloc] init];
    self.textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.textLabel.backgroundColor = [UIColor whiteColor];
    [self.textLabel setEditable:NO];
    [self.textLabel setScrollEnabled:NO];
//    self.textLabel.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 7);
    self.textLabel.tintColor = [UIColor hexColor:@"#1C58F6"];
    // 设置文本容器的缩进为 0
    self.textLabel.textContainer.lineFragmentPadding = 0;
    [self.textLabel setTextAlignment:NSTextAlignmentLeft];
    self.textLabel.layer.cornerRadius = 8;
    self.textLabel.layer.masksToBounds = YES;
    [self.backgroundImageView addSubview:self.textLabel];
    self.textLabel.adjustsFontForContentSizeCategory = NO;//禁止字体缩放
    //张超0507 上面换成textview
    
    

    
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
    self.changBtn.titleLabel.font = [UIFont systemFontOfSize:15];
    self.changBtn.titleLabel.textAlignment = NSTextAlignmentRight;
    [self.changBtn setTitle:@"换一换" forState:UIControlStateNormal];
    if (self.message.isOrderGrayed) {
        [self.changBtn setTitleColor:[[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5]  forState:UIControlStateNormal];
        self.changBtn.userInteractionEnabled = NO;
    } else {
        [self.changBtn setTitleColor:[UIColor hexColor:@"#7C7C7C"] forState:UIControlStateNormal];
        self.changBtn.userInteractionEnabled = YES;
    }

    [self.changBtn addTarget:self
                      action:@selector(changeGuessYouAskABatch)
            forControlEvents:UIControlEventTouchUpInside];
    [self.backgroundImageView addSubview:self.changBtn];
    
    self.hotQuessionTableView = [[UITableView alloc]
            initWithFrame:CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height)];
    self.hotQuessionTableView.delegate = self;
    self.hotQuessionTableView.dataSource = self;
    self.hotQuessionTableView.showsVerticalScrollIndicator = NO;
    self.hotQuessionTableView.showsHorizontalScrollIndicator = NO;
    [self.backgroundImageView addSubview:self.hotQuessionTableView];
    self.hotQuessionTableView.userInteractionEnabled = YES;
    self.hotQuessionTableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.hotQuessionTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.hotQuessionTableView.layer.cornerRadius = 10;
    self.hotQuessionTableView.layer.masksToBounds = YES;
    self.hotQuessionTableView.contentInset = UIEdgeInsetsMake(4, 0, 4, 0);
//    UIView *showview = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.hotQuessionTableView.jx_width, 5)];
//    showview.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
//    self.hotQuessionTableView.tableFooterView = showview;
//    self.hotQuessionTableView.tableHeaderView = showview;
    self.hotQuessionTableView.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
    [self _setupGuessYouAskBubbleConstraints];
//    self.hotQuessionTableView.backgroundColor = [UIColor yellowColor];
}

- (void)updateGuessYouAskMargin:(UIEdgeInsets)margin {
//    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
//        _margin.left == margin.left && _margin.right == margin.right) {
//        return;
//    }
//    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupGuessYouAskBubbleConstraints];
}

#pragma mark - UITableViewDataSource
/*
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.showHotQuessions.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"JXHotquestionCell";
    JXHotquestionCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[JXHotquestionCell alloc] initWithStyle:UITableViewCellStyleDefault
                                      reuseIdentifier:cellId];
    }
    cell.accessoryType = UITableViewCellAccessoryNone;
    NSString *text = [self.showHotQuessions objectAtIndex:indexPath.row];
    // 加载自定义图片
    UIImage *customImage = JXChatImage(@"arr03");
    cell.itemImageView.image = customImage;
    cell.nameLabel.text = text;
    cell.nameLabel.numberOfLines = 1;
    cell.nameLabel.font = [UIFont systemFontOfSize:15];
    cell.nameLabel.textColor = [UIColor hexColor:@"#202020"];
    cell.nameLabel.textAlignment = NSTextAlignmentLeft;
    cell.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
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
    return 56;
}
*/
#pragma mark - 方法
- (void)changeGuessYouAskABatch {
    JXALogMsg(@"点击换一换");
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
    [self.hotQuessionTableView reloadData];
    

    
    CGFloat height = subCount * 56;
    self.showHotQuessionsCount = subCount;
    JXALogMsg(@"showHotQuessionsCount=%zd,subCount=%zd",self.showHotQuessionsCount,subCount);
    [self removeConstraints:self.marginConstraints];
    [self _setupGuessYouAskBubbleMarginConstraints];
    
    //显示的数据为subCount
    
    if ([self.delegate respondsToSelector:@selector(guessYouAskShowGuessItems:)]) {
        [self.delegate guessYouAskShowGuessItems:subCount];
    }
}

- (void)getShowHotQuessionsCount {
    if (self.hotQuessions.count < 5) {
        self.showHotQuessionsCount = self.hotQuessions.count;
    }
}
 
@end

