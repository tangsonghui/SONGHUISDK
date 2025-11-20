//
//  JXMallTableViewCell.h
//

#import <UIKit/UIKit.h>

#import "JXItemModel.h"

@interface JXMallTableViewCell : UITableViewCell

@property(nonatomic, strong) UIImageView *goodImageView;
@property(nonatomic, strong) UILabel *nameLabel;
@property(nonatomic, strong) UILabel *infoLabel;
@property(nonatomic, strong) UILabel *discountInfoLabel;
@property(nonatomic, strong) UILabel *discountPriceLabel;
@property(nonatomic, strong) UILabel *regularPriceLabel;

@property(nonatomic, strong) JXItemModel *good;

- (id)initWithStyle:(UITableViewCellStyle)style
    reuseIdentifier:(NSString *)reuseIdentifier
              model:(JXItemModel *)model;

@end
