//
//  JXSendBtn.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXSendBtn.h"

@implementation JXSendBtn

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (void)layoutSubviews {
    [super layoutSubviews];
    
    // 如果没有设置自定义图片大小，使用图片原始大小
    CGSize imageSize = self.customImageSize;
    if (CGSizeEqualToSize(imageSize, CGSizeZero)) {
        imageSize = self.imageView.image.size;
    }
    
    // 获取文字大小
    CGSize titleSize = [self.titleLabel.text sizeWithAttributes:@{NSFontAttributeName: self.titleLabel.font}];
    
    // 计算总宽度
    CGFloat totalWidth = titleSize.width + imageSize.width + self.spacing;
    
    // 调整图片和文字的位置
    self.imageView.frame = CGRectMake(self.bounds.size.width - imageSize.width - (self.bounds.size.width - totalWidth) / 2,
                                      (self.bounds.size.height - imageSize.height) / 2,
                                      imageSize.width,
                                      imageSize.height);
    
    self.titleLabel.frame = CGRectMake((self.bounds.size.width - totalWidth) / 2,
                                      (self.bounds.size.height - titleSize.height) / 2,
                                      titleSize.width,
                                      titleSize.height);
}

@end
