//
//  NMVideoView.h
//  voip_demo
//
//  Created by tangsonghui on 2025/4/22.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NMVideoView : UIView
- (instancetype)initWithOutgoing:(NSString *)name;

- (instancetype)initWithIncoming:(NSString *)name;

- (void)setup;
@end

NS_ASSUME_NONNULL_END
