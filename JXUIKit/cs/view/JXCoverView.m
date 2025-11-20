//
//  JXCoverView.m
//  JXUIKit
//
//  Created by tangsonghui on 2019/4/10.
//  Copyright © 2019年 DY. All rights reserved.
//

#import "JXCoverView.h"
#import "JXSDKHelper.h"
#import <CoreText/CoreText.h>
#import "JXHeadView.h"
#import "JXQuestion.h"

@interface JXCoverView ()<UITableViewDelegate,UITableViewDataSource,JXHeaderViewDelegate>
@property(nonatomic, strong) UITableView *mainTableView;
@property(nonatomic, assign) BOOL isshowtable;
@property(nonatomic, strong) UIView *cView;

@end

@implementation JXCoverView

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
//        self.backgroundColor = [UIColor yellowColor];
        [self setupSubviews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
//        self.backgroundColor = [UIColor yellowColor];
        [self setupSubviews];
    }
    return self;
}

- (void)removeFromSuperview {
    [super removeFromSuperview];
    if (self.closedComplete) {
        self.closedComplete(self);
    }
}

- (void)setupSubviews {
    _margin = 5.f;
    [self addSubview:self.mainTableView];
    [self addSubview:self.cView];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(close)];
    [self.cView addGestureRecognizer:tap];
    // 设置组控件的高度
    self.mainTableView.sectionHeaderHeight = 44;
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1
                                                      constant:200]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.cView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                          attribute:NSLayoutAttributeTop
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self.cView
                                                          attribute:NSLayoutAttributeBottom
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                          attribute:NSLayoutAttributeLeft
                                                          relatedBy:NSLayoutRelationEqual
                                                             toItem:self
                                                          attribute:NSLayoutAttributeLeft
                                                         multiplier:1
                                                           constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.mainTableView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1
                                                      constant:0]];
}

- (UITableView *)mainTableView {
    if (_mainTableView == nil) {
        _mainTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _mainTableView.translatesAutoresizingMaskIntoConstraints = NO;
        _mainTableView.delegate = self;
        _mainTableView.dataSource = self;
//        _mainTableView.backgroundColor = [UIColor yellowColor];
//        _mainTableView.scrollEnabled = NO;
    }
    return _mainTableView;
}

- (UIView *)cView {
    if (_cView == nil) {
        _cView = [[UIView alloc] init];
        _cView.translatesAutoresizingMaskIntoConstraints = NO;
        _cView.backgroundColor = [UIColor blackColor];
        _cView.alpha = 0.3;
    }
    return _cView;
}

- (void)close {
    [self removeFromSuperview];
}


- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"UITableViewCellconv";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                      reuseIdentifier:cellId];
    }
    JXQuestion *question = self.datasource[indexPath.section];
    NSString *text = question.answer;
//    NSString *userName = @"高中时候，一天自习前座男生突然回过头深情的对我说：我脑子里全是你~~当时偶脸刷的下红了……过了两秒，想起刚才我貌似刚骂过他：你脑子里都是屎！！反应过来，揍他……评论：学到了，以后就拿这整我们办公室的女同事";
    cell.textLabel.text = text;
    cell.textLabel.textAlignment = NSTextAlignmentLeft;
    cell.textLabel.font = [UIFont systemFontOfSize:16];
    cell.textLabel.numberOfLines = 0;
    cell.backgroundColor = [UIColor lightGrayColor];
    return cell;
}

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    JXQuestion *question = self.datasource[section];
    return question.isShowAnswer;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.datasource.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {

//NSString *text = @"高中时候，一天自习前座男生突然回过头深情的对我说：我脑子里全是你~~当时偶脸刷的下红了……过了两秒，想起刚才我貌似刚骂过他：你脑子里都是屎！！反应过来，揍他……评论：学到了，以后就拿这整我们办公室的女同事";
    JXQuestion *question = self.datasource[indexPath.section];

    NSString *text = question.answer;
    if (!text) {
        return 0;
    }
    CGRect rect = [text boundingRectWithSize:CGSizeMake(self.mainTableView.frame.size.width -20, CGFLOAT_MAX)
                                     options:NSStringDrawingUsesLineFragmentOrigin|NSStringDrawingUsesFontLeading
                                  attributes:@{
                                               NSFontAttributeName : [UIFont systemFontOfSize:16]
                                               }
                                     context:NULL];
    return rect.size.height + 20;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    JXHeadView *headView = [JXHeadView headerViewWithTableView:tableView];
    headView.delegate = self;
    JXQuestion *question = self.datasource[section];
    NSInteger num = section + 1;
    headView.questionLabel.text = [NSString stringWithFormat:@"%zd、%@",num,question.question];
    headView.backgroundColor = [UIColor whiteColor];
    headView.question = question;
    return headView;
}

//- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
//    return 60;
//}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}
#pragma mark JXHeaderViewDelegate
- (void)headerViewDidClickedBtn:(JXHeadView *)headerView {
    JXQuestion *question = headerView.question;
    for (JXQuestion *ques in self.datasource) {
        if (ques != question) {
            ques.isShowAnswer = NO;
        }
    }
    [self.mainTableView reloadData];
}





@end

