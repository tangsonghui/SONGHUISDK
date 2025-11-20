//
//  JXChatViewController+Chatroom.m
//

#import "JXChatViewController+MessageSend.h"
#import "JXChatViewController+Toolbar.h"
#import "JXMessageToolbar.h"
#import "JXVideoConverter.h"
#import "JXVideoRecordViewController.h"

#import <MobileCoreServices/MobileCoreServices.h>
#import <objc/runtime.h>
#import "JXLocationWebController.h"
#import <Photos/Photos.h>
#import <PhotosUI/PhotosUI.h>
#import <PhotosUI/PHPhotoLibrary+PhotosUISupport.h>
#import <AVFoundation/AVFoundation.h>
#import "ShortTimeCustomView.h"

#import <CTAssetsPickerController/CTAssetsPickerController.h>

static const void *kVoiceRecorder = &kVoiceRecorder;

@implementation JXChatViewController (Toolbar)

#pragma mark - public

- (void)toolBarAddPhotoItemWithTitle:(NSString *)title andImage:(UIImage *)image {
    [self.messageToolbar moreViewAddPhotoItemWithTitle:title andImage:image];
}

- (void)toolbarAddCameraItemWithTitle:(NSString *)title andImage:(UIImage *)image {
    [self.messageToolbar moreViewAddCameraItemWithTitle:title andImage:image];
}

- (void)toolbarAddVideoItemWithTitle:(NSString *)title andImage:(UIImage *)image {
    [self.messageToolbar moreViewAddVideoItemWithTitle:title andImage:image];
}

- (void)toolbarAddAudioCallItemWithTitle:(NSString *)title andImage:(UIImage *)image {
    [self.messageToolbar moreViewAddAudioCallItemWithTitle:title andImage:image];
}

- (void)toolbarAddVideoCallItemWithTitle:(NSString *)title andImage:(UIImage *)image {
    [self.messageToolbar moreViewAddVideoCallItemWithTitle:title andImage:image];
}

- (void)toolbarAddLocationItemWithTitle:(NSString *)title andImage:(UIImage *)image {
    [self.messageToolbar moreViewAddLocationItemWithTitle:title andImage:image];
}


- (void)toolbarAddCustomItemWithTitle:(NSString *)title
                             andImage:(UIImage *)image
                            andAction:(void (^)(NSInteger index))action {
    [self.messageToolbar moreViewAddCustomItemWithTitle:title andImage:image andAction:action];
}

- (void)toolbarDeleteCustomItemWithTitle:(NSString *)title
                                andImage:(UIImage *)image
                               andAction:(void (^)(NSInteger index))action {
    [self.messageToolbar moreViewDeleteCustomItemWithTitle:title andImage:image andAction:action];
}

- (void)toolbarDeleteAllCustomItem {
    [self.messageToolbar moreViewDeleteAllCustomItems];
}
- (void)hideToolbar:(BOOL)hidden {
    [self.messageToolbar resignFirstResponder];
    self.messageToolbar.hidden = hidden;
}

#pragma mark - private

- (void)recordOverTime {
    // if finish before prepare done, it would not start recording
    self.voiceRecorder.isCancelled = YES;
    // convert format
    if ([self.delegate respondsToSelector:@selector(chatViewController:
                                                    didSelectRecordView:
                                                    withEvenType:)]) {
        [self.delegate chatViewController:self
                      didSelectRecordView:self.messageToolbar.recordView
                             withEvenType:JXRecordViewTypeTouchUpInside];
    } else {
        [(JXRecordView *)self.messageToolbar.recordView recordButtonTouchUpInside];
        [self.messageToolbar.recordView removeFromSuperview];
    }
    [self sendVoiceMessageWithLocalPath:self.voiceRecorder.recordPath
                               duration:self.voiceRecorder.recordDuration];
}

- (JXVoiceMessageRecorder *)voiceRecorder {
    JXVoiceMessageRecorder *ret = objc_getAssociatedObject(self, kVoiceRecorder);
    if (!ret) {
        ret = [[JXVoiceMessageRecorder alloc] init];
        objc_setAssociatedObject(self, kVoiceRecorder, ret, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        WEAKSELF;
        ret.maxTimeStopRecorderCompletion = ^{
            [weakSelf recordOverTime];
        };
        ret.maxTimeStopRecorderCancel = ^{
            [weakSelf recordOverTimeCancel];
        };
    }
    return ret;
}

- (void)recordOverTimeCancel {
    [(JXRecordView *)self.messageToolbar.recordView recordButtonTouchUpInside];
    [self.messageToolbar.recordView removeFromSuperview];
}

#pragma mark - JXMessageToolbarDelegate

- (void)didChangeFrameToHeight:(CGFloat)toHeight {
    [self.revokeBtn removeFromSuperview];
    [self.cpBtn removeFromSuperview];
    [self.cpAndRevokeimageview removeFromSuperview];
    //    [UIView animateWithDuration:0.3
    //                     animations:^{
    CGRect rect = self.tableView.frame;
    rect.origin.y = 0;
    CGFloat safeAreaBottom = 0;
    if (@available(iOS 11.0, *)) {
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        if (window.safeAreaInsets.bottom > 0.0) {
            safeAreaBottom = 34;
        }
    } else {
        // Fallback on earlier versions
    }
    CGFloat quickEntranceHight = 0;
    if ([JXMCSUserManager sharedInstance].isHaveQuickEntrance) {
        quickEntranceHight = 50+10-7-3;
    }
    rect.size.height = self.view.frame.size.height - safeAreaBottom - toHeight - quickEntranceHight;
    self.tableView.frame = rect;
    if (self.quickEntranceView) {
        self.quickEntranceView.frame = CGRectMake(0, self.tableView.bounds.size.height, self.view.bounds.size.width, 50+10-7-3);
    }
    
    if (self.EvaluationView) {
        JXALogMsg(@"toHeighttoHeight=%f",toHeight);
        if (toHeight > 200) {
            //缓存起来
            [[NSUserDefaults standardUserDefaults] setFloat:toHeight forKey:@"EvaluationViewKeybordHeight"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
//        CGFloat y;
//        if (toHeight > 100) {
//            y = toHeight;
//        } else {
//            y = 0;
//        }
//        self.EvaluationView.frame = CGRectMake(0, (0 - y +20), self.view.bounds.size.width, self.view.bounds.size.height);
    }
    
    if (self.robotEvaluationView) {
        JXALogMsg(@"trobotoHeighttoHeight=%f",toHeight);
        if (toHeight > 200) {
            //缓存起来
            [[NSUserDefaults standardUserDefaults] setFloat:toHeight forKey:@"robotEvaluationViewKeybordHeight"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
//        CGFloat y;
//        if (toHeight > 100) {
//            y = toHeight;
//        } else {
//            y = 0;
//        }
//        
//        if (y > 0) {
//            self.robotEvaluationView.frame = CGRectMake(0, (0 - y +20), self.view.bounds.size.width, self.view.bounds.size.height);
//        } else {
//            self.robotEvaluationView.frame = CGRectMake(0, (0 - y ), self.view.bounds.size.width, self.view.bounds.size.height);
//        }
       
    }
    //    }];
    
    if (self.goodView) {
        //        if (self.quickEntranceView) {
        //            self.goodView.frame = CGRectMake(20, self.quickEntranceView.frame.origin.y - 100, self.view.bounds.size.width - 40, 90);
        //        } else {
        self.goodView.frame = CGRectMake(20, self.tableView.frame.size.height - (100+4), self.view.bounds.size.width - 40, 90);
        //        }
        
        JXALogMsg(@"goodView.y5=%lf",self.goodView.frame.origin.y);
    }
    
    JXALogMsg(@"tow2toHeight=%f",toHeight);
    if ([JXMCSUserManager sharedInstance].config.goodsInfo) {
        /*
         tow2toHeight=46.000000 //底部
         tow2toHeight=146.000000 //点右边加，1行菜单
         tow2toHeight=246.000000//点右边加，2行菜单
         tow2toHeight=388.000000 //键盘顶上去
         */
        //        if (self.goodView) {
        //            CGFloat y;
        //            if (toHeight > 100) {
        //                y = 300;
        //            } else {
        //                y = -300;
        //            }
        //            CGRect frame = self.goodView.frame;
        //            frame.origin.y = frame.origin.y - y;
        //            self.goodView.frame = frame;
        //
        //        }
        
        if (self.messageToolbarToheight != toHeight) {
            if (self.goodView) {
                //
                //                CGRect frame = self.goodView.frame;
                //                CGFloat y;
                //                if (toHeight > 300) {
                //                    y = 300;
                //                } else if (toHeight > 200 &&toHeight < 300 ) {
                //                    y = 200;
                //                } else if (toHeight > 100 &&toHeight < 200 ) {
                //                    y = 100;
                //                }else {
                //
                //                    if (frame.origin.y > 300) {//frame.origin.y1=488.000000
                //                        y = -100;
                //                    } else if (frame.origin.y > 200 &&frame.origin.y < 300 ) {//frame.origin.y2=288.000000
                //                        y = -200;
                //                    } else if (frame.origin.y > 100 &&frame.origin.y < 200 ) {//frame.origin.y2=188.000000
                //                        y = -300;
                //                    } else {
                //                        y = -300;
                //                    }
                //
                //                }
                //
                //                if (self.messageToolbarToheight >200 && self.messageToolbarToheight < 300) {
                //                    if (toHeight >300) {
                //                        y=100;
                //                    }
                //                }
                //
                //                if (self.messageToolbarToheight >100 && self.messageToolbarToheight < 200) {
                //                    if (toHeight >300) {
                //                        y=200;
                //                    }
                //                }
                //
                //                JXALogMsg(@"frame.origin.y1=%f",frame.origin.y);
                //                frame.origin.y = frame.origin.y - y;
                //                JXALogMsg(@"frame.origin.y2=%f",frame.origin.y);
                //                self.goodView.frame = frame;
                //                JXALogMsg(@"goodView.y1=%lf",self.goodView.frame.origin.y);
                
                self.messageToolbarToheight = toHeight;
            }
        }
        
        
    }
    [self.tableView layoutSubviews];//张超0413 （解决撤回界面不跟随气泡的bug）
    [self.tableView scrollToBottomWithAnimation:YES];
}

- (void)inputTextViewWillBeginEditing:(JXMessageTextView *)inputTextView {
    // if (_menuController == nil) {
    //    _menuController = [UIMenuController sharedMenuController];
    //}
    //[_menuController setMenuItems:nil];
}

- (void)didSendText:(NSString *)text {
    if (text && text.length > 0) {
        [self sendTextMessage:text];
    }
}

/**
 *  按下录音按钮开始录音
 */
- (void)didStartRecordingVoiceAction:(UIView *)recordView {
    [self startRecordingVoiceAction:recordView];
    
    /*
    if ([self.delegate respondsToSelector:@selector(chatViewController:
                                                    didSelectRecordView:
                                                    withEvenType:)]) {
        [self.delegate chatViewController:self
                      didSelectRecordView:recordView
                             withEvenType:JXRecordViewTypeTouchDown];
    } else {
        [(JXRecordView *)self.messageToolbar.recordView recordButtonTouchDown];
    }
    
    if ([self.voiceRecorder canRecord]) {
        // 录音停止播放
        [sVoiceMessagePlayer stopPlayAudio];
        JXRecordView *tmpView = (JXRecordView *)recordView;
        //        tmpView.center = self.view.center;
//        [self.view addSubview:tmpView];
//        [self.view bringSubviewToFront:recordView];
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        [window addSubview:tmpView];
        [window bringSubviewToFront:tmpView];
        
        int x = arc4random() % 100000;
        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
        NSString *fileName = [NSString stringWithFormat:@"%d%d", (int)time, x];
        self.tableView.userInteractionEnabled = NO;
        
        WEAKSELF;
        self.voiceRecorder.isCancelled = NO;
        [self.voiceRecorder prepareWithFilePath:fileName
                                  andCompletion:^{
            if (weakSelf.voiceRecorder.isCancelled) return;
            [weakSelf.voiceRecorder startWithCompletion:^{
            }];
        }];
    } else {
        [[JXHUD sharedHUD] showMessage:@"无麦克风访问权限，请去设置中打开" duration:1.0 inView:self.view];
    }
     */
}

- (void)startRecordingVoiceAction1:(UIView *)recordView {
    if ([self.delegate respondsToSelector:@selector(chatViewController:
                                                    didSelectRecordView:
                                                    withEvenType:)]) {
        [self.delegate chatViewController:self
                      didSelectRecordView:recordView
                             withEvenType:JXRecordViewTypeTouchDown];
    } else {
        [(JXRecordView *)self.messageToolbar.recordView recordButtonTouchDown];
    }
    
    if ([self.voiceRecorder canRecord]) {
        // 录音停止播放
        [sVoiceMessagePlayer stopPlayAudio];
        JXRecordView *tmpView = (JXRecordView *)recordView;
        //        tmpView.center = self.view.center;
//        [self.view addSubview:tmpView];
//        [self.view bringSubviewToFront:recordView];
        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
        [window addSubview:tmpView];
        [window bringSubviewToFront:tmpView];
        
        int x = arc4random() % 100000;
        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
        NSString *fileName = [NSString stringWithFormat:@"%d%d", (int)time, x];
        self.tableView.userInteractionEnabled = NO;
        
        WEAKSELF;
        self.voiceRecorder.isCancelled = NO;
        [self.voiceRecorder prepareWithFilePath:fileName
                                  andCompletion:^{
            if (weakSelf.voiceRecorder.isCancelled) return;
            [weakSelf.voiceRecorder startWithCompletion:^{
            }];
        }];
    } else {
        [[JXHUD sharedHUD] showMessage:@"无麦克风访问权限，请去设置中打开" duration:1.0 inView:self.view];
    }
}
- (void)startRecordingVoiceAction:(UIView *)recordView  {
    // 检查麦克风权限状态
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];
    switch (status) {
        case AVAuthorizationStatusAuthorized:
            // 权限已授予，开始语音录制
            [self startRecordingVoiceAction1:recordView];
            
            break;
        case AVAuthorizationStatusDenied:
        case AVAuthorizationStatusRestricted:
            // 权限被拒绝或受限，提示用户去设置中开启权限
            [self showRecordingVoicePermissionAlert];
            break;
        case AVAuthorizationStatusNotDetermined:
            // 权限未确定，请求权限
            [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL granted) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (granted) {
                        // 用户允许权限，开始语音录制
//                        [self startRecordingVoiceAction1:recordView];
                    } else {
                        // 用户拒绝权限，提示用户去设置中开启权限
//                        [self showRecordingVoicePermissionAlert];
                    }
                });
            }];
            break;
//        default:
//            break;
    }
}

- (void)showRecordingVoicePermissionAlert {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"权限提示"
                                                                             message:@"应用需要访问您的麦克风，请在设置中开启麦克风权限。"
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction =
    [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {

    }];
    
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"去设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

/**
 *  手指向上滑动取消录音
 */
- (void)didCancelRecordingVoiceAction:(UIView *)recordView {
    if ([self.delegate respondsToSelector:@selector(chatViewController:
                                                    didSelectRecordView:
                                                    withEvenType:)]) {
        [self.delegate chatViewController:self
                      didSelectRecordView:recordView
                             withEvenType:JXRecordViewTypeTouchUpOutside];
    } else {
        [(JXRecordView *)self.messageToolbar.recordView recordButtonTouchUpOutside];
        [self.messageToolbar.recordView removeFromSuperview];
    }
    
    self.tableView.userInteractionEnabled = YES;
    self.voiceRecorder.isCancelled = YES;
    [self.voiceRecorder cancelCurrentRecord];
}

/**
 *  松开手指完成录音
 */
- (void)didFinishRecordingVoiceAction:(UIView *)recordView {
    // if finish before prepare done, it would not start recording
    self.voiceRecorder.isCancelled = YES;
    // convert format
    if ([self.delegate respondsToSelector:@selector(chatViewController:
                                                    didSelectRecordView:
                                                    withEvenType:)]) {
        [self.delegate chatViewController:self
                      didSelectRecordView:recordView
                             withEvenType:JXRecordViewTypeTouchUpInside];
    } else {
        [(JXRecordView *)self.messageToolbar.recordView recordButtonTouchUpInside];
        [self.messageToolbar.recordView removeFromSuperview];
    }
    
    self.tableView.userInteractionEnabled = YES;
    WEAKSELF;
    [self.voiceRecorder stopWithCompletion:^(JXRecordErrorType type) {
        if (type == JXRecordErrorTypeRecordTimeToShort) {
            [[JXHUD sharedHUD] showMessage:@"说话时间太短" duration:2.0 inView:weakSelf.view];
            
            //张超0420
//                        UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
//                        UIView *blackView = [[UIView alloc] initWithFrame:window.bounds];
//                        blackView.backgroundColor = [UIColor whiteColor];
//                        blackView.alpha = 0.5;
//                        [window addSubview:blackView];
//                        [window bringSubviewToFront:blackView];
//                        // 创建弹框
//                        ShortTimeCustomView *alert = [[ShortTimeCustomView alloc] initWithMessage:@"录音时间太短!" frame:CGRectMake(0, 200, 130, 100)];
//                          //张超0507 （解决332bug）录音时间太短!
//            
//            //            alert.center = self.view.center;
//                        alert.blackView = blackView;
//                        [window addSubview:alert];
//                        [window bringSubviewToFront:alert];
//
//                        alert.translatesAutoresizingMaskIntoConstraints = NO;
//                        [NSLayoutConstraint activateConstraints:@[
//                            [alert.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
//                            [alert.centerYAnchor constraintEqualToAnchor:window.centerYAnchor],
//                            // 固定宽度
//                            [alert.widthAnchor constraintEqualToConstant:130],
//                            // 固定高度
//                            [alert.heightAnchor constraintEqualToConstant:100]
//                        ]];
//                        
//                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{//张超0507 （解决332bug） 改成2秒
//                            [blackView removeFromSuperview];
//                                [alert removeFromSuperview];
//                            });
            
            
            
        } else if (type == JXRecordErrorTypeNone) {
            [weakSelf sendVoiceMessageWithLocalPath:weakSelf.voiceRecorder.recordPath
                                           duration:weakSelf.voiceRecorder.recordDuration];
        }
    }];
}

- (void)didDragInsideAction:(UIView *)recordView {
    if ([self.delegate respondsToSelector:@selector(chatViewController:
                                                    didSelectRecordView:
                                                    withEvenType:)]) {
        [self.delegate chatViewController:self
                      didSelectRecordView:recordView
                             withEvenType:JXRecordViewTypeDragInside];
    } else {
        [(JXRecordView *)self.messageToolbar.recordView recordButtonDragInside];
    }
}

- (void)didDragOutsideAction:(UIView *)recordView {
    if ([self.delegate respondsToSelector:@selector(chatViewController:
                                                    didSelectRecordView:
                                                    withEvenType:)]) {
        [self.delegate chatViewController:self
                      didSelectRecordView:recordView
                             withEvenType:JXRecordViewTypeDragOutside];
    } else {
        [(JXRecordView *)self.messageToolbar.recordView recordButtonDragOutside];
    }
}

/**
 *  录音音量
 */
- (double)currentVolume {
    return self.voiceRecorder.currentVolume;
}

#pragma mark -相册发图
/**
 *  moreView选择发送图片
 */
- (void)didSelectedPhotoAction:(UIView *)moreView {
    [self sendImage];
    
}

- (void)sendImage {
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatusForAccessLevel:PHAccessLevelReadWrite];
    switch (status) {
        case PHAuthorizationStatusLimited:
            
            if (@available(iOS 14.0, *)) {
                JXALogMsg(@"图片应用受显示");
                [[PHPhotoLibrary sharedPhotoLibrary] presentLimitedLibraryPickerFromViewController:self completionHandler:^(NSArray<NSString *> * _Nonnull) {
                    // 已授权，打开相册选择图片
                    [self openPhotoLibrary];
                }];
                
                
            } else {
                // 这里可以处理 iOS 14 以下版本的情况，比如给出提示
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"不支持的功能" message:@"此功能仅支持 iOS 14 及以上版本" preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil];
                [alert addAction:okAction];
                [self presentViewController:alert animated:YES completion:nil];
            }
            break;
        case PHAuthorizationStatusAuthorized:
            // 已授权，打开相册选择图片
            [self openPhotoLibrary];
            break;
        case PHAuthorizationStatusDenied:
        case PHAuthorizationStatusRestricted:
            // 权限被拒绝或受限，提示用户去设置中开启权限
            [self showPermissionAlert1];
            break;
        case PHAuthorizationStatusNotDetermined:
            // 权限未确定，请求权限
            [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus newStatus) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (newStatus == PHAuthorizationStatusAuthorized) {
                        // 用户允许权限，打开相册选择图片
                        [self openPhotoLibrary];
                    } else {
                        // 用户拒绝权限，提示用户去设置中开启权限
                        [self showPermissionAlert1];
                    }
                });
            }];
            break;
            //            default:
            //                break;
            
    }
}

//- (void)openPhotoLibrary {
//    dispatch_async(dispatch_get_main_queue(), ^{
//        //(NSString *)kUTTypeImage, (NSString *)kUTTypeMovie
//        if ([UIImagePickerController
//                    isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) {
//            UIImagePickerController *imagePicker = [[UIImagePickerController alloc] init];
//            imagePicker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
//            imagePicker.mediaTypes = [[NSArray alloc]
//                    initWithObjects:(NSString *)kUTTypeImage, (NSString *)kUTTypeMovie, nil];
//            imagePicker.navigationBar.tintColor = [UIColor whiteColor];
//            imagePicker.delegate = self;
//            imagePicker.modalPresentationStyle = 0;
//            [self presentViewController:imagePicker animated:YES completion:nil];
//        } else {
//            [[JXHUD sharedHUD] showMessage:@"无相册访问权限，请去设置中打开" duration:1.0 inView:self.view];
//
////            [sJXHUD showMessage:JXUIString(@"app could not acess album") duration:1.6];
//        }
//    });
//}

- (void)openPhotoLibrary {
    [self upLoading];
}

- (void)showPermissionAlert1 {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"权限提示"
                                                                             message:@"应用需要访问您的相册来选择图片发送，请在设置中开启相册权限。"
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"去设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

//- (void)didSelectedPhotoAction:(UIView *)moreView {
//    dispatch_async(dispatch_get_main_queue(), ^{
//        [self upLoading];
//    });
//}

#pragma mark -拍照
/**
 *  moreView选择拍照
 */
- (void)didSelectedCameraAction:(UIView *)moreView {
    [self takePhoto];
   
}

- (void)takePhoto {
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    switch (status) {
        case AVAuthorizationStatusAuthorized:
            // 已授权，直接打开相机拍照
            [self openCameraForPhoto];
            break;
        case AVAuthorizationStatusDenied:
        case AVAuthorizationStatusRestricted:
            // 未授权，提示用户去设置中开启权限
            [self showPhotoCameraPermissionAlert];
            break;
        case AVAuthorizationStatusNotDetermined:
            // 权限未确定，请求权限
            [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (granted) {
                        // 用户允许权限，打开相机拍照
                        [self openCameraForPhoto];
                    } else {
                        // 用户拒绝权限，提示用户去设置中开启权限
                        [self showPhotoCameraPermissionAlert];
                    }
                });
            }];
            break;
//        default:
//            break;
    }
}

- (void)openCameraForPhoto {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
//            JXALogMsg(@"app can acess camera");
            UIImagePickerController *imagePicker = [[UIImagePickerController alloc] init];
            imagePicker.sourceType = UIImagePickerControllerSourceTypeCamera;
            imagePicker.navigationBar.tintColor = [UIColor whiteColor];
            imagePicker.delegate = self;
            imagePicker.modalPresentationStyle = 0;
            [self presentViewController:imagePicker animated:YES completion:nil];
        } else {
            [[JXHUD sharedHUD] showMessage:@"无摄像头访问权限，请去设置中打开" duration:1.0 inView:self.view];
//            JXALogMsg(@"app could not acess camera");
//            [sJXHUD showMessage:JXUIString(@"app could not acess camera") duration:1.6];
        }
    });
}

- (void)showPhotoCameraPermissionAlert {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"权限提示"
                                                                             message:@"应用需要访问您的相机进行拍照，请在设置中开启相机权限。"
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"去设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

#pragma mark -小视频
/**
 *  moreView选择小视频
 */
- (void)didSelectedVideoAction:(UIView *)moreView {
    [self recordVideo];
}



- (void)openCameraForVideoRecording {
    //    //提示选择发送视频或者录制小视频
            dispatch_async(dispatch_get_main_queue(), ^{
                if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        //            JXALogMsg(@"app can acess camera");
                    UIImagePickerController *imagePicker = [[UIImagePickerController alloc] init];
                    imagePicker.sourceType = UIImagePickerControllerSourceTypeCamera;
                    imagePicker.cameraDevice = UIImagePickerControllerCameraDeviceRear;
                    imagePicker.modalPresentationStyle = UIModalPresentationFullScreen;
                    NSTimeInterval  videoDuration = (NSTimeInterval) [sClient.mcsManager videoDuration];
                    if (videoDuration == 0) {
                        videoDuration = 15;
                    }
                    imagePicker.videoMaximumDuration = videoDuration;
                    imagePicker.mediaTypes = @[(NSString *)kUTTypeMovie];
                            //视频上传质量
                            //UIImagePickerControllerQualityTypeHigh高清
                            //UIImagePickerControllerQualityTypeMedium中等质量
                            //UIImagePickerControllerQualityTypeLow低质量
                            //UIImagePickerControllerQualityType640x480
                    imagePicker.videoQuality = UIImagePickerControllerQualityTypeHigh;
                            //设置摄像头模式（拍照，录制视频）为录像模式
                    imagePicker.cameraCaptureMode = UIImagePickerControllerCameraCaptureModeVideo;

                    imagePicker.navigationBar.tintColor = [UIColor whiteColor];
                    imagePicker.delegate = self;
                    imagePicker.modalPresentationStyle = 0;
                    [self presentViewController:imagePicker animated:YES completion:nil];
                } else {
                    [[JXHUD sharedHUD] showMessage:@"无摄像头访问权限，请去设置中打开" duration:1.0 inView:self.view];
        //            JXALogMsg(@"app could not acess camera");
        //            [sJXHUD showMessage:JXUIString(@"app could not acess camera") duration:1.6];
                }
            });
}

- (void)recordVideo {
    // 检查相机权限
    AVAuthorizationStatus cameraStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    // 检查麦克风权限
    AVAuthorizationStatus microphoneStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];

    if (cameraStatus == AVAuthorizationStatusAuthorized && microphoneStatus == AVAuthorizationStatusAuthorized) {
        // 相机和麦克风权限都已授权，打开相机录制视频
        [self openCameraForVideoRecording];
    } else {
        NSMutableArray<NSString *> *missingPermissions = [NSMutableArray array];
        if (cameraStatus != AVAuthorizationStatusAuthorized) {
            [missingPermissions addObject:@"相机"];
        }
        if (microphoneStatus != AVAuthorizationStatusAuthorized) {
            [missingPermissions addObject:@"麦克风"];
        }

        NSString *permissionMessage = [NSString stringWithFormat:@"应用需要访问您的%@权限来录制视频，请授予权限。", [missingPermissions componentsJoinedByString:@"和"]];

        if (cameraStatus == AVAuthorizationStatusNotDetermined || microphoneStatus == AVAuthorizationStatusNotDetermined) {
            // 有未确定的权限，请求权限
            [self requestPermissionsWithMessage:permissionMessage];
        } else {
            // 权限被拒绝，提示用户去设置中开启权限
            [self showPermissionAlertWithMessage:permissionMessage];
        }
    }
}

- (void)requestPermissionsWithMessage:(NSString *)message {
    __block BOOL needToRequestCamera = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == AVAuthorizationStatusNotDetermined;
    __block BOOL needToRequestMicrophone = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio] == AVAuthorizationStatusNotDetermined;

    if (needToRequestCamera) {
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if (granted) {
                needToRequestCamera = NO;
            }
            if (!needToRequestCamera && !needToRequestMicrophone) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if ([AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == AVAuthorizationStatusAuthorized &&
                        [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio] == AVAuthorizationStatusAuthorized) {
                        // 相机和麦克风权限都已授权，打开相机录制视频
                        [self openCameraForVideoRecording];
                    } else {
                        [self showPermissionAlertWithMessage:message];
                    }
                });
            }
        }];
    }

    if (needToRequestMicrophone) {
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL granted) {
            if (granted) {
                needToRequestMicrophone = NO;
            }
            if (!needToRequestCamera && !needToRequestMicrophone) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if ([AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == AVAuthorizationStatusAuthorized &&
                        [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio] == AVAuthorizationStatusAuthorized) {
                        // 相机和麦克风权限都已授权，打开相机录制视频
                        [self openCameraForVideoRecording];
                    } else {
                        [self showPermissionAlertWithMessage:message];
                    }
                });
            }
        }];
    }
}

- (void)showPermissionAlertWithMessage:(NSString *)message {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"权限提示"
                                                                             message:message
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"去设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}




/**
 *  moreView选择视频通话
 */
- (void)didSelectedVideoCallAction:(UIView *)moreView {
}

/**
 *  moreView选择语音通话
 */
- (void)didSelectedAudioCallAction:(UIView *)moreView {
}

/**
 *  moreView选择发送位置
 */
- (void)didselectedLocationAction:(UIView *)moreView {
//    WEAKSELF;
//    dispatch_async(dispatch_get_main_queue(), ^{
//        //旧版本
////        JXLocationViewController *locationVC = [[JXLocationViewController alloc] init];
////        locationVC.locationBlock = ^(NSString *locationStr, CLLocation *location,UIImage *image) {
////            [weakSelf sendLocationMessage:locationStr
////                                 latitude:location.coordinate.latitude
////                                longitude:location.coordinate.longitude
////                                    image:image];
////        };
////        UINavigationController *nav =
////                [[UINavigationController alloc] initWithRootViewController:locationVC];
////        nav.modalPresentationStyle = 0;
////        [weakSelf presentViewController:nav animated:YES completion:nil];
//        
//        //新版发送位置，通过H5获取经纬度信息  调原生api发送
//    //    [self.navigationController pushViewController:netViewController animated:YES];
//        JXLocationWebController * locationWebVC = [[JXLocationWebController alloc] init];
//        locationWebVC.title = @"发送位置";
////        //开发环境：http://172.16.169.66:8190/webmcs/visitorSendGeolocation.html?app=true&ios=ture
////        //测试环境
////        locationWebVC.netString = @"https://web.jiaxinyun.com/visitorSendGeolocation.html?id=z3vkdjdvahiwbq&appName=wwh704&appChannel=20003&app=true&ios=true";
//        
//        locationWebVC.netString = [sClient.mcsManager sendLocationURL].absoluteString;
//        
//        WEAKSELF;
//        locationWebVC.locationBlock = ^(NSString * _Nonnull address, double lat, double lon,UIImage *image) {
//             [weakSelf sendLocationMessage:address
//                                        latitude:lat
//                                       longitude:lon
//             image:image];
//        };
//        [weakSelf.navigationController pushViewController:locationWebVC animated:YES];
//    });
    
    [self sendLocationButtonTapped];
}

- (void)openH5Location {
    WEAKSELF;
    dispatch_async(dispatch_get_main_queue(), ^{
        //旧版本
//        JXLocationViewController *locationVC = [[JXLocationViewController alloc] init];
//        locationVC.locationBlock = ^(NSString *locationStr, CLLocation *location,UIImage *image) {
//            [weakSelf sendLocationMessage:locationStr
//                                 latitude:location.coordinate.latitude
//                                longitude:location.coordinate.longitude
//                                    image:image];
//        };
//        UINavigationController *nav =
//                [[UINavigationController alloc] initWithRootViewController:locationVC];
//        nav.modalPresentationStyle = 0;
//        [weakSelf presentViewController:nav animated:YES completion:nil];
        
        //新版发送位置，通过H5获取经纬度信息  调原生api发送
    //    [self.navigationController pushViewController:netViewController animated:YES];
        JXLocationWebController * locationWebVC = [[JXLocationWebController alloc] init];
        locationWebVC.title = @"发送位置";
//        //开发环境：http://172.16.169.66:8190/webmcs/visitorSendGeolocation.html?app=true&ios=ture
//        //测试环境
//        locationWebVC.netString = @"https://web.jiaxinyun.com/visitorSendGeolocation.html?id=z3vkdjdvahiwbq&appName=wwh704&appChannel=20003&app=true&ios=true";
        
        locationWebVC.netString = [sClient.mcsManager sendLocationURL].absoluteString;
        
        WEAKSELF;
        locationWebVC.locationBlock = ^(NSString * _Nonnull address, double lat, double lon,UIImage *image) {
             [weakSelf sendLocationMessage:address
                                        latitude:lat
                                       longitude:lon
             image:image];
        };
//        [weakSelf.navigationController pushViewController:locationWebVC animated:YES];
        [self.navigationController pushViewController:locationWebVC animated:YES];
    });
}
- (void)sendLocationButtonTapped {
    // 检查位置权限状态
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    if (status == kCLAuthorizationStatusNotDetermined) {
        // 请求位置权限
        [self.locationManager requestWhenInUseAuthorization];
    } else if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
        // 已授权，检查精准位置权限
        if (@available(iOS 14.0, *)) {
            if (self.locationManager.accuracyAuthorization != CLAccuracyAuthorizationFullAccuracy) {
                // 未开启精准位置，引导用户去设置
                [self showLocationAccuracyAlert];
            } else {
                // 已开启精准位置，开始获取位置
//                [self.locationManager startUpdatingLocation];
                [self openH5Location];
            }
        } else {
            // iOS 14 以下系统，直接开始获取位置
//            [self.locationManager startUpdatingLocation];
            [self openH5Location];
        }
    } else {
        // 未授权，提示用户去设置
        [self showLocationPermissionAlert];
    }
}

- (void)showLocationPermissionAlert {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"位置权限未开启" message:@"请在设置中开启位置权限，以便使用此功能。" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"前往设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

- (void)showLocationAccuracyAlert {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"精准位置未开启" message:@"请在设置中开启精准位置，以便使用此功能。" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"前往设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
            [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:nil];
        }
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:settingsAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

//- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
//    if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
//        if (@available(iOS 14.0, *)) {
//            if (manager.accuracyAuthorization != CLAccuracyAuthorizationFullAccuracy) {
//                [self showLocationAccuracyAlert];
//            } else {
//                [manager startUpdatingLocation];
//            }
//        } else {
//            [manager startUpdatingLocation];
//        }
//    }
//}
//
//- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
//    CLLocation *location = locations.lastObject;
//    JXALogMsg(@"获取到的位置信息：纬度 %f，经度 %f", location.coordinate.latitude, location.coordinate.longitude);
//    // 停止更新位置
//    [manager stopUpdatingLocation];
//}

- (BOOL)toolBarAllowEmojiChat:(JXMessageToolbar *)toolbar {
    if (self.isAllowEmojiChat) {
        return YES;
    }
    return NO;
}

- (BOOL)toolBarAllowVoiceChat:(JXMessageToolbar *)toolbar {
    if (self.isAllowVoiceChat) {
        return YES;
    }
    return NO;
}

#pragma mark - UIImagePickerControllerDelegate

- (void)imagePickerController:(UIImagePickerController *)picker
        didFinishPickingMediaWithInfo:(NSDictionary<NSString *, id> *)info {
    if ([info[UIImagePickerControllerMediaType] isEqualToString:@"public.movie"]) {
        // 设置文件名
        int x = arc4random() % 100000;
        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
        NSString *fileName = [NSString stringWithFormat:@"%d%d", (int)time, x];
        NSString *recordPath = [NSTemporaryDirectory() stringByAppendingPathComponent:fileName];
        NSString *newMp4FilePath =
                [[recordPath stringByDeletingPathExtension] stringByAppendingPathExtension:@"mp4"];
        // 生成输出路径
        NSURL *outputURL = [NSURL fileURLWithPath:newMp4FilePath];
        
        
        NSString *thunbFilePath = [recordPath stringByAppendingString:@"thumb.img"];
        JXALogMsg(@"开始发视频4-1");
        NSURL *mp4url = info[UIImagePickerControllerMediaURL];


        AVURLAsset *zcasset = [AVURLAsset URLAssetWithURL:mp4url options:nil];
        AVAssetExportSession *exportSession = [[AVAssetExportSession alloc] initWithAsset:zcasset presetName:AVAssetExportPreset960x540];//张超0513 压缩视频质量

        // 清理旧文件
        if ([[NSFileManager defaultManager] fileExistsAtPath:outputURL.path]) {
            [[NSFileManager defaultManager] removeItemAtPath:outputURL.path error:nil];
        }
        exportSession.outputURL = outputURL;
        exportSession.outputFileType = AVFileTypeMPEG4;
        exportSession.shouldOptimizeForNetworkUse = YES; // 优化网络传输
        
        [exportSession exportAsynchronouslyWithCompletionHandler:^{//张超0513 压缩视频
            dispatch_async(dispatch_get_main_queue(), ^{
                if (exportSession.status == AVAssetExportSessionStatusCompleted) {
                    JXALogMsg(@"压缩成功:");
                    JXALogMsg(@"开始发视频5");
                    // 获取文件时长
                    NSDictionary *opts =
                            [NSDictionary dictionaryWithObject:[NSNumber numberWithBool:NO]
                                                        forKey:AVURLAssetPreferPreciseDurationAndTimingKey];
                    AVURLAsset *urlAsset =
                            [AVURLAsset URLAssetWithURL:outputURL options:opts];
                    float duration = urlAsset.duration.value / urlAsset.duration.timescale;
                    // 判断视频是否过大
                    if ([NSData dataWithContentsOfFile:outputURL.path].length > 1024 * 1024 * 100) {
                        [[NSFileManager defaultManager] removeItemAtPath:outputURL.path error:nil];
        //                sJXHUDMes(@"file size is too big", 1.3);
                        [[JXHUD sharedHUD] showMessage:@"视频不能超过100M" duration:1.0 inView:self.view];
                        [picker dismissViewControllerAnimated:YES completion:nil];
                        return;
                    }
                    
                    //[image fixOrientation]
        //            UIImage *fiximage = [UIImage image:image rotation:UIImageOrientationRight];
                    // 获取缩略图
                    WEAKSELF;
                    [[JXVideoConverter sharedInstance]
                            convertVideoFirstFrameWithURL:outputURL
                                              finishBlock:^(id image) {
                        if ([self isVideoLandscape:outputURL]) {
                            //横屏录制
                            JXALogMsg(@"横屏录制");
                            if ([UIImagePNGRepresentation([UIImage image:image rotation:UIImageOrientationUp])
                                        writeToFile:thunbFilePath
                                         atomically:YES]) {
                                [weakSelf sendVideoMessageWithLocalPah:outputURL.path
                                                             thumbPath:thunbFilePath
                                                              duration:duration];
                            }
                            
                        } else  {//竖屏录制//UIImageOrientationRight
                            JXALogMsg(@"竖屏录制");
                            UIImage *image1 = (UIImage *)image;
                            CGSize imageSize = image1.size;
                            // 获取图片的宽度
                                       CGFloat imageWidth = imageSize.width;
                                       // 获取图片的高度
                                       CGFloat imageHeight = imageSize.height;

                                       JXALogMsg(@"图片宽度: %.2f", imageWidth);
                                       JXALogMsg(@"图片高度: %.2f", imageHeight);
                            UIImageOrientation imageOrientation;
                            if (imageWidth < imageHeight) {
                                imageOrientation = UIImageOrientationUp;
                            } else {
                                imageOrientation = UIImageOrientationRight;
                            }
                           
                          
                            if ([UIImagePNGRepresentation([UIImage image:image rotation:imageOrientation])
                                        writeToFile:thunbFilePath
                                         atomically:YES]) {
//                                [weakSelf sendVideoMessageWithLocalPah:outputURL.path
//                                                             thumbPath:thunbFilePath
//                                                              duration:duration];
                                [weakSelf sendVideoMessageWithLocalPah:outputURL.path thumbPath:thunbFilePath image:image duration:duration];
                            }
                            
                        }
                                                
                                                  [picker dismissViewControllerAnimated:YES completion:nil];
                                              }];

                    
                } else {
                    JXALogMsg(@"压缩失败: %@", exportSession.error.localizedDescription);
                }
            });
        }];

    } else {
        WEAKSELF;
        //张超0512  压缩图片
        UIImage *image = [info[UIImagePickerControllerOriginalImage] fixOrientation];
        NSData *compressedData = UIImageJPEGRepresentation(image, 0.2);
        CGFloat fileSizeMB = compressedData.length / (1024.0 * 1024.0);
        JXALogMsg(@"精确文件大小：%.2f MB", fileSizeMB);

        if (UIImagePNGRepresentation(image).length > 1024 * 1024 * 100) {
            [[JXHUD sharedHUD] showMessage:@"图片不能超过100M" duration:1.0 inView:self.view];
            [picker dismissViewControllerAnimated:YES completion:nil];
            return;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if ([picker.mediaTypes count] > 0) {
                [weakSelf sendImageMessage:[UIImage imageWithData:compressedData]];
            }
        });
        [picker dismissViewControllerAnimated:YES completion:nil];
    }
}

//- (void)imagePickerController:(UIImagePickerController *)picker
//        didFinishPickingMediaWithInfo:(NSDictionary<NSString *, id> *)info {
//    if ([info[UIImagePickerControllerMediaType] isEqualToString:@"public.movie"]) {
//        // 设置文件名
//        int x = arc4random() % 100000;
//        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
//        NSString *fileName = [NSString stringWithFormat:@"%d%d", (int)time, x];
//        NSString *recordPath = [NSTemporaryDirectory() stringByAppendingPathComponent:fileName];
//        NSString *mp4FilePath =
//                [[recordPath stringByDeletingPathExtension] stringByAppendingPathExtension:@"mp4"];
//        NSString *thunbFilePath = [recordPath stringByAppendingString:@"thumb.img"];
//        JXALogMsg(@"开始发视频4-1");
//        // MOV转为MP4
//        if ([JXVideoConverter convertMovToMP4:info[UIImagePickerControllerMediaURL]
//                                        ToURL:[NSURL fileURLWithPath:mp4FilePath]]) {
//            JXALogMsg(@"开始发视频5");
//            // 获取文件时长
//            NSDictionary *opts =
//                    [NSDictionary dictionaryWithObject:[NSNumber numberWithBool:NO]
//                                                forKey:AVURLAssetPreferPreciseDurationAndTimingKey];
//            AVURLAsset *urlAsset =
//                    [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:mp4FilePath] options:opts];
//            float duration = urlAsset.duration.value / urlAsset.duration.timescale;
//            // 判断视频是否过大
//            if ([NSData dataWithContentsOfFile:mp4FilePath].length > 1024 * 1024 * 100) {
//                [[NSFileManager defaultManager] removeItemAtPath:mp4FilePath error:nil];
////                sJXHUDMes(@"file size is too big", 1.3);
//                [[JXHUD sharedHUD] showMessage:@"视频不能超过100M" duration:1.0 inView:self.view];
//                [picker dismissViewControllerAnimated:YES completion:nil];
//                return;
//            }
//
//            //[image fixOrientation]
////            UIImage *fiximage = [UIImage image:image rotation:UIImageOrientationRight];
//            // 获取缩略图
//            WEAKSELF;
//            [[JXVideoConverter sharedInstance]
//                    convertVideoFirstFrameWithURL:[NSURL fileURLWithPath:mp4FilePath]
//                                      finishBlock:^(id image) {
//                if ([self isVideoLandscape:[NSURL fileURLWithPath:mp4FilePath]]) {
//                    //横屏录制
//                    JXALogMsg(@"横屏录制");
//                    if ([UIImagePNGRepresentation([UIImage image:image rotation:UIImageOrientationUp])
//                                writeToFile:thunbFilePath
//                                 atomically:YES]) {
//                        [weakSelf sendVideoMessageWithLocalPah:mp4FilePath
//                                                     thumbPath:thunbFilePath
//                                                      duration:duration];
//                    }
//
//                } else  {//竖屏录制//UIImageOrientationRight
//                    JXALogMsg(@"竖屏录制");
//                    UIImage *image1 = (UIImage *)image;
//                    CGSize imageSize = image1.size;
//                    // 获取图片的宽度
//                               CGFloat imageWidth = imageSize.width;
//                               // 获取图片的高度
//                               CGFloat imageHeight = imageSize.height;
//
//                               JXALogMsg(@"图片宽度: %.2f", imageWidth);
//                               JXALogMsg(@"图片高度: %.2f", imageHeight);
//                    UIImageOrientation imageOrientation;
//                    if (imageWidth < imageHeight) {
//                        imageOrientation = UIImageOrientationUp;
//                    } else {
//                        imageOrientation = UIImageOrientationRight;
//                    }
//
//
//                    if ([UIImagePNGRepresentation([UIImage image:image rotation:imageOrientation])
//                                writeToFile:thunbFilePath
//                                 atomically:YES]) {
//                        [weakSelf sendVideoMessageWithLocalPah:mp4FilePath
//                                                     thumbPath:thunbFilePath
//                                                      duration:duration];
//                    }
//
//                }
//
//                                          [picker dismissViewControllerAnimated:YES completion:nil];
//                                      }];
//        }
//    } else {
//        WEAKSELF;
//        [picker dismissViewControllerAnimated:YES completion:nil];
//        UIImage *image = [info[UIImagePickerControllerOriginalImage] fixOrientation];
//
//
//        if (UIImagePNGRepresentation(image).length > 1024 * 1024 * 100) {
//            [[JXHUD sharedHUD] showMessage:@"图片不能超过100M" duration:1.0 inView:self.view];
//            [picker dismissViewControllerAnimated:YES completion:nil];
//            return;
//        }
//        dispatch_async(dispatch_get_main_queue(), ^{
//            if ([picker.mediaTypes count] > 0) {
//                NSData *fileData = [self compressImage:image];
//                UIImage *image1 = [UIImage imageWithData:fileData];
//                [weakSelf sendImageMessage:image1];
//            }
//        });
//    }
//}

// 压缩图片到指定大小的方法
- (NSData *)compressImage:(UIImage *)image  {
    CGFloat compression = 0.1;
    CGFloat minCompression = 0.05;
    NSData *imageData = UIImageJPEGRepresentation(image, compression);
    NSInteger targetSize = imageData.length * compression;
    
    // 循环压缩，直到达到指定大小或压缩比例达到最小值
    while ([imageData length] > targetSize && compression > minCompression) {
        compression -= 0.1;
        imageData = UIImageJPEGRepresentation(image, compression);
        JXALogMsg(@"[fileData2 length]=%zd",[imageData length]);
    }
    
    // 如果压缩后仍然大于指定大小，返回当前最小压缩比例下的图片数据
    if ([imageData length] > targetSize) {
        return imageData;
    }
    
    return imageData;
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (BOOL)isVideoLandscape:(NSURL *)videoURL {
    AVAsset *asset = [AVAsset assetWithURL:videoURL];
    AVAssetTrack *videoTrack = [[asset tracksWithMediaType:AVMediaTypeVideo] firstObject];
    CGAffineTransform preferredTransform = videoTrack.preferredTransform;
    // 如果视频的宽大于高，则认为是横屏
    return preferredTransform.a != 0 && preferredTransform.d != 0 && fabs(preferredTransform.a) > fabs(preferredTransform.d);
}

//多图
- (void)upLoading {
  [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status){
    if (status !=PHAuthorizationStatusAuthorized)return;
    dispatch_async(dispatch_get_main_queue(), ^{
      CTAssetsPickerController *picker = [[CTAssetsPickerController alloc] init];
      picker.delegate = self;
      // 显示选择的索引
      picker.showsSelectionIndex =YES;
        picker.showsNumberOfAssets = YES;
        picker.alwaysEnableDoneButton = YES;
      // 设置相册的类型：相机胶卷 +自定义相册
      picker.assetCollectionSubtypes =@[
                        @(PHAssetCollectionSubtypeSmartAlbumUserLibrary),
                        @(PHAssetCollectionSubtypeAlbumRegular)];
        
      // 不需要显示空的相册
      picker.showsEmptyAlbums =NO;
      picker.modalPresentationStyle = 0;
      [self presentViewController:picker animated:YES completion:nil];
    });
  }];
}

-(BOOL)assetsPickerController:(CTAssetsPickerController *)picker shouldSelectAsset:(PHAsset *)asset
{
   
  NSInteger max =9;
  if (picker.selectedAssets.count >= max) {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"提示"message:[NSString stringWithFormat:@"最多选择%zd张图片", max] preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"好的"style:UIAlertActionStyleDefault handler:nil]];
    [picker presentViewController:alert animated:YES completion:nil];
    // 这里不能使用self来modal别的控制器，因为此时self.view不在window上
    return NO;
  }
  return YES;
}

- (void)assetsPickerController:(CTAssetsPickerController *)picker didFinishPickingAssets:(NSArray *)assets {
    WEAKSELF;
    [picker dismissViewControllerAnimated:YES completion:nil];
    for (NSInteger i =0; i < assets.count; i++) {
        PHAsset *asset = assets[i];
        if (asset.mediaType == PHAssetMediaTypeVideo) {//视频
            [weakSelf sendVideoWithassit:asset];
        } else {
            // 基本配置
            CGFloat scale = [UIScreen mainScreen].scale;
            PHImageRequestOptions *options = [[PHImageRequestOptions alloc] init];
            options.resizeMode  =PHImageRequestOptionsResizeModeExact;
            options.deliveryMode =PHImageRequestOptionsDeliveryModeHighQualityFormat;
            CGSize size =CGSizeMake(asset.pixelWidth / scale, asset.pixelHeight / scale);
            // 获取图片
            [[PHImageManager defaultManager] requestImageForAsset:asset targetSize:size contentMode:PHImageContentModeDefault options:options resultHandler:^(UIImage *_Nullable result,NSDictionary *_Nullable info) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSData *pngData = UIImagePNGRepresentation(result);
                    if (pngData.length > 1024 * 1024 * 100) {
                
                            [sJXHUD showMessage:@"文件大小不能超过100M" duration:2 inView:self.view];
                            
                        return;
                    }
                    UIImage *image = [result fixOrientation];
                    [weakSelf sendImageMessage:image];
                });
            }];
        }
    }
}


- (void)sendVideoWithassit:(PHAsset *)asset {
    PHVideoRequestOptions *options = [[PHVideoRequestOptions alloc] init];
    options.version = PHImageRequestOptionsVersionCurrent;
    options.deliveryMode = PHVideoRequestOptionsDeliveryModeAutomatic;
    
    PHImageManager *manager = [PHImageManager defaultManager];
    [manager requestAVAssetForVideo:asset options:options resultHandler:^(AVAsset * _Nullable asset, AVAudioMix * _Nullable audioMix, NSDictionary * _Nullable info) {
        // 设置文件名
        int x = arc4random() % 100000;
        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
        NSString *fileName = [NSString stringWithFormat:@"%d%d", (int)time, x];
        NSString *recordPath = [NSTemporaryDirectory() stringByAppendingPathComponent:fileName];
        NSString *mp4FilePath =
        [[recordPath stringByDeletingPathExtension] stringByAppendingPathExtension:@"mp4"];
        NSString *thunbFilePath = [recordPath stringByAppendingString:@"thumb.img"];
        
        AVURLAsset *zcurlAsset = (AVURLAsset *)asset;
        NSURL *videoURL = zcurlAsset.URL;
        
//        // MOV转为MP4
//        if ([JXVideoConverter convertMovToMP4:videoURL
//                                        ToURL:[NSURL fileURLWithPath:mp4FilePath]]) {
            // 获取文件时长
            NSDictionary *opts =
            [NSDictionary dictionaryWithObject:[NSNumber numberWithBool:NO]
                                        forKey:AVURLAssetPreferPreciseDurationAndTimingKey];
            AVURLAsset *urlAsset =
            [AVURLAsset URLAssetWithURL:videoURL options:opts];
            float duration = urlAsset.duration.value / urlAsset.duration.timescale;
            // 判断视频是否过大
            if ([NSData dataWithContentsOfFile:videoURL.path].length > 1024 * 1024 * 100) {
//                    [[NSFileManager defaultManager] removeItemAtPath:mp4FilePath error:nil];
                dispatch_async(dispatch_get_main_queue(), ^{

                    [sJXHUD showMessage:@"文件大小不能超过100M" duration:2 inView:self.view];
                    
                });
                return;
            }
            
            // 获取缩略图
            WEAKSELF;
            [[JXVideoConverter sharedInstance]
             convertVideoFirstFrameWithURL:[NSURL fileURLWithPath:videoURL.path]
             finishBlock:^(id image) {
                JXALogMsg(@"竖屏录制");
                UIImage *image1 = (UIImage *)image;
                CGSize imageSize = image1.size;
                // 获取图片的宽度
                           CGFloat imageWidth = imageSize.width;
                           // 获取图片的高度
                           CGFloat imageHeight = imageSize.height;

                           JXALogMsg(@"图片宽度: %.2f", imageWidth);
                           JXALogMsg(@"图片高度: %.2f", imageHeight);
                UIImageOrientation imageOrientation;
                if (imageWidth < imageHeight) {
                    imageOrientation = UIImageOrientationUp;
                } else {
                    imageOrientation = UIImageOrientationRight;
                }
                if ([UIImagePNGRepresentation([UIImage image:image rotation:imageOrientation])
                     writeToFile:thunbFilePath
                     atomically:YES]) {
                    [weakSelf sendVideoMessageWithLocalPah:videoURL.path
                                                 thumbPath:thunbFilePath
                                                  duration:duration];
                }
            }];
//        }
    }];
    
}

@end
