//
//  JXQuickCard.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/6.
//  Copyright © 2025 DY. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JXQuickCard : NSObject
@property(nonatomic, strong) NSDictionary *params;
@property(nonatomic, copy) NSString *text;
@property(nonatomic, copy) NSString *value;
@property(nonatomic, copy) NSString *type;
@property(nonatomic, copy) NSString *iconUrl;
@end

NS_ASSUME_NONNULL_END
