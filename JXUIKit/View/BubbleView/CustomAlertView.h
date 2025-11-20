//
//  CustomAlertView.h
//  mcs_user
//
//  Created by 张超 on 2025/4/19.
//  Copyright © 2025 jiaxin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class CustomAlertView;
@protocol CustomAlertViewDelegate <NSObject>
- (void)alertView:(CustomAlertView *)alertView didClickButtonAtIndex:(NSInteger)index;
@end

@interface CustomAlertView : UIView

@property (nonatomic, weak) id<CustomAlertViewDelegate> delegate;
@property (nonatomic, strong) UIView *blackView;
@property (nonatomic, assign) NSInteger tag;

- (instancetype)initWithSensitiveWord:(NSString *)word frame:(CGRect)frame;
- (void)showInView:(UIView *)view;


@end

NS_ASSUME_NONNULL_END

