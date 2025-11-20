//
//  JXGoodsModel.h
//  mcs_demo
//
//  Created by 刘佳 on 2017/12/18.
//  Copyright © 2017年 jiaxin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JXMCSUserManager.h"

@interface JXGoodsModel : NSObject <JXGoodsInfoModel>

@property(nonatomic, copy) NSString *title;
@property(nonatomic, strong) NSString *picture;
@property(nonatomic, copy) NSString *price;
@property(nonatomic, copy) NSString *url;
@property(nonatomic, copy) NSString *productId;




//@property(nonatomic, strong) NSString *imageUrl;//对应picture
//@property(nonatomic, copy) NSString *content;//对应price


@end
