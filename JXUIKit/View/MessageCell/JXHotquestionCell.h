//
//  JXHotquestionCell.h
//  mcs_user
//
//  Created by tangsonghui on 2025/3/19.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXLabel.h" //张超 0417 修改热门问题中 如果内容是多行，只显示一行的bug
NS_ASSUME_NONNULL_BEGIN

@interface JXHotquestionCell : UITableViewCell
//@property(nonatomic, strong) UILabel *nameLabel;
@property(nonatomic, strong) JXLabel *nameLabel;//张超 0417 修改热门问题中 如果内容是多行，只显示一行的bug
@property(nonatomic, strong) UIImageView *itemImageView;
@end

NS_ASSUME_NONNULL_END
