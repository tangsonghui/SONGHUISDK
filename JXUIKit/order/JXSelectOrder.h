//
//  JXSelectOrder.h
//  JXUIKit
//
//  Created by 刘佳 on 2017/10/31.
//  Copyright © 2017年 DY. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface JXSelectOrder : NSObject

@property(nonatomic, copy) NSString *orderCreatTime;
@property(nonatomic, copy) NSString *OrderId;
@property(nonatomic, copy) NSString *StoreLogoUrl;
@property(nonatomic, copy) NSString *StoreName;
@property(nonatomic, copy) NSString *StoreId;
@property(nonatomic, copy) NSString *OrderPayPrice;
@property(nonatomic, copy) NSString *ProdUrl;

- (instancetype)initWithDict:(NSDictionary *)dict;

@end
