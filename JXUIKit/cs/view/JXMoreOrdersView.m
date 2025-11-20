//
//  JXMoreOrdersView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXMoreOrdersView.h"
#import "JXSDKHelper.h"

@interface JXMoreOrdersView ()
@end
@implementation JXMoreOrdersView

/*
 // Only override drawRect: if you perform custom drawing.
 // An empty implementation adversely affects performance during animation.
 - (void)drawRect:(CGRect)rect {
 // Drawing code
 }
 */
- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self setupSubviews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        
        [self setupSubviews];
    }
    return self;
}

- (instancetype)initWithOrdersList:(NSArray *)dataSource
                           delegate:(id<JXMoreOrdersViewDelegate>)delegate
                             frame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.dataSource = dataSource;
        self.userInteractionEnabled = YES;
        [self setupSubviews];
        if (delegate) {
            self.delegate = delegate;
        }

    }
    return self;
}
- (void)setupSubviews {
    _bgView = [[UIView alloc] init];
    _bgView.translatesAutoresizingMaskIntoConstraints = NO;
    _bgView.backgroundColor = [UIColor blackColor];
    _bgView.alpha = 0.5;
    [self addSubview:_bgView];
    
    
    _EView = [[UIView alloc] init];
    _EView.translatesAutoresizingMaskIntoConstraints = NO;
    _EView.backgroundColor = [UIColor whiteColor];
    _EView.layer.masksToBounds = YES;
    _EView.layer.cornerRadius = 10.0;
    [self addSubview:_EView];
    
    self.ordersLabel = [[UILabel alloc] init];
    self.ordersLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.ordersLabel setBackgroundColor:[UIColor clearColor]];
    [self.ordersLabel setTextColor:[UIColor hexColor:@"#202020"]];
    self.ordersLabel.textAlignment = NSTextAlignmentLeft;
    self.ordersLabel.font = [UIFont boldSystemFontOfSize:16];
    self.ordersLabel.userInteractionEnabled = NO;
    [self.EView addSubview:self.ordersLabel];
    self.ordersLabel.numberOfLines = 0;
    self.ordersLabel.text = @"请选择您要咨询的售后订单";
    
    self.ordersTableView = [[UITableView alloc]
                            initWithFrame:CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height)];
    self.ordersTableView.delegate = self;
    self.ordersTableView.dataSource = self;
    self.ordersTableView.showsVerticalScrollIndicator = NO;
    self.ordersTableView.showsHorizontalScrollIndicator = NO;
    [self.EView addSubview:self.ordersTableView];
    self.ordersTableView.userInteractionEnabled = YES;
    self.ordersTableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.ordersTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.ordersTableView.layer.cornerRadius = 8;
    self.ordersTableView.layer.masksToBounds = YES;
    self.ordersTableView.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
    
    
    _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _closeBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [_closeBtn setBackgroundImage:JXChatImage(@"quxiao") forState:UIControlStateNormal];
    _closeBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 0);
    [_closeBtn addTarget:self
                  action:@selector(close)
        forControlEvents:UIControlEventTouchUpInside];
    [self.EView addSubview:_closeBtn];
    
    //bgView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.bgView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    
    //EView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.EView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.EView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.EView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.EView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:537]];
    
    //ordersLabel
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                           attribute:NSLayoutAttributeTop
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.EView
                                                           attribute:NSLayoutAttributeTop
                                                          multiplier:1
                                                            constant:12]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                           attribute:NSLayoutAttributeLeft
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.EView
                                                           attribute:NSLayoutAttributeLeft
                                                          multiplier:1
                                                            constant:20]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                           attribute:NSLayoutAttributeRight
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.EView
                                                           attribute:NSLayoutAttributeRight
                                                          multiplier:1
                                                            constant:-20-18-20]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersLabel
                                                           attribute:NSLayoutAttributeHeight
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:nil
                                                           attribute:NSLayoutAttributeNotAnAttribute
                                                          multiplier:1
                                                            constant:27]];
    
    //closeBtn
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.closeBtn
                                                           attribute:NSLayoutAttributeTop
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.EView
                                                           attribute:NSLayoutAttributeTop
                                                          multiplier:1
                                                            constant:12]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.closeBtn
                                                           attribute:NSLayoutAttributeRight
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.EView
                                                           attribute:NSLayoutAttributeRight
                                                          multiplier:1
                                                            constant:-15]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.closeBtn
                                                           attribute:NSLayoutAttributeHeight
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:nil
                                                           attribute:NSLayoutAttributeNotAnAttribute
                                                          multiplier:1
                                                            constant:30]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.closeBtn
                                                           attribute:NSLayoutAttributeWidth
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:nil
                                                           attribute:NSLayoutAttributeNotAnAttribute
                                                          multiplier:1
                                                            constant:30]];
    
    //ordersTableView
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                           attribute:NSLayoutAttributeTop
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.ordersLabel
                                                           attribute:NSLayoutAttributeBottom
                                                          multiplier:1.0
                                                            constant:12]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                           attribute:NSLayoutAttributeRight
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.EView
                                                           attribute:NSLayoutAttributeRight
                                                          multiplier:1.0
                                                            constant:-20]];
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                           attribute:NSLayoutAttributeLeft
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:self.EView
                                                           attribute:NSLayoutAttributeLeft
                                                          multiplier:1.0
                                                            constant:20]];
    
    [self.EView addConstraint:[NSLayoutConstraint constraintWithItem:self.ordersTableView
                                                           attribute:NSLayoutAttributeHeight
                                                           relatedBy:NSLayoutRelationEqual
                                                              toItem:nil
                                                           attribute:NSLayoutAttributeNotAnAttribute
                                                          multiplier:1
                                                            constant:107*4]];
}




#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"JXProductOrderBigCell";
    JXProductOrderCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[JXProductOrderCell alloc] initWithStyle:UITableViewCellStyleDefault
                                      reuseIdentifier:cellId];
    }
    
    NSDictionary *order = [self.dataSource objectAtIndex:indexPath.row];
    NSString *orderStatusDesc = order[@"orderStatusDesc"];
    NSString *applyTime = order[@"applyTime"];
    
    NSArray *itemVOs = order[@"itemVOs"];
    NSDictionary *orderItem = itemVOs.firstObject;
    NSString *orderItemId = orderItem[@"orderItemId"];
    NSString *goodsName = orderItem[@"goodsName"];
  
    cell.delegate = self;
    cell.oddNumbersLabel.text = [NSString stringWithFormat:@"售后单号:%@",orderItemId];
    cell.orderContentLabel.text = goodsName;
    cell.timeLabel.text = [NSString stringWithFormat:@"申请时间:%@",applyTime];
    cell.orderStatusLabel.text = [NSString stringWithFormat:@"售后状态:%@",orderStatusDesc];
    cell.order = order;
    
//    cell.oddNumbersLabel.text = @"售后单号:20241104205615872182024110411";
//    cell.orderContentLabel.text = @"SL03十万辆用户可买SKU";
//    cell.timeLabel.text = @"申请时间:2024-11-04 20:56:16";
//    cell.orderStatusLabel.text = @"售后状态:用户撤销";
//    cell.delegate = self;
   
        // 判断是否隐藏分割线
         BOOL isLastRow = (indexPath.row == [tableView numberOfRowsInSection:indexPath.section] - 1);
         cell.shouldHideSeparator = isLastRow;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 107;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
}

#pragma mark -close
- (void)close {
    [UIView animateWithDuration:0.25
            animations:^{
                self.alpha = 0;
            }
            completion:^(BOOL finished) {
                [self removeFromSuperview];
            }];
}

#pragma mark - JXProductOrderCellDelegate
- (void)sendOrder:(NSDictionary *)order {
    if (self.message.messageId) {
           [[NSUserDefaults standardUserDefaults] setObject:@1
                                                     forKey:[NSString stringWithFormat:@"isSendOrder_%@",self.message.messageId]
            ];
           [[NSUserDefaults standardUserDefaults] synchronize];
       }

    [UIView animateWithDuration:0.25
            animations:^{
                self.alpha = 0;
            }
            completion:^(BOOL finished) {
                [self removeFromSuperview];
        if ([self.delegate respondsToSelector:@selector(moreViewSendOrder:message:)]) {
            [self.delegate moreViewSendOrder:order message:self.message];
        }
            }];
   
}
@end
