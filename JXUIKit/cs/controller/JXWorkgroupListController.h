//
//  JXCSViewController.h
//

#import <UIKit/UIKit.h>
#import "JXBaseTableViewController.h"

@interface JXWorkgroupListController : JXBaseTableViewController

@property(nonatomic, strong) NSArray *workgroupList;
@property(nonatomic ,copy) NSString *pageUrl;
@property(nonatomic ,copy) NSString *pageTitle;

@end
