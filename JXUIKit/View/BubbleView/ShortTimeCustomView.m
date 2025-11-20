//
//  ShortTimeCustomView.m
//  mcs_user
//
//  Created by 张超 on 2025/4/20.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import "ShortTimeCustomView.h"
#import "JXSDKHelper.h"

@implementation ShortTimeCustomView

- (instancetype)initWithMessage:(NSString *)message frame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
        self.messageLabel.text = message;
    }
    return self;
}

- (void)setupUI {
    // 基础配置
    self.backgroundColor = [UIColor hexColor:@"#202020"];
    self.alpha = 0.8;
    self.layer.cornerRadius = 8;
    self.layer.masksToBounds = YES;
//    self.translatesAutoresizingMaskIntoConstraints = NO;
    
    // 图片视图
    UIImage* image = JXChatImage(@"jx_ic_recording_short_hint");
    self.iconImageView = [[UIImageView alloc] initWithImage:image];
    self.iconImageView.frame = CGRectMake(self.frame.size.width/2 -20, 16, 40, 40);

    [self addSubview:self.iconImageView];
    
    // 文字标签
    self.messageLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, self.iconImageView.frame.origin.y + 50, self.frame.size.width, 24)];
    self.messageLabel.textColor = [UIColor whiteColor];
    self.messageLabel.font = [UIFont systemFontOfSize:16];
    self.messageLabel.textAlignment = NSTextAlignmentCenter;
//    _messageLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.messageLabel];
    
    
}

@end
