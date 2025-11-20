//
//  JXChatViewController+MessageSend.m
//

#import "JXChatViewController+MessageSend.h"

#import "JXSDKHelper.h"
#import "NSString+Extends.h"
#import "JXUserInfo.h"
#import "NSString+Extends.h"

@implementation JXChatViewController (MessageSend)

- (JXMessage *)sendMessageWithContentType:(JXMessageType)type
                              textContent:(NSString *)text
                                 filePath:(NSString *)filePath
                                    image:(UIImage *)image
                               videoThumb:(NSString *)videoThumb
                            audioDuration:(NSInteger)millisecond
                                 latitude:(double)latitude
                                longitude:(double)longitude {
    if (JXMessageTypeText == type) {
        if ([text length] <= 0) {
            NSAssert(text, @"message text can not be empty!");
            return nil;
        }
    } else if (JXMessageTypeLocation == type) {
    } else if (JXMessageTypeForeseeComposing == type) {
    } else if (JXMessageTypeForeseeRecording == type) {
    } else if (JXMessageTypeImage == type) {
        if (!image) {
            NSAssert(image, @"image can not be nil");
            return nil;
        }
    } else if (!filePath) {
        NSAssert(filePath, @"filePath can not be nil");
        return nil;
    }
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    switch (type) {
        case JXMessageTypeText: {
            //            [message setTextContent:[NSString convertToCustomEmoticons:text]];
            [message setTextContent:text];
            if (self.isLeaveMessage) {
                message.isLeaveMessage = YES;
            }
            
            if (self.isCloseLeaveMessage) {
                message.isCloseLeaveMessage = YES;
            }
        } break;
        case JXMessageTypeImage: {
            //张超0513
            [message setImageContent:UIImageJPEGRepresentation(image, 0.7) compressionRate:0.5];
            CGSize size = image.size;
            message.width = size.width;
            message.height = size.height;
        } break;
        case JXMessageTypeAudio: {
            [message setAudioContent:filePath duration:millisecond];
        } break;
        case JXMessageTypeVideo: {
            [message setVideoContent:filePath thumbPath:videoThumb duration:millisecond];
            CGSize size = image.size;
            message.width = size.width;
            message.height = size.height;
        } break;
        case JXMessageTypeFile: {
            [message setFileContent:UIImagePNGRepresentation(image)];
        } break;
        case JXMessageTypeVcard: {
            // TODO:发送名片
            JXDebugAssert(NO);
        } break;
        case JXMessageTypeLocation: {
//            [message setLocContent:text latitude:latitude longitude:longitude];
            [message setLocContent:text latitude:latitude longitude:longitude image:image];
        } break;
        case JXMessageTypeForeseeComposing: {
            [message setForeseeContent:[NSString convertToCustomEmoticons:text]
                               andType:JXMessageTypeForeseeComposing];
        } break;
        case JXMessageTypeForeseeRecording: {
            [message setForeseeContent:nil andType:JXMessageTypeForeseeRecording];
        } break;
        default:
            break;
    }
    if ([text containsString:@"<p>"]) {
        message.extData[@"richHtml"] = @"true";
    }
   
    if ([JXMCSUserManager sharedInstance].isEndSession && message.type != JXMessageTypeForeseeComposing) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return nil;
    }
    [sClient.chatManager sendMessage:message];
    
    return message;
}

- (void)insertTipsMessage:(NSString *)tips {
    JXMessage *message = [[JXMessage alloc] initWithReceiver:self.conversation.chatter
                                                     andType:self.conversation.type
                                                     channel:self.conversation.channelNo];
    [message setTipsContent:tips];
    [sClient.chatManager addMessage:message];
}

- (void)sendTextMessage:(NSString *)text {
    if ([NSString isBlankString:text]) return;
    

    [self sendMessageWithContentType:JXMessageTypeText
                           textContent:text
                              filePath:nil
                                 image:nil
                            videoThumb:nil
                         audioDuration:0
                              latitude:0
                             longitude:0];
    JXALogMsg(@"self.conversation.chatter=%@",self.conversation.chatter);
}

- (void)sendRobotActionWithDic:(NSDictionary *)dic {
    if (!dic) {
        return;
    }
    
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
//    [message setTextContent:dic[@"text"]];
    [message setRobotActtionWithDic:dic];
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendGuessActionWithDic:(NSDictionary *)dic {
    if (!dic) {
        return;
    }
    
    JXMessage *newMessage = [[JXMessage alloc] initWithConversation:self.conversation];
//    [message setTextContent:dic[@"text"]];
    [newMessage setGuessActtionWithDic:dic];
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:newMessage];
}

- (void)sendLocationMessage:(NSString *)address
                   latitude:(double)latitude
                  longitude:(double)longitude
                      image:(UIImage *)image{
    if (!address.length) {
        return;
    }
    [self sendMessageWithContentType:JXMessageTypeLocation
                           textContent:address
                              filePath:nil
                                 image:image
                            videoThumb:nil
                         audioDuration:0
                              latitude:latitude
                             longitude:longitude];
}

- (void)sendImageMessage:(UIImage *)image {
    if (!image) {
        return;
    }
    [self sendMessageWithContentType:JXMessageTypeImage
                           textContent:nil
                              filePath:nil
                                 image:image
                            videoThumb:nil
                         audioDuration:0
                              latitude:0
                             longitude:0];
}

- (void)sendImageMessageWithUrl:(NSString *)imageUrl {
    if (!imageUrl.length) {
        return;
    }
    
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setImageUrl:imageUrl];
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendVoiceMessageWithLocalPath:(NSString *)localPath duration:(NSInteger)duration {
    if (!localPath.length || !duration) {
        return;
    }
    [self sendMessageWithContentType:JXMessageTypeAudio
                           textContent:nil
                              filePath:localPath
                                 image:nil
                            videoThumb:nil
                         audioDuration:duration
                              latitude:0
                             longitude:0];
}

- (void)sendRichMessageWithImage:(UIImage *)image
                           title:(NSString *)title
                         content:(NSString *)content
                             url:(NSString *)url {
    if (!image || !title.length) {
        return;
    }
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setRichTextContent:content
                          title:title
                        linkURL:url
                          image:UIImagePNGRepresentation(image)];
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendRichmessageWithImageUrl:(NSString *)imageUrl
                              title:(NSString *)title
                            content:(NSString *)content
                                url:(NSString *)url {
    if (!imageUrl.length || !title.length) {
        return;
    }
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setRichTextContent:content
                          title:title
                        linkURL:url
                       imageURL:imageUrl];
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendRichmessageWithImageUrl:(NSString *)imageUrl
                              title:(NSString *)title
                            content:(NSString *)content
                                url:(NSString *)url
                          productId:(NSString *)productId {
    if (!imageUrl.length || !title.length) {
        return;
    }
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setRichTextContent:content
                          title:title
                        linkURL:url
                       imageURL:imageUrl];
    message.productId = productId;
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendOrdermessageWithOrder:(NSDictionary *)order {
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setOrderContentWithOrder:order];
  
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendPreSalesMallOrdermessageWithOrder:(NSDictionary *)order {
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setPreSalesMallOrderContentWithOrder:order];

  
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendRichMessageWithImageUrl:(NSString *)imageUrl
                              title:(NSString *)title
                            content:(NSString *)content
                            subText:(NSString *)subText
                            linkUrl:(NSString *)linkUrl {
    if (!imageUrl.length || !title.length) {
        return;
    }
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setRichTextContent:content
                          title:title
                        linkURL:linkUrl
                       imageURL:imageUrl];
    [message.extData setObject:subText forKey:@"jx_ordertime"];
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];

}

- (void)sendVideoMessageWithLocalPah:(NSString *)localPath
                           thumbPath:(NSString *)videoThumb
                            duration:(NSInteger)duration {
    if (!localPath.length || !videoThumb.length) {
        return;
    }
    [self sendMessageWithContentType:JXMessageTypeVideo
                           textContent:nil
                              filePath:localPath
                                 image:nil
                            videoThumb:videoThumb
                         audioDuration:duration
                              latitude:0
                             longitude:0];
}

- (void)sendVideoMessageWithLocalPah:(NSString *)localPath
                           thumbPath:(NSString *)videoThumb
                               image:(UIImage *)image
                            duration:(NSInteger)duration {
    if (!localPath.length || !videoThumb.length) {
        return;
    }
    [self sendMessageWithContentType:JXMessageTypeVideo
                           textContent:nil
                              filePath:localPath
                                 image:image
                            videoThumb:videoThumb
                         audioDuration:duration
                              latitude:0
                             longitude:0];
}

- (void)sendPicTextMessageWithText:(NSString *)title
                           content:(NSString *)content
                            picUrl:(NSString *)picUrl
                           linkUrl:(NSString *)linkUrl
                              date:(NSString *)date {
    JXMessage *message = [[JXMessage alloc] initWithConversation:self.conversation];
    [message setPicTextContent:content title:title picUrl:picUrl linkUrl:linkUrl date:date];
    if ([JXMCSUserManager sharedInstance].isEndSession) {
        [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
        return ;
    }
    [sClient.chatManager sendMessage:message];
}

- (void)sendForeseeMessage:(NSString *)title {
    [self sendMessageWithContentType:JXMessageTypeForeseeComposing
                           textContent:title
                              filePath:nil
                                 image:nil
                            videoThumb:nil
                         audioDuration:0
                              latitude:0
                             longitude:0];
}




- (void)resendMessage:(JXMessage *)message {
    if (!message) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong JXMessage *msg = message;
        msg.isResendMessage = YES;
        [self.conversation deleteMessage:msg];
        dispatch_async(dispatch_get_main_queue(), ^{
            msg.timestamp = [[NSDate date] timeIntervalSince1970];
            if ([JXMCSUserManager sharedInstance].isEndSession) {
                [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
                return ;
            }
            [sClient.chatManager sendMessage:msg];
        });
    });
}

- (void)sendRevokeMessage:(JXMessage *)message {
    JXMessage *revokeMessage = [[JXMessage alloc] initWithConversation:self.conversation];
    if ([revokeMessage setRevokeWithType:JXMessageTypeRevoke receiptId:message.messageId]) {
        if ([JXMCSUserManager sharedInstance].isEndSession) {
            [sJXHUD showMessage:@"请重新进入会话" duration:2 inView:self.view];
            return ;
        }
        [sClient.chatManager sendMessage:revokeMessage];
    }
}

- (void)sendCloseLeaveMessage:(JXMessage *)message {
//    JXMessage *closeMessage = [[JXMessage alloc] initWithConversation:self.conversation];
//    if (self.isCloseLeaveMessage) {
//        closeMessage.isCloseLeaveMessage = YES;
//        [closeMessage setCustomMessageType:JXMessageTypeText];
//    }
//        [sClient.chatManager sendMessage:closeMessage];
   
    [self sendMessageWithContentType:JXMessageTypeText
                           textContent:@" "
                              filePath:nil
                                 image:nil
                            videoThumb:nil
                         audioDuration:0
                              latitude:0
                             longitude:0];
}

- (void)sendRobotAnswerSatifyMessage:(JXMessage *)message {
    if (message.messageId) {
        [[NSUserDefaults standardUserDefaults] setObject:@1
                                                  forKey:[NSString stringWithFormat:@"isTouchedSatidyOrunSatidy_%@",message.messageId]
         ];
        [[NSUserDefaults standardUserDefaults] setObject:@1
                                                  forKey:[NSString stringWithFormat:@"isTouchedSatidy_%@",message.messageId]
         ];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    JXMessage *robotAnswerSatifyMessage = [[JXMessage alloc] initWithConversation:self.conversation];
    if ([robotAnswerSatifyMessage setRobotAnswerSatifyMessageTextContent:message.answerMessageId isSatify:YES]) {
        [sClient.chatManager sendRobotAnswerSatifyMessage:robotAnswerSatifyMessage isSatify:YES];
    }
}

- (void)sendRobotAnswerUnSatifyMessage:(JXMessage *)message {
    if (message.messageId) {
        [[NSUserDefaults standardUserDefaults] setObject:@1
                                                  forKey:[NSString stringWithFormat:@"isTouchedSatidyOrunSatidy_%@",message.messageId]
         ];
        [[NSUserDefaults standardUserDefaults] setObject:@1
                                                  forKey:[NSString stringWithFormat:@"isTouchedunSatidy_%@",message.messageId]
         ];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    JXMessage *robotAnswerSatifyMessage = [[JXMessage alloc] initWithConversation:self.conversation];
    if ([robotAnswerSatifyMessage setRobotAnswerSatifyMessageTextContent:message.answerMessageId isSatify:NO]) {
        [sClient.chatManager sendRobotAnswerSatifyMessage:robotAnswerSatifyMessage isSatify:YES];
    }
}
@end
