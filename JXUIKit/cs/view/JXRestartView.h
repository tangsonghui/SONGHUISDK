//
//  JXRestartView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/4/1.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol JXRestartViewDelegate <NSObject>

- (void)restartSession;


@end


@interface JXRestartView : UIView
@property(nonatomic, strong) UIView *backView;
@property(nonatomic, strong) UIButton *sendBtn;
@property (nonatomic,weak) id<JXRestartViewDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
