//
//  JXItemDetailViewController.m
//

#import "JXItemDetailViewController.h"

#import "JXWorkgroupListController.h"
#import "JXChatViewController.h"
#import "JXHistoricalVisitManager.h"
#import "JXLocalPushManager.h"
#import "JXMCSUserManager.h"
#import "JXTool.h"
#import "JXGoodsModel.h"
#import "JXWebViewController.h"
//#import "JXCallViewController.h"

#import "JXActivityIndicatorView.h"


@interface JXItemDetailViewController ()<JXClientDelegate,UITextViewDelegate>

@property(nonatomic, strong) UIImage *goodImage;
@property(nonatomic, strong) NSMutableArray *indexContainer;
@property(nonatomic, strong) UITextView *textView;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) NSArray *buttonTitles;
@property (nonatomic, strong) JXActivityIndicatorView *activity;
@end

@implementation JXItemDetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setTitle:@"商品详情"];
    [self setupDefaultLeftButtonItem];
    
    _indexContainer = [NSMutableArray
            arrayWithArray:[JXHistoricalVisitManager sharedInstance].historys];
    [_indexContainer addObject:[NSNumber numberWithInteger:self.selectedIndexPath]];
    [[JXHistoricalVisitManager sharedInstance] setHistorys:_indexContainer];
    [[NSUserDefaults standardUserDefaults] synchronize];

    CGFloat safeAreaBottom = 0;
       if (@available(iOS 11.0, *)) {
           UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
           if (window.safeAreaInsets.bottom > 0.0) {
               safeAreaBottom = 34;
           }
       } else {
           // Fallback on earlier versions
       }
    UIImageView *bgView =
            [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, self.view.jx_width, self.view.jx_height - 64 - safeAreaBottom )];
    bgView.userInteractionEnabled = YES;
    if (self.selectedIndexPath) {
        NSString *imageName = [NSString stringWithFormat:@"%ldInfo", (long)self.selectedIndexPath];
        bgView.image = JXGetSuitableImage(imageName);
    }
    
//    UIButton *chatBtn = [[UIButton alloc]
//            initWithFrame:CGRectMake(0, self.view.jx_height - 60 - 64, 150, 150)];
    UIButton *chatBtn = [[UIButton alloc]
            initWithFrame:CGRectMake(100, 100, 150, 150)];
   
    chatBtn.layer.masksToBounds = YES;
    chatBtn.layer.cornerRadius = 4.0;
    chatBtn.backgroundColor = JXColorWithRGB(255, 134, 107);
    chatBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [chatBtn setTitle:@"联系客服" forState:UIControlStateNormal];
    [chatBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [chatBtn addTarget:self action:@selector(requestCSForUI) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:chatBtn];

//    [self.view addSubview:bgView];
    
//    [self zhengzepipeiabiaoqian];
//    [self dddddd];
//    [self ecd];
//    [self rrrrrr];
    
//    [self beeeeuttonTitles];
    
    NSString *dd = @"😄";
    NSUInteger length = [dd length];
    NSLog(@"length=%zd",length);
    
//    [self dwerq];
    
    UIButton *chatBtn1 = [[UIButton alloc]
            initWithFrame:CGRectMake(100, 300, 150, 100)];
   
    chatBtn1.layer.masksToBounds = YES;
    chatBtn1.layer.cornerRadius = 4.0;
    chatBtn1.backgroundColor = JXColorWithRGB(255, 134, 107);
    chatBtn1.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [chatBtn1 setTitle:@"导出日志" forState:UIControlStateNormal];
    [chatBtn1 setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [chatBtn1 addTarget:self action:@selector(exportLogToWindows) forControlEvents:UIControlEventTouchUpInside];
//    [self.view addSubview:chatBtn1];
   
}

- (void)exportLogToWindows {
    
    NSString *documentsPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    NSString *logPath = [documentsPath stringByAppendingPathComponent:@"app.log"];
    NSURL *logFileURL = [NSURL fileURLWithPath:logPath];
    
    UIActivityViewController *activityVC = [[UIActivityViewController alloc]
        initWithActivityItems:@[logFileURL]
        applicationActivities:nil];
    [self presentViewController:activityVC animated:YES completion:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
//    [self.navigationController.navigationBar setBackgroundImage:JXImage(@"basicNav")
//                                                  forBarMetrics:UIBarMetricsDefault];
}

- (void)requestCSForUI {
    if (![JXMCSUserManager sharedInstance].isLogin) {
//        [sJXHUD showMessage:@"掉线重连中，请稍后再试" duration:2 inView:self.view];
//        return;
        BOOL _isUseOldSDK = [[[NSUserDefaults standardUserDefaults] objectForKey:@"mySwitch"] boolValue];
        NSString *appkey;
        NSString *JX_HOST;
        NSString *JX_TYPE;
        if (_isUseOldSDK) {
//            appkey = @"mg52og1vnmixdw#zacs239#10003";
//            JX_HOST = @"https://kfrest-t.changan.com.cn";
            appkey = @"cmgzbwfnnm5wea#qmtllzx243#10004";
            JX_HOST = @"https://kfrest.changan.com.cn";
            JX_TYPE = @"qmtchangan";
            [[NSUserDefaults standardUserDefaults] setObject:JX_HOST
                                                      forKey:@"JX_CACHEHOST"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            [[NSUserDefaults standardUserDefaults] setObject:JX_TYPE
                                                      forKey:@"JX_CACHETYPE"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            
        } else {
            appkey = @"edk4zhnicxdtbw#qmtllzx861#10002";
            JX_HOST = @"https://zhjhzxrest-uat.changan.com.cn";
//            appkey = @"m2rnewhja2u5bg#zaqczhj569#10001";
//            JX_HOST = @"https://caccrest.changan.com.cn";
            JX_TYPE = @"zhchangan";
            [[NSUserDefaults standardUserDefaults] setObject:JX_HOST
                                                      forKey:@"JX_CACHEHOST"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            [[NSUserDefaults standardUserDefaults] setObject:JX_TYPE
                                                      forKey:@"JX_CACHETYPE"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
        
        
        NSString *cachedCid = [[NSUserDefaults standardUserDefaults] objectForKey:@"kJXCachedCid"];
        
        // set your own app key here
        NSDictionary *config =
                @{
                  @"cid" : cachedCid,
                  @"crm": @{
                        @"name": @"采蘑菇",
                        @"province": @"广东省",
                        @"city": @"广州市",
                        @"remark": @"帅哥4一个",
                        @"mobile": cachedCid
                  }
                   };
        
        
        [sClient initializeSDKWithAppKey:appkey
                        andLaunchOptions:nil
                               andConfig:config];
    //    [sJXHUD showMessageWithActivityIndicatorView:@"正在登录..."];
        [[SLHudView sharedHUD] showHUD];
        [[JXMCSUserManager sharedInstance] loginWithCallback:^(BOOL success, id responseObject) {
            if (success) {
                [sJXHUD hideHUD];
                [[SLHudView sharedHUD] hideHUD];
                LocalizationSetLanguage(@"zh-Hans");
                
                 if (!sClient.mcsManager.activeService) {
                     JXMcsChatConfig *config = [JXMcsChatConfig defaultConfig];
                     JXGoodsModel *goods = [[JXGoodsModel alloc] init];
                     goods.title = @"长安深蓝1212购车盛典/长安深蓝新车。";
                     goods.price = @"440000.00";
                     goods.url = @"https://www.baidu.com";
                     goods.picture =  @"https://img2.baidu.com/it/u=3454455799,1509395202&fm=253&fmt=auto&app=120&f=JPEG?w=500&h=666";
                     goods.productId = @"678765";
                     
                     config.goodsInfo = goods;
                 }



                
            //    [JXMCSUserManager sharedInstance].deepalRoute = ^(int type, NSString *urlString) {
            //        //以下代码为深蓝传入
            //        NSLog(@"点击了链接=%@",urlString);
            //        NSLog(@"点击了链接type=%d",type);
            //    };
            //
            //    [JXMCSUserManager sharedInstance].deepalMapRoute = ^(double longitude, double latitude, NSString *label, NSString *desc) {
            //        //以下代码为深蓝传入地图代码
            //        NSLog(@"地图longitude= %f",longitude);
            //        NSLog(@"地图latitude= %f",latitude);
            //        NSLog(@"地图label= %@",label);
            //        NSLog(@"地图desc= %@",desc);
            //    };
            //
            //    [JXMCSUserManager sharedInstance].deepalProductRoute = ^(NSString *urlString) {
            //        //以下代码为深蓝传入
            //        NSLog(@"点击了商品链接=%@",urlString);
            //    };
                
                
                if ([JXMCSUserManager sharedInstance].isLogin) {
                    [[JXMCSUserManager sharedInstance] requestCSForUI:self.navigationController withPageTitle:@"baiduTitle" andPageUrl:@"https://www.baidu.com"];
//                    [[JXMCSUserManager sharedInstance] requestCSForUI:self.navigationController];
                }
               
            } else {
                JXError *error = responseObject;
                [sJXHUD showMessage:[error getLocalDescription] duration:1.f];
            }
        }];
    } else {
        //    LocalizationSetLanguage(@"zh-Hans");
            LocalizationSetLanguage(@"zh-Hans");
        //    LocalizationSetLanguage(@"en");
        //    NSDictionary *config =
        //    @{ @"cid" : @"13528111334",
        //       @"crm" : @{@"mobile" : @"13528111334", @"name" : @"张三风"}};
        //    [sClient initializeSDKWithAppKey:@"b2jkmjazcnducw#papoc274#10001"
        //                    andLaunchOptions:nil
        //                           andConfig:config];
        [[SLHudView sharedHUD] showHUD];
             if (!sClient.mcsManager.activeService) {
                 JXMcsChatConfig *config = [JXMcsChatConfig defaultConfig];
                 JXGoodsModel *goods = [[JXGoodsModel alloc] init];
                 goods.title = @"长安深蓝1212购车盛典/长安深蓝新车。";
                 goods.price = @"440000.00";
                 goods.url = @"www.baidu.com";
                 goods.picture =  @"https://img2.baidu.com/it/u=3454455799,1509395202&fm=253&fmt=auto&app=120&f=JPEG?w=500&h=666";
                 goods.productId = @"678765";
                 
                 config.goodsInfo = goods;
             }



            
//            [JXMCSUserManager sharedInstance].deepalRoute = ^(int type, NSString *urlString) {
//                //以下代码为深蓝传入
//                NSLog(@"点击了链接=%@",urlString);
//                NSLog(@"点击了链接type=%d",type);
//            };
//        
//            [JXMCSUserManager sharedInstance].deepalMapRoute = ^(double longitude, double latitude, NSString *label, NSString *desc) {
//                //以下代码为深蓝传入地图代码
//                NSLog(@"地图longitude= %f",longitude);
//                NSLog(@"地图latitude= %f",latitude);
//                NSLog(@"地图label= %@",label);
//                NSLog(@"地图desc= %@",desc);
//            };
//        
//            [JXMCSUserManager sharedInstance].deepalProductRoute = ^(NSString *urlString) {
//                //以下代码为深蓝传入
//                NSLog(@"点击了商品链接=%@",urlString);
//            };
            
            
            if ([JXMCSUserManager sharedInstance].isLogin) {
                [[JXMCSUserManager sharedInstance] requestCSForUI:self.navigationController withPageTitle:@"baiduTitle" andPageUrl:@"https://www.baidu.com"];
                
//                [[JXMCSUserManager sharedInstance] requestCSForUI:self.navigationController];
            }
           
    }

     
}



- (void)zhengzepipeiabiaoqian {
    // 示例 HTML 字符串
            NSString *htmlString = @"这是一个 <a href='https://www.example.com'>示例链接</a> 和另一个 <a href='https://www.test.com'>测试链接</a>。";
            
    // 定义正则表达式模式，用于匹配 <a> 标签
        NSString *pattern = @"(<a\\s+[^>]*>.*?</a>)";
        NSError *error = nil;
        // 创建正则表达式对象
        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern
                                                                               options:NSRegularExpressionCaseInsensitive
                                                                                 error:&error];
        if (error) {
            NSLog(@"正则表达式创建失败: %@", error.localizedDescription);
          
        }
        // 执行替换操作，在匹配到的 <a> 标签前后添加 <br/> 标签
        NSString *result = [regex stringByReplacingMatchesInString:htmlString
                                                           options:0
                                                             range:NSMakeRange(0, htmlString.length)
                                                      withTemplate:@"<br/>$0<br/>"];
    
    NSLog(@"result=%@",result);
}


- (void)dddddd {
    // 包含 <strong> 标签的 HTML 字符串
        NSString *htmlString = @"<p>这是一段普通文本，<strong>这部分stone标签文字会加粗显示</strong>，<b>这部分是b标签文字会加粗显示</b>然后又是普通文本。</p>";

        // 将 HTML 字符串转换为 NSData
        NSData *htmlData = [htmlString dataUsingEncoding:NSUnicodeStringEncoding];

        NSError *error;
        // 将 HTML 数据转换为 NSAttributedString
        NSAttributedString *attributedString = [[NSAttributedString alloc] initWithData:htmlData
                                                                               options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType}
                                                                    documentAttributes:nil
                                                                                 error:&error];
        if (error) {
            NSLog(@"转换 HTML 到富文本时出错: %@", error.localizedDescription);
        } else {
            // 创建 UITextView
            UITextView *textView = [[UITextView alloc] initWithFrame:CGRectMake(50, 300, 300, 200)];
            // 设置富文本内容
            textView.attributedText = attributedString;
            // 添加到视图中
            [self.view addSubview:textView];
        }
    
       
        
}

NSString *processStringWithATags(NSString *originalString) {
    NSString *pattern = @"<a([^>]*)>(.*?)</a>";
    NSError *error = nil;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern options:NSRegularExpressionCaseInsensitive error:&error];
    if (!error) {
        // 替换匹配到的内容，在<a>标签内的内容前添加两个空格
        originalString = [regex stringByReplacingMatchesInString:originalString options:0 range:NSMakeRange(0, originalString.length) withTemplate:@"<a$1>  $2</a>"];
    }
    return originalString;
}

- (void)ecd {
    // 创建 UITextView
        UITextView *textView = [[UITextView alloc] initWithFrame:CGRectMake(50, 100, 300, 200)];
        [self.view addSubview:textView];

        // 原始文本
        NSString *fullText = @"这是一段普通文本，这是需要加粗的文本，这又是一段普通文本。";

        // 找出需要加粗的文本范围
        NSRange rangeToBold = [fullText rangeOfString:@"这是需要加粗的文本"];

        // 创建基础属性
        NSDictionary<NSAttributedStringKey, id> *normalAttributes = @{
            NSFontAttributeName: [UIFont systemFontOfSize:17]
        };

        // 创建加粗属性
        NSDictionary<NSAttributedStringKey, id> *boldAttributes = @{
            NSFontAttributeName: [UIFont boldSystemFontOfSize:17]
        };

        // 创建可变属性字符串
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:fullText attributes:normalAttributes];

        // 为指定范围的文本应用加粗属性
        [attributedString addAttributes:boldAttributes range:rangeToBold];

        // 将属性字符串设置给 UITextView
        textView.attributedText = attributedString;
}

- (void)rrrrrr {
    // 创建 UITextView
       self.textView = [[UITextView alloc] initWithFrame:CGRectMake(50, 450, 300, 200)];
       [self.view addSubview:self.textView];

       // 富文本
       NSString *htmlString = @"这是一段<strong>加粗字体</strong>，这不是，这是一段<b>加b粗字体</b>";

       // 将 HTML 字符串转换为 NSAttributedString
       NSData *htmlData = [htmlString dataUsingEncoding:NSUTF8StringEncoding];
       NSDictionary *options = @{
           NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType,
           NSCharacterEncodingDocumentAttribute: @(NSUTF8StringEncoding)
       };
       NSError *error;
       NSAttributedString *attributedString = [[NSAttributedString alloc] initWithData:htmlData options:options documentAttributes:nil error:&error];

       if (!error) {
           // 创建可变属性字符串
           NSMutableAttributedString *mutableAttributedString = [[NSMutableAttributedString alloc] initWithAttributedString:attributedString];

           // 用于存储加粗字体的范围
           NSMutableArray<NSValue *> *boldRanges = [NSMutableArray array];

           // 遍历属性字符串，找出加粗字体的范围并记录下来
           [mutableAttributedString enumerateAttribute:NSFontAttributeName inRange:NSMakeRange(0, mutableAttributedString.length) options:0 usingBlock:^(id  _Nullable value, NSRange range, BOOL * _Nonnull stop) {
               if ([value isKindOfClass:[UIFont class]]) {
                   UIFont *font = (UIFont *)value;
                   if ([font.fontName containsString:@"Bold"]) {
                       [boldRanges addObject:[NSValue valueWithRange:range]];
                   }
               }
           }];

           // 设置全局字体大小
           [mutableAttributedString addAttribute:NSFontAttributeName
                                           value:[UIFont systemFontOfSize:18]
                                           range:NSMakeRange(0, mutableAttributedString.length)];

           // 为之前记录的加粗范围重新应用加粗样式
           for (NSValue *rangeValue in boldRanges) {
               NSRange boldRange = [rangeValue rangeValue];
               UIFont *boldFont = [UIFont boldSystemFontOfSize:18];
               [mutableAttributedString addAttribute:NSFontAttributeName
                                               value:boldFont
                                               range:boldRange];
           }

           // 将处理后的属性字符串设置给 UITextView
           self.textView.attributedText = mutableAttributedString;
       } else {
           NSLog(@"解析 HTML 文本时出错: %@", error.localizedDescription);
       }
}

- (void)beeeeuttonTitles {
 

    self.buttonTitles = @[@"我的活动", @"我的活动1", @"精彩活动dasdfsdfaaf1", @"精彩活动dasdfsdfaaf2",@"精彩活动dasdfsdfaaf3",@"精彩活动dasdfsdfaaf4",@"精彩活动dasdfsdfaaf5",@"精彩活动dasdfsdfaaf6",@"精彩活动dasdfsdfaaf7",@"精彩活动dasdfsdfaaf8"];

    // 创建 UIScrollView
    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 400, self.view.bounds.size.width, 30)];
    [self.view addSubview:self.scrollView];

    CGFloat x = 10;
    for (NSString *title in self.buttonTitles) {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.frame = CGRectMake(x, 0, 0, 30);
        [button setTitle:title forState:UIControlStateNormal];
        [button setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [button addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];
        [button sizeToFit]; // 让按钮根据文字内容自动调整宽度
        [self.scrollView addSubview:button];
        x += button.frame.size.width + 10; // 按钮之间间隔 10
        [button setBackgroundColor:[UIColor yellowColor]];
    }

    self.scrollView.contentSize = CGSizeMake(x, 30); // 设置滚动视图的内容大小
}

- (void)buttonClicked:(UIButton *)sender {
    NSString *buttonTitle = sender.titleLabel.text;
    NSLog(@"点击了按钮：%@", buttonTitle);
    // 在这里添加按钮点击后的具体逻辑，比如页面跳转等
}

- (void)dwerq {
    _activity = [[JXActivityIndicatorView alloc] initWithFrame:CGRectMake(100, 400, 50, 50)];
//    _activity.hidden = YES;
    _activity.backgroundColor = [UIColor yellowColor];
    [self.view addSubview:_activity];
    
    [_activity startAnimating];
}
@end
