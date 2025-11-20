//
//  JXQuickCardTableViewCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/6.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXQuickCardTableViewCell.h"
#import "JXSDKHelper.h"
#import <CoreText/CoreText.h>
#import "JXQCViewCollectionViewCell.h"
#import "JXQuickCard.h"


CGFloat const JXQuickCardCellPadding = 5;
//#define kChatMoreOptionViewRowHeight 100
#define kItemSpace1 10
#define kEndageSpaceX1 15
#define kItemWidth1 70
#define kItemHeight1 70

@interface JXQuickCardTableViewCell ()<UICollectionViewDataSource, UICollectionViewDelegate>


@end

@implementation JXQuickCardTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

+ (void)initialize {
    // UIAppearance Proxy Defaults
    JXQuickCardTableViewCell *cell = [self appearance];
//    cell.titleLabelColor = [UIColor grayColor];
    cell.titleLabelFont = [UIFont systemFontOfSize:12];
//    cell.titleLabelCornerRadious = cell.titleLabelFont.lineHeight * 0.35;
//    cell.titleLabelBkgColor = [UIColor colorWithWhite:0.8 alpha:1];
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self loadContentView];
    }

    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    // 设置内容视图的边距
//       self.contentView.frame = CGRectInset(self.contentView.frame, 0, 10);
    
}

#pragma mark - setup subviews



#pragma mark - Setup Constraints



#pragma mark - setter



#pragma mark - public

+ (NSString *)cellIdentifier {
    return @"QuickCardTableViewCellCell";
}

- (BOOL)isCustomBubbleView:(JXMessage *)message {
    return NO;
}

- (void)updateMessageStatus {
    
}

- (void)edit:(UIButton *)button {
    
}



- (void)loadContentView {
    JXALogMsg(@"loadContentView卡片");
    self.backgroundColor = [UIColor clearColor];
    self.userInteractionEnabled = YES;
    
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    CGFloat width = window.bounds.size.width - 40;
    
    UIView *blurEffectBackView = [[UIView alloc] initWithFrame:CGRectMake(20, 14, width, 85)];
    blurEffectBackView.backgroundColor = [UIColor clearColor];
    blurEffectBackView.layer.cornerRadius = 10;
    blurEffectBackView.layer.masksToBounds = YES;
    [self.contentView addSubview:blurEffectBackView];
    
    // 创建一个模糊效果，毛玻璃效果的做法是整个显示层的view只再毛玻璃UIVisualEffectView上加背景颜色和透明度
    UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight];
    UIVisualEffectView *blurEffectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
    blurEffectView.frame = CGRectMake(0, 0, width, 85);
    blurEffectView.backgroundColor = [UIColor hexColor:@"#ffffff"];
    blurEffectView.alpha = 0.75;
    blurEffectView.layer.cornerRadius = 10;
    blurEffectView.layer.masksToBounds = YES;
    [blurEffectBackView addSubview:blurEffectView];
    
    //创建UICollectionView
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.itemSize = CGSizeMake(kItemWidth1, kItemHeight1);
    layout.minimumInteritemSpacing = 10;
//    layout.minimumLineSpacing = 10;
    layout.minimumLineSpacing = (width - kItemWidth1 * 4 - kEndageSpaceX1 * 2) /3; //0604
    JXALogMsg(@"最小水平间距=%lf",layout.minimumLineSpacing);
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.sectionInset = UIEdgeInsetsMake(10, kEndageSpaceX1, 10, kEndageSpaceX1);

    _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(20, 14, width, 85)
                                      collectionViewLayout:layout];
    _collectionView.delegate = self;
    _collectionView.dataSource = self;
    _collectionView.userInteractionEnabled = YES;
    _collectionView.backgroundColor = [UIColor clearColor];
    _collectionView.allowsSelection = YES;
    _collectionView.pagingEnabled = NO;
    _collectionView.showsHorizontalScrollIndicator = NO;
    _collectionView.showsVerticalScrollIndicator = NO;
    _collectionView.layer.cornerRadius = 10;
    _collectionView.layer.masksToBounds = YES;

    [_collectionView registerClass:[JXQCViewCollectionViewCell class]
            forCellWithReuseIdentifier:[[JXQCViewCollectionViewCell class] description]];
    [self.contentView addSubview:_collectionView];
    
    

}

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
    JXALogMsg(@"item选择=%@",item);
    if ([self.delegate respondsToSelector:@selector(selectQuickCardItem:)]) {
        [self.delegate selectQuickCardItem:item];
    }
}

- (BOOL)collectionView:(UICollectionView *)collectionView
        shouldHighlightItemAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (void)collectionView:(UICollectionView *)collectionView
        didHighlightItemAtIndexPath:(NSIndexPath *)indexPath {
}

- (void)collectionView:(UICollectionView *)collectionView
        didUnhighlightItemAtIndexPath:(NSIndexPath *)indexPath {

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
    JXQCViewCollectionViewCell *cell = (JXQCViewCollectionViewCell *)[collectionView
            dequeueReusableCellWithReuseIdentifier:[[JXQCViewCollectionViewCell class] description]
                                      forIndexPath:indexPath];
    cell.backgroundColor = [UIColor clearColor];
    if ([self.optionItems count] > indexPath.row) {
        NSDictionary *dic = self.optionItems[indexPath.row];
        JXQuickCard *quickCard = [[JXQuickCard alloc] init];
        /*@property(nonatomic, strong) NSDictionary *params;
         @property(nonatomic, copy) NSString *text;
         @property(nonatomic, copy) NSString *value;
         @property(nonatomic, copy) NSString *type;
         @property(nonatomic, copy) NSString *iconUrl;**/
        NSString *params = dic[@"params"];
        quickCard.text = dic[@"text"];
        quickCard.value = dic[@"value"];
        quickCard.type = dic[@"type"];
        
        NSString * jsonString = params;
        NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
        NSError *error;
        NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
        NSString *urlstr = [sClient.mcsManager mcsHostURLString];
        NSString *iconUrl = [NSString stringWithFormat:@"%@%@",urlstr,dict[@"icon"]];
        JXALogMsg(@"iconUrl=%@",iconUrl);
        quickCard.iconUrl = iconUrl;
        cell.item = quickCard;
        
        
    }
    return cell;
}

@end




