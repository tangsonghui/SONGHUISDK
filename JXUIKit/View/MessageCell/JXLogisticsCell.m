//
//  JXLogisticsCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2025/5/29.
//  Copyright © 2025 DY. All rights reserved.
//

#import "JXLogisticsCell.h"
#import "JXSDKHelper.h"
#import "Masonry.h"

@implementation JXLogisticsCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    // Configure the view for the selected state
}


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self loadContentView];
    }
    
    return self;
}

- (void)loadContentView {
    JXALogMsg(@"loadContentView卡片");
    self.backgroundColor = [UIColor clearColor];
    self.userInteractionEnabled = YES;

    //@property (nonatomic, strong) UIImageView *dotView; // 用于显示圆点
//    @property (nonatomic, strong) UILabel *dateLabel;
//    @property (nonatomic, strong) UILabel *infoLabel;
//    @property (nonatomic, strong) UILabel *lineLabel;

    // 圆点视图
           _dotView = [[UIImageView alloc] init];
           _dotView.backgroundColor = [UIColor clearColor];
    _dotView.translatesAutoresizingMaskIntoConstraints = NO;
    _dotView.image = JXChatImage(@"blueyuan");
//           _dotView.layer.cornerRadius = 6;
//           _dotView.clipsToBounds = YES;
           [self.contentView addSubview:_dotView];
//    _dotView.contentMode = UIViewContentModeScaleToFill;

           // 日期标签
           _dateLabel = [[UILabel alloc] init];
           _dateLabel.font = [UIFont systemFontOfSize:12];
    _dateLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _dateLabel.textColor = [UIColor hexColor:@"#202020"];
           [self.contentView addSubview:_dateLabel];


        // 信息标签
                _infoLabel = [[UITextView alloc] init];
  
                _infoLabel.font = [UIFont systemFontOfSize:10];
                [self.contentView addSubview:_infoLabel];
        _infoLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _infoLabel.textContainer.lineFragmentPadding = 0;
       _infoLabel.layoutManager.allowsNonContiguousLayout = YES;
//        _infoLabel.dataDetectorTypes = UIDataDetectorTypePhoneNumber|UIDataDetectorTypeLink;
        _infoLabel.backgroundColor = [UIColor clearColor];
        _infoLabel.layoutManager.allowsNonContiguousLayout=NO;
        [_infoLabel setSelectable: YES];
        [_infoLabel setEditable:NO];
        [_infoLabel setScrollEnabled:NO];
        _infoLabel.contentMode = UIViewContentModeScaleAspectFit;
        _infoLabel.textContainerInset = UIEdgeInsetsMake(0, 0, 0, 0);
        [_infoLabel setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
        _infoLabel.adjustsFontForContentSizeCategory = NO;//禁止字体缩放
    [_infoLabel setTextColor:[UIColor hexColor:@"#7C7C7C"]];
        [_infoLabel setTextAlignment:NSTextAlignmentLeft];

           // 线条标签（用于显示分割线）
           _lineLabel = [[UILabel alloc] init];
           _lineLabel.backgroundColor = [UIColor hexColor:@"#DEDEDE"];
    _lineLabel.translatesAutoresizingMaskIntoConstraints = NO;
           [self.contentView addSubview:_lineLabel];




           // 禁用系统分隔线
           self.separatorInset = UIEdgeInsetsMake(0, CGFLOAT_MAX, 0, 0);


    // 布局设置
           [self setupConstraints];
}

//- (void)setupConstraints {
//    // 圆点视图约束
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.dotView
//                                                                     attribute:NSLayoutAttributeTop
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeTop
//                                                                    multiplier:1.0
//                                                                      constant:0]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.dotView
//                                                                     attribute:NSLayoutAttributeLeft
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeLeft
//                                                                    multiplier:1.0
//                                                                      constant:12]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.dotView
//                                                                     attribute:NSLayoutAttributeWidth
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:nil
//                                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                                    multiplier:1.0
//                                                                      constant:12]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.dotView
//                                                                     attribute:NSLayoutAttributeHeight
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:nil
//                                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                                    multiplier:1.0
//                                                                      constant:12]];
//
//        // 日期标签约束
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.dateLabel
//                                                                     attribute:NSLayoutAttributeLeft
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.dotView
//                                                                     attribute:NSLayoutAttributeRight
//                                                                    multiplier:1.0
//                                                                      constant:8]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.dateLabel
//                                                                     attribute:NSLayoutAttributeTop
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeTop
//                                                                    multiplier:1.0
//                                                                      constant:5]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.dateLabel
//                                                                     attribute:NSLayoutAttributeRight
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeRight
//                                                                    multiplier:1.0
//                                                                      constant:-12]];
//
//        // 信息标签约束
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.infoLabel
//                                                                     attribute:NSLayoutAttributeLeft
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.dateLabel
//                                                                     attribute:NSLayoutAttributeLeft
//                                                                    multiplier:1.0
//                                                                      constant:0]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.infoLabel
//                                                                     attribute:NSLayoutAttributeTop
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.dateLabel
//                                                                     attribute:NSLayoutAttributeBottom
//                                                                    multiplier:1.0
//                                                                      constant:5]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.infoLabel
//                                                                     attribute:NSLayoutAttributeRight
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeRight
//                                                                    multiplier:1.0
//                                                                      constant:-12]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.infoLabel
//                                                                     attribute:NSLayoutAttributeBottom
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeBottom
//                                                                    multiplier:1.0
//                                                                      constant:-5]];
//
//        // 线条标签约束
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.lineLabel
//                                                                     attribute:NSLayoutAttributeLeft
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeLeft
//                                                                    multiplier:1.0
//                                                                      constant:18]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.lineLabel
//                                                                     attribute:NSLayoutAttributeTop
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.dotView
//                                                                     attribute:NSLayoutAttributeBottom
//                                                                    multiplier:1.0
//                                                                      constant:0]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.lineLabel
//                                                                     attribute:NSLayoutAttributeBottom
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:self.contentView
//                                                                     attribute:NSLayoutAttributeBottom
//                                                                    multiplier:1.0
//                                                                      constant:0]];
//        [self.contentView addConstraint:[NSLayoutConstraint constraintWithItem:self.lineLabel
//                                                                     attribute:NSLayoutAttributeHeight
//                                                                     relatedBy:NSLayoutRelationEqual
//                                                                        toItem:nil
//                                                                     attribute:NSLayoutAttributeNotAnAttribute
//                                                                    multiplier:1.0
//                                                                      constant:0.5]];
//}



// 重写hitTest方法，让按钮处理点击，其他区域不响应
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *view = [super hitTest:point withEvent:event];

//    // 如果点击的是按钮或其子视图，返回按钮
//    if ([view isDescendantOfView:self.sendBtn]) {
//        return view;
//    }

    // 其他区域不响应点击
    return nil;
}

//- (void)loadContentView {
//    // 日期标签
//            _dateLabel = [[UILabel alloc] init];
//            _dateLabel.font = [UIFont systemFontOfSize:15];
//    _infoLabel.translatesAutoresizingMaskIntoConstraints = NO;
//            [self.contentView addSubview:_dateLabel];
//            
//            // 信息标签
//            _infoLabel = [[UITextView alloc] init];
////            _infoLabel.numberOfLines = 0; // 允许多行显示
//            _infoLabel.font = [UIFont systemFontOfSize:15];
//            [self.contentView addSubview:_infoLabel];
//    _infoLabel.translatesAutoresizingMaskIntoConstraints = NO;
//    //文本气泡高注释2
//    _infoLabel.textContainer.lineFragmentPadding = 0;
//   _infoLabel.layoutManager.allowsNonContiguousLayout = YES;
//    
//
//    _infoLabel.dataDetectorTypes = UIDataDetectorTypePhoneNumber|UIDataDetectorTypeLink;
//    _infoLabel.backgroundColor = [UIColor clearColor];
//
//    _infoLabel.layoutManager.allowsNonContiguousLayout=NO;
//    [_infoLabel setSelectable: YES];
//    [_infoLabel setEditable:NO];
//    [_infoLabel setScrollEnabled:NO];
//    _infoLabel.contentMode = UIViewContentModeScaleAspectFit;
//    _infoLabel.textContainerInset = UIEdgeInsetsMake(0, 0, 0, 0);
//    [_infoLabel setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
////    self.textLabel.textContainer.lineFragmentPadding = 0;  确保没有额外的内边距影响对齐
////    self.textLabel.textContainerInset = UIEdgeInsetsZero; // 确保没有额外的内边距
//    _infoLabel.adjustsFontForContentSizeCategory = NO;//禁止字体缩放
//    
//    
//    [self.textLabel setTextAlignment:NSTextAlignmentLeft];
//    
//    // 布局设置
//           [self setupConstraints];
//}
//
- (void)setupConstraints {
    [_dotView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(12);
        make.top.equalTo(self.contentView).offset(0);
        make.width.equalTo(@12);
        make.height.equalTo(@12);
    }];
    
    [_lineLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.dotView).offset(0);
        make.top.equalTo(self.dotView.mas_bottom).offset(-1);
        make.width.equalTo(@1);
        make.bottom.equalTo(self.contentView).offset(3);
    }];
    
    [_dateLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.dotView.mas_right).mas_offset(8);
        make.top.equalTo(self.contentView).offset(-3);
        make.right.equalTo(self.contentView).offset(-12);
        make.height.equalTo(@18);
    }];
    
    [_infoLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.dateLabel).offset(0);
        make.top.equalTo(_dateLabel.mas_bottom).offset(0);
        make.right.equalTo(self.contentView).offset(-12);
        make.bottom.equalTo(self.contentView).offset(-7);
    }];
}

@end
