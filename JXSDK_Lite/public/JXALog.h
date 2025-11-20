//
//  JXALog.h
//  JXSDK
//
//  Created by tangsonghui on 2025/5/28.
//  Copyright © 2025 DY. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
//#define JXALog(msg) [[JXALog shared] log:(msg)]
//#define JXALog(fmt, ...) [[JXALog shared] log:(fmt), ##__VA_ARGS__]
//#define JXALog(fmt, ...) [[JXALog shared] log:[NSString stringWithFormat:(fmt), ##__VA_ARGS__]]
#define JXALogMsg(format, ...) [[JXALog shared] log:(format), ##__VA_ARGS__]
@interface JXALog : NSObject
+ (instancetype)shared;

// 初始化日志系统
- (void)setupLogging;

// 记录日志
- (void)log:(NSString *)format, ...;

// 获取日志文件URL
- (NSURL *)logFileURL;

// 清理旧日志
- (void)cleanupOldLogs;
@end

NS_ASSUME_NONNULL_END
