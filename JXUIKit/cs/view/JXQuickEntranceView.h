//
//  JXQuickEntranceView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/1/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol JXQuickEntranceViewDelegate <NSObject>
- (void)selectQuickEntranceItem:(NSDictionary *)selectItem;
@end

@interface JXQuickEntranceView : UIView
@property(nonatomic, strong) UICollectionView *contentView;
@property(nonatomic, strong) NSMutableArray *optionItems;
@property (nonatomic,weak) id<JXQuickEntranceViewDelegate> delegate;
@property(nonatomic, strong) UIScrollView *scrollView;

- (void)loadContentView;
@end

NS_ASSUME_NONNULL_END
