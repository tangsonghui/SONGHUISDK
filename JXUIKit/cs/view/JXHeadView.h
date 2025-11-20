//
//  JXHeadView.h
//  JXUIKit
//
//  Created by tangsonghui on 2019/5/9.
//  Copyright © 2019年 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXQuestion.h"

@class JXHeadView;
@protocol JXHeaderViewDelegate <NSObject>
@optional
-(void)headerViewDidClickedBtn:(JXHeadView *)headerView;
@end

NS_ASSUME_NONNULL_BEGIN

@interface JXHeadView : UITableViewHeaderFooterView
+(instancetype)headerViewWithTableView:(UITableView *)tableView;

/**
 *  问题展示label
 */
@property(nonatomic,strong)UILabel *questionLabel;

@property(nonatomic,weak) id<JXHeaderViewDelegate> delegate;

@property(nonatomic, strong)JXQuestion *question;
@end

NS_ASSUME_NONNULL_END
