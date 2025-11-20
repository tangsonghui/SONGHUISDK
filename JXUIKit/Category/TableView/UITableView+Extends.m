//
//  UITableView+Extends.m
//

#import "UITableView+Extends.h"
#import "UIView+Extends.h"

@implementation UITableView (Extends)

//- (void)scrollToBottomWithAnimation:(BOOL)animation {
////    if (self.contentSize.height <= self.jx_height) {
////        return;
////    }
////    NSUInteger sections = [self numberOfSections];
//    NSUInteger rows = [self numberOfRowsInSection:1];
//    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:rows - 1 inSection:1];
//    [self scrollToRowAtIndexPath:indexPath
//                  atScrollPosition:UITableViewScrollPositionBottom
//                          animated:animation];
//}

- (void)scrollToBottomWithAnimation:(BOOL)animation {
//    if (self.contentSize.height <= self.jx_height) {
//        return;
//    }
    // 确保在主线程执行UI操作 张超0418
           __weak typeof(self) weakSelf = self;

          
    
    dispatch_async(dispatch_get_main_queue(), ^{
        NSInteger lastSection = [weakSelf numberOfSections] - 1;
        if (lastSection < 0) return;

        NSInteger lastRow = [weakSelf numberOfRowsInSection:lastSection] - 1;
        if (lastRow < 0) return;

        NSIndexPath *indexPath = [NSIndexPath indexPathForRow:lastRow inSection:lastSection];
        [weakSelf scrollToRowAtIndexPath:indexPath
                                  atScrollPosition:UITableViewScrollPositionBottom
                                          animated:YES];
    });
//    NSUInteger sections = [self numberOfSections];
//    NSUInteger rows = [self numberOfRowsInSection:sections - 1];
//    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:rows - 1 inSection:sections - 1];
//    [self scrollToRowAtIndexPath:indexPath
//                  atScrollPosition:UITableViewScrollPositionBottom
//                          animated:animation];
}
@end
