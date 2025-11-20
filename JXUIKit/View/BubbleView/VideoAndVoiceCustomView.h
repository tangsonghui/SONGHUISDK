//
//  VideoAndVoiceCustomView.h
//  mcs_user
//
//  Created by 张超 on 2025/4/21.
//  Copyright © 2025 jiaxin. All rights reserved.
//

//#import <UIKit/UIKit.h>
//
//NS_ASSUME_NONNULL_BEGIN
//
//@interface VideoAndVoiceCustomView : UIView
//
//@end
//
//NS_ASSUME_NONNULL_END
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class VideoAndVoiceCustomView;
@protocol VideoAndVoiceCustomViewDelegate <NSObject>
- (void)VideoAndVoicealertView:(VideoAndVoiceCustomView *)alertView didClickButtonAtIndex:(NSInteger)index;
@end

@interface VideoAndVoiceCustomView : UIView

@property (nonatomic, weak) id<VideoAndVoiceCustomViewDelegate> delegate;
@property (nonatomic, strong) UIView *blackView;

- (instancetype)initWithSensitiveWord:(NSString *)word frame:(CGRect)frame;
- (void)showInView:(UIView *)view;


@end

NS_ASSUME_NONNULL_END
