//
//  JXLogisticsCell.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/29.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface JXLogisticsCell : UITableViewCell
@property (nonatomic, strong) UILabel *dateLabel;
@property (nonatomic, strong) UITextView *infoLabel;
@property (nonatomic, strong) UIImageView *dotView; // 用于显示圆点
@property (nonatomic, strong) UILabel *lineLabel;
@end

NS_ASSUME_NONNULL_END
