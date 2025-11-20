//
//  JXLocationWebController.m
//  JXUIKit
//
//  Created by tangsonghui on 2020/3/24.
//  Copyright © 2020 DY. All rights reserved.
//

#import "JXLocationWebController.h"
#import "JXHUD.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import<WebKit/WebKit.h>
#import "SLHudView.h"
#import <YPNavigationBarTransition/YPNavigationBarTransition.h>
#import "UIColor+ZWHexColor.h"
#import "UIImage+Extensions.h"
#import "JXSDKHelper.h"

@interface JXLocationWebController ()<WKUIDelegate,WKNavigationDelegate, WKScriptMessageHandler, UIDocumentInteractionControllerDelegate,YPNavigationBarConfigureStyle>
@property(nonatomic, strong) WKWebView *webView;
@end

@implementation JXLocationWebController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupDefaultLeftButtonItem];
    if (self.title.length == 0) {
        self.title = self.netString;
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
        
        WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
        config.preferences = [[WKPreferences alloc] init];
        config.preferences.minimumFontSize = 10;
        config.preferences.javaScriptEnabled = YES;
        config.preferences.javaScriptCanOpenWindowsAutomatically = NO;
        config.userContentController = [[WKUserContentController alloc] init];
        config.processPool = [[WKProcessPool alloc] init];
        self.webView = [[WKWebView alloc] initWithFrame:frame
        configuration:config];
        //记得实现对应协议,不然方法不会实现.
        self.webView.UIDelegate = self;
        self.webView.navigationDelegate =self;
        [self.view addSubview:self.webView];
        [self.webView loadRequest:request];
         
        // **************** 此处划重点 **************** //
        //添加注入js方法, oc与js端对应实现
        [config.userContentController addScriptMessageHandler:self  name:@"sendLoaction"];
        [config.userContentController addScriptMessageHandler:self  name:@"hideInput"];
         
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
//    self.navigationController.navigationBarHidden = YES;

}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self hideHUD];
    [[SLHudView sharedHUD] hideHUD];
     self.navigationController.navigationBarHidden = NO;
}

- (void)popSelf {
    if (self.isModal) {
        [self.navigationController dismissViewControllerAnimated:YES completion:nil];
    } else {
        [super popSelf];
    }
}
/*
#pragma mark - UIWebViewDelegate

- (void)webViewDidFinishLoad:(UIWebView *)webView {
    [self hideHUD];
    if (self.webView) {
        [self.webView stringByEvaluatingJavaScriptFromString:@"window.close = function () { "
                                                             @"location.href = "
                                                             @"'jiaxin://window.close'; }"];
        JSContext *context =
                [webView valueForKeyPath:@"documentView.webView.mainFrame.javaScriptContext"];
        context[@"window"][@"alert"] = ^(JSValue *message) {
            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:JXUIString(@"tips title")
                                                            message:[message toString]
                                                           delegate:nil
                                                  cancelButtonTitle:@"OK"
                                                  otherButtonTitles:nil];

            [alert show];
        };
    }
}

- (BOOL)webView:(UIWebView *)webView
        shouldStartLoadWithRequest:(NSURLRequest *)request
                    navigationType:(UIWebViewNavigationType)navigationType {
    NSString *urlString = request.URL.absoluteString;
    NSString *scheme = @"jiaxin://";
    if ([urlString hasPrefix:scheme]) {
        NSString *function = [urlString substringFromIndex:scheme.length];
        if ([function isEqualToString:@"window.close"]) {
            [self popSelf];
        }
        return NO;
    }
    return YES;
}
*/
// 按钮点击事件
- (void)dismissKeyboard {
    [self.webView evaluateJavaScript:@"document.activeElement.blur()" completionHandler:nil];
    [self.webView endEditing:YES]; // 双重保险
}

#pragma mark - WKUIDelegate
- (void)webViewDidClose:(WKWebView *)webView {
    JXALogMsg(@"页面关闭");
     [self popSelf];
}

//实现js注入方法的协议方法

-(void)userContentController:(WKUserContentController *)userContentController
didReceiveScriptMessage:(WKScriptMessage *)message {
//找到对应js端的方法名,获取messge.body
/*2020-03-24 10:09:32.853796+0800 mcs_demo[29623:6242727] {
    label = "\U5e7f\U4e1c\U7701\U5e7f\U5dde\U5e02\U5929\U6cb3\U533a\U68e0\U4e0b\U8857\U9053\U5fa1\U5bcc\U79d1\U8d38\U56ed";
    lat = "23.126222";
    lon = "113.389103";
}*/
    if ([message.name isEqualToString:@"hideInput"]) {
        [self dismissKeyboard];
        return;
    }

if ([message.name isEqualToString:@"sendLoaction"]) {
    NSDictionary *dic = message.body;
    NSString *adress = dic[@"label"];
    double lat = [dic[@"lat"] doubleValue];
    double lon = [dic[@"lon"] doubleValue];
    
    NSString *jingtaiurl;
    NSString *type;
    NSString *cachedType = [[NSUserDefaults standardUserDefaults] objectForKey:@"JX_CACHETYPE"];
  if (cachedType.length) {
      type = cachedType;
  } else {
      type = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_TYPE"];
  }
    
    if ([type isEqualToString:@"zhchangan"]) {
        //https://api.map.baidu.com/staticimage/v2?ak=2zqnALtJMzG0czmzyF6KQsDWPT1us6Ig&width=600&height=300&center=113.35062595189,23.127035612733&zoom=16&markers=113.35062595189,23.127035612733
        jingtaiurl = [NSString stringWithFormat:@"https://api.map.baidu.com/staticimage/v2?ak=2zqnALtJMzG0czmzyF6KQsDWPT1us6Ig&width=600&height=300&center=%f,%f&zoom=16&markers=%f,%f",lon,lat,lon,lat];
    }else {
        jingtaiurl = [NSString stringWithFormat:@"https://restapi.amap.com/v3/staticmap?location=%f,%f&zoom=16&size=600*300&markers=mid,,A:%f,%f&key=d994545ab3d9d1e0091170e27928ffd0",lon,lat,lon,lat];
    }
    
               
jingtaiurl=  [jingtaiurl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    
//    NSString *jingtaiurl = [NSString stringWithFormat:@"https://restapi.amap.com/v3/staticmap?location=%f,%f&zoom=16&size=750*300&markers=mid,,A:%f,%f&key=ee95e52bf08006f63fd29bcfbcf21df0",lon,lat,lon,lat];
//    jingtaiurl=  [jingtaiurl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSData *data = [NSData dataWithContentsOfURL:[NSURL URLWithString:jingtaiurl]];
    UIImage *image = [UIImage imageWithData:data];
    
    JXALogMsg(@"%@", message.body);
    if (self.locationBlock) {
        self.locationBlock(adress, lat, lon,image);
        [self.navigationController popViewControllerAnimated:YES];
    }
}
    
}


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
