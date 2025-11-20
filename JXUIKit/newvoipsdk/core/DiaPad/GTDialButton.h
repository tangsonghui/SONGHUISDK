//
//  GTDialButton.h
//  GTGJ
//
//

#import <UIKit/UIKit.h>

typedef void(^GTDialButtonBlock)(NSString * reMark);

@interface GTDialButton : UIButton

-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font;

-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font color:(UIColor *)color selectColor:(UIColor *) sColor;

-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font withImage:(NSString *)imageName;

-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font withImage:(NSString *)imageName selectImage:(NSString *)selectImageName;

/**
 设置layer
 */
- (void) layerCornerRadius:(CGFloat)radius borderWidth:(CGFloat)border borderColor:(UIColor *)color;

@property (nonatomic,copy) GTDialButtonBlock block;

/**
 
 标签
 默认设置为title
 */
@property (nonatomic,strong) NSString * reMark;

@end
