//
//  JXImageViewController.m
//

#import "JXImageViewController.h"

#import "JXHUD.h"
#import "JXMessageFileDownloader.h"
#import "JXSDPieLoopProgressView.h"
#import "UIImage+Extensions.h"
#import "JXMessage+Extends.h"
#import "JXSDKHelper.h"

@interface JXImageViewController ()<UIScrollViewDelegate, JXMessageFileDownloaderDelegate>

@property(nonatomic, strong) JXMessage *message;
@property(nonatomic, strong) UIImageView *contentView;
@property(nonatomic, strong) UIScrollView *scrollView;
@property(nonatomic, strong) JXSDPieLoopProgressView *progressView;

@end

@implementation JXImageViewController

- (instancetype)initWithMessage:(JXMessage *)message {
    if (self = [super init]) {
        _message = message;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hideNavBar = YES;
    self.view.backgroundColor = [UIColor blackColor];

    [JXMessageFileDownloader addDownloadStatusObserver:self];
    NSData *imgData = [NSData dataWithContentsOfFile:self.message.localURL];
    if ([imgData length] < self.message.fileSize || (self.message.fileSize == 0 && [imgData length] <= 0)) {
        _progressView = [[JXSDPieLoopProgressView alloc] initWithFrame:self.view.frame];
        _progressView.jx_width = 100;
        _progressView.jx_height = 100;
        _progressView.center = self.view.center;
        if (![JXMessageFileDownloader isDownloadingMessage:self.message.messageId]) {
            [JXMessageFileDownloader downloadFileForMessage:self.message];
        }
    }

    CGRect selfFrame = self.view.frame;
    UIScrollView *scrollView = [[UIScrollView alloc] initWithFrame:selfFrame];
    scrollView.delegate = self;
    scrollView.minimumZoomScale = 1;
    scrollView.maximumZoomScale = 2.0;
    scrollView.scrollEnabled = YES;
    scrollView.userInteractionEnabled = YES;
    UITapGestureRecognizer *tapGestureRecognizer =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapView:)];
    [scrollView addGestureRecognizer:tapGestureRecognizer];
    
    //长按下载
    UILongPressGestureRecognizer *longPressGestureRecognizer = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(imglongTapClick:)];
    [scrollView addGestureRecognizer:longPressGestureRecognizer];
    UIImageView *imageView = [[UIImageView alloc] initWithFrame:selfFrame];
    imageView.contentMode = UIViewContentModeScaleAspectFit;
    imageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.contentView = imageView;
    [self setImageView];

    [scrollView addSubview:self.contentView];
    [scrollView addSubview:_progressView];
    [self.view addSubview:scrollView];
}

- (void)setImageView {
    NSData *imgData = [NSData dataWithContentsOfFile:self.message.localURL];
    if (!imgData) {
        imgData = [NSData dataWithContentsOfFile:self.message.thumbUrlToDisplay];
    }
    self.contentView.image = [UIImage animatedImageWithAnimatedGIFData:imgData];
}

- (void)resetImageFrame {
    UIImage *image = self.contentView.image;
    CGFloat scale = image.size.height / image.size.width;
    if (!image) {
        scale = 0;
    }

    CGFloat width = self.contentView.frame.size.width;
    CGFloat height = width * scale;
    NSInteger top = 0;
    if (scale < 1 || height < self.view.frame.size.height) {
        top = fabs(self.view.frame.size.height - height) * 0.5;
    }
    if (height) {
        self.contentView.frame = CGRectMake(0, top, width, height);
    }
}

- (void)viewDidPop {
    [super viewDidPop];
    [JXMessageFileDownloader removeDownloadStatusObserver:self];
}

- (void)tapView:(UITapGestureRecognizer *)tapGestureRecognizer {
    [self.navigationController popViewControllerAnimated:YES];
}


-(void)imglongTapClick:(UILongPressGestureRecognizer*)gesture {
    
    if(gesture.state==UIGestureRecognizerStateBegan)
        
    {
        
        UIAlertController *alertControl = [UIAlertController alertControllerWithTitle:@"保存图片" message:nil preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
            JXALogMsg(@"取消保存图片");
        }];
        
        UIAlertAction *confirm = [UIAlertAction actionWithTitle:@"确认" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            
            JXALogMsg(@"确认保存图片");
            
            // 保存图片到相册
            UIImageWriteToSavedPhotosAlbum(self.contentView.image,self,@selector(imageSavedToPhotosAlbum:didFinishSavingWithError:contextInfo:),nil);
            
        }];
        
        [alertControl addAction:cancel];
        [alertControl addAction:confirm];
        
        [self presentViewController:alertControl animated:YES completion:nil];
        
    }
    
}





- (void)imageSavedToPhotosAlbum:(UIImage*)image didFinishSavingWithError:  (NSError*)error contextInfo:(id)contextInfo {
    
    NSString *message;
    
    if(!error) {
        
        message =@"成功保存到相册";
        
        UIAlertController *alertControl = [UIAlertController alertControllerWithTitle:@"提示" message:message preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *action = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        
        [alertControl addAction:action];
        
        [self presentViewController:alertControl animated:YES completion:nil];
        
    }else
        
    {
        
        message = [error description];
        
        
        UIAlertController *alertControl = [UIAlertController alertControllerWithTitle:@"提示" message:message preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *action = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        
        [alertControl addAction:action];
        
        [self presentViewController:alertControl animated:YES completion:nil];
        
    }
    
}


#pragma mark - JXMessageFileDownloadHelperDelegate

- (void)didMessage:(NSString *)messageID updateProgress:(float)progress {
    if (messageID != self.message.messageId) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        _progressView.progress = progress;
    });
}

//下载成功
- (void)messageFileDownloadSuccesed:(NSString *)messageID {
    if (messageID != self.message.messageId) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [_progressView dismiss];
        [self setImageView];
        [self resetImageFrame];
    });
}

- (void)messageFileDownloadFailed:(NSString *)messageID {
    if (messageID != self.message.messageId) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        sJXHUDMes(@"fail to download", 1.5);
    });
}

#pragma mark - UIScrollViewDelegate

- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView {
    return self.contentView;
}

- (void)scrollViewDidZoom:(UIScrollView *)scrollView {
    [self resetImageFrame];
}

@end
