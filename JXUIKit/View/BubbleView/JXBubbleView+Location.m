//
//  JXBubbleView+Location.m
//

#import "JXBubbleView+Location.h"

#import "JXSDKHelper.h"

@implementation JXBubbleView (Location)

#pragma mark - private

- (void)_setupLocationBubbleConstraints {
 //placeNameLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.placeNameLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeTop
                                                    multiplier:1.0
                                                      constant:10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.placeNameLabel
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:-10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.placeNameLabel
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.placeNameLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:20]];

//locationLabel
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationLabel
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.placeNameLabel
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:5]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationLabel
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:-10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationLabel
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:10]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationLabel
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:20]];
    
    //locationImageView
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationImageView
                                                     attribute:NSLayoutAttributeTop
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.locationLabel
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:5]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationImageView
                                                     attribute:NSLayoutAttributeRight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeRight
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationImageView
                                                     attribute:NSLayoutAttributeLeft
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeLeft
                                                    multiplier:1.0
                                                      constant:0]];
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationImageView
                                                     attribute:NSLayoutAttributeBottom
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:self.backgroundImageView
                                                     attribute:NSLayoutAttributeBottom
                                                    multiplier:1.0
                                                      constant:0]];
}

#pragma mark - public


- (void)setupLocationBubbleView {
    self.backgroundImageView.layer.cornerRadius = 10;
    self.backgroundImageView.layer.masksToBounds = YES;
    self.backgroundImageView.backgroundColor = [UIColor whiteColor];
    
    self.locationImageView = [[UIImageView alloc] init];
    self.locationImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.locationImageView.backgroundColor = [UIColor clearColor];
    self.locationImageView.clipsToBounds = YES;
    //UIViewContentModeScaleToFill
//    self.locationImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.locationImageView.contentMode =  UIViewContentModeCenter;
    [self.backgroundImageView addSubview:self.locationImageView];
//    self.locationImageView.layer.cornerRadius = 10;
//    self.locationImageView.layer.masksToBounds = YES;

    self.placeNameLabel = [[UILabel alloc] init];
    self.placeNameLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.placeNameLabel.numberOfLines = 1;
    self.placeNameLabel.backgroundColor = [UIColor clearColor];
//    self.placeNameLabel.layer.cornerRadius = 10;
//    self.placeNameLabel.layer.masksToBounds = YES;
    [self.backgroundImageView addSubview:self.placeNameLabel];
    
    self.locationLabel = [[UILabel alloc] init];
    self.locationLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.locationLabel.numberOfLines = 1;
    self.locationLabel.backgroundColor = [UIColor clearColor];
    [self.backgroundImageView addSubview:self.locationLabel];

    [self _setupLocationBubbleConstraints];
}

- (void)updateLocationMargin:(UIEdgeInsets)margin {
    if (_margin.top == margin.top && _margin.bottom == margin.bottom &&
        _margin.left == margin.left && _margin.right == margin.right) {
        return;
    }
    _margin = margin;

    [self removeConstraints:self.marginConstraints];
    [self _setupLocationBubbleConstraints];
}

- (void)setupLocationBubbleViewWithbili:(CGFloat)bili {
    JXALogMsg(@"self.backgroundImageView.jx_width *bili=%lf",self.backgroundImageView.jx_width *bili);
    [self addConstraint:[NSLayoutConstraint constraintWithItem:self.locationImageView
                                                     attribute:NSLayoutAttributeHeight
                                                     relatedBy:NSLayoutRelationEqual
                                                        toItem:nil
                                                     attribute:NSLayoutAttributeNotAnAttribute
                                                    multiplier:1.0
                                                      constant:self.backgroundImageView.jx_width *bili]];
    
}

@end
