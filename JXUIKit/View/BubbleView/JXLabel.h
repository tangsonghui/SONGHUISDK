//
//  JXLabel.h
//  mcs_user
//
//  Created by 张超 on 2025/4/17.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface JXLabel : UILabel

/// 文本内边距（上下左右）
@property (nonatomic) UIEdgeInsets textPadding;

/// 快速创建方法（可选）
+ (instancetype)labelWithPadding:(UIEdgeInsets)padding;

@end

NS_ASSUME_NONNULL_END
