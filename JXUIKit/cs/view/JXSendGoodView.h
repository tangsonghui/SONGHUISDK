//
//  JXSendGoodView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/1/26.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol JXSendGoodViewDelegate <NSObject>

- (void)didSendGoodsMessage;


@end

@interface JXSendGoodView : UIView
@property(nonatomic, strong) UIView *backView;
@property(nonatomic, strong) UIImageView *imageView;
@property(nonatomic, strong) UILabel *titleLabel;
@property(nonatomic, strong) UILabel *priceLabel;
@property(nonatomic, strong) UIButton *closeBtn;
@property(nonatomic, strong) UIButton *sendBtn;

@property (nonatomic,weak) id<JXSendGoodViewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
