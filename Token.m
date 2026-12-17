#import <CryptoTokenKit/CryptoTokenKit.h>
#import <Security/Security.h>
#import "CertiliaCard.h"

static NSString *const SignatureKeyID = @"certilia-gen2-identification-key";
static NSString *const PINConstraint = @"certilia-identification-pin";

static BOOL SetTokenError(NSError **error, NSInteger code, NSString *message) {
    if (error) {
        *error = CertiliaError(code, message);
    }
    return NO;
}

static BOOL IsRawECDSA(TKTokenKeyAlgorithm *algorithm) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return [algorithm isAlgorithm:kSecKeyAlgorithmECDSASignatureRFC4754] ||
           [algorithm isAlgorithm:kSecKeyAlgorithmECDSASignatureDigestRFC4754] ||
           [algorithm isAlgorithm:kSecKeyAlgorithmECDSASignatureDigestRFC4754SHA384];
#pragma clang diagnostic pop
}

static BOOL IsDERECDSA(TKTokenKeyAlgorithm *algorithm) {
    return [algorithm isAlgorithm:kSecKeyAlgorithmECDSASignatureDigestX962] ||
           [algorithm isAlgorithm:kSecKeyAlgorithmECDSASignatureDigestX962SHA384];
}

@interface CertiliaTokenSession : TKTokenSession <TKTokenSessionDelegate>
@property (nonatomic, strong) CertiliaCard *card;
@property (nonatomic, strong, nullable) NSNumber *authentication;
- (instancetype)initWithToken:(TKToken *)token card:(CertiliaCard *)card;
- (BOOL)authenticatePIN:(NSString *)pin error:(NSError **)error;
@end

@interface CertiliaPINOperation : TKTokenPasswordAuthOperation
@property (nonatomic, weak) CertiliaTokenSession *session;
@end

@implementation CertiliaPINOperation
- (BOOL)finishWithError:(NSError **)error {
    CertiliaTokenSession *session = self.session;
    NSString *pin = self.password;
    self.password = nil;
    if (!session || pin.length == 0) {
        return SetTokenError(error, TKErrorCodeCanceledByUser, NSLocalizedString(@"card.pin-cancelled", nil));
    }
    return [session authenticatePIN:pin error:error];
}
@end

@implementation CertiliaTokenSession
- (instancetype)initWithToken:(TKToken *)token card:(CertiliaCard *)card {
    self = [super initWithToken:token];
    if (self) {
        _card = card;
        self.delegate = self;
    }
    return self;
}

- (BOOL)authenticatePIN:(NSString *)pin error:(NSError **)error {
    NSNumber *authentication = [self.card authenticate:pin error:error];
    self.authentication = authentication;
    if (!authentication) {
        return NO;
    }

    NSLog(@"CertiliaCTK: identification PIN accepted");
    __weak CertiliaTokenSession *weakSession = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC),
                   dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        CertiliaTokenSession *session = weakSession;
        [session.card closeAuthentication:authentication];
    });
    return YES;
}

- (TKTokenAuthOperation *)tokenSession:(TKTokenSession *)session
                beginAuthForOperation:(TKTokenOperation)operation
                           constraint:(TKTokenOperationConstraint)constraint
                                error:(NSError **)error {
    if (operation != TKTokenOperationSignData || ![PINConstraint isEqual:constraint]) {
        SetTokenError(error, TKErrorCodeNotImplemented, NSLocalizedString(@"card.operation", nil));
        return nil;
    }

    NSLog(@"CertiliaCTK: requesting identification PIN");
    CertiliaPINOperation *auth = [CertiliaPINOperation new];
    auth.session = self;
    return auth;
}

- (BOOL)tokenSession:(TKTokenSession *)session supportsOperation:(TKTokenOperation)operation
            usingKey:(TKTokenObjectID)keyObjectID algorithm:(TKTokenKeyAlgorithm *)algorithm {
    return operation == TKTokenOperationSignData && [SignatureKeyID isEqual:keyObjectID] &&
           (IsRawECDSA(algorithm) || IsDERECDSA(algorithm));
}

- (NSData *)tokenSession:(TKTokenSession *)session signData:(NSData *)digest
                usingKey:(TKTokenObjectID)keyObjectID algorithm:(TKTokenKeyAlgorithm *)algorithm
                   error:(NSError **)error {
    if (![self tokenSession:session supportsOperation:TKTokenOperationSignData
                   usingKey:keyObjectID algorithm:algorithm] || digest.length != 48) {
        SetTokenError(error, TKErrorCodeNotImplemented, NSLocalizedString(@"card.signature-algorithm", nil));
        return nil;
    }
    NSNumber *authentication = self.authentication;
    if (!authentication) {
        SetTokenError(error, TKErrorCodeAuthenticationNeeded, NSLocalizedString(@"card.pin-required", nil));
        return nil;
    }

    self.authentication = nil;
    NSData *raw = [self.card signDigest:digest authentication:authentication error:error];
    if (!raw) {
        return nil;
    }
    NSLog(@"CertiliaCTK: card signed the ECDSA request");
    return IsRawECDSA(algorithm) ? raw : CertiliaECDSAToDER(raw);
}

- (void)dealloc {
    if (_authentication) {
        [_card closeAuthentication:_authentication];
    }
}
@end

@interface CertiliaToken : TKToken <TKTokenDelegate>
@property (nonatomic, strong) CertiliaCard *card;
@end

@implementation CertiliaToken
- (TKTokenSession *)token:(TKToken *)token createSessionWithError:(NSError **)error {
    NSLog(@"CertiliaCTK: creating signing session");
    return [[CertiliaTokenSession alloc] initWithToken:token card:self.card];
}
@end

@interface CertiliaTokenDriver : TKTokenDriver <TKTokenDriverDelegate>
@end

@implementation CertiliaTokenDriver
- (TKToken *)tokenDriver:(TKTokenDriver *)driver tokenForConfiguration:(TKTokenConfiguration *)configuration error:(NSError **)error {
    NSLog(@"CertiliaCTK: opening configured identification token");
    TKTokenKeychainCertificate *certificate = [configuration certificateForObjectID:@"certilia-gen2-identification-certificate" error:error];
    if (!certificate) {
        return nil;
    }
    CertiliaCard *card = [CertiliaCard readIdentificationCard:error];
    if (!card || ![card.certificate isEqualToData:certificate.data]) {
        SetTokenError(error, TKErrorCodeTokenNotFound, NSLocalizedString(@"card.mismatch", nil));
        return nil;
    }
    CertiliaToken *token = [[CertiliaToken alloc] initWithTokenDriver:driver instanceID:configuration.instanceID];
    token.card = card;
    token.delegate = token;
    return token;
}
@end
