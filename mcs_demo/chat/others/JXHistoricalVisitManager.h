//
//  JXHistoryList.h
//

#import "JXItemModel.h"

#define kJXHistoryGood @"kJXHistoryGood"
#define GoodTitle @"title"
#define GoodDetail @"detail"
#define GoodImageName @"imageName"
#define JXImageShow @"imageShow"

@interface JXHistoricalVisitManager : NSObject

@property (nonatomic, assign) BOOL isSendItem;
@property (nonatomic, strong) NSMutableArray *historys;

+ (instancetype)sharedInstance;

- (NSArray *)loadFakeHistoricalGoods;

- (void)clearHistory;

@end

