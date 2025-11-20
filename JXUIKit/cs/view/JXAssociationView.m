//
//  JXAssociationView.m
//  JXUIKit
//
//  Created by tangsonghui on 2018/12/28.
//  Copyright © 2018年 DY. All rights reserved.
//

#import "JXAssociationView.h"

@interface JXAssociationView ()<UITableViewDataSource, UITableViewDelegate>


@end

@implementation JXAssociationView

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        [self setupSubviews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        [self setupSubviews];
    }
    return self;
}

- (void)setupSubviews {
//    self.mainTableView.frame = self.frame;
    [self addSubview:self.mainTableView];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                          attribute:NSLayoutAttributeLeft
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeLeft
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
}


- (UITableView *)mainTableView {
    if (_mainTableView == nil) {
        _mainTableView = [[UITableView alloc] initWithFrame:self.frame style:UITableViewStylePlain];
        _mainTableView.translatesAutoresizingMaskIntoConstraints = NO;
        _mainTableView.delegate = self;
        _mainTableView.dataSource = self;
//        _mainTableView.backgroundColor = [UIColor redColor];

    }
    return _mainTableView;
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"UIrobotTableViewCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                      reuseIdentifier:cellId];

    }
    NSString *userName;
    if (self.dataSource.count > indexPath.row) {
        userName = [self.dataSource objectAtIndex:indexPath.row];
    }

    cell.textLabel.text = userName;
    cell.textLabel.textAlignment = NSTextAlignmentCenter;
    return cell;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.dataSource.count > indexPath.row) {
        NSString *question = [self.dataSource objectAtIndex:indexPath.row];
        if (self.delegate &&
            [self.delegate respondsToSelector:@selector(didSelectRobotQuestion:)]) {
            [self.delegate didSelectRobotQuestion:question];
        }
    }
}


@end
