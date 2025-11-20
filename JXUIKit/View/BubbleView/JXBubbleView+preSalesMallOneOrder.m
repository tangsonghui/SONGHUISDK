//
//  JXBubbleView+preSalesMallOneOrder.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView+preSalesMallOneOrder.h"

@implementation JXBubbleView (preSalesMallOneOrder)
- (void)_setupPreSalesMallOneOrderBubbleMarginConstraints {
    [self.marginConstraints removeAllObjects];
   
    
    //oneOrderTableView
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.oneOrderTableView
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.oneOrderTableView
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-12]];
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.oneOrderTableView
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.backgroundImageView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:12]];
   
    [self.marginConstraints addObject:[NSLayoutConstraint constraintWithItem:self.oneOrderTableView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:88]];
    [self addConstraints:self.marginConstraints];
}

- (void)updatePreSalesMallOneOrderMargin:(UIEdgeInsets)margin; {
    //    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
    //        _margin.left == margin.left && _margin.right == margin.right) {
    //        return;
    //    }
    //    _margin = margin;

        [self removeConstraints:self.marginConstraints];
        [self _setupPreSalesMallOneOrderBubbleMarginConstraints];
}

#pragma mark - public

- (void)setupPreSalesMallOneOrderBubbleView {

//    @property(nonatomic, strong) UITableView *oneOrderTableView;
    
    self.oneOrderTableView = [[UITableView alloc]
            initWithFrame:CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height)];
    self.oneOrderTableView.delegate = self;
    self.oneOrderTableView.dataSource = self;
    self.oneOrderTableView.showsVerticalScrollIndicator = NO;
    self.oneOrderTableView.showsHorizontalScrollIndicator = NO;
    [self.backgroundImageView addSubview:self.oneOrderTableView];
    self.oneOrderTableView.userInteractionEnabled = YES;
    self.oneOrderTableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.oneOrderTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.oneOrderTableView.layer.cornerRadius = 8;
    self.oneOrderTableView.layer.masksToBounds = YES;
    self.oneOrderTableView.backgroundColor = [UIColor hexColor:@"#F7F8F9"];

    [self _setupPreSalesMallOneOrderBubbleMarginConstraints];

}
@end
