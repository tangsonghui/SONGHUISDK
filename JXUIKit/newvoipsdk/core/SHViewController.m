//
//  SHViewController.m
//  yin
//
//  Created by tangsonghui on 2025/1/18.
//

#import "SHViewController.h"
#import "GTDialPadView.h"
#import "Masonry.h"

@interface SHViewController ()<GTDialPadViewDelegate>
@property (nonatomic, copy)NSString *callNumber;
@property (nonatomic, copy)NSString *uid;
@property (nonatomic, assign)BOOL isLaiDian;
@end

@implementation SHViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    __weak typeof(self) weakSelf = self;
    GTDialPadView *diaPadView = [[GTDialPadView alloc] initWithCallNumber:self.callNumber andUID:self.uid pushVC:self];
    diaPadView.delegate = self;
    [self.view addSubview:diaPadView];
    [diaPadView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(weakSelf.view.mas_left);
        make.right.equalTo(weakSelf.view.mas_right);
        make.height.equalTo(@(diaPadView.height));
        make.bottom.equalTo(weakSelf.view.mas_bottom);
    }];
    
    if (!_isLaiDian) {
        [diaPadView makePhoneCall];
    } else {
        [diaPadView jietongPhoneCall];
    }
   
    
}

- (instancetype)initWithCallNumber:(NSString *)callNumber andUID:(NSString *)uid
{
    if (self = [super init]) {
//        callNumber = @"edk4zhnicxdtbw_mcs_6ea1d83ac20268728aa6f16bf4f55893";
//        callNumber = @"997323480920016";
//        callNumber = @"997162602160689";
        self.callNumber = callNumber;
        self.uid = uid;
    }
    return self;
}

- (instancetype)initWithCallNumber:(NSString *)callNumber fangxiang:(BOOL)laidian
{
    if (self = [super init]) {
        
        self.callNumber = callNumber;
        self.isLaiDian = laidian;
    }
    return self;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)guaduan {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
