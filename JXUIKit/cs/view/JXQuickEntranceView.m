//
//  JXQuickEntranceView.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/1/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXQuickEntranceView.h"
#import "JXSDKHelper.h"
#import <CoreText/CoreText.h>
#import "JXQEViewCollectionViewCell.h"

#define kChatMoreOptionViewRowHeight 100
#define kItemSpace 10
#define kEndageSpaceX 20
#define kItemWidth 80
#define kItemHeight 30

@interface JXQuickEntranceView ()<UICollectionViewDataSource, UICollectionViewDelegate,UIScrollViewDelegate,UICollectionViewDelegateFlowLayout>
@end

@implementation JXQuickEntranceView

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
//        self.backgroundColor = [UIColor clearColor];
//        [self loadContentView];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {

//        self.backgroundColor = [UIColor clearColor];
//        [self loadContentView];
    }
    return self;
}

- (void)loadContentView {
    [self.scrollView removeFromSuperview];
    self.backgroundColor = [UIColor hexColor:@"#ffffff"];
//    self.backgroundColor = JXColorRGB(246, 246, 246);
    self.userInteractionEnabled = YES;
    
    // 创建 UIScrollView
        self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 15, self.jx_width, 30)];
        self.scrollView.showsHorizontalScrollIndicator = NO;
        self.scrollView.delegate = self;
        [self addSubview:self.scrollView];
    
    CGFloat x = 20;
    for (int i = 0; i < self.optionItems.count; i++) {
        NSDictionary *dic = self.optionItems[i];
        NSString *title;
        NSString *text = dic[@"text"];
        NSString *type = dic[@"type"];
        if ([type isEqualToString:@"message"]) {
            //发送消息
            title = text;
          
        } else if ([type isEqualToString:@"link"]){
            //链接跳转
            title = text;
        }else if ([type isEqualToString:@"action"]){
            //关联知识
            title = text;
        }else{
            title = text;
        }
        JXALogMsg(@"po=%@",title);
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
                [button setTitle:title forState:UIControlStateNormal];
                button.titleLabel.textAlignment = NSTextAlignmentCenter;
        //        _titleLabel.backgroundColor = [UIColor whiteColor];
//                button.titleLabel.textColor = [UIColor hexColor:@"#202020"];
                button.titleLabel.numberOfLines = 1;
                button.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
                button.titleLabel.font = JXSystemFont(15.0);
                button.layer.masksToBounds = YES;
                button.layer.cornerRadius = 8;
                button.backgroundColor = [UIColor hexColor:@"#FFFFFF"];
        //        _titleLabel.backgroundColor =  JXColorRGB(246, 246, 246);
                button.userInteractionEnabled = YES;
                button.layer.borderColor = [UIColor hexColor:@"#DEDEDE"].CGColor;
                button.layer.borderWidth = 1;
                [button setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
                button.tag = i;
                [button addTarget:self action:@selector(buttonClicked:) forControlEvents:UIControlEventTouchUpInside];


                // 设置按钮宽度
                if (title.length <= 4) {
                    // 少于 4 个字，固定宽度
                    button.frame = CGRectMake(x, 0, 80, 30);
                } else {
                    // 多于 4 个字，自适应宽度
                    [button sizeToFit];
                    button.frame = CGRectMake(x, 0, button.frame.size.width + 20, 30); // 适当增加宽度以增加内边距
                }

                [self.scrollView addSubview:button];
                x += button.frame.size.width + 10; // 按钮之间间隔 10
    }
       
    self.scrollView.contentSize = CGSizeMake(x, 30); // 设置滚动视图的内容大小
//    self.scrollView.contentInset = UIEdgeInsetsMake(10+5, kEndageSpaceX, 10, kEndageSpaceX);
}

- (void)buttonClicked:(UIButton *)sender {
    NSString *buttonTitle = sender.titleLabel.text;
    JXALogMsg(@"点击了按钮：%@", buttonTitle);
    
    
    // 在这里添加按钮点击后的具体逻辑，比如页面跳转等
    NSDictionary *item = self.optionItems[sender.tag];
    if ([self.delegate respondsToSelector:@selector(selectQuickEntranceItem:)]) {
        [self.delegate selectQuickEntranceItem:item];
    }
}

//- (void)loadContentViewold {
//    self.backgroundColor = [UIColor hexColor:@"#ffffff"];
////    self.backgroundColor = JXColorRGB(246, 246, 246);
//    self.userInteractionEnabled = YES;
//    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
//    layout.itemSize = CGSizeMake(kItemWidth, kItemHeight);
//    layout.minimumInteritemSpacing = 10;
//    layout.minimumLineSpacing = 10;
//    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
//    layout.sectionInset = UIEdgeInsetsMake(10+5, kEndageSpaceX, 10, kEndageSpaceX);
//
//    _contentView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, self.jx_width, self.jx_height)
//                                      collectionViewLayout:layout];
//    _contentView.delegate = self;
//    _contentView.dataSource = self;
//    _contentView.userInteractionEnabled = YES;
//    _contentView.backgroundColor = [UIColor hexColor:@"#ffffff"];
////    _contentView.backgroundColor =  JXColorRGB(246, 246, 246);
//    _contentView.allowsSelection = YES;
//    _contentView.pagingEnabled = NO;
//    _contentView.showsHorizontalScrollIndicator = NO;
//    _contentView.showsVerticalScrollIndicator = NO;
//
//    [_contentView registerClass:[JXQEViewCollectionViewCell class]
//            forCellWithReuseIdentifier:[[JXQEViewCollectionViewCell class] description]];
//    [self addSubview:_contentView];
//}

#pragma mark UICollectionViewDelegate

- (BOOL)collectionView:(UICollectionView *)collectionView
        shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (BOOL)collectionView:(UICollectionView *)collectionView
        shouldDeselectItemAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (void)collectionView:(UICollectionView *)collectionView
        didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
   
    NSDictionary *item = self.optionItems[indexPath.row];
    if ([self.delegate respondsToSelector:@selector(selectQuickEntranceItem:)]) {
        [self.delegate selectQuickEntranceItem:item];
    }
}

- (BOOL)collectionView:(UICollectionView *)collectionView
        shouldHighlightItemAtIndexPath:(NSIndexPath *)indexPath {
    //    if(0 == indexPath.section && 0 == indexPath.item){
    //        return NO;
    //    }
    return YES;
}

- (void)collectionView:(UICollectionView *)collectionView
        didHighlightItemAtIndexPath:(NSIndexPath *)indexPath {
}

- (void)collectionView:(UICollectionView *)collectionView
        didUnhighlightItemAtIndexPath:(NSIndexPath *)indexPath {
    //    YWSubscribeCell *cell = (YWSubscribeCell *)[collectionView
    //    cellForItemAtIndexPath:indexPath];
    ////    cell.contentView.backgroundColor = [UIColor clearColor];
    //    cell.titleLabel.backgroundColor = [UIColor clearColor];
}

#pragma mark - UICollectionViewDataSource

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView
     numberOfItemsInSection:(NSInteger)section {
    return [self.optionItems count];
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView
                  cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    JXQEViewCollectionViewCell *cell = (JXQEViewCollectionViewCell *)[collectionView
            dequeueReusableCellWithReuseIdentifier:[[JXQEViewCollectionViewCell class] description]
                                      forIndexPath:indexPath];
    if ([self.optionItems count] > indexPath.row) {
        NSDictionary *dic = self.optionItems[indexPath.row];
        NSString *text = dic[@"text"];
        NSString *type = dic[@"type"];
        if ([type isEqualToString:@"message"]) {
            //发送消息
            cell.titleLabel.text = text;
          
        } else if ([type isEqualToString:@"link"]){
            //链接跳转
            cell.titleLabel.text = text;
        }else if ([type isEqualToString:@"action"]){
            //关联知识
            cell.titleLabel.text = text;
        }else{
            
        }
    }
    return cell;
}

//// UICollectionViewDelegateFlowLayout 协议方法
//- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
//    // 计算每个单元格的宽度
//        CGFloat interitemSpacing = ((UICollectionViewFlowLayout *)collectionViewLayout).minimumInteritemSpacing;
//        UIEdgeInsets sectionInset = ((UICollectionViewFlowLayout *)collectionViewLayout).sectionInset;
//        CGFloat availableWidth = collectionView.bounds.size.width - sectionInset.left - sectionInset.right;
//        CGFloat width = (availableWidth - (self.optionItems.count - 1) * interitemSpacing) / self.optionItems.count;
//        return CGSizeMake(width, 30); // 高度固定为 100
//}
#pragma mark - getter

- (NSMutableArray *)optionItems {
    if (!_optionItems) {
        _optionItems = [NSMutableArray array];
    }
    return _optionItems;
}

@end
