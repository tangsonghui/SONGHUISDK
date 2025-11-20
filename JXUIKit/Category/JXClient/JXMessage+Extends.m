//
//  JXMessage+Extends.m
//

#import "JXMessage+Extends.h"
#import <objc/runtime.h>
#import "JXSDKHelper.h"
#import "JXEmotion.h"
#import "NSString+Extends.h"
#import "SDWebImageManager.h"
static void *kText = &kText;
static void *kwechatText = &kwechatText;
static void *kAvatarImage = &kAvatarImage;
static void *kNickname = &kNickname;
static void *kCellHeight = &kCellHeight;
static void *kCellWidth = &kCellWidth;
static void *kIndexInTableView = &kIndexInTableView;
static void *kProgress = &kProgress;
static void *kFailedName = &kFailedName;
static void *kIsMediaPlaying = &kIsMediaPlaying;
static void *kAttributedText = &kAttributedText;
static void *kURLMatches = &kURLMatches;
static void *kHasHTMLTag = &kHasHTMLTag;
static void *kIsSetHTMLlink = &kIsSetHTMLlink;

@implementation JXMessage (Extends)

- (UIImage *)avatarImage {
    UIImage *image = objc_getAssociatedObject(self, kAvatarImage);
    if (!image) {
        image = JXChatImage(@"head_robot");
        JXALogMsg(@"avatarImag1e=%@",self.textToDisplay);
    }
    return image;
}

- (void)setAvatarImage:(UIImage *)avatarImage {
    objc_setAssociatedObject(self, kAvatarImage, avatarImage, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSString *)failedImageName {
    NSString *name = objc_getAssociatedObject(self, kFailedName);
    if (!name) {
        name = @"ms_failed";
    }
    return name;
}

- (void)setFailedImageName:(NSString *)failedImageName {
    objc_setAssociatedObject(self, kFailedName, failedImageName, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSString *)nickname {
    return objc_getAssociatedObject(self, kNickname);
}

- (void)setNickname:(NSString *)nickname {
    objc_setAssociatedObject(self, kNickname, nickname, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (CGFloat)cellHeight {
    NSNumber *height = objc_getAssociatedObject(self, kCellHeight);
    return height ? height.doubleValue : -1;
}

- (void)setCellHeight:(CGFloat)cellHeight {
    NSNumber *height = [NSNumber numberWithDouble:cellHeight];
    objc_setAssociatedObject(self, kCellHeight, height, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (CGFloat)cellWidth {
    NSNumber *width = objc_getAssociatedObject(self, kCellWidth);
    return width ? width.doubleValue : -1;
}

- (void)setCellWidth:(CGFloat)cellWidth {
    NSNumber *width = [NSNumber numberWithDouble:cellWidth];
    objc_setAssociatedObject(self, kCellWidth, width, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, kAttributedText, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSInteger)indexInTableView {
    NSNumber *index = objc_getAssociatedObject(self, kIndexInTableView);
    return index ? index.integerValue : -1;
}

- (void)setIndexInTableView:(NSInteger)indexInTableView {
    objc_setAssociatedObject(self, kIndexInTableView, [NSNumber numberWithInteger:indexInTableView],
                             OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (float)progress {
    NSNumber *n = objc_getAssociatedObject(self, kProgress);
    return n ? n.floatValue : 0;
}

- (void)setProgress:(float)progress {
    objc_setAssociatedObject(self, kProgress, [NSNumber numberWithFloat:progress],
                             OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)isMediaPlaying {
    NSNumber *playing = objc_getAssociatedObject(self, kIsMediaPlaying);
    return playing.boolValue;
}

- (void)setIsMediaPlaying:(BOOL)isMediaPlaying {
    objc_setAssociatedObject(self, kIsMediaPlaying, [NSNumber numberWithBool:isMediaPlaying],
                             OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)isSetHTMLlink {
    NSNumber *playing = objc_getAssociatedObject(self, kIsSetHTMLlink);
    return playing.boolValue;
}

- (void)setIsSetHTMLlink:(BOOL)isSetHTMLlink {
    objc_setAssociatedObject(self, kIsSetHTMLlink, [NSNumber numberWithBool:isSetHTMLlink],
                             OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)isSender {
    return self.direction == JXMessageDirectionSend;
}

- (NSString *)textWithEmoji {
    NSString *ret;
    if ((ret = objc_getAssociatedObject(self, kText))) {
        return ret;
    }
    ret = [NSString convertToSystemEmoji:self.textToDisplay];
    objc_setAssociatedObject(self, kText, ret, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return ret;
}

- (NSAttributedString *)textWithWechatEmoji:(NSString *)text {
    NSAttributedString *ret;
    if ((ret = objc_getAssociatedObject(self, kwechatText))) {
        return ret;
    }
    ret = [JXEmotion attributedEmojiStringWithText:text];
    if (!ret) {
        ret = [[NSAttributedString alloc] initWithString:@""];
    }
    objc_setAssociatedObject(self, kwechatText, ret, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return ret;
}

- (UIImage *)defaultImage {
    return JXChatImage(@"PhotoDefaultIcon");
}

- (CGSize)thumbnailImageSize {
    CGSize ret = CGSizeMake(0, 0);
    if (self.type == JXMessageTypeImage || self.type == JXMessageTypeVideo) {
        UIImage *img = [UIImage imageWithContentsOfFile:self.thumbUrlToDisplay];
        if (!img) {
            img = [self defaultImage];
        }
        ret = img.size;
    }
    return ret;
}

- (NSString *)fileSizeDes {
    if (self.fileSize > 1024 * 1024) {
        return [NSString stringWithFormat:@"%.2fM", (float)self.fileSize / (1024 * 1024)];
    } else if (self.fileSize > 1024) {
        return [NSString stringWithFormat:@"%.2fK", (float)self.fileSize / 1024];
    } else {
        return [NSString stringWithFormat:@"%.2fB", (float)self.fileSize];
    }
}

- (NSString *)durationDes {
    if (self.type == JXMessageTypeVideo) {
        NSInteger m = self.duration / 60;
        NSInteger s = self.duration % 60;
        return [NSString stringWithFormat:@"%02zd:%02zd", m, s];
    } else if (self.type == JXMessageTypeAudio) {
        NSInteger s = (int)self.duration;
        if (self.duration > s) {
            s += 1;
        }
        
        NSMutableString *res = [NSMutableString string];
        for (NSInteger i = s; i > 1; --i) {
            if (i > 20) i = 20;
            [res appendString:@"  "];
        }
//        if (self.isSender) {
//            return [NSString stringWithFormat:@"%@%zd''", res, s];
//        } else {
//            return [NSString stringWithFormat:@"%zd''%@", s, res];
//        }
        
        if (self.isSender) {
            return [NSString stringWithFormat:@"%zd''", s];
        } else {
            return [NSString stringWithFormat:@"%zd''", s];
        }
    }
    return nil;
}

- (NSMutableAttributedString *)attributedText {
    NSMutableAttributedString *ret;
    if ((ret = objc_getAssociatedObject(self, kAttributedText))) {
        return ret;
    }
    NSString *textToDisplay = [self setHTMLlink:self.textToDisplay];
    self.textToDisplay = textToDisplay;
   NSString *fixtext = [self fixRobotFlowHTMLlink:self.textToDisplay];

    self.textToDisplay = fixtext;
    JXALogMsg(@"textToDisplay222=%@",self.textToDisplay);
    if ([self hasHTMLTag]) {
       
        if (self.cellWidth > 0) {
        
            textToDisplay = [self fixImgSizeInHTML:self.cellWidth];
        }
        JXALogMsg(@"textToDisplay2221=%@",textToDisplay);
        textToDisplay = [self setHTMLlink:textToDisplay];
//        self.textToDisplay = textToDisplay;
        self.textToDisplay = [textToDisplay stringByReplacingPatternInString:@"\n" withTemplate:@"<br/>"];
        JXALogMsg(@"textToDisplay223=%@",self.textToDisplay);
        
        
//        [self loadHTMLString:self.textToDisplay intoTextView:nil];
        
        
        
        
        //张超 20250430
        //###################
        // 1. 使用正则表达式提取所有 <audio> 和 <video> 的 src 链接
        NSError *error = nil;
        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<(audio|video)[^>]+src=\"([^\"]+)\"[^>]*>" options:0 error:&error];
        NSMutableString *processedHtml = [self.textToDisplay mutableCopy];
        __block NSInteger offset = 0;
        [regex enumerateMatchesInString:self.textToDisplay options:0 range:NSMakeRange(0, self.textToDisplay.length) usingBlock:^(NSTextCheckingResult *result, NSMatchingFlags flags, BOOL *stop) {
            NSRange tagRange = [result rangeAtIndex:0];
            NSRange srcRange = [result rangeAtIndex:2];
            NSString *srcUrl = [self.textToDisplay substringWithRange:srcRange];
            // 将 <audio> 或 <video> 标签替换为可点击链接
            NSString *replacement = [NSString stringWithFormat:@"<a href=\"%@\">%@</a>", srcUrl, srcUrl];
            [processedHtml replaceCharactersInRange:NSMakeRange(tagRange.location + offset, tagRange.length) withString:replacement];
            offset += (replacement.length - tagRange.length);
        }];
        // 2. 生成 NSAttributedString
        NSData *htmlData = [processedHtml dataUsingEncoding:NSUnicodeStringEncoding];
        ret = [[NSMutableAttributedString alloc] initWithData:htmlData
                                                                     options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType}
                                                          documentAttributes:nil
                                                                       error:&error];
        
        //###################
        
        //注释
        //NSUnicodeStringEncoding
//        ret = [[NSMutableAttributedString alloc]
//                      initWithData:[self.textToDisplay dataUsingEncoding:NSUTF8StringEncoding]
//                           options:@{
//                               NSDocumentTypeDocumentAttribute : NSHTMLTextDocumentType,
//                               NSCharacterEncodingDocumentAttribute: @(NSUTF8StringEncoding)
//                           }
//                documentAttributes:nil
//                             error:nil];


        JXALogMsg(@"urlMatches=%zd",[self urlMatches].count);

    } else if ((self.type == JXMessageTypeText || self.type == JXMessageTypeLeaveMessage || self.type == JXMessageTypeSatisfield || self.type == JXMessageTypeThreeInOne || self.type == JXMessageTypeLogistics) && [self urlMatches].count && !self.isNotCheckPhone) {
        ret = [[NSMutableAttributedString alloc] initWithString:textToDisplay];
        for (NSTextCheckingResult *match in [self urlMatches]) {
            if ([match resultType] == NSTextCheckingTypeLink ||
                [match resultType] == NSTextCheckingTypeReplacement ||
                [match resultType] == NSTextCheckingTypePhoneNumber) {
                NSRange matchRange = [match range];
//                [ret addAttribute:NSUnderlineStyleAttributeName
//                               value:[NSNumber numberWithInteger:NSUnderlineStyleNone]
//                               range:matchRange];

            }
        }
    } else if ((self.type == JXMessageTypeText || self.type == JXMessageTypeLeaveMessage || self.type == JXMessageTypeSatisfield || self.type == JXMessageTypeThreeInOne || self.type == JXMessageTypeLogistics) &&
               [self textWithWechatEmoji:textToDisplay].string.length) {
        ret = [[self textWithWechatEmoji:textToDisplay] mutableCopy];
    }

    
    // 创建可变属性字符串
    NSMutableAttributedString *mutableAttributedString = [[NSMutableAttributedString alloc] initWithAttributedString:ret];

            // 用于存储加粗字体的范围
            NSMutableArray<NSValue *> *boldRanges = [NSMutableArray array];

            // 遍历属性字符串，找出加粗字体的范围并记录下来
    [mutableAttributedString enumerateAttribute:NSFontAttributeName inRange:NSMakeRange(0, mutableAttributedString.length) options:0 usingBlock:^(id  _Nullable value, NSRange range, BOOL * _Nonnull stop) {
        if ([value isKindOfClass:[UIFont class]]) {
            UIFont *font = (UIFont *)value;
            if ([font.fontName containsString:@"Bold"]) {
                JXALogMsg(@"有加粗字体");
                [boldRanges addObject:[NSValue valueWithRange:range]];
            }
        }
    }];
    self.boldRanges = boldRanges;
    
    if (ret) {
        objc_setAssociatedObject(self, kAttributedText, ret, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    JXALogMsg(@"ret223=%@",ret.string);
    
    
    return ret;
}



- (NSMutableAttributedString *)attributedTextWithText:(NSString *)text {
    NSMutableAttributedString *ret;
    BOOL hasHtml = NO;
    NSRegularExpression *regex =
            [NSRegularExpression regularExpressionWithPattern:
             @"<(img|br|p|a)[^>]+>|</?p>|<b>|</b>|<div>|</div>|<br>|<p>|</p>|<span>|</span>|<a>"
                                                      options:NSRegularExpressionCaseInsensitive
                                                        error:nil];
    NSTextCheckingResult *match = [regex firstMatchInString:text
                                                    options:NSMatchingReportCompletion
                                                      range:NSMakeRange(0, text.length)];
    hasHtml = match ? YES : NO;
    if (hasHtml) {
            NSString *imgWidth = [NSString stringWithFormat:@"<img style=\"max-width:%ld;\"", (long)self.cellWidth];
            NSString *tmp = [text stringByReplacingPatternInString:@"<p>" withTemplate:@" "];

            //p标签转换行
            tmp = [text stringByReplacingPatternInString:@"<p>" withTemplate:@""];
            tmp = [tmp stringByReplacingPatternInString:@"</p>" withTemplate:@"<br/>"];

            //去除字符串最后的<br/>,三合一不去掉
        if (self.type != JXMessageTypeThreeInOne) {
            NSString *ss = [tmp substringWithRange:NSMakeRange(tmp.length -5 , 5)];
            if ([ss isEqualToString:@"<br/>"]) {
                tmp = [tmp substringToIndex:tmp.length -5];
                JXALogMsg(@"去除字符串最后的<br/>,三合一不去掉");
            }
        }
        //张超
        NSString *searchPattern = imgWidth;
        // 直接匹配
        BOOL containsStyle = ([tmp rangeOfString:searchPattern].location != NSNotFound);
        JXALogMsg(@"zc是否包含样式：%@", containsStyle ? @"是" : @"否");
        if(containsStyle) {
            text = tmp;
        }else{
            tmp = [tmp stringByReplacingOccurrencesOfString:@"<img" withString:imgWidth];

            text = tmp;
        }
        
            
           
        }
    ret = [[NSMutableAttributedString alloc]
           initWithData:[text dataUsingEncoding:NSUnicodeStringEncoding]
                       options:@{
                           NSDocumentTypeDocumentAttribute : NSHTMLTextDocumentType
                       }
            documentAttributes:nil
                         error:nil];
    [ret
     addAttribute:NSFontAttributeName
     value:[UIFont boldSystemFontOfSize:16]
     range:NSMakeRange(0, [ret.string length])];
    
    [ret addAttribute:NSForegroundColorAttributeName
                                   value:JXColorRGB(25, 25, 25)
                        range:NSMakeRange(0, [ret.string length])];
    

    return ret;
}
    
- (NSString *)setHTMLlink:(NSString *)textToDisplay {
    if (self.isSetHTMLlink) {
        return textToDisplay;
    }
    JXALogMsg(@"vvvv==%@",textToDisplay);
    NSDictionary *guide = self.guide;
    NSMutableString *str = [NSMutableString stringWithFormat:@"%@",textToDisplay];
    if (guide) {
        NSArray *questionList = guide[@"questionList"];
        if (questionList.count) {
            for (NSString *question in questionList) {
                NSRegularExpression *regex =
                [NSRegularExpression regularExpressionWithPattern:
                 question options:NSRegularExpressionCaseInsensitive
                                                            error:nil];
               NSArray *matchs = [regex matchesInString:str options:NSMatchingReportCompletion range:NSMakeRange(0, str.length)];
                NSTextCheckingResult *match = matchs.lastObject;
                if (match.range.location!= NSNotFound) {
                    NSString *urlstr = [NSString stringWithFormat:@"%@%@",@"jiaxin://",question];
                    NSString *utf8Str = [urlstr stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
                    NSString *frontTag = [NSString stringWithFormat:@"<a href=\"%@\">",utf8Str];
                    NSString *bagTag = @"</a>";
                    [str insertString:bagTag atIndex:match.range.location + match.range.length];
                    [str insertString:frontTag atIndex:match.range.location];
                }
            }
        }
    }
    self.isSetHTMLlink = YES;
    return [NSString stringWithString:str];
}

- (NSString *)fixRobotFlowHTMLlink:(NSString *)textToDisplay {
    NSString *fixTextToDisplay = [textToDisplay copy];
    NSString *urlPattern =  @"<a href=(?:.*?)>(.*?)<\\/a>";
    NSError *error = nil;
    NSRegularExpression *regex =
            [NSRegularExpression regularExpressionWithPattern:urlPattern
                                                      options:NSRegularExpressionCaseInsensitive
                                                        error:&error];

    NSArray *matches = [regex matchesInString:textToDisplay
                                      options:NSMatchingReportCompletion
                                        range:NSMakeRange(0, [textToDisplay length])];
    
//    NSMutableArray *substrs = [NSMutableArray array];
//    NSTextCheckingResult *firstMatch = [matches firstObject];
//    NSRange firstRange = NSMakeRange(0, ([firstMatch range].location -1));
//    NSString *firstSubstr = [textToDisplay substringWithRange:firstRange];
//    JXALogMsg(@"firstSubstr=%@",firstSubstr);
//    [substrs addObject:firstSubstr];
    
    for (NSTextCheckingResult *match in [matches reverseObjectEnumerator]) {
        NSRange matchRange = [match range];
        NSString *subStr = [textToDisplay substringWithRange:matchRange];
        JXALogMsg(@"subStr=%@",subStr);
        //替换a标签的链接
        NSString *fid;
        NSString *currentQuestion;
        //1、查找 rel=\"6271\"
//        NSRegularExpression *regex =
//                [NSRegularExpression regularExpressionWithPattern:
//                 @"rel=\".*?\"  options:NSRegularExpressionCaseInsensitive
//                                                            error:nil];
        NSRegularExpression *regexfid =
                [NSRegularExpression regularExpressionWithPattern:
                 @"rel=\".*?\""
                                                          options:NSRegularExpressionCaseInsensitive
                                                            error:nil];
        NSTextCheckingResult *fidmatch = [regexfid firstMatchInString:subStr
                                                        options:NSMatchingReportCompletion
                                                          range:NSMakeRange(0, subStr.length)];
        if (fidmatch) {
            NSString *fidMatchStr = [subStr substringWithRange:[fidmatch range]];
            JXALogMsg(@"fidMatchStr=%@",fidMatchStr);
            
//            NSRange relrange = [fidMatchStr rangeOfString:@"rel="];
//            NSRange relLastRange = [fidMatchStr rangeOfString:@"\""];
//            fid = [fidMatchStr substringWithRange:NSMakeRange(relrange.location +relrange.length +1, relLastRange.location - (relrange.location +relrange.length +1))];
            
            fid = [fidMatchStr substringWithRange:NSMakeRange(5, fidMatchStr.length - 6)];
            JXALogMsg(@"fid = %@",fid);
            
        }
        
        //2、查找>充币MEMO错误或漏写</a>
        NSRegularExpression *regexqa =
                [NSRegularExpression regularExpressionWithPattern:
                 @">.*?</a>"
                                                          options:NSRegularExpressionCaseInsensitive
                                                            error:nil];
        NSTextCheckingResult *qamatch = [regexqa firstMatchInString:subStr
                                                        options:NSMatchingReportCompletion
                                                          range:NSMakeRange(0, subStr.length)];
        if (qamatch) {
            NSString *qaMatchStr = [subStr substringWithRange:[qamatch range]];
            JXALogMsg(@"qaMatchStr=%@",qaMatchStr);
            
            
            currentQuestion = [qaMatchStr substringWithRange:NSMakeRange(1, qaMatchStr.length - 5)];
            
            JXALogMsg(@"currentQuestion = %@",currentQuestion);
            
        }
        
        //3、组装一个链接 robotFlow://flowhtml?originalQuestion=xxx&currentQuestion=xxx&fid=6271
//        NSString *htmlLink = [NSString stringWithFormat:@"robotFlow://flowhtml?originalQuestion=%@&currentQuestion=%@&fid=%@",self.question,currentQuestion,fid];
        /*
        NSRegularExpression *regexjavascript =
                [NSRegularExpression regularExpressionWithPattern:
                 @"href=.*? "
                                                          options:NSRegularExpressionCaseInsensitive
                                                            error:nil];
        NSTextCheckingResult *javascriptmatch = [regexjavascript firstMatchInString:subStr
                                                        options:NSMatchingReportCompletion
                                                          range:NSMakeRange(0, subStr.length)];
        
        if (javascriptmatch) {
            NSString *javascriptmatchStr = [subStr substringWithRange:[javascriptmatch range]];
            JXALogMsg(@"javascriptmatchStr=%@",javascriptmatchStr);
            NSString *htmlLink1 = [NSString stringWithFormat:@"robotFlow://flowhtml?originalQuestion=%@&currentQuestion=%@&fid=%@",currentQuestion,currentQuestion,fid];
            NSString *htmlEndLink = [NSString stringWithFormat:@"href='%@' ",htmlLink1];
            JXALogMsg(@"htmlEndLink=%@",htmlEndLink);
            NSString *fixEndSubStr = [subStr stringByReplacingOccurrencesOfString:javascriptmatchStr withString:htmlEndLink];
            JXALogMsg(@"fixEndSubStr=%@",fixEndSubStr);
            fixTextToDisplay = [fixTextToDisplay stringByReplacingOccurrencesOfString:subStr withString:fixEndSubStr];
            JXALogMsg(@"fixTextToDisplay=%@",fixTextToDisplay);
            return fixTextToDisplay;
        }
        
        */
 
        
        //4、替换https://jiaxinfaq.faqrobot.cn/javascript:void(0);
//        NSString *fixSubStr = [subStr stringByReplacingOccurrencesOfString:@"https://jiaxinfaq.faqrobot.cn/javascript:void(0);" withString:htmlLink];
       NSString *host = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"JX_HOST"];
        NSString *javascriptStr = @"https://jiaxinfaq.faqrobot.cn/javascript:void(0);";
        if ([host isEqualToString:@"https://kfrest-t.changan.com.cn"]) {
            javascriptStr = @"javascript:void(0);";
        }
         
        if ([host isEqualToString:@"https://kfrest.changan.com.cn"]) {
            javascriptStr = @"http://kfrobot.changan.com.cn/javascript:void(0);";
        }
        NSString *htmlLink = [NSString stringWithFormat:@"robotFlow://flowhtml?originalQuestion=%@&currentQuestion=%@&fid=%@",currentQuestion,currentQuestion,fid];
        NSString *fixSubStr = [subStr stringByReplacingOccurrencesOfString:javascriptStr withString:htmlLink];
        JXALogMsg(@"fixSubStr=%@",fixSubStr);
//        [substrs addObject:subStr];
        fixTextToDisplay = [fixTextToDisplay stringByReplacingOccurrencesOfString:subStr withString:fixSubStr];
        JXALogMsg(@"fixText=%@",fixTextToDisplay);
        
    }
    
//    NSTextCheckingResult *lastMatch = [matches lastObject];
//    NSString *lastSubstr = [textToDisplay substringFromIndex:lastMatch.range.location + lastMatch.range.length];
//    JXALogMsg(@"lastSubstr=%@",lastSubstr);
//    [substrs addObject:lastSubstr];
    
    //替换src标签的链接
    if ([fixTextToDisplay containsString:@"src="]) {
        if (!self.fixRobotSrcHTMLlink) {
            JXALogMsg(@"替换src标签的链接");
            fixTextToDisplay = [self fixRobotSrcHTMLlink1:fixTextToDisplay];
        }
    }
   
    return fixTextToDisplay;
}

- (NSString *)fixRobotSrcHTMLlink:(NSString *)textToDisplay {

    NSString *fixTextToDisplay = [textToDisplay copy];
    NSString *src = @"/pri-jimi-source";
    NSString *urlstr = [sClient.mcsManager mcsHostURLString];
    NSString *replaceSrc = [NSString stringWithFormat:@"%@/pri-jimi-source",urlstr];
   
    fixTextToDisplay =  [fixTextToDisplay stringByReplacingOccurrencesOfString:src withString:replaceSrc];
    self.imageUrlStrings = [self getImageurlFromHtml:fixTextToDisplay];
    self.fixRobotSrcHTMLlink = YES;
    return fixTextToDisplay;
}

- (NSString *)fixRobotSrcHTMLlink1:(NSString *)textToDisplay {

    NSString *fixTextToDisplay = [textToDisplay copy];
    
    
    // 正则表达式模式，匹配 <img> 标签及其 src 属性值
            NSString *pattern = @"<img\\s+[^>]*src=\"([^\"]+)\"[^>]*>";
            
            // 创建 NSRegularExpression 对象
            NSError *error = nil;
            NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern
                                                                                 options:0
                                                                                   error:&error];
       
            
            // 进行匹配
            NSArray<NSTextCheckingResult *> *matches = [regex matchesInString:fixTextToDisplay
                                                                     options:0
                                                                       range:NSMakeRange(0, fixTextToDisplay.length)];
            
           BOOL isNeedFix = YES;
            // 处理匹配结果
            for (NSTextCheckingResult *match in matches) {
                // 提取 src 属性值
                NSString *src = [fixTextToDisplay substringWithRange:[match rangeAtIndex:1]];
                JXALogMsg(@"匹配到的图片 src: %@", src);
                if ([src containsString:@"http"] && [src containsString:@"pri-jimi-source"]) {
                    isNeedFix = NO;
                    break;
                }
            }
    if (isNeedFix) {
        NSString *src = @"/pri-jimi-source";
        NSString *urlstr = [sClient.mcsManager mcsHostURLString];
        NSString *replaceSrc = [NSString stringWithFormat:@"%@/pri-jimi-source",urlstr];
       
        fixTextToDisplay =  [fixTextToDisplay stringByReplacingOccurrencesOfString:src withString:replaceSrc];
       
    }
    self.imageUrlStrings = [self getImageurlFromHtml:fixTextToDisplay];
    self.fixRobotSrcHTMLlink = YES;
   
    return fixTextToDisplay;
}

- (NSArray *)getImageurlFromHtml:(NSString *)textToDisplay
{
    if (textToDisplay.length==0) {
        return nil;
    }
    NSString *webStr  = [NSString stringWithFormat:@"%@",textToDisplay];
    NSMutableArray *imageurlArray = [NSMutableArray array];
    NSMutableArray *rangeArr = [NSMutableArray arrayWithCapacity:1];
    
    //标签匹配
//    NSString *parten = @"<img(.*?)>";
    NSString *parten = @"src(.*?)>";
//    NSString *parten = @"src";
    NSError* error = NULL;
    NSRegularExpression *reg = [NSRegularExpression regularExpressionWithPattern:parten options:0 error:&error];
    
    NSArray* match = [reg matchesInString:webStr options:0 range:NSMakeRange(0, webStr.length - 1)];
    
    for (NSTextCheckingResult * result in match) {
        
        //过去数组中的标签
        NSRange range = [result range];
        [rangeArr addObject:NSStringFromRange(range)];
        NSString * subString = [webStr substringWithRange:range];
        JXALogMsg(@"imageirrl=%@",subString);
        
        //从图片中的标签中提取ImageURL
        NSRegularExpression *subReg = [NSRegularExpression regularExpressionWithPattern:@"https://(.*?)\"" options:0 error:NULL];
        NSArray* match = [subReg matchesInString:subString options:0 range:NSMakeRange(0, [subString length] - 1)];
        if (match.count == 0) {
            return nil;
        }
        NSTextCheckingResult * subRes = match[0];
        NSRange subRange = [subRes range];
        subRange.length = subRange.length -1;
        NSString * imagekUrl = [subString substringWithRange:subRange];
        
        //将提取出的图片URL添加到图片数组中
        [imageurlArray addObject:imagekUrl];
        JXALogMsg(@"imagekUrl=%@",imagekUrl);
    }
    return imageurlArray;
}

//- (void)setHTMLlink:(NSString *)textToDisplay {
//        NSDictionary *guide = self.guide;
//        if (guide) {
//            NSArray *questionList = guide[@"questionList"];
//            if (questionList.count) {
//                for (NSString *question in questionList) {
//                    JXALogMsg(@"question= %@",question);
//                    JXALogMsg(@"textToDisplay = %@",textToDisplay);
//                   NSString *text1 = [textToDisplay stringByReplacingOccurrencesOfString:@"<br/>" withString:@""];
//                   NSString *text2= [text1 stringByReplacingOccurrencesOfString:@"<br>" withString:@""];
//                    NSRange range = [text2 rangeOfString:question];
//                    JXALogMsg(@"text2 = %@",text2);
//                    JXALogMsg(@"range.location = %zd,length = %zd,texttodisplay.length= %zd",range.location,range.length,textToDisplay.length);
//                    if (range.location!= NSNotFound) {
//                        NSString *urlstr = [NSString stringWithFormat:@"%@%@",@"jiaxin://",question];
//                       NSString *utf8Str = [urlstr stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
//                        NSURL *url = [NSURL URLWithString:utf8Str];
//                         JXALogMsg(@"url = %@",url.absoluteString);
//                        if (range.location + range.length < text2.length) {
////    [ret addAttribute:NSLinkAttributeName value:url range:[text2 rangeOfString:question]];
//                        }
//
//
//                    }
//                }
//            }
//        }
//}
#pragma mark - url parsing

- (NSString *)fixImgSizeInHTML:(NSInteger)width {
    
    NSString *imgWidth = [NSString stringWithFormat:@"<img style=\"max-width:%ld;\"", (long)width];
    NSString *tmp = [self.textToDisplay stringByReplacingPatternInString:@"<p>" withTemplate:@""];
    
    NSString *searchPattern = imgWidth;

    // 直接匹配
    BOOL containsStyle = ([tmp rangeOfString:searchPattern].location != NSNotFound);
    JXALogMsg(@"是否包含样式：%@", containsStyle ? @"是" : @"否");
    if(containsStyle){
        tmp = [self.textToDisplay stringByReplacingPatternInString:@"<p>" withTemplate:@""];
        
    }else{
        
        
        //p标签转换行
        tmp = [self.textToDisplay stringByReplacingPatternInString:@"<p>" withTemplate:@""];
        
        //去除字符串最后的<p/>
        NSString *ss = [tmp substringWithRange:NSMakeRange(tmp.length -4 , 4)];
        if ([ss isEqualToString:@"</p>"]) {
            tmp = [tmp substringToIndex:tmp.length -4];
            JXALogMsg(@"去除字符串最后的</p>");
        }
        //把其他的p标签换成br标签
        tmp = [tmp stringByReplacingPatternInString:@"</p>" withTemplate:@"<br/>"];
        
        //    //去除字符串最后的<br/>
        //    NSString *ss = [tmp substringWithRange:NSMakeRange(tmp.length -5 , 5)];
        //    if ([ss isEqualToString:@"<br/>"]) {
        ////        tmp = [tmp substringToIndex:tmp.length -5];
        //        JXALogMsg(@"去除字符串最后的<br/>");
        //    }
        
        tmp = [tmp stringByReplacingOccurrencesOfString:@"<img" withString:imgWidth];
        
        
    }
    return tmp;
}

- (BOOL)hasHTMLTag {
    if (self.type != JXMessageTypeText && self.type != JXMessageTypeSatisfield && self.type != JXMessageTypeThreeInOne && self.type != JXMessageTypeLogistics) {
        return NO;
    }
    NSString *text = self.textToDisplay;
    if (!text.length) {
        return NO;
    }
    NSNumber *ret;
    if ((ret = objc_getAssociatedObject(self, kHasHTMLTag))) {
        return [ret boolValue];
    }

    NSRegularExpression *regex =
            [NSRegularExpression regularExpressionWithPattern:
             @"<(img|br|p|a)[^>]+>|</?p>|<b>|</b>|<div>|</div>|<br>|<p>|</p>|<span>|</span>|<a>"
                                                      options:NSRegularExpressionCaseInsensitive
                                                        error:nil];
    NSTextCheckingResult *match = [regex firstMatchInString:text
                                                    options:NSMatchingReportCompletion
                                                      range:NSMakeRange(0, text.length)];
    ret = [NSNumber numberWithBool:match ? YES : NO];
    objc_setAssociatedObject(self, kHasHTMLTag, ret, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return [ret boolValue];
}

- (NSInteger)nextLineTagCount {
    if (self.type != JXMessageTypeText && self.type != JXMessageTypeSatisfield) {
        return 0;
    }
    NSString *text = self.textToDisplay;
    if (!text.length) {
        return 0;
    }

    NSRegularExpression *regex =
    [NSRegularExpression regularExpressionWithPattern:
     @"<br>|\n|\r|<br/>" options:NSRegularExpressionCaseInsensitive error:nil];

    NSInteger count = [regex numberOfMatchesInString:text options:NSMatchingReportCompletion range:NSMakeRange(0, text.length)];
    return count;
}

- (NSArray<NSTextCheckingResult *> *)urlMatches {
    NSArray *ret;
    if ((ret = objc_getAssociatedObject(self, kURLMatches))) {
        return ret;
    }
    JXALogMsg(@"textToDisplay00001=%@",self.textToDisplay);
    if ([self hasHTMLTag]) {
        self.textToDisplay = [self fixImgSizeInHTML:self.cellWidth];
    }
    JXALogMsg(@"textToDisplay00002=%@",self.textToDisplay);
    NSDataDetector *detector = [NSDataDetector
            dataDetectorWithTypes:NSTextCheckingTypeLink | NSTextCheckingTypePhoneNumber
                            error:nil];
//    NSString *text =
//            [self.textToDisplay stringByReplacingOccurrencesOfString:@"https" withString:@"http"];

    ret = [detector matchesInString:self.textToDisplay options:0 range:NSMakeRange(0, self.textToDisplay.length)];
    if (!ret) ret = [NSArray array];
    objc_setAssociatedObject(self, kURLMatches, ret, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return ret;
}


// 加载富文本并处理图片
- (void)loadHTMLString:(NSString *)htmlString intoTextView:(UITextView *)textView {
    // Step 1: 转换为 NSAttributedString（基础文本）
    NSData *data = [htmlString dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *options = @{
        NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType,
        NSCharacterEncodingDocumentAttribute: @(NSUTF8StringEncoding)
    };
    NSAttributedString *attributedString = [[NSAttributedString alloc] initWithData:data options:options documentAttributes:nil error:nil];
    
    // Step 2: 创建可变富文本
    NSMutableAttributedString *mutableAttributedString = [[NSMutableAttributedString alloc] initWithAttributedString:attributedString];
    
    // Step 3: 正则匹配图片标签
    NSError *error = nil;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<img[^>]+src=\"([^\">]+)\"[^>]*>" options:0 error:&error];
    NSArray *matches = [regex matchesInString:htmlString options:0 range:NSMakeRange(0, htmlString.length)];
    
    // 反向遍历避免 Range 错位
    for (NSTextCheckingResult *match in [matches reverseObjectEnumerator]) {
        NSRange imgTagRange = [match rangeAtIndex:0];
        NSRange srcRange = [match rangeAtIndex:1];
        NSString *imgURLString = [htmlString substringWithRange:srcRange];
        
        // Step 4: 插入占位符
        NSTextAttachment *placeholder = [[NSTextAttachment alloc] init];
        placeholder.image = [UIImage systemImageNamed:@"photo"]; // 默认占位图
//        placeholder.bounds = CGRectMake(0, 0, textView.frame.size.width - 20, 100);
//        NSAttributedString *placeholderString = [NSAttributedString attributedStringWithAttachment:placeholder];
//        [mutableAttributedString replaceCharactersInRange:imgTagRange withAttributedString:placeholderString];
        
        // Step 5: 异步下载图片
        NSURL *imgURL = [NSURL URLWithString:imgURLString];
        [[SDWebImageManager sharedManager] loadImageWithURL:imgURL options:0 progress:nil completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, SDImageCacheType cacheType, BOOL finished, NSURL * _Nullable imageURL) {
            if (image) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    // 替换占位符为真实图片
                    NSTextAttachment *imageAttachment = [[NSTextAttachment alloc] init];
                    imageAttachment.image = image;
                    // 动态计算图片尺寸（按宽度适配）
                    CGFloat imageWidth = textView.frame.size.width - 20;
                    CGFloat imageHeight = image.size.height * (imageWidth / image.size.width);
                    imageAttachment.bounds = CGRectMake(0, 0, imageWidth, imageHeight);
                    NSAttributedString *imageString = [NSAttributedString attributedStringWithAttachment:imageAttachment];
                    [mutableAttributedString replaceCharactersInRange:imgTagRange withAttributedString:imageString];
                    
                    // 强制刷新 UITextView
                    textView.attributedText = mutableAttributedString;
                    [textView layoutIfNeeded];
                });
            }
        }];
    }
    
    // 初始显示（含占位图）
    textView.attributedText = mutableAttributedString;
}








@end
