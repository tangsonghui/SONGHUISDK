//
//  SHVideoView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/1/18.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SHVideoView : UIView
- (instancetype)initWithOutgoing:(NSString *)name;

- (instancetype)initWithIncoming:(NSString *)name;

- (void)setup;
@end

NS_ASSUME_NONNULL_END
