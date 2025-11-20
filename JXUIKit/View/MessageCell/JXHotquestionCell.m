//
//  JXHotquestionCell.m
//  mcs_user
//
//  Created by tangsonghui on 2025/3/19.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import "JXHotquestionCell.h"
#import "JXSDKHelper.h"

@implementation JXHotquestionCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

//张超 0417 修改热门问题中 如果内容是多行，只显示一行的bug
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // 创建带内边距的 Label
        _nameLabel = [JXLabel labelWithPadding:UIEdgeInsetsMake(10, 15, 10, 15)];
        _nameLabel.numberOfLines = 0;
        _nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
   
        [self.contentView addSubview:_nameLabel];
        //图片样式
        _itemImageView = [[UIImageView alloc] initWithFrame:CGRectMake(self.contentView.jx_width-7, (56-25)/2, 25, 25)];
        _itemImageView.translatesAutoresizingMaskIntoConstraints = NO;
        _itemImageView.userInteractionEnabled = NO;
        
//        self.itemImageView.frame = CGRectMake(self.contentView.jx_width-20-10, (56-25)/2, 25, 25);
        [self.contentView addSubview:_itemImageView];
        _itemImageView.image = JXChatImage(@"arr03");
        [self.contentView addSubview:_itemImageView];
        // 设置 AutoLayout 约束
        [NSLayoutConstraint activateConstraints:@[
            // 上下左右贴边（实际显示内容受 textPadding 影响）
            [_nameLabel.topAnchor constraintEqualToAnchor:self.contentView.topAnchor],
            [_nameLabel.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],
            [_nameLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
            [_nameLabel.trailingAnchor constraintEqualToAnchor:self.itemImageView.trailingAnchor]
        ]];
        
        // 设置_itemImageView  约束
        //hotQuessionTableView
        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.itemImageView
                                                                       attribute:NSLayoutAttributeTop
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.contentView
                                                                       attribute:NSLayoutAttributeTop
                                                                      multiplier:1.0
                                                                        constant:(56-25)/2]];//改430的bug，原值是30现在改为24
        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.itemImageView
                                                                       attribute:NSLayoutAttributeRight
                                                                       relatedBy:NSLayoutRelationEqual
                                                                          toItem:self.contentView
                                                                       attribute:NSLayoutAttributeRight
                                                                      multiplier:1.0
                                                                        constant:-12]];
        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.itemImageView
                                                         attribute:NSLayoutAttributeWidth
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeNotAnAttribute
                                                        multiplier:1
                                                          constant:25]];

        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.itemImageView
                                                         attribute:NSLayoutAttributeHeight
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:nil
                                                         attribute:NSLayoutAttributeNotAnAttribute
                                                        multiplier:1
                                                          constant:25]];
       
        
        // 可选样式设置
        _nameLabel.font = [UIFont systemFontOfSize:15.f];
        _nameLabel.numberOfLines = 0;
        _nameLabel.textAlignment = NSTextAlignmentCenter;
        _nameLabel.textColor = [UIColor hexColor:@"#202020"];
        
       
    }
    return self;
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
