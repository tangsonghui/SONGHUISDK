//
//  JXThreeInOneCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/3/24.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXThreeInOneCell.h"
#import "JXSDKHelper.h"

@implementation JXThreeInOneCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (UILabel *)threeInOnenameLabel {
    if (!_threeInOnenameLabel) {
        _threeInOnenameLabel = [[UILabel alloc] init];
        _threeInOnenameLabel.font = [UIFont systemFontOfSize:15.f];
        _threeInOnenameLabel.numberOfLines = 0;
        _threeInOnenameLabel.textAlignment = NSTextAlignmentCenter;
        _threeInOnenameLabel.textColor = [UIColor hexColor:@"#202020"];
        [self.contentView addSubview:_threeInOnenameLabel];
    }
    return _threeInOnenameLabel;
}

- (UIImageView *)threeInOneImageView {
    if (!_threeInOneImageView) {
        _threeInOneImageView = [[UIImageView alloc] init];
        [self.contentView addSubview:_threeInOneImageView];
        _threeInOneImageView.backgroundColor = [UIColor clearColor];
        _threeInOneImageView.image = JXChatImage(@"drop");
//        _threeInOneImageView.layer.cornerRadius = 5/2;
//        _threeInOneImageView.layer.masksToBounds = YES;
    }
    return _threeInOneImageView;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    
    self.threeInOneImageView.frame = CGRectMake(20, (24-5)/2, 5, 5);
    self.threeInOnenameLabel.frame= CGRectMake(20+5+10, (24-20)/2, self.contentView.jx_width-35-20, 20);
//    _threeInOneImageView.layer.cornerRadius = 5/2;
//    _threeInOneImageView.layer.masksToBounds = YES;
}

@end
