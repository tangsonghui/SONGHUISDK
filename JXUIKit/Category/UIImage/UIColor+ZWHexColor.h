//
//  UIColor+ZWHexColor.h
//  JXUIKit
//
//  Created by tangsonghui on 2022/11/17.
//  Copyright © 2022 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIColor (ZWHexColor)
+ (UIColor *)hexColor:(NSString *)color;
+ (UIColor *)hexColor:(NSString *)color alpha:(CGFloat)alpha;
@end

NS_ASSUME_NONNULL_END
