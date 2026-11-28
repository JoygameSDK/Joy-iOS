#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface Floating18PlusConfig : NSObject <NSCopying>

// ─── Layout / Position ────────────────────────────────────────────────────────
@property (nonatomic, assign) CGFloat initialXRatio;          // 0..1
@property (nonatomic, assign) CGFloat initialYRatio;          // 0..1
@property (nonatomic, assign) BOOL    snapToEdgeEnabled;
@property (nonatomic, assign) CGFloat compactTargetSize;
@property (nonatomic, assign) CGFloat compactMinScreenRatio;
@property (nonatomic, assign) CGFloat compactMaxScreenRatio;
@property (nonatomic, assign) CGFloat expandedTargetWidth;
@property (nonatomic, assign) CGFloat expandedMinScreenRatio;
@property (nonatomic, assign) CGFloat expandedMaxScreenRatio;
@property (nonatomic, copy, nullable) NSString *remoteMetadataURLString;

// ─── Size reference ───────────────────────────────────────────────────────────
/// Giới hạn trên của reference width dùng để tính kích thước compact/expanded.
/// Mặc định 430pt (iPhone Pro Max) — floating không scale to hơn trên iPad/Mac.
@property (nonatomic, assign) CGFloat maxReferenceWidth;

// ─── Idle fade ────────────────────────────────────────────────────────────────
/// Giây chờ trước khi compact/expanded tự mờ. Mặc định 3.0.
@property (nonatomic, assign) NSTimeInterval idleFadeDelay;
/// Bật/tắt tự mờ cho compact view. Mặc định YES.
@property (nonatomic, assign) BOOL idleFadeEnabledForCompact;
/// Bật/tắt tự mờ cho expanded view. Mặc định YES.
@property (nonatomic, assign) BOOL idleFadeEnabledForExpanded;

// ─── Badge dot ────────────────────────────────────────────────────────────────
/// Hiển thị chấm đỏ góc trên-trái của expanded view. Mặc định NO.
@property (nonatomic, assign) BOOL badgeDotVisible;

+ (instancetype)defaultConfig;
@end

NS_ASSUME_NONNULL_END
