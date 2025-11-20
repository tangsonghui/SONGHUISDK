//
//  JXSmallAudioCallView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/28.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXSmallAudioCallView.h"
#import "JXSDKHelper.h"
@implementation JXSmallAudioCallView

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self setupSubviews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {

        [self setupSubviews];
    }
    return self;
}

- (void)setupSubviews {
    self.backgroundColor = [UIColor whiteColor];
    [self addSubview:self.callImageView];
    [self addSubview:self.timeLabel];
    //callImageView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callImageView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:5]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callImageView
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callImageView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:25]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.callImageView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:25]];
    //timeLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.callImageView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:5]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                     attribute:NSLayoutAttributeCenterX
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeCenterX
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:20]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.timeLabel
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:80]];
}
- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.textAlignment = NSTextAlignmentCenter;
        _timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _timeLabel.textColor = [UIColor blackColor];
        _timeLabel.font = [UIFont systemFontOfSize:15.f];
        _timeLabel.userInteractionEnabled = YES;
    }
    return _timeLabel;
}

- (UIImageView *)callImageView {
    if (!_callImageView) {
        _callImageView = [[UIImageView alloc] initWithImage:JXChatImage(@"telephone")];
        _callImageView.backgroundColor = [UIColor clearColor];
        _callImageView.translatesAutoresizingMaskIntoConstraints = NO;
        _callImageView.userInteractionEnabled = YES;
    }
    return _callImageView;
}
@end
