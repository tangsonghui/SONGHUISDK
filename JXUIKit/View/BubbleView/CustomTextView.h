//
//  CustomTextView.h
//  ces
//
//  Created by 张超 on 2025/4/14.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class CustomTextView;

@protocol CustomTextViewDelegate <NSObject>
- (void)textViewDidTap:(CustomTextView *)textView gesture:(UITapGestureRecognizer *)gesture ; // 点击回调 张超0513
@end

@interface CustomTextView : UITextView

@property (nonatomic, weak) id<CustomTextViewDelegate> tapDelegate;

@end

NS_ASSUME_NONNULL_END
