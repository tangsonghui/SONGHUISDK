//
//  JXCoverView.h
//  JXUIKit
//
//  Created by tangsonghui on 2019/4/10.
//  Copyright © 2019年 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface JXCoverView : UIView
@property (nonatomic, copy) NSString *contentString;
@property (nonatomic, assign) CGFloat margin; // default is 5.f
@property (nonatomic, copy) void (^closedComplete)(JXCoverView *coverView); // tipview被移除时调用

@property (nonatomic, strong)NSArray *datasource;
@end

NS_ASSUME_NONNULL_END
