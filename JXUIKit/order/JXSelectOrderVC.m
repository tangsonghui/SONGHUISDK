//
//  JXSelectOrderVC.m
//  JXUIKit
//
//  Created by 刘佳 on 2017/10/26.
//  Copyright © 2017年 DY. All rights reserved.
//

#import "JXSelectOrderVC.h"
#import "JXOrderCell.h"
#import "JXOrderAlertView.h"

static NSString *JXOrderCellReuseId = @"JXOrderCellReuseId";

@interface JXSelectOrderVC () <OrderAlertViewDelegate>

@property(nonatomic, strong) NSArray *orderList;
@property(nonatomic, strong) JXSelectOrder *selectedOrder;

@end

@implementation JXSelectOrderVC

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupDefaultLeftButtonItem];
//    self.title = @"选择订单";
    [self.tableView registerClass:[JXOrderCell class] forCellReuseIdentifier:JXOrderCellReuseId];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    [self loadData];
}

- (void)loadData {
    // FIXME: 使用本地数据
    NSString *jsonPath = [[NSBundle mainBundle] pathForResource:@"order" ofType:@"json"];
    NSData *jsonData = [[NSData alloc]initWithContentsOfFile:jsonPath];
    NSArray *srcArr = [NSJSONSerialization JSONObjectWithData:jsonData
                                                      options:NSJSONReadingAllowFragments
                                                        error:nil];
    NSMutableArray *ret = [NSMutableArray arrayWithCapacity:srcArr.count];
    for (NSDictionary *dict in srcArr) {
        JXSelectOrder *order = [[JXSelectOrder alloc] initWithDict:dict];
        [ret addObject:order];
    }
    _orderList = ret;
    [self.tableView reloadData];
}

#pragma mark - OrderAlertViewDelegate

- (void)clickOrderAlertView:(JXOrderAlertView *)view {
    if ([_delegate respondsToSelector:@selector(selectOrderVC:model:)]) {
        [_delegate selectOrderVC:self model:self.selectedOrder];
    }
    [self popSelf];
}

#pragma mark - UITableViewDelegate & UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.orderList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    JXOrderCell *cell = [tableView dequeueReusableCellWithIdentifier:JXOrderCellReuseId forIndexPath:indexPath];
    JXSelectOrder *order = self.orderList[indexPath.row];
    cell.order = order;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 108.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    JXSelectOrder *orderModel = self.orderList[indexPath.row];
    JXOrderAlertView *orderView = [JXOrderAlertView initWithFrame:CGRectZero bgView:tableView orderModel:orderModel];
    orderView.delegate = self;
    self.selectedOrder = orderModel;
}

@end
