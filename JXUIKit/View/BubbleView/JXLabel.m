//
//  JXLabel.m
//  mcs_user
//
//  Created by 张超 on 2025/4/17.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import "JXLabel.h"

@implementation JXLabel

#pragma mark - 初始化方法
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _textPadding = UIEdgeInsetsZero;
    }
    return self;
}

+ (instancetype)labelWithPadding:(UIEdgeInsets)padding {
    JXLabel *label = [[JXLabel alloc] init];
    label.textPadding = padding;
    return label;
}

#pragma mark - 核心绘制逻辑
// 重写文本绘制区域
- (void)drawTextInRect:(CGRect)rect {
    [super drawTextInRect:UIEdgeInsetsInsetRect(rect, self.textPadding)];
}

// 自动计算内容大小（包含内边距）
- (CGSize)intrinsicContentSize {
    CGSize size = [super intrinsicContentSize];
    size.width  += self.textPadding.left + self.textPadding.right;
    size.height += self.textPadding.top + self.textPadding.bottom;
    return size;
}

// 手动计算大小（适配 sizeToFit 等方法）
- (CGSize)sizeThatFits:(CGSize)size {
    CGSize adjustedSize = CGSizeMake(size.width - (self.textPadding.left + self.textPadding.right),
                                     size.height - (self.textPadding.top + self.textPadding.bottom));
    CGSize targetSize = [super sizeThatFits:adjustedSize];
    targetSize.width  += self.textPadding.left + self.textPadding.right;
    targetSize.height += self.textPadding.top + self.textPadding.bottom;
    return targetSize;
}

@end
