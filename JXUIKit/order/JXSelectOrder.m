//
//  JXSelectOrder.m
//  JXUIKit
//
//  Created by 刘佳 on 2017/10/31.
//  Copyright © 2017年 DY. All rights reserved.
//

#import "JXSelectOrder.h"

@implementation JXSelectOrder

- (instancetype)initWithDict:(NSDictionary *)dict {
    if (self = [super init]) {
        [self setValuesForKeysWithDictionary:dict];
    }
    return self;
}

- (void)setValue:(id)value forUndefinedKey:(NSString *)key {
    
}

@end
