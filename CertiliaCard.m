#import "CertiliaCard.h"

#import <CryptoTokenKit/CryptoTokenKit.h>
#import <Security/Security.h>
#import <dlfcn.h>
#import <string.h>

static NSString *const IdentificationTokenLabel = @"CertiliaGen2Card (Iden)";
static const char *const MiddlewarePath =
    "/Applications/CertiliaMiddleware.app/Contents/pkcs11/libCertiliaPkcs11.dylib";
static const CK_SESSION_HANDLE NoSession = CK_INVALID_HANDLE;
enum { ECDSAComponentSize = 48 };

static CK_FUNCTION_LIST_PTR Module;
static CK_SESSION_HANDLE SigningSession = CK_INVALID_HANDLE;
static NSUInteger AuthenticationNumber;

NSError *CertiliaError(NSInteger code, NSString *message) {
    return [NSError errorWithDomain:TKErrorDomain code:code
                            userInfo:@{NSLocalizedDescriptionKey: message}];
}

static void ClearPIN(void *buffer, size_t length) {
    volatile unsigned char *bytes = buffer;
    while (length > 0) {
        *bytes++ = 0;
        length--;
    }
}

static void SetFailure(NSError **error, NSInteger code, NSString *message) {
    if (error) {
        *error = CertiliaError(code, message);
    }
}

static void ModuleFailure(NSError **error, NSString *operation, CK_RV status) {
    NSInteger code = TKErrorCodeCommunicationError;
    if (status == CKR_PIN_INCORRECT || status == CKR_PIN_LOCKED ||
        status == CKR_PIN_LEN_RANGE || status == CKR_USER_ALREADY_LOGGED_IN) {
        code = TKErrorCodeAuthenticationFailed;
    } else if (status == CKR_DEVICE_REMOVED || status == CKR_TOKEN_NOT_PRESENT) {
        code = TKErrorCodeTokenNotFound;
    }
    SetFailure(error, code, [NSString stringWithFormat:@"%@ (PKCS#11 0x%lX).",
                             operation, status]);
}

static BOOL IsAuthenticMiddleware(void) {
    NSURL *url = [NSURL fileURLWithPath:@(MiddlewarePath)];
    SecStaticCodeRef code = NULL;
    SecRequirementRef requirement = NULL;
    OSStatus status = SecStaticCodeCreateWithPath((__bridge CFURLRef)url, kSecCSDefaultFlags, &code);
    if (status == errSecSuccess) {
        status = SecRequirementCreateWithString(
            CFSTR("anchor apple generic and certificate leaf[subject.OU] = \"AHQWP895JA\""),
            kSecCSDefaultFlags, &requirement);
    }
    if (status == errSecSuccess) {
        status = SecStaticCodeCheckValidity(code, kSecCSDefaultFlags, requirement);
    }
    if (requirement) {
        CFRelease(requirement);
    }
    if (code) {
        CFRelease(code);
    }
    return status == errSecSuccess;
}

static BOOL LoadModule(NSError **error) {
    if (![[NSFileManager defaultManager] fileExistsAtPath:@(MiddlewarePath)]) {
        SetFailure(error, TKErrorCodeCommunicationError,
                   NSLocalizedString(@"card.middleware-missing", nil));
        return NO;
    }
    if (Module) {
        return YES;
    }
    if (!IsAuthenticMiddleware()) {
        SetFailure(error, TKErrorCodeCommunicationError,
                   NSLocalizedString(@"card.middleware-signature", nil));
        return NO;
    }
    void *handle = dlopen(MiddlewarePath, RTLD_LOCAL | RTLD_NOW);
    if (!handle) {
        SetFailure(error, TKErrorCodeCommunicationError, NSLocalizedString(@"card.middleware-unavailable", nil));
        return NO;
    }

    CK_C_GetFunctionList getFunctions = (CK_C_GetFunctionList)dlsym(handle, "C_GetFunctionList");
    CK_FUNCTION_LIST_PTR functions = NULL;
    CK_RV status = getFunctions ? getFunctions(&functions) : CKR_FUNCTION_NOT_SUPPORTED;
    if (status == CKR_OK && functions) {
        CK_C_INITIALIZE_ARGS args = {.flags = CKF_OS_LOCKING_OK};
        status = functions->C_Initialize(&args);
    }
    if (!functions || (status != CKR_OK && status != CKR_CRYPTOKI_ALREADY_INITIALIZED)) {
        ModuleFailure(error, NSLocalizedString(@"card.middleware-start", nil), status);
        dlclose(handle);
        return NO;
    }
    Module = functions;
    return YES;
}

static BOOL FindIdentificationSlot(CK_SLOT_ID *slot, NSError **error) {
    CK_ULONG count = 0;
    CK_RV status = Module->C_GetSlotList(CK_TRUE, NULL, &count);
    if (status != CKR_OK) {
        ModuleFailure(error, NSLocalizedString(@"card.list", nil), status);
        return NO;
    }

    CK_SLOT_ID slots[32];
    if (count > sizeof(slots) / sizeof(*slots)) {
        SetFailure(error, TKErrorCodeBadParameter, NSLocalizedString(@"card.slot-limit", nil));
        return NO;
    }
    if (count > 0) {
        status = Module->C_GetSlotList(CK_TRUE, slots, &count);
        if (status != CKR_OK) {
            ModuleFailure(error, NSLocalizedString(@"card.list", nil), status);
            return NO;
        }
    }

    NSUInteger matches = 0;
    for (CK_ULONG index = 0; index < count; index++) {
        CK_TOKEN_INFO info;
        if (Module->C_GetTokenInfo(slots[index], &info) == CKR_OK) {
            NSString *padded = [[NSString alloc] initWithBytes:info.label
                                                       length:sizeof(info.label)
                                                     encoding:NSASCIIStringEncoding];
            NSString *label = [padded stringByTrimmingCharactersInSet:
                [NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if ([label isEqualToString:IdentificationTokenLabel]) {
                *slot = slots[index];
                matches++;
            }
        }
    }
    if (matches != 1) {
        SetFailure(error, TKErrorCodeTokenNotFound, NSLocalizedString(@"error.card", nil));
    }
    return matches == 1;
}

static BOOL OpenSession(CK_SLOT_ID slot, CK_SESSION_HANDLE *session, NSError **error) {
    CK_RV status = Module->C_OpenSession(slot, CKF_SERIAL_SESSION, NULL, NULL, session);
    if (status != CKR_OK) {
        ModuleFailure(error, NSLocalizedString(@"card.open-session", nil), status);
    }
    return status == CKR_OK;
}

static BOOL FindOne(CK_SESSION_HANDLE session, CK_ATTRIBUTE *attributes, CK_ULONG length,
                    CK_OBJECT_HANDLE *object, NSError **error) {
    CK_RV status = Module->C_FindObjectsInit(session, attributes, length);
    if (status != CKR_OK) {
        ModuleFailure(error, NSLocalizedString(@"card.search-start", nil), status);
        return NO;
    }

    CK_ULONG count = 0;
    CK_OBJECT_HANDLE candidates[2];
    status = Module->C_FindObjects(session, candidates, 2, &count);
    CK_RV endStatus = Module->C_FindObjectsFinal(session);
    if (status != CKR_OK || endStatus != CKR_OK) {
        ModuleFailure(error, NSLocalizedString(@"card.search", nil), status != CKR_OK ? status : endStatus);
        return NO;
    }
    if (count != 1) {
        SetFailure(error, TKErrorCodeObjectNotFound, NSLocalizedString(@"card.object", nil));
        return NO;
    }
    *object = candidates[0];
    return YES;
}

static NSData *ReadAttribute(CK_SESSION_HANDLE session, CK_OBJECT_HANDLE object,
                             CK_ATTRIBUTE_TYPE type, NSError **error) {
    CK_ATTRIBUTE attribute = {type, NULL, 0};
    CK_RV status = Module->C_GetAttributeValue(session, object, &attribute, 1);
    if (status != CKR_OK) {
        ModuleFailure(error, NSLocalizedString(@"card.read-attribute", nil), status);
        return nil;
    }
    if (attribute.ulValueLen == 0 || attribute.ulValueLen > 65536) {
        SetFailure(error, TKErrorCodeCorruptedData, NSLocalizedString(@"card.attribute-length", nil));
        return nil;
    }

    NSMutableData *data = [NSMutableData dataWithLength:attribute.ulValueLen];
    attribute.pValue = data.mutableBytes;
    status = Module->C_GetAttributeValue(session, object, &attribute, 1);
    if (status != CKR_OK) {
        ModuleFailure(error, NSLocalizedString(@"card.read-data", nil), status);
        return nil;
    }
    data.length = attribute.ulValueLen;
    return data;
}

static BOOL FindCertificate(CK_SESSION_HANDLE session, CK_OBJECT_HANDLE *object, NSError **error) {
    CK_OBJECT_CLASS type = CKO_CERTIFICATE;
    CK_CERTIFICATE_TYPE format = CKC_X_509;
    CK_ATTRIBUTE attributes[] = {{CKA_CLASS, &type, sizeof(type)},
                                 {CKA_CERTIFICATE_TYPE, &format, sizeof(format)}};
    return FindOne(session, attributes, 2, object, error);
}

static void CloseSigningSession(void) {
    if (SigningSession != NoSession) {
        Module->C_Logout(SigningSession);
        Module->C_CloseSession(SigningSession);
        SigningSession = NoSession;
    }
}

static void AppendDERInteger(NSMutableData *target, const unsigned char *bytes) {
    NSUInteger count = ECDSAComponentSize;
    while (count > 1 && *bytes == 0) {
        bytes++;
        count--;
    }
    BOOL needsPadding = (*bytes & 0x80) != 0;
    unsigned char header[] = {0x02, (unsigned char)(count + needsPadding)};
    [target appendBytes:header length:sizeof(header)];
    if (needsPadding) {
        const unsigned char zero = 0;
        [target appendBytes:&zero length:1];
    }
    [target appendBytes:bytes length:count];
}

NSData *CertiliaECDSAToDER(NSData *signature) {
    if (signature.length != 2 * ECDSAComponentSize) {
        return nil;
    }
    const unsigned char *bytes = signature.bytes;
    NSMutableData *integers = [NSMutableData data];
    AppendDERInteger(integers, bytes);
    AppendDERInteger(integers, bytes + ECDSAComponentSize);

    unsigned char header[] = {0x30, (unsigned char)integers.length};
    NSMutableData *result = [NSMutableData dataWithBytes:header length:sizeof(header)];
    [result appendData:integers];
    return result;
}

@interface CertiliaCard ()
@property (nonatomic, readwrite) NSData *certificate;
@property (nonatomic, readwrite) CK_SLOT_ID slot;
@property (nonatomic, readwrite) NSData *keyID;
@end

@implementation CertiliaCard

+ (BOOL)checkMiddlewareWithError:(NSError **)error {
    @synchronized(self) {
        return LoadModule(error);
    }
}

+ (instancetype)readIdentificationCard:(NSError **)error {
    @synchronized(self) {
        CK_SLOT_ID slot = 0;
        CK_SESSION_HANDLE session = NoSession;
        if (!LoadModule(error) || !FindIdentificationSlot(&slot, error) ||
            !OpenSession(slot, &session, error)) {
            return nil;
        }

        CK_OBJECT_HANDLE object;
        NSData *certificate = nil;
        NSData *keyID = nil;
        if (FindCertificate(session, &object, error)) {
            certificate = ReadAttribute(session, object, CKA_VALUE, error);
            if (certificate) {
                keyID = ReadAttribute(session, object, CKA_ID, error);
            }
        }
        Module->C_CloseSession(session);
        if (!certificate || !keyID) {
            return nil;
        }

        CertiliaCard *card = [self new];
        card.certificate = certificate;
        card.keyID = keyID;
        card.slot = slot;
        return card;
    }
}

- (NSNumber *)authenticate:(NSString *)pin error:(NSError **)error {
    if (pin.length == 0 || pin.length > 64) {
        SetFailure(error, TKErrorCodeCanceledByUser, NSLocalizedString(@"card.pin-cancelled", nil));
        return nil;
    }

    @synchronized([CertiliaCard class]) {
        CloseSigningSession();
        CK_SLOT_ID slot = 0;
        CK_SESSION_HANDLE session = NoSession;
        if (!FindIdentificationSlot(&slot, error) || !OpenSession(slot, &session, error)) {
            return nil;
        }

        CK_OBJECT_HANDLE object;
        if (!FindCertificate(session, &object, error)) {
            Module->C_CloseSession(session);
            return nil;
        }
        NSData *certificate = ReadAttribute(session, object, CKA_VALUE, error);
        if (!certificate || ![certificate isEqualToData:self.certificate]) {
            Module->C_CloseSession(session);
            if (certificate) {
                SetFailure(error, TKErrorCodeTokenNotFound, NSLocalizedString(@"card.mismatch", nil));
            }
            return nil;
        }

        char bytes[65];
        BOOL encoded = [pin getCString:bytes maxLength:sizeof(bytes) encoding:NSUTF8StringEncoding];
        if (!encoded) {
            ClearPIN(bytes, sizeof(bytes));
            Module->C_CloseSession(session);
            SetFailure(error, TKErrorCodeBadParameter, NSLocalizedString(@"card.pin-encoding", nil));
            return nil;
        }
        CK_RV status = Module->C_Login(session, CKU_USER, (CK_UTF8CHAR *)bytes, strlen(bytes));
        ClearPIN(bytes, sizeof(bytes));
        if (status != CKR_OK) {
            Module->C_CloseSession(session);
            ModuleFailure(error, NSLocalizedString(@"card.pin-failed", nil), status);
            NSLog(@"CertiliaCTK: card authentication failed with PKCS#11 0x%lX", status);
            return nil;
        }

        SigningSession = session;
        return @(++AuthenticationNumber);
    }
}

- (NSData *)signDigest:(NSData *)digest authentication:(NSNumber *)authentication
                 error:(NSError **)error {
    @synchronized([CertiliaCard class]) {
        if (SigningSession == NoSession || authentication.unsignedIntegerValue != AuthenticationNumber) {
            SetFailure(error, TKErrorCodeAuthenticationNeeded, NSLocalizedString(@"card.pin-required", nil));
            return nil;
        }

        CK_OBJECT_CLASS type = CKO_PRIVATE_KEY;
        CK_KEY_TYPE keyType = CKK_EC;
        CK_ATTRIBUTE attributes[] = {{CKA_CLASS, &type, sizeof(type)},
                                     {CKA_KEY_TYPE, &keyType, sizeof(keyType)},
                                     {CKA_ID, (void *)self.keyID.bytes, self.keyID.length}};
        CK_OBJECT_HANDLE key;
        if (!FindOne(SigningSession, attributes, 3, &key, error)) {
            CloseSigningSession();
            return nil;
        }

        CK_MECHANISM mechanism = {.mechanism = CKM_ECDSA};
        CK_RV status = Module->C_SignInit(SigningSession, &mechanism, key);
        CK_BYTE signature[2 * ECDSAComponentSize];
        CK_ULONG length = sizeof(signature);
        if (status == CKR_OK) {
            status = Module->C_Sign(SigningSession, (CK_BYTE_PTR)digest.bytes, digest.length,
                                    signature, &length);
        }
        CloseSigningSession();
        if (status != CKR_OK) {
            ModuleFailure(error, NSLocalizedString(@"card.signature-failed", nil), status);
            return nil;
        }
        if (length != sizeof(signature)) {
            SetFailure(error, TKErrorCodeCorruptedData, NSLocalizedString(@"card.signature-format", nil));
            return nil;
        }
        return [NSData dataWithBytes:signature length:length];
    }
}

- (void)closeAuthentication:(NSNumber *)authentication {
    @synchronized([CertiliaCard class]) {
        if (authentication.unsignedIntegerValue == AuthenticationNumber) {
            CloseSigningSession();
        }
    }
}
@end
