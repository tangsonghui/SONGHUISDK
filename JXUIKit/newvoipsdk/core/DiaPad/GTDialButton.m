//
//  GTDialButton.m
//  GTGJ
//
//

#import "GTDialButton.h"

#define GTColor16RGB(s)  [UIColor colorWithRed:(((s & 0xFF0000) >> 16))/255.0 green:(((s &0xFF00) >>8))/255.0 blue:((s &0xFF))/255.0 alpha:1.0]
#define mainTextColor GTColor16RGB(0x323232)

@implementation GTDialButton
-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font{
	
	if (self = [super init]) {
		
		[self title:title image:nil selectImage:nil font:font];
		
	}
	return self;
}
-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font color:(UIColor *)color selectColor:(UIColor *) sColor{
	
	if (self = [super init]) {
		
		[self title:title image:nil selectImage:nil font:font];
		
		
		if (color) {
			[self setTitleColor:color forState:UIControlStateNormal];
		}
		
		if (sColor) {
			[self setTitleColor:sColor forState:UIControlStateSelected];
		}
		
	}
	return self;
}

-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font withImage:(NSString *)imageName{
	
	if (self = [super init]) {
		
		[self title:title image:imageName selectImage:nil font:font];
	}
	return self;
}


-(instancetype)initWithTitle:(NSString *)title font:(UIFont *)font withImage:(NSString *)imageName selectImage:(NSString *)selectImageName{
	
	if (self = [super init]) {
		[self title:title image:imageName selectImage:selectImageName font:font];
	}
	return self;
}


- (void)title:(NSString *)title image:(NSString *)image selectImage:(NSString *)selectImage font:(UIFont *)font {
	
	self.reMark = @"";
	
	if (title) {
		self.reMark = title;
		[self setTitle:title forState:UIControlStateNormal];
		[self setTitleColor:mainTextColor forState:UIControlStateNormal];
	}
	
	if (image) {
		[self setImage:[UIImage imageNamed:image] forState:UIControlStateNormal];
	}
	
	if (selectImage) {
		[self setImage:[UIImage imageNamed:selectImage] forState:UIControlStateSelected];
	}
	
	if (font) {
		self.titleLabel.font = font;
	}
	
	[self addTarget:self action:@selector(btnClick) forControlEvents:UIControlEventTouchUpInside];
}

-(void)btnClick{
	
	if (self.block) {
		self.block(self.reMark);
	}
}

/**
 设置layer
 */
- (void) layerCornerRadius:(CGFloat)radius borderWidth:(CGFloat)border borderColor:(UIColor *)color{
	self.layer.cornerRadius = radius;
	self.layer.borderWidth = border;
	self.layer.borderColor = color.CGColor;
}


@end
