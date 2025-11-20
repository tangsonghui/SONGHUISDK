//
//  JXLocationViewController.m
//

#import "JXLocationViewController.h"

#import "JXHUD.h"
#import <MapKit/MapKit.h>
#import "SLHudView.h"
#import "JXSDKHelper.h"

@interface JXAnnotation : NSObject<MKAnnotation>

@property(nonatomic) CLLocationCoordinate2D coordinate;
@property(nonatomic, copy) NSString *title;
@property(nonatomic, copy) NSString *subtitle;

@end

@implementation JXAnnotation
@end

@interface JXLocationViewController ()<MKMapViewDelegate, CLLocationManagerDelegate> {
    CLLocationManager *_locationManager;
    CLGeocoder *_geocoder;
}
@property(nonatomic, strong) MKMapView *mapView;
@property(nonatomic, copy) CLLocation *currentLocation;
@property(nonatomic, strong) UIButton *jumpBtn;
@property(nonatomic, copy) NSString *placeAndAddress;
@property(nonatomic, strong) UIImage *jingtaiImage;

@property(nonatomic, strong) UIView *contentView;
@property(nonatomic, strong) UILabel *placeLabel;
@property(nonatomic, strong) UILabel *addrLabel;
@end

@implementation JXLocationViewController

- (instancetype)initWithLoction:(CLLocation *)location {
    self = [super init];
    if (self) {
        self.currentLocation = location;
    }
    return self;
}
- (void)viewDidLoad {
    [super viewDidLoad];
//    self.title = self.locationDescribe;
    self.title = @"位置";
    if (self.currentLocation) {
        [self setupDefaultLeftButtonItem];
    } else {

        WEAKSELF;
        
//        [self setupDefaultLeftButtonItemWithTitle:JXUIString(@"cancel")];
        [self setupDefaultLeftButtonItem];
        [self setupRightBarButtonItemWithTitle:JXUIString(@"send")
                                     andAction:^(id sender) {
                                         [weakSelf sendCurrentLocation:sender];
                                     }];
    }

    CGFloat safeAreaBottom = 0;
       if (@available(iOS 11.0, *)) {
           UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
           if (window.safeAreaInsets.bottom > 0.0) {
               safeAreaBottom = 34;
           }
       } else {
           // Fallback on earlier versions
       }
    
    _mapView = [[MKMapView alloc] initWithFrame:CGRectMake(0, 0, self.view.jx_width, self.view.jx_height -150-safeAreaBottom)];
    // 用户位置追踪(用户位置追踪用于标记用户当前位置，此时会调用定位服务)
    _mapView.userTrackingMode = MKUserTrackingModeFollow;
    _mapView.mapType = MKMapTypeStandard;
    if (!self.currentLocation) {
        _mapView.showsUserLocation = YES;
    } else {
        _mapView.showsUserLocation = NO;
    }
    _mapView.delegate = self;
    _mapView.pitchEnabled = YES;
    _mapView.zoomEnabled = YES;

    if (self.currentLocation) {
        [_mapView setCenterCoordinate:self.currentLocation.coordinate animated:YES];

        MKCoordinateRegion viewRegion =
                MKCoordinateRegionMakeWithDistance(self.currentLocation.coordinate, 2000, 2000);
        MKCoordinateRegion adjustedRegion = [_mapView regionThatFits:viewRegion];
        [_mapView setRegion:adjustedRegion animated:YES];

        MKPointAnnotation *ann = [[MKPointAnnotation alloc] init];
        ann.coordinate = _currentLocation.coordinate;
        [ann setSubtitle:self.locationDescribe];
        [_mapView addAnnotation:ann];
    }
    [self.view addSubview:_mapView];
    
    _contentView = [[UIView alloc] initWithFrame:CGRectMake(0, self.view.jx_height -150-safeAreaBottom, self.view.jx_width, 150)];
    _contentView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:_contentView];
    [self.view bringSubviewToFront:_contentView];
    
   
    NSRange range = [self.locationDescribe rangeOfString:@"|"];
    NSString *place;
    NSString *addr;
    if (range.length) {
        place = [self.locationDescribe substringToIndex:range.location];
        addr = [self.locationDescribe substringFromIndex:range.location + range.length];
    } else {
        addr = self.locationDescribe;
    }
   
    _placeLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 20, self.view.jx_width - 100, 30)];
    _placeLabel.numberOfLines = 0;
    _placeLabel.text = place;
    _placeLabel.font = [UIFont systemFontOfSize:20];
    _placeLabel.backgroundColor = [UIColor clearColor];
    [_placeLabel setTextAlignment:NSTextAlignmentLeft];
    _placeLabel.textColor = [UIColor blackColor];
    [self.contentView addSubview:_placeLabel];
    [self.contentView bringSubviewToFront:_placeLabel];
    
    
    _addrLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 50, self.view.jx_width - 100, 20)];
    _addrLabel.numberOfLines = 0;
    _addrLabel.text = addr;
    _addrLabel.font = [UIFont systemFontOfSize:15];
    _addrLabel.backgroundColor = [UIColor clearColor];
    [_addrLabel setTextAlignment:NSTextAlignmentLeft];
    _addrLabel.textColor = [UIColor grayColor];
    [self.contentView addSubview:_addrLabel];
    [self.contentView bringSubviewToFront:_addrLabel];
    
    
//    if (self.currentLocation) {
        _jumpBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _jumpBtn.layer.masksToBounds = YES;
        _jumpBtn.layer.cornerRadius = 4.0;
         _jumpBtn.backgroundColor = [UIColor hexColor:@"#1C58F6"];
        _jumpBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
        [_jumpBtn setTitle:@"导航" forState:UIControlStateNormal];
    [_jumpBtn setTitleColor:[UIColor hexColor:@"#F7F7F7"] forState:UIControlStateNormal];
        [_jumpBtn addTarget:self
                          action:@selector(onClickButton)
                forControlEvents:UIControlEventTouchUpInside];

        _jumpBtn.frame =
                CGRectMake(self.view.frame.size.width - 60, 20, 50, 30);
        [_contentView addSubview:_jumpBtn];
        [_contentView bringSubviewToFront:_jumpBtn];
//    }


    //请求定位服务
    if (!self.currentLocation) {
        if ([CLLocationManager locationServicesEnabled]) {
            _locationManager = [[CLLocationManager alloc] init];
            _locationManager.delegate = self;
            //兼容iOS8定位
            SEL requestSelector = NSSelectorFromString(@"requestWhenInUseAuthorization");
            if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusNotDetermined &&
                [_locationManager respondsToSelector:requestSelector]) {
                [_locationManager requestWhenInUseAuthorization];
            } else {
                [_locationManager startUpdatingLocation];
            }
//            [sJXHUD showMessageWithActivityIndicatorView:JXUIString(@"loading") inView:self.view];
            [[SLHudView sharedHUD] showHUD];
        } else {
            [sJXHUD showMessage:JXUIString(@"app could not access location") duration:1.7];
        }
    }
        

}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];
//    _mapView = [[MKMapView alloc] initWithFrame:CGRectMake(0, 0, self.view.jx_width, self.view.jx_height -100)];
//    _jumpBtn.frame =
//            CGRectMake(self.view.frame.size.width - 60, self.view.frame.size.height -60, 50, 30);
//    _contentView = [[UIView alloc] initWithFrame:CGRectMake(0, self.view.jx_height -100, self.view.jx_width, 100)];
//    _placeLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 10, self.view.jx_width - 100, 30)];
//    _addrLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 40, self.view.jx_width - 100, 20)];
    
}

- (void)getCurrentLocation {
    if ([CLLocationManager locationServicesEnabled]) {
        _locationManager = [[CLLocationManager alloc] init];
        _locationManager.delegate = self;
        //兼容iOS8定位
        SEL requestSelector = NSSelectorFromString(@"requestWhenInUseAuthorization");
        if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusNotDetermined &&
            [_locationManager respondsToSelector:requestSelector]) {
            [_locationManager requestWhenInUseAuthorization];
        } else {
            [_locationManager startUpdatingLocation];
        }
//        [sJXHUD showMessageWithActivityIndicatorView:JXUIString(@"loading") inView:self.view];
    } else {
        [sJXHUD showMessage:JXUIString(@"app could not access location") duration:1.7];
    }
}

- (void)sendCurrentLocation:(id)sender {
    if (!self.currentLocation) {
        sJXHUDMes(JXUIString(@"fail to access location"), 1.4);
        return;
    }
    if (self.locationBlock) {
        UIButton *btn = (UIButton *)sender;
        btn.enabled = NO;
        self.locationBlock(self.placeAndAddress, self.currentLocation,self.jingtaiImage);
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
                       [self.navigationController dismissViewControllerAnimated:YES
                                                                     completion:^{
                                                                     }];
                   });
}

#pragma mark -
#pragma mark - MKMapViewDelegate
- (void)mapView:(MKMapView *)mapView didUpdateUserLocation:(MKUserLocation *)userLocation {
    if (!_geocoder) {
        _geocoder = [[CLGeocoder alloc] init];
    }
    self.currentLocation = userLocation.location;
    NSString *jingtaiurl = [NSString stringWithFormat:@"https://restapi.amap.com/v3/staticmap?location=%f,%f&zoom=16&size=750*300&markers=mid,,A:%f,%f&key=ee95e52bf08006f63fd29bcfbcf21df0",self.currentLocation.coordinate.longitude,self.currentLocation.coordinate.latitude,self.currentLocation.coordinate.longitude,self.currentLocation.coordinate.latitude];
    jingtaiurl=  [jingtaiurl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSData *data = [NSData dataWithContentsOfURL:[NSURL URLWithString:jingtaiurl]];
    UIImage *image = [UIImage imageWithData:data];
    self.jingtaiImage = image;
    WEAKSELF;
    [_geocoder reverseGeocodeLocation:userLocation.location
                    completionHandler:^(NSArray *placemarks, NSError *error) {
        JXALogMsg(@"placemarks=%@",placemarks);
                        CLPlacemark *placemark = [placemarks firstObject];
        
        NSString *placeName = placemark.name;
        NSArray *arr = placemark.addressDictionary[@"FormattedAddressLines"];
        NSString *addr = (NSString *)[arr objectAtIndex:0];
        
        weakSelf.placeAndAddress = [NSString stringWithFormat:@"%@|%@",placeName,addr];
        weakSelf.locationDescribe = addr;
        userLocation.subtitle = addr;
        [sJXHUD hideHUD];
//        weakSelf.title = addr;
    }];
    

    /*CLLocationCoordinate2D coordinate = userLocation.coordinate;
    MKCoordinateSpan span = MKCoordinateSpanMake(0.1, 0.1);
    MKCoordinateRegion region = MKCoordinateRegionMake(coordinate, span);
    [_mapView setRegion:region animated:YES];*/
}

- (void)mapView:(MKMapView *)mapView didFailToLocateUserWithError:(NSError *)error {
}

- (void)mapViewDidFailLoadingMap:(MKMapView *)mapView withError:(NSError *)error {
    sJXHUDMes(JXUIString(@"fail to access location"), 1.4);
}

- (void)mapViewDidFinishLoadingMap:(MKMapView *)mapView {
}

#pragma mark -
#pragma mark - CLLocationManagerDelegate

- (void)locationManager:(CLLocationManager *)manager
        didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status == kCLAuthorizationStatusAuthorizedWhenInUse) {
        [_locationManager startUpdatingLocation];
    } else if (status == kCLAuthorizationStatusAuthorized) {
        // iOS 7 will redundantly call this line.
        [_locationManager startUpdatingLocation];
    } else if (status > kCLAuthorizationStatusNotDetermined) {
        [_locationManager startUpdatingLocation];
    }
}

//开始导航
- (void)onClickButton {
    
    UIAlertController *alertController =
    [UIAlertController alertControllerWithTitle:nil
                                        message:nil
                                 preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:JXUIString(@"cancel") style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
//        [self dismissViewControllerAnimated:YES completion:nil];
    }];
    [alertController addAction:cancelAction];
    
    //腾讯地图
    UIAlertAction *txdtAction = [UIAlertAction actionWithTitle:@"腾讯地图" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        WEAKSELF;
        NSString *urlsting;
        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"qqmap://"]]){
            urlsting =[[NSString stringWithFormat:@"qqmap://map/routeplan?type=drive&from=%@&to=%@&tocoord=%lf,%lf&referer=OB4BZ-D4W3U-B7VVO-4PJWW-6TKDJ-WPB77",@"我的位置",weakSelf.locationDescribe,weakSelf.currentLocation.coordinate.latitude,weakSelf.currentLocation.coordinate.longitude] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
        } else {
            [[JXHUD sharedHUD] showMessage:@"请先下载腾讯地图" duration:1.0 inView:self.view];
        }
        
        if (@available(iOS 10.0, *)) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting] options:@{} completionHandler:nil];
        } else {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting]];
        }
        
    }];
    [alertController addAction:txdtAction];
    
    
    //高德地图
    UIAlertAction *gddtAction = [UIAlertAction actionWithTitle:@"高德地图" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        WEAKSELF;
        NSString *urlsting;
        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"iosamap://"]]) {
            urlsting =[[NSString stringWithFormat:@"iosamap://path?sourceApplication=applicationName&sid=BGVIS1&did=BGVIS2&dlat=%lf&dlon=%lf&dname=%@&dev=0&t=0",weakSelf.currentLocation.coordinate.latitude,weakSelf.currentLocation.coordinate.longitude,weakSelf.locationDescribe] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
        }else {
            [[JXHUD sharedHUD] showMessage:@"请先下载高德地图" duration:1.0 inView:self.view];
        }
     
        if (@available(iOS 10.0, *)) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting] options:@{} completionHandler:nil];
        } else {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting]];
        }
        
    }];
    [alertController addAction:gddtAction];
    
    //百度地图
    UIAlertAction *bddtAction = [UIAlertAction actionWithTitle:@"百度地图" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        WEAKSELF;
        NSString *urlsting;
        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"baidumap://"]]){
//            //转换百度坐标
//            CLLocationCoordinate2D xcoordinate=[self getBaiDuCoordinateByGaoDeCoordinate:coordinate];
            urlsting =[[NSString stringWithFormat:@"baidumap://map/direction?origin=我的位置&destination=latlng:%f,%f|name:%@&mode=driving&coord_type=gcj02",weakSelf.currentLocation.coordinate.latitude,weakSelf.currentLocation.coordinate.longitude,weakSelf.locationDescribe] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
        } else {
            [[JXHUD sharedHUD] showMessage:@"请先下载百度地图" duration:1.0 inView:self.view];
        }
        
        if (@available(iOS 10.0, *)) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting] options:@{} completionHandler:nil];
        } else {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlsting]];
        }
        
    }];
    [alertController addAction:bddtAction];
    
    //Apple地图
    UIAlertAction *appledtAction = [UIAlertAction actionWithTitle:@"Apple地图" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        WEAKSELF;
        MKMapItem *currentLocation = [MKMapItem mapItemForCurrentLocation];
        MKMapItem *tolocation = [[MKMapItem alloc] initWithPlacemark:[[MKPlacemark alloc] initWithCoordinate:weakSelf.currentLocation.coordinate addressDictionary:nil]];
        tolocation.name=weakSelf.locationDescribe;
        [MKMapItem openMapsWithItems:@[currentLocation,tolocation]launchOptions:@{MKLaunchOptionsDirectionsModeKey:MKLaunchOptionsDirectionsModeDriving,MKLaunchOptionsShowsTrafficKey:[NSNumber numberWithBool:YES]}];
    }];
    [alertController addAction:appledtAction];
    
    alertController.modalPresentationStyle = 0;
    [self presentViewController:alertController animated:YES completion:nil];
}

@end
