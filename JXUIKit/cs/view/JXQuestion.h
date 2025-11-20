//
//  JXQuestion.h
//  JXUIKit
//
//  Created by tangsonghui on 2019/5/12.
//  Copyright © 2019年 DY. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JXQuestion : NSObject
@property(nonatomic, copy) NSString *question;
@property(nonatomic, copy) NSString *answer;
@property(nonatomic, assign) BOOL isShowAnswer;

@end

NS_ASSUME_NONNULL_END
