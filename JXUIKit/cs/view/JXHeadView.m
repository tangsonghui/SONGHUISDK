//
//  JXHeadView.m
//  JXUIKit
//
//  Created by tangsonghui on 2019/5/9.
//  Copyright © 2019年 DY. All rights reserved.
//

#import "JXHeadView.h"
#import "JXSDKHelper.h"
@interface JXHeadView()
/**
 *  展开按钮
 */
@property(nonatomic, strong)UIButton *clickButton;
@property(nonatomic, strong)UILabel *linelabel;
@end
@implementation JXHeadView

+(instancetype)headerViewWithTableView:(UITableView *)tableView{
    // 先从缓存池获得headerView
    static NSString *ID = @"header";
    JXHeadView *headerView = [tableView dequeueReusableHeaderFooterViewWithIdentifier:ID];
    // 没有获得可重用的headerView
    if (headerView == nil) {
        headerView = [[self alloc] initWithReuseIdentifier:ID];
    }
    return headerView;
}

/**
 一个控件看不见原因有哪些？
 > 是否设置了frame
 > hiden是否为YES
 > 是否添加到父控件上面
 > alpha是否等于0
 > 是否有背景颜色或是否设置了内容
 > 是否被其他子控件挡住了
 > 查看父控件上面的几种情况

 *
 */
- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithReuseIdentifier:reuseIdentifier]) {
        // 创建子控件
        // 创建按钮
        UIButton *clickButton = [UIButton buttonWithType:UIButtonTypeCustom];

        // 设置右边的图片
        [clickButton setImage:JXChatImage(@"open_click") forState:UIControlStateNormal];
        // 监听按钮点击
        [clickButton addTarget:self action:@selector(btnClick) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:clickButton];
        self.clickButton = clickButton;

        // 创建文本标签
        UILabel *questionLabel = [[UILabel alloc] init];

        // 设置对其方式
        questionLabel.textAlignment = NSTextAlignmentLeft;
        questionLabel.font = [UIFont systemFontOfSize:16];
        questionLabel.textColor = [UIColor blackColor];
        questionLabel.numberOfLines = 0;
        [self addSubview:questionLabel];
        self.questionLabel = questionLabel;

        self.linelabel = [[UILabel alloc] init];
        self.linelabel.backgroundColor = [UIColor grayColor];
        [self addSubview:self.linelabel];
    }
    return self;
}
/**
 *  监听按钮的点击
 */
- (void)btnClick{
//    [self.clickButton setTransform:CGAffineTransformMakeRotation(M_PI)];
    // 修改模型opened属性
//    self.friendGroup.opened = !self.friendGroup.opened;
    //假设控件初始状态为状态1.
//    [UIView animateWithDuration:1.5f animations:^{
//        [self.clickButton setTransform:CGAffineTransformMakeRotation(M_PI)];
//        //rotation后面跟的是控件旋转的最终位置，当前为顺时针180度位置。目前为状态2.
//        [self.clickButton setTransform:CGAffineTransformMakeRotation(0)];
//        //这段代码使控件旋转到离初始状态（即状态1）0度旋转量的位置，也就是归位操作。这里有个有趣的现象：归位时控件仍然是顺时针旋转，为了达到逆时针旋转归位的效果调整代码如下：
//        [self.clickButton setTransform:CGAffineTransformMakeRotation(M_PI*0.0000001)];//这个现象的原理目前还未深究，有时间仔细研究一下，我猜测是：最终位置度数－初始位置度数>=-180即顺时针，0～-180测逆时针。
//
//    }];
    self.question.isShowAnswer = !self.question.isShowAnswer;
    // 通知代理
    if ([self.delegate respondsToSelector:@selector(headerViewDidClickedBtn:)]) {
        [self.delegate headerViewDidClickedBtn:self];
    }
}
/**
 *  当控件的frame发生改变的时候就调用(一般在这个方法中布局子控件)
 */
- (void)layoutSubviews {
#warning 必须先调用父类的方法
    [super layoutSubviews];
    // 设置按钮frame
    CGFloat questionLabelW = self.bounds.size.width - 70;
    CGFloat questionLabelX = 20;
    CGFloat questionLabelY = 0;
    CGFloat questionLabelH = self.bounds.size.height;
    self.questionLabel.frame = CGRectMake(questionLabelX, questionLabelY, questionLabelW, questionLabelH);

    // 设置文本标签的frame
    CGFloat clickButtonW = 50;
    CGFloat clickButtonX = self.bounds.size.width - clickButtonW - 10;
    CGFloat clickButtonY = 0;
    CGFloat clickButtonH = self.bounds.size.height;
    self.clickButton.frame = CGRectMake(clickButtonX, clickButtonY, clickButtonW, clickButtonH);

    // 设置文本标签的frame
    CGFloat linelabelW = self.bounds.size.width;
    CGFloat linelabelX = 0;
    CGFloat linelabelY = self.bounds.size.height-1;
    CGFloat linelabelH = 1;
    self.linelabel.frame = CGRectMake(linelabelX, linelabelY, linelabelW, linelabelH);
}

//- (void)setFriendGroup:(HMFriendGroup *)friendGroup {
//    _friendGroup = friendGroup;
//
//    // 设置按钮的标题
//    [self.nameBtn setTitle:friendGroup.name forState:UIControlStateNormal];
//
//    // 设置在线人数
//    self.onLineLabel.text = [NSString stringWithFormat:@"%zd/%zd",friendGroup.online,friendGroup.friends.count];
//}

@end
