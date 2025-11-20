//
//  JXLocationWebController.h
//  JXUIKit
//
//  Created by tangsonghui on 2020/3/24.
//  Copyright © 2020 DY. All rights reserved.
//

#import "JXBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
typedef void (^JXWebLocationResponseBlock)(NSString *address,double lat,double lon, UIImage *image);

@interface JXLocationWebController : JXBaseViewController
@property(nonatomic, copy) NSString* netString;

@property(nonatomic, assign) BOOL isModal;

@property(nonatomic, copy) JXWebLocationResponseBlock locationBlock;
@end

NS_ASSUME_NONNULL_END
