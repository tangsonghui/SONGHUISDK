//
//  JXRestartView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/4/1.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXRestartView.h"
#import "JXSDKHelper.h"
#import <CoreText/CoreText.h>

@implementation JXRestartView

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        [self setupSubviews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {

        self.backgroundColor = [UIColor whiteColor];
        [self setupSubviews];
    }
    return self;
}

- (void)removeFromSuperview {
    [super removeFromSuperview];
}

- (void)setupSubviews {
    [self addSubview:self.backView];
    [self addSubview:self.sendBtn];
    
    // backView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
//    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
//                                                     attribute:NSLayoutAttributeBottom
//                                                     relatedBy:NSLayoutRelationEqual
//                                                        toItem:self
//                                                     attribute:NSLayoutAttributeBottom
//                                                    multiplier:1
//                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:80]];
    
    
    
    
    // sendBtn
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:-20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.sendBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];

    
  
    
   
}



#pragma mark -初始化
- (UIView *)backView {
    if (!_backView) {
        _backView = [[UIView alloc] init];
        [_backView setBackgroundColor:[UIColor whiteColor]];
        _backView.translatesAutoresizingMaskIntoConstraints = NO;
       
    }
    return _backView;
}


- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _sendBtn.translatesAutoresizingMaskIntoConstraints = NO;
        _sendBtn.layer.masksToBounds = YES;
        _sendBtn.layer.cornerRadius = 4.0;
//        _sendBtn.backgroundColor = [UIColor hexColor:@"#F7F8F9"];
        _sendBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
        _sendBtn.titleLabel.textAlignment = NSTextAlignmentRight;
        [_sendBtn setTitle:@"重新开始会话" forState:UIControlStateNormal];
//        [_sendBtn setImage:JXChatImage(@"restartsession") forState:UIControlStateNormal];
        [_sendBtn setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
        _sendBtn.layer.masksToBounds = YES;
        _sendBtn.layer.cornerRadius = 20;
        //设置边框宽度
        _sendBtn.layer.borderWidth = 1.5;
        //设置边框颜色
        _sendBtn.layer.borderColor = [UIColor hexColor:@"#202020"].CGColor;
        
        [_sendBtn addTarget:self
                          action:@selector(send)
                forControlEvents:UIControlEventTouchUpInside];
    }
    return _sendBtn;
}

#pragma mark -调用方法
- (void)send {
    if ([self.delegate respondsToSelector:@selector(restartSession)]) {
        [self.delegate restartSession];
    }
    [self close];
}

- (void)close {
    [UIView animateWithDuration:0.25
            animations:^{
                self.alpha = 1;
            }
            completion:^(BOOL finished) {
        self.hidden = YES;
        [self removeFromSuperview];
            }];
}

@end
