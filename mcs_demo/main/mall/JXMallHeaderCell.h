//
//  JXMallHeaderCell.h
//

#import <UIKit/UIKit.h>

@interface JXMallHeaderCell : UITableViewCell


@property (nonatomic, strong) UIImageView *backgroundImageView;

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier backgroundImage:(UIImage *)image;

@end
