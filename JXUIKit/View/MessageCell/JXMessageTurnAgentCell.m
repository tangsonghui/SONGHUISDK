//
//  JXMessageTurnAgentCell.m
//  JXUIKit
//
//  Created by tangsonghui on 2018/12/24.
//  Copyright © 2018年 DY. All rights reserved.
//

#import "JXMessageTurnAgentCell.h"
#import "JXSDKHelper.h"

CGFloat const JXMessageTurnAgentPadding = 6;

@interface JXMessageTurnAgentCell ()
@property(nonatomic,strong) UIView *backView;
@property(nonatomic,strong) UIImageView *agentImageView;
@property(nonatomic,strong) UILabel *verticalLineLabel;
@property(nonatomic, strong) UIButton *turnAgnetBtn;

@end

@implementation JXMessageTurnAgentCell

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
    JXMessageTurnAgentCell *cell = [self appearance];
//    cell.titleLabelColor = JXColorRGB(33, 64, 114);
//    cell.titleLabelFont = [UIFont systemFontOfSize:12];
//    cell.titleLabelCornerRadious = cell.titleLabelFont.lineHeight * 0.35;
//    cell.titleLabelBkgColor = [UIColor colorWithWhite:0.8 alpha:1];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self _setupSubview];
    }

    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

}

#pragma mark - setup subviews

- (void)_setupSubview {
    _backView = [[UIView alloc] init];
    _backView.translatesAutoresizingMaskIntoConstraints = NO;
    _backView.backgroundColor = [UIColor whiteColor];
    _backView.layer.cornerRadius = 34/2;
    _backView.layer.masksToBounds = YES;
    [self.contentView addSubview:_backView];
    
    self.agentImageView = [[UIImageView alloc] init];
    self.agentImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.agentImageView.backgroundColor = [UIColor clearColor];
    self.agentImageView.layer.cornerRadius = 10;
    self.agentImageView.layer.masksToBounds = YES;
    [self.agentImageView setImage:JXChatImage(@"Transferlabor")];
    [_backView addSubview:self.agentImageView];

    self.verticalLineLabel = [[UILabel alloc] init];
    self.verticalLineLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.verticalLineLabel setBackgroundColor:[UIColor hexColor:@"#DEDEDE"]];
    self.verticalLineLabel.userInteractionEnabled = NO;
    [_backView addSubview:self.verticalLineLabel];
   
    
    _turnAgnetBtn = [UIButton buttonWithType:UIButtonTypeCustom];

    _turnAgnetBtn = [[UIButton alloc] initWithFrame:CGRectZero];
    _turnAgnetBtn.translatesAutoresizingMaskIntoConstraints = NO;
    _turnAgnetBtn.userInteractionEnabled = YES;
    [_turnAgnetBtn setTitle:@"转人工" forState:UIControlStateNormal];
    _turnAgnetBtn.titleLabel.textAlignment = NSTextAlignmentLeft;
    [_turnAgnetBtn setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateNormal];
    [_turnAgnetBtn setTitleColor:[UIColor hexColor:@"#202020"] forState:UIControlStateSelected];

    _turnAgnetBtn.titleLabel.font = [UIFont systemFontOfSize:15];
    [_turnAgnetBtn setBackgroundColor:[UIColor clearColor]];
    [_turnAgnetBtn addTarget:self action:@selector(clickBtn) forControlEvents:UIControlEventTouchUpInside];
    [_backView addSubview:_turnAgnetBtn];

    [self _setupTurnAgentConstraints];

}

#pragma mark - Setup Constraints

- (void)_setupTurnAgentConstraints {
    //_backView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:-3]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.contentView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:70+6]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:111-2]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.backView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:34]];
    
    //agentImageView
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.agentImageView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXMessageTurnAgentPadding]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.agentImageView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:10]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.agentImageView
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:22]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.agentImageView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:22]];
    //verticalLineLabel
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.verticalLineLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXMessageTurnAgentPadding+2]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.verticalLineLabel
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:-JXMessageTurnAgentPadding-2]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.verticalLineLabel
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.agentImageView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:8]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.verticalLineLabel
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:1]];

    //turnAgnetBtn
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.turnAgnetBtn
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:JXMessageTurnAgentPadding+1]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.turnAgnetBtn
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.verticalLineLabel
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:8]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.turnAgnetBtn
                                                     attribute:NSLayoutAttributeWidth
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:50]];
    [self.backView addConstraint:[NSLayoutConstraint constraintWithItem:self.turnAgnetBtn
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:20]];
    
}



#pragma mark - setter



#pragma mark - public

+ (NSString *)cellIdentifier {
    return @"MessageTurnAgentCell";
}

- (BOOL)isCustomBubbleView:(JXMessage *)message {
    return NO;
}

- (void)clickBtn {
    if (_delegate && [_delegate respondsToSelector:@selector(turnAgentmessageCellSelectedMessage:)]) {
        [_delegate turnAgentmessageCellSelectedMessage:self.message];
    }
}

- (void)updateMessageStatus {
    
}
@end
