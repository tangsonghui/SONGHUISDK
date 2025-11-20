//
//  JXFlowViewController.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/27.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXFlowViewController.h"
#import "JXFlow.h"
#import <YPNavigationBarTransition/YPNavigationBarTransition.h>
#import "UIColor+ZWHexColor.h"
#import "UIImage+Extensions.h"
#import "JXSDKHelper.h"


@interface JXFlowViewController ()<YPNavigationBarConfigureStyle>
@property(nonatomic, strong) UITextView *flowLabel;
@end

@implementation JXFlowViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupDefaultLeftButtonItem];
    self.flowLabel.frame = CGRectMake(0, 0, self.view.bounds.size.width, self.view.bounds.size.height-64);
    [self.view addSubview:self.flowLabel];
    
//    NSMutableString *showString = [[NSMutableString alloc] init];
    NSMutableAttributedString *showAttributedString = [[NSMutableAttributedString alloc] init];
    for (int i = 0; i < self.flowArray.count; i++) {
        JXFlow *flow = self.flowArray[i];
        JXALogMsg(@"flow.title=%@",flow.title);
        NSMutableAttributedString *flowTitle = [[NSMutableAttributedString alloc] initWithString:flow.title];
        [flowTitle
         addAttribute:NSFontAttributeName
         value:[UIFont systemFontOfSize:16]
         range:NSMakeRange(0, [flowTitle.string length])];
        [flowTitle addAttribute:NSForegroundColorAttributeName
                                       value:JXColorRGB(90, 96, 102)
                            range:NSMakeRange(0, [flowTitle.string length])];
        
        NSMutableParagraphStyle *paragraphStyle1 = [[NSMutableParagraphStyle alloc] init];
        [paragraphStyle1 setAlignment:NSTextAlignmentCenter];
        
        [flowTitle addAttribute:NSParagraphStyleAttributeName
                                 value:paragraphStyle1
                                 range:NSMakeRange(0, flowTitle.length)];
        

        
        // 创建一个包含换行符的NSAttributedString
        NSAttributedString *newLine = [[NSAttributedString alloc] initWithString:@"\n\n"];
        
        JXALogMsg(@"flow.content=%@",flow.content);
//        flow.content = @"<p>这是一段普通文本，<b>这部分文字会加粗显示</b>，然后又是普通文本。</p>";
        NSMutableAttributedString *flowContent = [[NSMutableAttributedString alloc]
                                                  initWithData:[flow.content dataUsingEncoding:NSUnicodeStringEncoding]
                                                       options:@{
                                                           NSDocumentTypeDocumentAttribute : NSHTMLTextDocumentType
                                                       }
                                            documentAttributes:nil
                                                         error:nil];
//        [[NSMutableAttributedString alloc] initWithString:flow.content];
        [flowContent
         addAttribute:NSFontAttributeName
         value:[UIFont systemFontOfSize:16]
         range:NSMakeRange(0, [flowContent.string length])];
        [flowContent addAttribute:NSForegroundColorAttributeName
                                       value:JXColorRGB(90, 96, 102)
                            range:NSMakeRange(0, [flowContent.string length])];
        [flowContent addAttribute:NSDocumentTypeDocumentAttribute
                                       value:NSHTMLTextDocumentType
                            range:NSMakeRange(0, [flowContent.string length])];
        
        NSMutableParagraphStyle *paragraphStyle2 = [[NSMutableParagraphStyle alloc] init];
        [paragraphStyle2 setAlignment:NSTextAlignmentLeft];
        [flowContent addAttribute:NSParagraphStyleAttributeName
                                 value:paragraphStyle2
                                 range:NSMakeRange(0, flowContent.length)];
        
       
        
        
        // 追加换行符
        [showAttributedString appendAttributedString:flowTitle];
        [showAttributedString appendAttributedString:newLine];
        [showAttributedString appendAttributedString:flowContent];
        [showAttributedString appendAttributedString:newLine];
   
        
//        NSString *bFlowTitle = [NSString stringWithFormat:@"<b>%@</b><br>",flow.title];
        
//        [showString appendString:bFlowTitle];
//        [showString appendString:flow.content];
    }
    
//    NSMutableAttributedString *showAttributedString = [[NSMutableAttributedString alloc]
//           initWithData:[showString dataUsingEncoding:NSUnicodeStringEncoding]
//                       options:@{
//                           NSDocumentTypeDocumentAttribute : NSHTMLTextDocumentType
//                       }
//            documentAttributes:nil
//                         error:nil];
//    [showAttributedString
//     addAttribute:NSFontAttributeName
//     value:[UIFont systemFontOfSize:16]
//     range:NSMakeRange(0, [showAttributedString.string length])];
//    
//    [showAttributedString addAttribute:NSForegroundColorAttributeName
//                                   value:JXColorRGB(25, 25, 25)
//                        range:NSMakeRange(0, [showAttributedString.string length])];
//
    
    //20250424松辉
//    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
//    [paragraphStyle setAlignment:NSTextAlignmentLeft];
//    
//    [showAttributedString addAttribute:NSParagraphStyleAttributeName
//                             value:paragraphStyle
//                             range:NSMakeRange(0, showAttributedString.length)];
//    
//    [showAttributedString addAttribute:NSDocumentTypeDocumentAttribute
//                             value:NSHTMLTextDocumentType
//                             range:NSMakeRange(0, showAttributedString.length)];
    

//    // Do any additional setup after loading the view.
//    
//    JXALogMsg(@"showString=%@",showString);
    self.flowLabel.attributedText = showAttributedString;
}

- (UITextView *)flowLabel {
    if (!_flowLabel) {
        _flowLabel = [[UITextView alloc] init];
        _flowLabel.dataDetectorTypes = UIDataDetectorTypeAll;
        _flowLabel.backgroundColor = [UIColor whiteColor];
        [_flowLabel setSelectable: YES];
        [_flowLabel setEditable:NO];
        [_flowLabel setScrollEnabled:YES];
        _flowLabel.textContainerInset = UIEdgeInsetsMake(10, 10, 10, 10);
        [_flowLabel setTextAlignment:NSTextAlignmentLeft];
        _flowLabel.font = [UIFont systemFontOfSize:15];
        _flowLabel.textColor = [UIColor blackColor];
        _flowLabel.layer.cornerRadius = 5;
        _flowLabel.clipsToBounds = YES;
    }
    return _flowLabel;
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

//#pragma mark-yp_navigtionBarConfiguration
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
