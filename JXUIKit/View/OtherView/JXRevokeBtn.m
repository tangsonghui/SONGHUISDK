//
//  JXRevokeBtn.m
//  JXUIKit
//
//  Created by tangsonghui on 2022/6/10.
//  Copyright © 2022 DY. All rights reserved.
//

#import "JXRevokeBtn.h"

@implementation JXRevokeBtn

// 内部图片的frame
- (CGRect)imageRectForContentRect:(CGRect)contentRect
{
    CGFloat imageW = contentRect.size.width *0.7;
    CGFloat imageH = contentRect.size.height *0.7;
    return CGRectMake((contentRect.size.width -imageW)/2, 0, imageW, imageH);
}


// 内部文字的frame
- (CGRect)titleRectForContentRect:(CGRect)contentRect
{
    CGFloat titleY = contentRect.size.height *0.5;
    CGFloat titleW = contentRect.size.width;
    CGFloat titleH = contentRect.size.height - titleY;
    return CGRectMake(0, titleY, titleW, titleH);
}





- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // 图标居中
        self.imageView.contentMode = UIViewContentModeCenter;
        // 文字居中
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
      
    }
    return self;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
