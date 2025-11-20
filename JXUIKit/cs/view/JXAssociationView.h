//
//  JXAssociationView.h
//  JXUIKit
//
//  Created by tangsonghui on 2018/12/28.
//  Copyright © 2018年 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol JXAssociationViewDelegate <NSObject>

/**
 *  评分改变
 *
 *  @param newRating 新的值
 */
- (void)didSelectRobotQuestion:(NSString *)question;


@end
@interface JXAssociationView : UIView

@property(nonatomic, strong) UITableView *mainTableView;
@property(nonatomic, strong) NSMutableArray *dataSource;
@property (nonatomic,weak) id<JXAssociationViewDelegate> delegate;

@end


