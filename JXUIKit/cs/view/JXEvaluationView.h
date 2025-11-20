//
//  JXEvaluationView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/2/7.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXMcsEvaluation.h"
NS_ASSUME_NONNULL_BEGIN

@protocol JXEvaluationViewDelegate<NSObject>

- (void)didfinishedCommandWithSatisfyOptionId:(NSInteger)satisfyOptionId evaluateFeedback:(NSString *)evaluateFeedback serviceResultTagId:(NSString *)serviceResultTagId;


@end

@interface JXEvaluationView : UIView
@property(nonatomic, strong) NSArray *satisfyList;
@property(nonatomic, strong) NSArray *optionItems;
@property(nonatomic, strong) NSArray *betterItems;
@property(nonatomic, strong) JXMcsEvaluation *evaluation;
@property(nonatomic, strong) UILabel *satifyLabel;
@property(nonatomic, strong) UILabel *etitleLabel;
@property(nonatomic, assign) BOOL isFirstOpenRobotEV;

- (instancetype)initWithSatisfyList:(NSArray *)satisfyList
                        optionItems:(NSArray *)optionItems
                           delegate:(id<JXEvaluationViewDelegate>)delegate
                              frame:(CGRect)frame;

- (void)reset;

@property(nonatomic, assign) id<JXEvaluationViewDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
