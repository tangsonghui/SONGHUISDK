//
//  JXQCViewCollectionViewCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/6.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXQCViewCollectionViewCell.h"
#import "JXSDKHelper.h"
#import "UIImageView+WebCache.h"

@implementation JXQCViewCollectionViewCell
//- (instancetype)initWithFrame:(CGRect)frame {
//    self = [super initWithFrame:frame];
//    if (self) {
//        _titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
//        _titleLabel.textAlignment = NSTextAlignmentCenter;
//        _titleLabel.backgroundColor = [UIColor whiteColor];
//        _titleLabel.textColor = JXColorWithRGB(35, 41, 52);
//        _titleLabel.numberOfLines = 1;
//        _titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
//        _titleLabel.font = JXSystemFont(13.0);
//        _titleLabel.layer.masksToBounds = YES;
//        _titleLabel.layer.cornerRadius = 20;
//        _titleLabel.backgroundColor = [UIColor whiteColor];
//        _titleLabel.userInteractionEnabled = YES;
//
//        [self.contentView addSubview:_titleLabel];
//    }
//    return self;
//}

//- (void)layoutSubviews {
//    [super layoutSubviews];
//    _titleLabel.frame = CGRectMake(0, 0,80,40);
//}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
    
        _cellImageView = [[JXBadgeImageView alloc] initWithFrame:CGRectZero];
        _cellImageView.backgroundColor = [UIColor clearColor];
//        _cellImageView.backgroundColor = JXColorWithRGB(242, 244, 246);
        _cellImageView.contentMode = UIViewContentModeScaleAspectFit;
//        _cellImageView.layer.masksToBounds = YES;
//        _cellImageView.layer.cornerRadius = 10.0;
        [self.contentView addSubview:_cellImageView];
//        self.cellImageView.image = JXChatImage(@"head_sender");
//        _cellImageView.userInteractionEnabled = NO;

        
        
        _titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.backgroundColor = [UIColor clearColor];
        _titleLabel.textColor = [UIColor hexColor:@"#202020"];
        _titleLabel.numberOfLines = 1;
        _titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
        _titleLabel.font = [UIFont boldSystemFontOfSize:12];
//        _titleLabel.userInteractionEnabled = NO;

        [self.contentView addSubview:_titleLabel];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _cellImageView.frame = CGRectMake((70-25)/2, 11, 24, 24);
//    _cellImageView.jx_centerX = self.jx_centerX;
    _titleLabel.frame = CGRectMake(0, _cellImageView.jx_bottom + 5, 70,
                                   20);
//    _titleLabel.jx_centerX = self.jx_centerX;
    
//    _cellImageView.frame = CGRectMake(0, 0, 50, 50);
//    _titleLabel.frame = CGRectMake(_cellImageView.jx_left - 5, _cellImageView.jx_bottom, _cellImageView.jx_width + 10,
//                                   self.jx_height - _cellImageView.jx_height);


}

/*@property(nonatomic, strong) NSDictionary *params;
 @property(nonatomic, copy) NSString *text;
 @property(nonatomic, copy) NSString *value;
 @property(nonatomic, copy) NSString *type;*/
- (void)setItem:(JXQuickCard *)item {
    _item = item;
    self.titleLabel.text = item.text;
//    self.cellImageView.image = JXChatImage(@"head_sender");
    [self.cellImageView sd_setImageWithURL:[NSURL URLWithString:item.iconUrl] placeholderImage:JXChatImage(@"quickcard")];//head_sender
//    self.cellImageView.image = [UIImage imageWithContentsOfFile:item.iconUrl];

}

@end
