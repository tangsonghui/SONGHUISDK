//
//  JXMcsChatViewController.h
//

#import "JXChatViewController.h"

@interface JXMcsChatViewController : JXChatViewController

- (instancetype)initWithWorkgroup:(JXWorkgroup *)workgroup agentJID:(NSString *)agentJID workgroups:(NSArray *)workgroups;

- (instancetype)initWithIMInfo:(NSDictionary *)IMInfo workgroups:(NSArray *)workgroups;

- (instancetype)initWithWorkgroup:(JXWorkgroup *)workgroup pageTitle:(NSString *)pageTitle andPageUrl:(NSString *)pageUrl;

@end
