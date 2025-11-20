//
//  JXLeaveMessageViewController.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/20.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXLeaveMessageViewController.h"
#import "JXHUD.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import<WebKit/WebKit.h>
#import "JXBadgeButton.h"
#import "JXMCSUserManager.h"
#import "JXMsgBoxViewController.h"
#import <YPNavigationBarTransition/YPNavigationBarTransition.h>

@interface JXLeaveMessageViewController ()<WKUIDelegate,WKNavigationDelegate, WKScriptMessageHandler, UIDocumentInteractionControllerDelegate,UIScrollViewDelegate,YPNavigationBarConfigureStyle>

@property(nonatomic, strong) WKWebView *webView;

@end

@implementation JXLeaveMessageViewController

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
        
//         WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
//        WKWebView *webView = [[WKWebView alloc] initWithFrame:frame configuration:configuration];
//        webView.backgroundColor = [UIColor whiteColor];
//        [self.view addSubview:webView];
//        self.webView = webView;
//         self.webView.UIDelegate = self;
//        self.webView.navigationDelegate = self;
//        [webView loadRequest:request];
        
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
        self.webView.scrollView.delegate = self;
        [self.view addSubview:self.webView];
        [self.webView loadRequest:request];
         
        // **************** 此处划重点 **************** //
        //添加注入js方法, oc与js端对应实现
        [config.userContentController addScriptMessageHandler:self  name:@"closeLeaveMessage"];
        
    }
    
//    [self setupRightItem];
}

- (void)setupRightItem {
    // 消息箱按钮
    JXBadgeButton *msgBoxBtn = [JXBadgeButton buttonWithType:UIButtonTypeCustom];
    [msgBoxBtn addTarget:self
                      action:@selector(openMsgBox)
            forControlEvents:UIControlEventTouchUpInside];

    
    [msgBoxBtn setImage:JXChatImage(@"leaveword") forState:UIControlStateNormal];
    msgBoxBtn.badgeValue = [NSString
            stringWithFormat:@"%zd", [JXMCSUserManager sharedInstance].unreadMessageCount];
    
    msgBoxBtn.jx_size = CGSizeMake(22, 22);

    


    UIBarButtonItem *msgBoxItem = [[UIBarButtonItem alloc] initWithCustomView:msgBoxBtn];
    if ([JXMCSUserManager sharedInstance].config.showMsgBoxItem) {
        UIBarButtonItem *fixitem =
                        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace
                                                                      target:nil
                                                                      action:nil];
                fixitem.width = 12;
       [self.navigationItem setRightBarButtonItems:@[fixitem,msgBoxItem]];
      
    }
}

- (void)openMsgBox {
    JXMsgBoxViewController *msgBoxVC = [[JXMsgBoxViewController alloc] init];
    [self.navigationController pushViewController:msgBoxVC animated:YES];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (@available(iOS 13.0, *)) {
//        UINavigationBarAppearance *navba =  [[UINavigationBarAppearance alloc ] init];
//        [navba setBackgroundImage:nil];
//        navba.shadowColor = [UIColor clearColor];
//    self.navigationController.navigationBar.scrollEdgeAppearance = navba;
//        [self.navigationController.navigationBar setShadowImage:[UIImage new]];
        
        UIColor *viewBackgroundColor = [UIColor whiteColor];
                   
                UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
                [appearance configureWithOpaqueBackground];
                appearance.backgroundColor = viewBackgroundColor; // 背景色
                appearance.shadowColor = [UIColor clearColor]; // 移除底部阴影线
                self.navigationController.navigationBar.standardAppearance = appearance;
                self.navigationController.navigationBar.scrollEdgeAppearance = appearance;
        
       
    } else {
         //Fallback on earlier versions
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self hideHUD];
    
}


- (void)popSelf {
//    if (self.isModal) {
//        [self.navigationController dismissViewControllerAnimated:YES completion:nil];
//    } else {
//        [super popSelf];
//    }
    
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark - WKUIDelegate
- (void)webViewDidClose:(WKWebView *)webView {
    JXALogMsg(@"页面关闭");
}

//实现js注入方法的协议方法

-(void)userContentController:(WKUserContentController *)userContentController
didReceiveScriptMessage:(WKScriptMessage *)message {
//找到对应js端的方法名,获取messge.body
/*2020-04-21 17:46:55.961932+0800 mcs_agent[4215:1028253] {
    orderNo = 2020042100009;
}*/
 
        if ([message.name isEqualToString:@"closeLeaveMessage"]) {
            [self popSelf];
        }
 
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(null_unspecified WKNavigation *)navigation {
    // 禁止放大缩小
    NSString *injectionJSString = @"var script = document.createElement('meta');"
    "script.name = 'viewport';"
    "script.content=\"width=device-width, initial-scale=1.0,maximum-scale=1.0, minimum-scale=1.0, user-scalable=no\";"
    "document.getElementsByTagName('head')[0].appendChild(script);";
    [webView evaluateJavaScript:injectionJSString completionHandler:nil];
}


#pragma mark -UIScrollViewDelegate
- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
       return nil;
}

//#pragma mark-yp_navigtionBarConfiguration
- (UIColor *) yp_navigationBarTintColor {
    return [UIColor hexColor:@"#F7F8F9"];;
}

- (YPNavigationBarConfigurations)yp_navigtionBarConfiguration {
    return YPNavigationBarShow | YPNavigationBarBackgroundStyleImage | YPNavigationBarBackgroundStyleColor;
}

- (UIImage *)yp_navigationBackgroundImageWithIdentifier:(NSString *__autoreleasing *)identifier {
    if (IOSVersion > 17) {
        return [UIImage imageWithColor:[UIColor hexColor:@"#F7F8F9"]];
    } else {
        return JXChatImage(@"bg01");//bg01
    }
   
}
@end
