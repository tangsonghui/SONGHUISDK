//
//  JXBubbleView+LeaveMessage.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/21.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXBubbleView.h"

NS_ASSUME_NONNULL_BEGIN

@interface JXBubbleView (LeaveMessage)
- (void)setupLeaveMessageBubbleViewWithIsSender:(BOOL)isSender;

- (void)updateLeaveMessageMargin:(UIEdgeInsets)margin WithIsSender:(BOOL)isSender;
@end

NS_ASSUME_NONNULL_END
