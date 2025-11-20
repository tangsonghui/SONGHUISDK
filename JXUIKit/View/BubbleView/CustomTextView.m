//
//  CustomTextView.m
//  ces
//
//  Created by 张超 on 2025/4/14.
//

// CustomTextView.m
#import "CustomTextView.h"

@implementation CustomTextView

#pragma mark - 禁用系统菜单
- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    self.editable = NO;
    self.selectable = YES;
    self.selectedTextRange = nil;
    self.userInteractionEnabled = YES; // 保持自身交互
    
    // 直接禁用所有系统菜单项
    return NO;
}

#pragma mark - 禁用长按手势（可选）
- (void)addGestureRecognizer:(UIGestureRecognizer *)gesture {
    // 屏蔽长按手势（避免触发系统菜单）
    if ([gesture isKindOfClass:[UILongPressGestureRecognizer class]]) {
        gesture.enabled = YES;
    }
    [super addGestureRecognizer:gesture];
   
}


#pragma mark - 添加点击手势
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        
        // 添加轻点手势
        UILongPressGestureRecognizer *tap = [[UILongPressGestureRecognizer alloc]
                    initWithTarget:self
                            action:@selector(handleTap:)];
                [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)handleTap:(UITapGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        // 触发代理方法
        [self.tapDelegate textViewDidTap:self gesture:gesture]; //张超0513
    }
}

@end
