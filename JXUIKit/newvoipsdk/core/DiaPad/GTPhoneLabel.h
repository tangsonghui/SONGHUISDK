//
//  GTPhoneLabel.h
//  GTGJ
//
//

#import <UIKit/UIKit.h>

@interface GTPhoneLabel : UILabel

- (instancetype) initWithText:(NSString *)text;

- (instancetype) initWithText:(NSString *)text color:(UIColor *)color;

- (instancetype) initWithText:(NSString *)text font:(UIFont *)font;

- (instancetype) initWithText:(NSString *)text font:(UIFont *)font color:(UIColor *)color;

@end
