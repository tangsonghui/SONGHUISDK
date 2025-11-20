//
//  VideoAndVoiceCustomView.m
//  mcs_user
//
//  Created by 张超 on 2025/4/21.
//  Copyright © 2025 jiaxin. All rights reserved.
//


#import "VideoAndVoiceCustomView.h"
#import "JXSDKHelper.h"

@interface VideoAndVoiceCustomView()
@property (nonatomic, strong) NSString *sensitiveWord;

@end

@implementation VideoAndVoiceCustomView

- (instancetype)initWithSensitiveWord:(NSString *)word frame:(CGRect)frame{
    
    self = [super initWithFrame:frame];
    if (self) {
        _sensitiveWord = word;

        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor whiteColor];
    self.layer.cornerRadius = 8;
    self.layer.masksToBounds = YES;
    
    // 标题
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 16, self.frame.size.width, 16)];
//    titleLabel.backgroundColor=[UIColor yellowColor];
    titleLabel.text = @"温馨提示";
    titleLabel.font = [UIFont boldSystemFontOfSize:18];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.textColor = [UIColor hexColor:@"#202020"];
    [self addSubview:titleLabel];
    

    // 内容
    UILabel *contentLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 64, self.frame.size.width - 16*2, 24)];
//    contentLabel.text = [NSString stringWithFormat:@"%@",self.sensitiveWord];
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 4; // 设置行高为4，可以根据需要调整
    NSDictionary *attributes = @{NSFontAttributeName: [UIFont systemFontOfSize:14], NSParagraphStyleAttributeName: paragraphStyle};
    NSAttributedString *attributedText = [[NSAttributedString alloc] initWithString:self.sensitiveWord attributes:attributes];
    contentLabel.attributedText = attributedText;
    
    contentLabel.font = [UIFont systemFontOfSize:14];
    contentLabel.numberOfLines = 0;
    contentLabel.textAlignment = NSTextAlignmentCenter;
    contentLabel.textColor = [UIColor hexColor:@"#202020"];
//    contentLabel.backgroundColor = [UIColor redColor];
    [contentLabel sizeToFit];
    contentLabel.frame = CGRectMake(contentLabel.frame.origin.x, contentLabel.frame.origin.y, self.frame.size.width - 32, contentLabel.frame.size.height);
    [self addSubview:contentLabel];
    
 
    

//     按钮容器
    UIView *buttonContainer = [[UIView alloc] initWithFrame:CGRectMake(0, contentLabel.frame.origin.y + contentLabel.frame.size.height +20, self.frame.size.width, 60)];

    // 拒绝按钮
    UIButton *rejectButton = [UIButton buttonWithType:UIButtonTypeSystem];
    rejectButton.frame = CGRectMake(16, 10, (self.frame.size.width - 16*2 -8)/2, 36);
    [rejectButton setTitle:@"拒绝" forState:UIControlStateNormal];
    [rejectButton setTitleColor:[UIColor colorWithRed:0.125 green:0.125 blue:0.125 alpha:1] forState:UIControlStateNormal];
        rejectButton.layer.borderColor = [[UIColor hexColor:@"#202020"] CGColor];
        rejectButton.layer.borderWidth = 1.0;
        rejectButton.layer.cornerRadius = 36/2;
        rejectButton.clipsToBounds = YES;
    rejectButton.titleLabel.font = [UIFont systemFontOfSize:16];
        [rejectButton addTarget:self action:@selector(rejectAction) forControlEvents:UIControlEventTouchUpInside];

    // 接受按钮
    UIButton *acceptButton = [UIButton buttonWithType:UIButtonTypeSystem];
    acceptButton.frame = CGRectMake(16+(self.frame.size.width - 16*2 -8)/2 + 8, 10,(self.jx_width - 16*2 -8)/2, 36);
    [acceptButton setTitle:@"接受" forState:UIControlStateNormal];
        [acceptButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        acceptButton.backgroundColor = [UIColor hexColor:@"#202020"];
        acceptButton.layer.cornerRadius = 36/2;
        acceptButton.clipsToBounds = YES;
    acceptButton.layer.borderColor = [[UIColor hexColor:@"#202020"] CGColor];
    acceptButton.layer.borderWidth = 1.0;
        [acceptButton addTarget:self action:@selector(acceptAction) forControlEvents:UIControlEventTouchUpInside];
    [buttonContainer addSubview:rejectButton];
    [buttonContainer addSubview:acceptButton];
    acceptButton.titleLabel.font = [UIFont systemFontOfSize:16];
    [self addSubview:buttonContainer];
    // 确认按钮
//    UIButton *sureButton = [UIButton buttonWithType:UIButtonTypeSystem];
//    sureButton.frame = CGRectMake(20, contentLabel.frame.origin.y + contentLabel.frame.size.height +20, (self.frame.size.width - 40), 48);
//    [sureButton setTitle:@"确认" forState:UIControlStateNormal];
//    [sureButton setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
//    sureButton.layer.borderColor = [[UIColor colorWithRed:0.125 green:0.125 blue:0.125 alpha:0.8] CGColor];
//    sureButton.layer.borderWidth = 1.0;
//    sureButton.layer.cornerRadius = 48/2;
//    sureButton.clipsToBounds = YES;
//        [sureButton addTarget:self action:@selector(rejectAction) forControlEvents:UIControlEventTouchUpInside];
//    [self addSubview:sureButton];
//    self.frame = CGRectMake(self.frame.origin.x, self.frame.origin.x, self.frame.size.width, 64+contentLabel.frame.size.height + 60);
}

- (void)showInView:(UIView *)view {
    self.center = view.center;
    self.transform = CGAffineTransformMakeScale(0.8, 0.8);
    self.alpha = 0;

    [view addSubview:self];

    [UIView animateWithDuration:0.3 animations:^{
        self.transform = CGAffineTransformIdentity;
        self.alpha = 1;
    }];
}

- (void)rejectAction {
    [self dismiss];
    [self.delegate VideoAndVoicealertView:self didClickButtonAtIndex:0];
}

- (void)acceptAction {
    [self dismiss];
    [self.delegate VideoAndVoicealertView:self didClickButtonAtIndex:1];
}

- (void)dismiss {
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 0;
        self.transform = CGAffineTransformMakeScale(0.8, 0.8);
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end


