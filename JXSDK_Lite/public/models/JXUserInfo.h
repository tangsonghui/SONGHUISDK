//
//  JXUserInfo.h
//  JXSDK
//
//  Created by lc
//  Copyright (c) 2015年 DY. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface JXUserInfo : NSObject

+ (NSString *)fullName;

+ (NSString *)username;

+ (NSString *)password;

+ (NSString *)token;

+ (NSString *)custormerId;

+ (NSString *)email;

+ (NSDictionary *)fetchSTSToken;

+ (NSInteger)lastError;

+ (BOOL)updateToken;

+ (BOOL)verifyToken;

+ (BOOL)initWithName:(NSString *)name andPwd:(NSString *)pwd;

+ (BOOL)initWithName:(NSString *)username
         custormerId:(NSString *)custormerId
            andToken:(NSString *)token;

+ (BOOL)regWithName:(NSString *)uid andPwd:(NSString *)pwd;

+ (BOOL)regWithName:(NSString *)uid andPwd:(NSString *)pwd crmConfig:(NSDictionary *)crmConfig;

+ (BOOL)initWithEmail:(NSString *)email andPwd:(NSString *)pwd;

@end
