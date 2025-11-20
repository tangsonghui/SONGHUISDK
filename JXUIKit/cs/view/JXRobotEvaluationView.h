//
//  JXRobotEvaluationView.h
//  JXUIKit
//
//  Created by tangsonghui on 2025/9/25.
//  Copyright © 2025 DY. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "JXMcsEvaluation.h"
NS_ASSUME_NONNULL_BEGIN

@protocol JXRobotEvaluationViewDelegate<NSObject>

- (void)didRobotfinishedCommandWithSolve:(int)solve
                                 comment:(int)comment
                           commentDetail:(NSString *)commentDetail
                                  reason:(NSString *)reason;




@end

@interface JXRobotEvaluationView : UIView
@property(nonatomic, strong) NSArray *satisfyList;
@property(nonatomic, strong) NSArray *optionItems;
@property(nonatomic, strong) NSArray *betterItems;
@property(nonatomic, strong) JXMcsEvaluation *evaluation;
@property(nonatomic, strong) UILabel *satifyLabel;
@property(nonatomic, strong) UILabel *etitleLabel;
@property(nonatomic, assign) BOOL isFirstOpenRobotEV;

- (instancetype)initWithSatisfyList:(NSArray *)satisfyList
                        optionItems:(NSArray *)optionItems
                           delegate:(id<JXRobotEvaluationViewDelegate>)delegate
                              frame:(CGRect)frame;

- (void)reset;

@property(nonatomic, assign) id<JXRobotEvaluationViewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
