//
//  CABaseNavigationController.m
//  CAQC
//
//  Created by 葶苧 on 2022/2/19.
//

#import "CABaseNavigationController.h"

@interface CABaseNavigationController ()<YPNavigationBarConfigureStyle>
@property(nonatomic, assign)BOOL iqkbEnabled;
@end

@implementation CABaseNavigationController

- (void)viewDidLoad {
    [super viewDidLoad];
}


//- (YPNavigationBarConfigurations) yp_navigtionBarConfiguration {
//    return YPNavigationBarHidden | YPNavigationBarStyleBlack | YPNavigationBarBackgroundStyleOpaque | YPNavigationBarBackgroundStyleNone;;
//}

//- (UIColor *) yp_navigationBarTintColor {
//    return [UIColor yellowColor];
//}

- (YPNavigationBarConfigurations)yp_navigtionBarConfiguration {
    return YPNavigationBarShow | YPNavigationBarBackgroundStyleImage | YPNavigationBarBackgroundStyleColor;
}
- (UIColor *) yp_navigationBarTintColor {
    return [UIColor clearColor];
}
- (UIImage *)yp_navigationBackgroundImageWithIdentifier:(NSString *__autoreleasing *)identifier {
    return JXChatImage(@"bg01");//bg01
}

- (UIColor *) yp_navigationBackgroundColor {
    return [UIColor hexColor:@"#F7F8F9"];
}

//- (BOOL)disableIQKeyboardForController:(UIViewController*)controller {
//    if ([controller isKindOfClass:NSClassFromString(@"JXMcsChatViewController")]) {
//        return YES;
//    }
//    return NO;
//}

//- (void)pushViewController:(UIViewController *)viewController animated:(BOOL)animated {
//    if ([self disableIQKeyboardForController:viewController]) {
//        _iqkbEnabled = IQKeyboardManager.sharedManager.enable;
//        IQKeyboardManager.sharedManager.enable = NO;
//    }
//    if (self.viewControllers.count == 1) {
//        viewController.hidesBottomBarWhenPushed = YES;
//    }
//    [super pushViewController:viewController animated:animated];
//}
//
//- (UIViewController *)popViewControllerAnimated:(BOOL)animated {
//    UIViewController* viewController = [super popViewControllerAnimated:animated];
//    if ([self disableIQKeyboardForController:viewController]) {
//        IQKeyboardManager.sharedManager.enable = _iqkbEnabled;
//    }
//    return viewController;
//}

@end
