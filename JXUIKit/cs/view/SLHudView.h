//
//  SLHudView.h
//  mcs_user
//
//  Created by tangsonghui on 2024/12/17.
//  Copyright © 2024 jiaxin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SLHudView : UIView

+ (instancetype)sharedHUD;

- (void)showHUD;

- (void)hideHUD;
@end

NS_ASSUME_NONNULL_END
