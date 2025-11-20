//
//  JXBubbleView+preSalesMallOrders.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+preSalesMallOrders.h"

@implementation JXBubbleView (preSalesMallOrders)
- (void)_setupPreSalesMallOrdersBubbleMarginConstraints {
    [self.marginConstraints removeAllObjects];
    //hotQuessionLabel
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:24]];
    
    //ordersTableView
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.ordersLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:12]];
    NSInteger count = self.message.orderItems.count > 3 ? 3 : self.message.orderItems.count;
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:88*count]];
    
    if (self.message.orderItems.count > 3) {
        //ConsultmoreBtn
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ConsultmoreBtn
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.ordersTableView
                                                                       attribute:NSLayoutAttributeBottom
                                                                      multiplier:1.0
                                                                        constant:12-3]];//因为按钮里文字本身就有内边距
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ConsultmoreBtn
                                                                       attribute:NSLayoutAttributeLeft
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeLeft
                                                                      multiplier:1.0
                                                                        constant:12]];
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ConsultmoreBtn
                                                                       attribute:NSLayoutAttributeRight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.backgroundImageView
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:-12]];
        
        [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.ConsultmoreBtn
                                                                       attribute:NSLayoutAttributeHeight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:nil
                                                                       attribute:NSLayoutAttributeNotAnAttribute
                                                                      multiplier:1
                                                                        constant:15]];
    }
 
    
    [self addConstraints:self.marginConstraints];
}

- (void)updatePreSalesMallOrdersMargin:(UIEdgeInsets)margin; {
    //    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
    //        _margin.left == margin.left && _margin.right == margin.right) {
    //        return;
    //    }
    //    _margin = margin;

        [self removeConstraints:self.marginConstraints];
        [self _setupPreSalesMallOrdersBubbleMarginConstraints];
}

#pragma mark - public

- (void)setupPreSalesMallOrdersBubbleView {
//    @property(nonatomic, strong) UILabel *ordersLabel;
//    @property(nonatomic, strong) UITableView *ordersTableView;
//    @property(nonatomic, strong) UIButton *ConsultmoreBtn;
    
    self.ordersLabel = [[UILabel alloc] init];
    self.ordersLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.ordersLabel setBackgroundColor:[UIColor clearColor]];
    [self.ordersLabel setTextColor:[UIColor hexColor:@"#202020"]];
    self.ordersLabel.textAlignment = NSTextAlignmentLeft;
    self.ordersLabel.font = [UIFont boldSystemFontOfSize:16];
    self.ordersLabel.userInteractionEnabled = NO;
    [self.backgroundImageView addSubview:self.ordersLabel];
    self.ordersLabel.numberOfLines = 0;
    self.ordersLabel.text = @"请选择您要咨询的订单";
    
    self.ordersTableView = [[UITableView alloc]
            initWithFrame:CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height)];
    self.ordersTableView.delegate = self;
    self.ordersTableView.dataSource = self;
    self.ordersTableView.showsVerticalScrollIndicator = NO;
    self.ordersTableView.showsHorizontalScrollIndicator = NO;
    [self.backgroundImageView addSubview:self.ordersTableView];
    self.ordersTableView.userInteractionEnabled = YES;
    self.ordersTableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.ordersTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.ordersTableView.layer.cornerRadius = 8;
    self.ordersTableView.layer.masksToBounds = YES;
    self.ordersTableView.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
//    self.ordersTableView.backgroundColor = [UIColor redColor];

    if (self.message.orderItems.count > 3) {
        self.ConsultmoreBtn = [JXSendBtn buttonWithType:UIButtonTypeCustom];
        self.ConsultmoreBtn.translatesAutoresizingMaskIntoConstraints = NO;
        self.ConsultmoreBtn.backgroundColor = [UIColor clearColor];
        self.ConsultmoreBtn.titleLabel.font = [UIFont systemFontOfSize:10];
        self.ConsultmoreBtn.titleLabel.textAlignment = NSTextAlignmentCenter;
        [self.ConsultmoreBtn setTitle:@"咨询更多" forState:UIControlStateNormal];
        [self.ConsultmoreBtn setImage:JXChatImage(@"arr03") forState:UIControlStateNormal];
        [self.ConsultmoreBtn setTitleColor:[UIColor hexColor:@"#7C7C7C"] forState:UIControlStateNormal];
        self.ConsultmoreBtn.spacing = 4; // 设置间距
        self.ConsultmoreBtn.customImageSize = CGSizeMake(15, 15); // 设置图片大小
        [self.ConsultmoreBtn addTarget:self
                                action:@selector(consultMorePreSalesMallOrders:)
                      forControlEvents:UIControlEventTouchUpInside];
        [self.backgroundImageView addSubview:self.ConsultmoreBtn];
    }

    [self _setupPreSalesMallOrdersBubbleMarginConstraints];

}

#pragma mark - UITableViewDataSource
/*
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.showHotQuessions.count;
}

//- (UITableViewCell *)tableView:(UITableView *)tableView
//         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
//    static NSString *cellId = @"UITableHotQuestionViewCell";
//    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
//    if (cell == nil) {
//        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
//                                      reuseIdentifier:cellId];
//    }
//    cell.accessoryType = UITableViewCellAccessoryNone;
//    NSString *text = [self.showHotQuessions objectAtIndex:indexPath.row];
//    // 加载自定义图片
//    UIImage *customImage = JXChatImage(@"arr03");
////        if (customImage) {
//            // 创建 UIImageView 并设置图片
//            UIImageView *customImageView = [[UIImageView alloc] initWithImage:customImage];
//            // 设置自定义视图为单元格的附件视图
//            cell.accessoryView = customImageView;
////        }
//    cell.textLabel.text = text;
//    cell.textLabel.numberOfLines = 1;
//    cell.textLabel.font = [UIFont systemFontOfSize:15];
//    cell.textLabel.textColor = [UIColor hexColor:@"#202020"];
//    cell.textLabel.textAlignment = NSTextAlignmentLeft;
//    cell.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
//    return cell;
//}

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
- (void)consultMorePreSalesMallOrders:(JXMessage *)message {
    JXALogMsg(@"点击咨询更多售前订单");
    if ([self.delegate respondsToSelector:@selector(consultMorePreSalesOrderOrders:)]) {
        [self.delegate consultMorePreSalesOrderOrders:self.message];
    }
   
}

@end
