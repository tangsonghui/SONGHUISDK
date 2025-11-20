//
//  JXWebViewController.m
//

#import "JXWebViewController.h"
#import "JXHUD.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import<WebKit/WebKit.h>
#import "SLHudView.h"
#import <YPNavigationBarTransition/YPNavigationBarTransition.h>
#import "UIColor+ZWHexColor.h"
#import "UIImage+Extensions.h"

@interface JXWebViewController ()<WKUIDelegate,WKNavigationDelegate, WKScriptMessageHandler, UIDocumentInteractionControllerDelegate,YPNavigationBarConfigureStyle>
@property(nonatomic, strong) WKWebView *webView;
@end

@implementation JXWebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupDefaultLeftButtonItem];
    if (self.title.length == 0) {
        self.title = self.netString;
    }
    if (![self.netString hasPrefix:@"https://"] && ![self.netString hasPrefix:@"http://"]) {
        self.netString = [NSString stringWithFormat:@"%@%@",@"https://",self.netString];
    }
    if (self.netString) {
        NSString *netString = [NSString stringWithFormat:@"%@", self.netString];
        NSURL *url = [NSURL URLWithString:netString];

        NSURLRequest *request = [NSURLRequest requestWithURL:url];
        CGRect frame = self.view.bounds;
        CGFloat safeAreaBottom = 0;
        
        if (@available(iOS 11.0, *)) {
            UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
            if (window.safeAreaInsets.bottom > 0.0) {
                safeAreaBottom = 34;
            }
        } else {
            // Fallback on earlier versions
        }
        frame.size.height -= 64 + safeAreaBottom;
         WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
        WKWebView *webView = [[WKWebView alloc] initWithFrame:frame configuration:configuration];
        webView.backgroundColor = [UIColor whiteColor];
        [self.view addSubview:webView];
        self.webView = webView;
         self.webView.UIDelegate = self;
        self.webView.navigationDelegate = self;
        [webView loadRequest:request];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
//    self.navigationController.navigationBarHidden = YES;

}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
//    [self hideHUD];
    [[SLHudView sharedHUD] hideHUD];
//     self.navigationController.navigationBarHidden = NO;
}

- (void)popSelf {
    if (self.isModal) {
        [self.navigationController dismissViewControllerAnimated:YES completion:nil];
    } else {
        [super popSelf];
    }
}

#pragma mark - UIWebViewDelegate

//- (void)webViewDidFinishLoad:(UIWebView *)webView {
//    JXALogMsg(@"页面关闭3");
//    [self hideHUD];
//    if (self.webView) {
////        [self.webView stringByEvaluatingJavaScriptFromString:@"window.close = function () { "
////                                                             @"location.href = "
////                                                             @"'jiaxin://window.close'; }"];
//        JSContext *context =
//                [webView valueForKeyPath:@"documentView.webView.mainFrame.javaScriptContext"];
//        context[@"window"][@"alert"] = ^(JSValue *message) {
//            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:JXUIString(@"tips title")
//                                                            message:[message toString]
//                                                           delegate:nil
//                                                  cancelButtonTitle:@"OK"
//                                                  otherButtonTitles:nil];
//
//            [alert show];
//        };
//    }
//}
//
//- (BOOL)webView:(UIWebView *)webView
//        shouldStartLoadWithRequest:(NSURLRequest *)request
//                    navigationType:(UIWebViewNavigationType)navigationType {
//    JXALogMsg(@"页面关闭2");
//    NSString *urlString = request.URL.absoluteString;
//    NSString *scheme = @"jiaxin://";
//    if ([urlString hasPrefix:scheme]) {
//        NSString *function = [urlString substringFromIndex:scheme.length];
//        if ([function isEqualToString:@"window.close"]) {
//            [self popSelf];
//        }
//        return NO;
//    }
//    return YES;
//}


#pragma mark - WKUIDelegate
//- (void)webViewDidClose:(WKWebView *)webView {
//    JXALogMsg(@"页面关闭");
//     [self popSelf];
//}
//
////#pragma mark-yp_navigtionBarConfiguration
- (UIColor *) yp_navigationBarTintColor {
    return [UIColor hexColor:@"#F7F8F9"];;
}

- (YPNavigationBarConfigurations)yp_navigtionBarConfiguration {
    return YPNavigationBarShow | YPNavigationBarBackgroundStyleImage | YPNavigationBarBackgroundStyleColor;
}

- (UIImage *)yp_navigationBackgroundImageWithIdentifier:(NSString *__autoreleasing *)identifier {
    if (IOSVersion > 17) {
        return [UIImage imageWithColor:[UIColor hexColor:@"#FFFFFF"]];
    } else {
        return JXChatImage(@"bg01");//bg01
    }
   
}
@end
