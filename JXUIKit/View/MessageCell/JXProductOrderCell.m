//
//  JXProductOrderCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXProductOrderCell.h"
#import "JXSDKHelper.h"

@implementation JXProductOrderCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self loadContentView];
    }

    return self;
}

- (void)loadContentView {
    JXALogMsg(@"loadContentView卡片");
    self.backgroundColor = [UIColor clearColor];
    self.userInteractionEnabled = YES;
    
    // 关闭自动转换约束
//           self.contentView.translatesAutoresizingMaskIntoConstraints = NO;
           
           // 初始化单号标签
    _oddNumbersLabel = [[UILabel alloc] init];
    _oddNumbersLabel.numberOfLines = 0;
    _oddNumbersLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _oddNumbersLabel.font = [UIFont systemFontOfSize:10];
    _oddNumbersLabel.textAlignment = NSTextAlignmentLeft;
    _oddNumbersLabel.textColor = [UIColor hexColor:@"#202020"];
    [self.contentView addSubview:_oddNumbersLabel];
           
           // 初始化内容标签
           _orderContentLabel = [[UILabel alloc] init];
           _orderContentLabel.numberOfLines = 0;
           _orderContentLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _orderContentLabel.font = [UIFont boldSystemFontOfSize:12];
    _orderContentLabel.textAlignment = NSTextAlignmentLeft;
    _orderContentLabel.textColor = [UIColor hexColor:@"#202020"];
           [self.contentView addSubview:_orderContentLabel];
           
           // 初始化时间标签
           _timeLabel = [[UILabel alloc] init];
           _timeLabel.numberOfLines = 0;
           _timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _timeLabel.font = [UIFont systemFontOfSize:10];
    _timeLabel.textAlignment = NSTextAlignmentLeft;
    _timeLabel.textColor = [UIColor hexColor:@"#7C7C7C"];
           [self.contentView addSubview:_timeLabel];
           
           // 初始化状态标签
           _orderStatusLabel = [[UILabel alloc] init];
           _orderStatusLabel.numberOfLines = 0;
           _orderStatusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _orderStatusLabel.font = [UIFont systemFontOfSize:10];
    _orderStatusLabel.textAlignment = NSTextAlignmentLeft;
    _orderStatusLabel.textColor = [UIColor hexColor:@"#7C7C7C"];
           [self.contentView addSubview:_orderStatusLabel];
           
           // 初始化发送按钮
    _sendBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _sendBtn.translatesAutoresizingMaskIntoConstraints = NO;
    _sendBtn.layer.masksToBounds = YES;
    _sendBtn.layer.cornerRadius = 7.2;
    _sendBtn.backgroundColor = [UIColor clearColor];
    _sendBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    //设置边框宽度
    _sendBtn.layer.borderWidth = 1;
    //设置边框颜色
    _sendBtn.layer.borderColor = [UIColor hexColor:@"#DEDEDE"].CGColor;
    [_sendBtn setTitle:@"发送" forState:UIControlStateNormal];
    [_sendBtn setTitleColor:[UIColor hexColor:@"#000000"] forState:UIControlStateNormal];
    [_sendBtn addTarget:self
                      action:@selector(send)
            forControlEvents:UIControlEventTouchUpInside];
           [self.contentView addSubview:_sendBtn];
           
           // 初始化分割线视图
           _separatorView = [[UIView alloc] init];
           _separatorView.backgroundColor = [UIColor hexColor:@"#DEDEDE"];
           _separatorView.translatesAutoresizingMaskIntoConstraints = NO;
           [self.contentView addSubview:_separatorView];
           
           // 禁用系统分隔线
           self.separatorInset = UIEdgeInsetsMake(0, CGFLOAT_MAX, 0, 0);
    
    
    // 布局设置
           [self setupConstraints];
}

- (void)setupConstraints {
    // 创建并激活约束
    //_oddNumbersLabel
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_oddNumbersLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeTop
                                                                  multiplier:1.0
                                                                    constant:16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_oddNumbersLabel
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_oddNumbersLabel
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_oddNumbersLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:14]];
    
    //_orderContentLabel
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderContentLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:_oddNumbersLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:4]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderContentLabel
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderContentLabel
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderContentLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:18]];
    
    //_timeLabel
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_timeLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:_orderContentLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:4]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_timeLabel
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_timeLabel
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-16-40-16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_timeLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:15]];
    
    //_orderStatusLabel
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderStatusLabel
                                                                   attribute:NSLayoutAttributeTop
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:_timeLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:4]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderStatusLabel
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderStatusLabel
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-16-40-16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_orderStatusLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:15]];
    
    //_sendBtn
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_sendBtn
                                                                   attribute:NSLayoutAttributeBottom
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:_orderStatusLabel
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:0]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_sendBtn
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_sendBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:40]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_sendBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:27]];
    
    //_separatorView
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_separatorView
                                                                   attribute:NSLayoutAttributeBottom
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeBottom
                                                                  multiplier:1.0
                                                                    constant:0]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_separatorView
                                                                   attribute:NSLayoutAttributeRight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeRight
                                                                  multiplier:1.0
                                                                    constant:-16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_separatorView
                                                                   attribute:NSLayoutAttributeLeft
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:self.contentView
                                                                   attribute:NSLayoutAttributeLeft
                                                                  multiplier:1.0
                                                                    constant:16]];
    [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:_separatorView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:0.6]];
    
//    // 单号标签约束
//    [NSLayoutConstraint activateConstraints:@[
//        [_oddNumbersLabel.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:16],
//        [_oddNumbersLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
//        [_oddNumbersLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
//        [_oddNumbersLabel.heightAnchor constraintEqualToConstant:14]
//    ]];
//
//    // 内容标签约束
//    [NSLayoutConstraint activateConstraints:@[
//        [_orderContentLabel.topAnchor constraintEqualToAnchor:_oddNumbersLabel.bottomAnchor constant:4],
//        [_orderContentLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
//        [_orderContentLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
//        [_oddNumbersLabel.heightAnchor constraintEqualToConstant:18]
//    ]];
//
//    // 时间标签约束
//    [NSLayoutConstraint activateConstraints:@[
//        [_timeLabel.topAnchor constraintEqualToAnchor:_orderContentLabel.bottomAnchor constant:4],
//        [_timeLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
//        [_timeLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16-40-16],
//        [_timeLabel.heightAnchor constraintEqualToConstant:15]
//    ]];
//
//    // 状态标签约束
//    [NSLayoutConstraint activateConstraints:@[
//        [_orderStatusLabel.topAnchor constraintEqualToAnchor:_timeLabel.bottomAnchor constant:4],
//        [_orderStatusLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
//        [_orderStatusLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16-40-16],
//        [_orderStatusLabel.heightAnchor constraintEqualToConstant:15]
//    ]];
//
//    // 发送按钮约束
//    [NSLayoutConstraint activateConstraints:@[
//        [_sendBtn.bottomAnchor constraintEqualToAnchor:_orderStatusLabel.bottomAnchor constant:0],
//        [_sendBtn.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
//        [_sendBtn.widthAnchor constraintEqualToConstant:40],
//        [_sendBtn.heightAnchor constraintEqualToConstant:27]
//    ]];
//
//    // 分割线约束
////    [NSLayoutConstraint activateConstraints:@[
////        [_separatorView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
////        [_separatorView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
////        [_separatorView.topAnchor constraintEqualToAnchor:_orderStatusLabel.bottomAnchor constant:16],
////        [_separatorView.heightAnchor constraintEqualToConstant:1]
////    ]];
//
//    // 分割线约束
//        [NSLayoutConstraint activateConstraints:@[
//            [_separatorView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
//            [_separatorView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
//            [_separatorView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],
//            [_separatorView.heightAnchor constraintEqualToConstant:(0.5)]
//        ]];
//
//        // 内容视图高度约束（确保单元格能自适应内容高度）
//        [NSLayoutConstraint activateConstraints:@[
//            [self.contentView.bottomAnchor constraintGreaterThanOrEqualToAnchor:_orderStatusLabel.bottomAnchor constant:16]
//        ]];
    
}

- (void)setShouldHideSeparator:(BOOL)shouldHideSeparator {
    _shouldHideSeparator = shouldHideSeparator;
    _separatorView.hidden = shouldHideSeparator;
}

- (void)send {
    //发送
    if (_delegate && [_delegate respondsToSelector:@selector(sendOrder:)]) {
        [_delegate sendOrder:self.order];
    }
}


// 重写hitTest方法，让按钮处理点击，其他区域不响应
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *view = [super hitTest:point withEvent:event];
    
    // 如果点击的是按钮或其子视图，返回按钮
    if ([view isDescendantOfView:self.sendBtn]) {
        return view;
    }
    
    // 其他区域不响应点击
    return nil;
}

//- (UILabel *)nameLabel {
//    if (!_nameLabel) {
//        _nameLabel = [[UILabel alloc] init];
//        _nameLabel.font = [UIFont systemFontOfSize:15.f];
//        _nameLabel.numberOfLines = 0;
//        _nameLabel.textAlignment = NSTextAlignmentCenter;
//        _nameLabel.textColor = [UIColor hexColor:@"#202020"];
//        [self.contentView addSubview:_nameLabel];
//    }
//    return _nameLabel;
//}
//
//- (UIImageView *)itemImageView {
//    if (!_itemImageView) {
//        _itemImageView = [[UIImageView alloc] init];
//        [self.contentView addSubview:_itemImageView];
//        _itemImageView.image = JXChatImage(@"arr03");
//        [self.contentView addSubview:_itemImageView];
////        _itemImageView.backgroundColor = [UIColor redColor];
//    }
//    return _itemImageView;
//}
//
////- (void)layoutSubviews {
////    [super layoutSubviews];
////    self.itemImageView.frame = CGRectMake(self.contentView.jx_width-25-10, (56-25)/2, 25, 25);
//////    self.itemImageView.frame = CGRectMake(100, (50-10)/2, 10, 10);
////    self.nameLabel.frame= CGRectMake(20, (56-25)/2, self.contentView.jx_width-50, 50);
////
////
////}
//
//- (void)layoutSubviews {
//    [super layoutSubviews];
//    self.itemImageView.frame = CGRectMake(self.contentView.jx_width-20-10, (56-25)/2, 20, 25);
////    self.itemImageView.frame = CGRectMake(100, (50-10)/2, 10, 10);
//    self.nameLabel.frame= CGRectMake(20, (56-40)/2, self.contentView.jx_width-50, 40);
//}
//
////- (void)layoutSubviews {
////    [super layoutSubviews];
////    self.itemImageView.frame = CGRectMake(self.contentView.jx_width-20-10, (56-20)/2, 20, 20);
//////    self.itemImageView.frame = CGRectMake(100, (50-10)/2, 10, 10);
////    self.nameLabel.frame= CGRectMake(20, (56-40)/2, self.contentView.jx_width-50, 40);
////
////
////}

@end
