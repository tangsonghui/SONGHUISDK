//
//  JXQCViewCollectionViewCell.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/6.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXBadgeImageView.h"
#import "JXQuickCard.h"

NS_ASSUME_NONNULL_BEGIN


@interface JXQCViewCollectionViewCell : UICollectionViewCell
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) JXBadgeImageView *cellImageView;
@property(nonatomic, strong) JXQuickCard *item;
@end

NS_ASSUME_NONNULL_END
