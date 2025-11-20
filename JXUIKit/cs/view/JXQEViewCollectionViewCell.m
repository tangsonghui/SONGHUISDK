//
//  JXQEViewCollectionViewCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/1/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXQEViewCollectionViewCell.h"
#import "JXSDKHelper.h"

@implementation JXQEViewCollectionViewCell
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
//        _titleLabel.backgroundColor = [UIColor whiteColor];
        _titleLabel.textColor = [UIColor hexColor:@"#202020"];
        _titleLabel.numberOfLines = 1;
        _titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _titleLabel.font = JXSystemFont(15.0);
        _titleLabel.layer.masksToBounds = YES;
        _titleLabel.layer.cornerRadius = 8;
        _titleLabel.backgroundColor = [UIColor hexColor:@"#FFFFFF"];
//        _titleLabel.backgroundColor =  JXColorRGB(246, 246, 246);
        _titleLabel.userInteractionEnabled = YES;
        _titleLabel.layer.borderColor = [UIColor hexColor:@"#DEDEDE"].CGColor;
        _titleLabel.layer.borderWidth = 1;
        [self.contentView addSubview:_titleLabel];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _titleLabel.frame = CGRectMake(0, 2.5+1,80,30);


}


@end
