//
//  SHViewController.h
//  yin
//
//  Created by tangsonghui on 2025/1/18.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SHViewController : UIViewController
- (instancetype)initWithCallNumber:(NSString *)callNumber andUID:(NSString *)uid;

- (instancetype)initWithCallNumber:(NSString *)callNumber fangxiang:(BOOL)laidian;
@end

NS_ASSUME_NONNULL_END
