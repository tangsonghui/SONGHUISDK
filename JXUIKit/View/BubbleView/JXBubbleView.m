//
//  JXBubbleView.m
//

#import "JXBubbleView.h"

#import "JXBubbleView+Image.h"
#import "JXBubbleView+Location.h"
#import "JXBubbleView+Text.h"
#import "JXBubbleView+Voice.h"
#import "JXHotquestionCell.h"
#import "JXThreeInOneCell.h"


@interface JXBubbleView ()

@property(nonatomic) NSLayoutConstraint *marginTopConstraint;
@property(nonatomic) NSLayoutConstraint *marginBottomConstraint;
@property(nonatomic) NSLayoutConstraint *marginLeftConstraint;
@property(nonatomic) NSLayoutConstraint *marginRightConstraint;

@end

@implementation JXBubbleView

@synthesize margin = _margin;

- (instancetype)initWithMargin:(UIEdgeInsets)margin isSender:(BOOL)isSender {
    if (self = [super init]) {
        _isSender = isSender;
        _margin = margin;

        _marginConstraints = [NSMutableArray array];
    }

    return self;
}

#pragma mark - Setup Constraints

- (void)_setupBackgroundImageViewConstraints {
    [self addConstraint:[NSLayoutConstraint constraintWithItem:_backgroundImageView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:_backgroundImageView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:_backgroundImageView
                                                     attribute:NSLayoutAttributeCenterY
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterY
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:_backgroundImageView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:_backgroundImageView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:0]];
}

#pragma mark - getter

- (UIImageView *)backgroundImageView {
    if (_backgroundImageView == nil) {
        _backgroundImageView = [[UIImageView alloc] init];
        _backgroundImageView.translatesAutoresizingMaskIntoConstraints = NO;
        _backgroundImageView.userInteractionEnabled = YES;
        _backgroundImageView.backgroundColor = [UIColor clearColor];
        [self addSubview:_backgroundImageView];
        [self _setupBackgroundImageViewConstraints];
    }

    return _backgroundImageView;
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.hotQuessionTableView) {
        return self.showHotQuessions.count;
    } else if (tableView == self.threeInoneTableView) {
        return self.showHotQuessions.count;
    } else if (tableView == self.ordersTableView) {
        //107*3
        CGFloat lal = self.message.afterSalesInfo.count;
        if (self.message.type == JXMessageTypeAfterSalesOrderRobot) {
            lal = self.message.afterSalesInfo.count;
        } else if (self.message.type == JXMessageTypePreSalesMallOrdersRobot) {
            lal = self.message.orderItems.count;
        } else {
            lal = self.message.afterSalesInfo.count;
        }
        
        if (lal > 3) {
            lal = 3;
        }
        return lal;
    } else if (tableView == self.oneOrderTableView) {
        return 1;
    } else if (tableView == self.logisticsInfoTableView) {
        JXALogMsg(@"物流行数=%zd",self.message.orderLogisticDetailHisOutputVOS.count);
        return self.message.orderLogisticDetailHisOutputVOS.count;
    }
    return self.showHotQuessions.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.hotQuessionTableView) {
        static NSString *cellId = @"JXHotquestionCell";
        JXHotquestionCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
        if (cell == nil) {
            cell = [[JXHotquestionCell alloc] initWithStyle:UITableViewCellStyleDefault
                                          reuseIdentifier:cellId];
        }
        cell.accessoryType = UITableViewCellAccessoryNone;
        NSString *text = [self.showHotQuessions objectAtIndex:indexPath.row];
       
      
        
        cell.nameLabel.text = text;
        cell.nameLabel.numberOfLines = 0;
        cell.nameLabel.font = [UIFont systemFontOfSize:15];
        cell.nameLabel.textAlignment = NSTextAlignmentLeft;
        if (self.message.isOrderGrayed) {
            // 加载自定义图片
            UIImage *customImage = JXChatImage(@"arr04");
            cell.itemImageView.image = customImage;
            cell.nameLabel.textColor = [[UIColor hexColor:@"#202020"] colorWithAlphaComponent:0.5];
            cell.backgroundColor = [[UIColor hexColor:@"#F7F8F9"] colorWithAlphaComponent:0.5];
            cell.userInteractionEnabled = NO;
        } else {
            // 加载自定义图片
            UIImage *customImage = JXChatImage(@"arr03");
            cell.itemImageView.image = customImage;
            cell.nameLabel.textColor = [UIColor hexColor:@"#202020"];
            cell.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
            cell.userInteractionEnabled = YES;
        }
       
        return cell;
    } else if (tableView == self.threeInoneTableView) {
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
    }else if (tableView == self.ordersTableView) {
        if (self.message.type == JXMessageTypeAfterSalesOrderRobot) {//售后订单
            static NSString *cellId = @"JXProductOrderCell";
            JXProductOrderCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
            if (cell == nil) {
                cell = [[JXProductOrderCell alloc] initWithStyle:UITableViewCellStyleDefault
                                              reuseIdentifier:cellId];
            }
           
            NSDictionary *order = [self.message.afterSalesInfo objectAtIndex:indexPath.row];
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
           
    //        // 判断是否隐藏分割线
             BOOL isLastRow = (indexPath.row == [tableView numberOfRowsInSection:indexPath.section] - 1);
             cell.shouldHideSeparator = isLastRow;
            
            BOOL isSendOrder = NO;
            id istouch =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isSendOrder_%@",self.message.messageId]];
            
            if ([istouch isKindOfClass:[NSNumber class]]) {
                isSendOrder = [istouch boolValue];
            }
            
            if (isSendOrder || self.message.isOrderGrayed) {
                cell.sendBtn.userInteractionEnabled = NO;
                cell.oddNumbersLabel.textColor = [[UIColor hexColor:@"#202020"] colorWithAlphaComponent:0.5];
                cell.orderContentLabel.textColor = [[UIColor hexColor:@"#202020"] colorWithAlphaComponent:0.5];
                cell.orderStatusLabel.textColor = [[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5];
                cell.timeLabel.textColor = [[UIColor hexColor:@"#7C7C7C"]colorWithAlphaComponent:0.5] ;
                cell.separatorView.backgroundColor = [UIColor hexColor:@"#ebebec"];
                cell.sendBtn.layer.borderColor = [UIColor hexColor:@"#ebebec"].CGColor;
                 [cell.sendBtn setTitleColor:[[UIColor hexColor:@"#000000"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
                self.ConsultmoreBtn.userInteractionEnabled = NO;
                [self.ConsultmoreBtn setTitleColor:[[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
                [self.ConsultmoreBtn setImage:JXChatImage(@"arr04") forState:UIControlStateNormal];
                
            }
            return cell;
        } else if (self.message.type == JXMessageTypePreSalesMallOrdersRobot) {//售前订单
            static NSString *cellId = @"JXProductPreSalesOrderCell";
            JXProductPreSalesOrderCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
            if (cell == nil) {
                cell = [[JXProductPreSalesOrderCell alloc] initWithStyle:UITableViewCellStyleDefault
                                              reuseIdentifier:cellId isHiddenSendBtn:NO];
            }
           
            NSDictionary *order = [self.message.orderItems objectAtIndex:indexPath.row];
            NSString *orderId = order[@"orderId"];
            NSString *orderStatus = order[@"orderStatus"];
            NSString *goodsName = order[@"goodsName"];
            
            
            cell.delegate = self;
            cell.order = order;
            cell.oddNumbersLabel.text = [NSString stringWithFormat:@"订单号:%@",orderId];
            cell.orderContentLabel.text = goodsName;
            cell.orderStatusLabel.text = [NSString stringWithFormat:@"订单状态:%@",orderStatus];
//            cell.oddNumbersLabel.text = @"订单号:20241104205615872182024110411";
//            cell.orderContentLabel.text = @"纽曼Q9骨传导概念开放式蓝牙耳机无线黑色";
//            cell.orderStatusLabel.text = @"订单状态:已完成";
           
    //        // 判断是否隐藏分割线
             BOOL isLastRow = (indexPath.row == [tableView numberOfRowsInSection:indexPath.section] - 1);
             cell.shouldHideSeparator = isLastRow;
            
            
            BOOL isSendOrder = NO;
            id istouch =  [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"isSendOrder_%@",self.message.messageId]];
            
            if ([istouch isKindOfClass:[NSNumber class]]) {
                isSendOrder = [istouch boolValue];
            }
            
            if (isSendOrder || self.message.isOrderGrayed) {
                cell.sendBtn.userInteractionEnabled = NO;
                cell.oddNumbersLabel.textColor = [[UIColor hexColor:@"#202020"] colorWithAlphaComponent:0.5];
                cell.orderContentLabel.textColor = [[UIColor hexColor:@"#202020"] colorWithAlphaComponent:0.5];
                cell.orderStatusLabel.textColor = [[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5];
                cell.separatorView.backgroundColor = [UIColor hexColor:@"#ebebec"];
                cell.sendBtn.layer.borderColor = [UIColor hexColor:@"#ebebec"].CGColor;
                 [cell.sendBtn setTitleColor:[[UIColor hexColor:@"#000000"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
                self.ConsultmoreBtn.userInteractionEnabled = NO;
                [self.ConsultmoreBtn setTitleColor:[[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
                [self.ConsultmoreBtn setImage:JXChatImage(@"arr04") forState:UIControlStateNormal];
                
            }
            return cell;
        } else {
            return nil;
        }
        
    } else if (tableView == self.oneOrderTableView) {
        if (self.message.type == JXMessageTypeAfterSalesOneOrder) {//售后访客发的一个订单
            static NSString *cellId = @"JXProductOrderCell";
            JXProductOrderCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
            if (cell == nil) {
                cell = [[JXProductOrderCell alloc] initWithStyle:UITableViewCellStyleDefault
                                              reuseIdentifier:cellId];
            }
            NSDictionary *yxQuestions = self.message.yxQuestions;
            NSDictionary *otherData = yxQuestions[@"otherData"];
            NSString *status = otherData[@"status"];
            NSString *goodsName = otherData[@"goodsName"];
            NSString *applyTime = otherData[@"applyTime"];
            NSString *content = yxQuestions[@"content"];
            NSString *originalString = content;
            NSString *targetString = nil;

            // 1. 按","分割字符串
            NSArray *components = [originalString componentsSeparatedByString:@","];
            if (components.count >= 2) {
                NSString *secondComponent = components[1]; // "商品:1220250526160112465390"
                
                // 2. 按":"分割获取后半部分
                NSArray *subComponents = [secondComponent componentsSeparatedByString:@":"];
                if (subComponents.count >= 2) {
                    targetString = subComponents[1];
                }
            }
            
            cell.oddNumbersLabel.text = [NSString stringWithFormat:@"售后单号:%@",targetString];
            cell.orderContentLabel.text = goodsName;
            cell.timeLabel.text = [NSString stringWithFormat:@"申请时间:%@",applyTime];
            cell.orderStatusLabel.text = [NSString stringWithFormat:@"售后状态:%@",status];
            cell.delegate = self;
//            cell.oddNumbersLabel.text = @"售后单号:20241104205615872182024110411";
            cell.sendBtn.hidden = YES;
           
    //        // 判断是否隐藏分割线
             BOOL isLastRow = (indexPath.row == [tableView numberOfRowsInSection:indexPath.section] - 1);
             cell.shouldHideSeparator = isLastRow;
            return cell;
        } else if (self.message.type == JXMessageTypePreSalesMallOneOrder) {//售前访客发的一个订单
            static NSString *cellId = @"JXProductPreSalesOrderCell";
            JXProductPreSalesOrderCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
            if (cell == nil) {
                cell = [[JXProductPreSalesOrderCell alloc] initWithStyle:UITableViewCellStyleDefault
                                              reuseIdentifier:cellId isHiddenSendBtn:YES];
            }
           
            NSDictionary *yxQuestions = self.message.yxQuestions;
            NSDictionary *otherData = yxQuestions[@"otherData"];
            NSString *status = otherData[@"orderStatus"];
            NSString *goodsName = otherData[@"goodsName"];
          
            NSString *content = yxQuestions[@"content"];
            NSString *originalString = content;
            NSString *targetString = nil;

            // 1. 按","分割字符串
            NSArray *components = [originalString componentsSeparatedByString:@","];
            if (components.count >= 2) {
                NSString *secondComponent = components[0]; //
                
                // 2. 按":"分割获取后半部分
                NSArray *subComponents = [secondComponent componentsSeparatedByString:@":"];
                if (subComponents.count >= 2) {
                    targetString = subComponents[1];
                }
            }
            
            cell.delegate = self;
            cell.oddNumbersLabel.text = [NSString stringWithFormat:@"订单号:%@",targetString];
            cell.orderContentLabel.text = goodsName;
            cell.orderStatusLabel.text = [NSString stringWithFormat:@"订单状态:%@",status];
            cell.sendBtn.hidden = YES;
           
    //        // 判断是否隐藏分割线
             BOOL isLastRow = (indexPath.row == [tableView numberOfRowsInSection:indexPath.section] - 1);
             cell.shouldHideSeparator = isLastRow;
            return cell;
        } else {
            return nil;
        }
       
    } else if (tableView == self.logisticsInfoTableView) {
        static NSString *cellId = @"JXLogisticsCell";
        JXLogisticsCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId forIndexPath:indexPath];
        if (cell == nil) {
            cell = [[JXLogisticsCell alloc] initWithStyle:UITableViewCellStyleDefault
                                          reuseIdentifier:cellId];
        }
       
        NSDictionary *logistic = [self.message.orderLogisticDetailHisOutputVOS objectAtIndex:indexPath.row];
        NSString *time = logistic[@"time"];
        NSString *info = logistic[@"info"];
        if (indexPath.row != 0) {
            cell.dotView.image = JXChatImage(@"grayyuan");
        } else {
            cell.dotView.image = JXChatImage(@"blueyuan");
        }
        
        if (indexPath.row == self.message.orderLogisticDetailHisOutputVOS.count - 1) {
            cell.lineLabel.hidden = YES;
        }
      

        cell.dateLabel.text = time;
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
           paragraphStyle.lineSpacing = 4; // 设置行间距
        // 创建属性字符串
            NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:info];
            [attributedText addAttribute:NSParagraphStyleAttributeName
                                   value:paragraphStyle
                                   range:NSMakeRange(0, info.length)];
        [attributedText
         addAttribute:NSFontAttributeName
         value:[UIFont systemFontOfSize:10]
         range:NSMakeRange(0, [attributedText.string length])];
        UIColor *color = [UIColor hexColor:@"#7C7C7C"];
        [attributedText addAttribute:NSForegroundColorAttributeName
                                       value:color
                            range:NSMakeRange(0, [attributedText.string length])];
        [attributedText addAttribute:NSDocumentTypeDocumentAttribute
                                       value:NSHTMLTextDocumentType
                            range:NSMakeRange(0, [attributedText.string length])];
      
          
        
       
        
        [cell.infoLabel setAttributedText:nil];
        [cell.infoLabel setAttributedText:attributedText];
//        cell.infoLabel.text = info;
       
    
        return cell;
    } else {
        return nil;
    }
    
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (tableView == self.ordersTableView || tableView == self.oneOrderTableView || tableView == self.logisticsInfoTableView) {
        return;
    }
    
    
    NSString *text = [self.showHotQuessions objectAtIndex:indexPath.row];
    JXALogMsg(@"text=%@",text);

    if (self.message.type == JXMessageTypeGuessYouAsk) {
        //判断有没有uuid
        NSDictionary *cbdata = self.message.cbData;
        NSString *uuid = cbdata[@"uuid"];
        if (uuid.length) {
            //
            NSMutableDictionary *finalDic = [NSMutableDictionary dictionary];
            NSArray *options = self.message.options;
            NSDictionary *optionItem = [options objectAtIndex:indexPath.row];
            
            [finalDic setObject:text forKey:@"msg"];
            
            NSMutableDictionary *yxQuestions = [NSMutableDictionary dictionary];
            NSDictionary *configData = @{@"answerType":optionItem[@"answerType"],
                                         @"optionIndex":optionItem[@"optionIndex"],
                                         @"uuid":uuid,
                                         @"optionName":optionItem[@"optionName"]};
            [yxQuestions setObject:text forKey:@"content"];
            [yxQuestions setObject:@"text" forKey:@"contentType"];
            [yxQuestions setObject:@"ans.questionCard" forKey:@"actionType"];
            [yxQuestions setObject:configData forKey:@"configData"];

            
            [finalDic setObject:yxQuestions forKey:@"yxQuestions"];
            
            
            
            if ([self.delegate respondsToSelector:@selector(guessYouAskSelectGuessItemWithDic:)]) {
                [self.delegate guessYouAskSelectGuessItemWithDic:finalDic];
            }
        } else {
            if ([self.delegate respondsToSelector:@selector(hotQuessionSelctedText:)]) {
                [self.delegate hotQuessionSelctedText:text];
            }
        }
        
    } else {
        if ([self.delegate respondsToSelector:@selector(hotQuessionSelctedText:)]) {
            [self.delegate hotQuessionSelctedText:text];
        }
    }
    
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.hotQuessionTableView) {
        //张超 0417 修改热门问题中 如果内容是多行，只显示一行的bug
        NSString *text = [self.showHotQuessions objectAtIndex:indexPath.row];

        // 定义字体和边距
            UIFont *font = [UIFont systemFontOfSize:15];
            CGFloat horizontalPadding = 20; // 左右边距 10*2
            CGFloat verticalPadding = 38;   // 上下边距 19*2
        // 计算文本行间距

            // 计算文本高度
            CGSize constraint = CGSizeMake(tableView.bounds.size.width - horizontalPadding, CGFLOAT_MAX);
            CGRect rect = [text boundingRectWithSize:constraint
                                             options:NSStringDrawingUsesLineFragmentOrigin
                                          attributes:@{NSFontAttributeName: font}
                                             context:nil];
        JXALogMsg(@"ceil(rect.size.height)=%f",ceil(rect.size.height));
        JXALogMsg(@"ceil(rect.size.height)=%f",ceil(rect.size.height)+ verticalPadding);
            return ceil(rect.size.height) + verticalPadding;

//        return 56;
    } else if (tableView == self.threeInoneTableView) {
//        return 32;
        return 24;
    }else if (tableView == self.ordersTableView || tableView == self.oneOrderTableView) {
        if (self.message.type == JXMessageTypeAfterSalesOrderRobot) {
            return 107;
        } else if (self.message.type == JXMessageTypePreSalesMallOrdersRobot) {
            return 88;
        } else if (self.message.type == JXMessageTypeAfterSalesOneOrder) {
            return 107;
        } else if (self.message.type == JXMessageTypePreSalesMallOneOrder) {
            return 88;
        } else {
            return 107;
        }
       
    } else if (tableView == self.logisticsInfoTableView) {
      
//                return 70;
        return UITableViewAutomaticDimension;
//        NSArray *array = self.message.orderLogisticDetailHisOutputVOS;
//        CGFloat width = [UIScreen mainScreen].bounds.size.width;
//        CGFloat bubbleMaxWidth = width - (45 + 10 + 20 +20);
//        CGFloat wuliububbleMaxWidth = bubbleMaxWidth - 12 * 4;
//        JXALogMsg(@"wuliububbleMaxWidth=%lf",wuliububbleMaxWidth);
//        NSDictionary *logistic = [array objectAtIndex:indexPath.row];
//        NSString *info = logistic[@"info"];
//        
//            
//            NSDictionary *attributes = @{NSFontAttributeName : [UIFont systemFontOfSize:15]};
//            CGRect rect =  [info boundingRectWithSize:CGSizeMake(wuliububbleMaxWidth, CGFLOAT_MAX)
//                                              options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
//                                           attributes:attributes
//                                              context:nil];
//        return  (12+18+12+rect.size.height);
        
            } else {
        return 56;
    }
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.logisticsInfoTableView) {
      
                return 100;

            }
    return 100; // 预估高度，可根据实际调整
}

#pragma mark-JXProductOrderCellDelegate
- (void)sendOrder:(NSDictionary *)order {
    if (self.message.messageId) {
           [[NSUserDefaults standardUserDefaults] setObject:@1
                                                     forKey:[NSString stringWithFormat:@"isSendOrder_%@",self.message.messageId]
            ];
           [[NSUserDefaults standardUserDefaults] synchronize];
       }
    self.ConsultmoreBtn.userInteractionEnabled = NO;
    [self.ConsultmoreBtn setTitleColor:[[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
    [self.ConsultmoreBtn setImage:JXChatImage(@"arr04") forState:UIControlStateNormal];
    [self.ordersTableView reloadData];
    
    if ([self.delegate respondsToSelector:@selector(sendOrder:)]) {
        [self.delegate sendOrder:order];
    }
}
#pragma mark-JXProductPreSalesOrderCellDelegate
- (void)sendPreSalesOrder:(NSDictionary *)order {
    if (self.message.messageId) {
           [[NSUserDefaults standardUserDefaults] setObject:@1
                                                     forKey:[NSString stringWithFormat:@"isSendOrder_%@",self.message.messageId]
            ];
           [[NSUserDefaults standardUserDefaults] synchronize];
       }
    self.ConsultmoreBtn.userInteractionEnabled = NO;
    [self.ConsultmoreBtn setTitleColor:[[UIColor hexColor:@"#7C7C7C"] colorWithAlphaComponent:0.5] forState:UIControlStateNormal];
    [self.ConsultmoreBtn setImage:JXChatImage(@"arr04") forState:UIControlStateNormal];
    [self.ordersTableView reloadData];
    if ([self.delegate respondsToSelector:@selector(sendPreSalesOrder:)]) {
        [self.delegate sendPreSalesOrder:order];
    }
}

@end
