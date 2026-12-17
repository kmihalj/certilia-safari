#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <p11-kit/pkcs11.h>

NS_ASSUME_NONNULL_BEGIN

NSError *CertiliaError(NSInteger code, NSString *message);
NSData * _Nullable CertiliaECDSAToDER(NSData *signature);

@interface CertiliaCard : NSObject
@property (nonatomic, readonly) NSData *certificate;
@property (nonatomic, readonly) CK_SLOT_ID slot;
@property (nonatomic, readonly) NSData *keyID;

+ (BOOL)checkMiddlewareWithError:(NSError **)error;
+ (nullable instancetype)readIdentificationCard:(NSError **)error;
- (nullable NSNumber *)authenticate:(NSString *)pin error:(NSError **)error;
- (nullable NSData *)signDigest:(NSData *)digest
                 authentication:(NSNumber *)authentication
                          error:(NSError **)error;
- (void)closeAuthentication:(NSNumber *)authentication;
@end

NS_ASSUME_NONNULL_END
