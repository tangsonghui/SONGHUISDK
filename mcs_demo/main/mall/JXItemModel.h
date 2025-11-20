//
//  JXItemModel.h
//

#import <Foundation/Foundation.h>

@interface JXItemModel : NSObject

@property(nonatomic, strong) UIImage *image;
@property(nonatomic, copy) NSString *name;
@property(nonatomic, copy) NSString *info;
@property(nonatomic, copy) NSString *regularPrice;
@property(nonatomic, copy) NSString *discountPrice;
@property(nonatomic, copy) NSString *discountInfo;
@property(nonatomic, copy) NSString *goodURL;

@end
