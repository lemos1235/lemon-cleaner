//
//  McCoreFunctionCommon.h
//  McCoreFunction
//
//  Created by developer on 12-1-12.
//  Copyright (c) 2012 Magican Software Ltd. All rights reserved.
//

#ifndef McCoreFunction_McCoreFunctionCommon_h
#define McCoreFunction_McCoreFunctionCommon_h

typedef void(^block_v_i)(int);
typedef void(^block_v_b)(BOOL);
typedef void(^block_v_d)(NSDictionary*);
typedef void(^block_v_a)(NSArray*);
typedef void(^block_v_ma)(NSMutableArray*);

#define kCleanRootFlags 99
typedef enum
{
    McCleanMoveTrash = 0,
    McCleanRemove,
    McCleanCutBinary,
    McCleanTruncate = kCleanRootFlags,
    McCleanMoveTrashRoot,
    McCleanRemoveRoot,
    McCleanCutBinaryRoot,
    McCleanTruncateRoot,
}McCleanRemoveType;

@protocol McCleanDelegate <NSObject>

- (BOOL)cleanProgressRate:(float)value;
- (void)cleanEnd;

@end

#endif
