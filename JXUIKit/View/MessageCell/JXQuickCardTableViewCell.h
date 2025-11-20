//
//  JXQuickCardTableViewCell.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/6.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXMessage.h"

NS_ASSUME_NONNULL_BEGIN

@protocol JXQuickCardTableViewCellDelegate <NSObject>
- (void)selectQuickCardItem:(NSDictionary *)selectItem;
@end

@interface JXQuickCardTableViewCell : UITableViewCell
@property(nonatomic) NSString *title;

// default [UIFont systemFontOfSize:12]
@property(nonatomic) UIFont *titleLabelFont UI_APPEARANCE_SELECTOR;
// default [UIColor whiteColor]
@property(nonatomic) UIColor *titleLabelColor UI_APPEARANCE_SELECTOR;
// default [UIColor colorWithWhite:0.8 alpha:1]
@property (nonatomic, strong) UIColor *titleLabelBkgColor UI_APPEARANCE_SELECTOR;
// default [UIColor colorWithWhite:0.8 alpha:1]
@property (nonatomic, assign) CGFloat titleLabelCornerRadious UI_APPEARANCE_SELECTOR;

+ (NSString *)cellIdentifier;

- (BOOL)isCustomBubbleView:(JXMessage *)message;

- (void)updateMessageStatus;


@property(nonatomic, strong) UICollectionView *collectionView;
@property(nonatomic, strong) NSArray *optionItems;
@property (nonatomic,weak) id<JXQuickCardTableViewCellDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
