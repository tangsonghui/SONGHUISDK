//
//  GTDialPadView.h
//  GTGJ
//
//

#import <UIKit/UIKit.h>

@class GTDialPadView;
@protocol GTDialPadViewDelegate <NSObject>
- (void)guaduan;
@end

@interface GTDialPadView : UIView

@property (nonatomic, weak) id<GTDialPadViewDelegate> delegate;
@property (nonatomic, assign) CGFloat height;

- (instancetype)initWithCallNumber:(NSString *)callNumber andUID:(NSString *)uid pushVC:(UIViewController *)pushVC;

- (void)makePhoneCall;

- (void)jietongPhoneCall;
@end
