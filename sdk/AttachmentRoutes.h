//
//  AttachmentRoutes.h
//  mage-ios-sdk
//
//  Created by Daniel Barela on 3/17/21.
//  Copyright © 2021 National Geospatial-Intelligence Agency. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "RouteMethod.h"

@class AttachmentCD;
@class ObservationCD;
NS_ASSUME_NONNULL_BEGIN

@interface AttachmentRoutes : NSObject

+ (instancetype) singleton;

- (RouteMethod *) push: (AttachmentCD *) attachment;
- (RouteMethod *) deleteRoute: (AttachmentCD *) attachment;

@end

NS_ASSUME_NONNULL_END
