//
//  JXBubbleView+satisfield.h
//  JXUIKit
//
//  Created by tangsonghui on 2018/12/26.
//  Copyright © 2018年 DY. All rights reserved.
//

#import "JXBubbleView.h"

NS_ASSUME_NONNULL_BEGIN

@interface JXBubbleView (satisfield)
- (void)setupSatisfieldTextBubbleView;
//- (void)setupSatisfieldTextBubbleViewWithMessage:(JXMessage *)message;

- (void)updateSatisfieldTextMargin:(UIEdgeInsets)margin;
@end

NS_ASSUME_NONNULL_END
