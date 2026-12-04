% Copyright PDC

class x509api_native
    open core

constants
    %+-------------------------------------------------------------------------
    %  Certificate Store open/property flags
    %--------------------------------------------------------------------------
    cert_store_no_crypt_release_flag : unsigned = 0x00000001.
    cert_store_set_localized_name_flag : unsigned = 0x00000002.
    cert_store_defer_close_until_last_free_flag : unsigned = 0x00000004.
    cert_store_delete_flag : unsigned = 0x00000010.
    cert_store_unsafe_physical_flag : unsigned = 0x00000020.
    cert_store_share_store_flag : unsigned = 0x00000040.
    cert_store_share_context_flag : unsigned = 0x00000080.
    cert_store_manifold_flag : unsigned = 0x00000100.
    cert_store_enum_archived_flag : unsigned = 0x00000200.
    cert_store_update_keyid_flag : unsigned = 0x00000400.
    cert_store_backup_restore_flag : unsigned = 0x00000800.
    cert_store_readonly_flag : unsigned = 0x00008000.
    cert_store_open_existing_flag : unsigned = 0x00004000.
    cert_store_create_new_flag : unsigned = 0x00002000.
    cert_store_maximum_allowed_flag : unsigned = 0x00001000.

constants
    % Location of the system store:
    cert_system_store_location_mask : unsigned = 0x00FF0000.
    cert_system_store_location_shift : unsigned = 16.
    %  Registry: HKEY_CURRENT_USER or HKEY_LOCAL_MACHINE
    cert_system_store_current_user_id : unsigned = 1.
    cert_system_store_local_machine_id : unsigned = 2.
    %  Registry: HKEY_LOCAL_MACHINE\Software\Microsoft\Cryptography\Services
    cert_system_store_current_service_id : unsigned = 4.
    cert_system_store_services_id : unsigned = 5.
    %  Registry: HKEY_USERS
    cert_system_store_users_id : unsigned = 6.
    %  Registry: HKEY_CURRENT_USER\Software\Policies\Microsoft\SystemCertificates
    cert_system_store_current_user_group_policy_id : unsigned = 7.
    %  Registry: HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\SystemCertificates
    cert_system_store_local_machine_group_policy_id : unsigned = 8.
    %  Registry: HKEY_LOCAL_MACHINE\Software\Microsoft\EnterpriseCertificates
    cert_system_store_local_machine_enterprise_id : unsigned = 9.
    cert_system_store_current_user : unsigned = 0x10000.
    % bit::setHigh16Of32(0, cert_system_store_current_user_id).
    cert_system_store_local_machine : unsigned = 0x20000.
    %    (cert_system_store_local_machine_id << cert_system_store_location_shift)
    cert_system_store_current_service : unsigned = 0x40000.
    %    (cert_system_store_current_service_id << cert_system_store_location_shift)
    cert_system_store_services : unsigned = 0x50000.
    %    (cert_system_store_services_id << cert_system_store_location_shift)
    cert_system_store_users : unsigned = 0x60000.
    %    (cert_system_store_users_id << cert_system_store_location_shift)
    cert_system_store_current_user_group_policy : unsigned = 0x70000.
    %    (cert_system_store_current_user_group_policy_id << cert_system_store_location_shift)
    cert_system_store_local_machine_group_policy : unsigned = 0x80000.
    %    (cert_system_store_local_machine_group_policy_id << cert_system_store_location_shift)
    cert_system_store_local_machine_enterprise : unsigned = 0x90000.
    %    (cert_system_store_local_machine_enterprise_id << cert_system_store_location_shift)

constants
    crypt_asn_encoding : unsigned = 0x00000001.
    crypt_ndr_encoding : unsigned = 0x00000002.
    x509_asn_encoding : unsigned = 0x00000001.
    x509_ndr_encoding : unsigned = 0x00000002.
    pkcs_7_asn_encoding : unsigned = 0x00010000.
    pkcs_7_ndr_encoding : unsigned = 0x00020000.

constants
    %+-------------------------------------------------------------------------
    %  Certificate Information Flags
    %--------------------------------------------------------------------------
    cert_info_version_flag : unsigned = 1.
    cert_info_serial_number_flag : unsigned = 2.
    cert_info_signature_algorithm_flag : unsigned = 3.
    cert_info_issuer_flag : unsigned = 4.
    cert_info_not_before_flag : unsigned = 5.
    cert_info_not_after_flag : unsigned = 6.
    cert_info_subject_flag : unsigned = 7.
    cert_info_subject_public_key_info_flag : unsigned = 8.
    cert_info_issuer_unique_id_flag : unsigned = 9.
    cert_info_subject_unique_id_flag : unsigned = 10.
    cert_info_extension_flag : unsigned = 11.

constants
    %+-------------------------------------------------------------------------
    % Certificate comparison functions
    %--------------------------------------------------------------------------
    cert_compare_mask : unsigned = 0xFFFF.
    cert_compare_shift : unsigned = 16.
    cert_compare_any : unsigned = 0.
    cert_compare_sha1_hash : unsigned = 1.
    cert_compare_name : unsigned = 2.
    cert_compare_attr : unsigned = 3.
    cert_compare_md5_hash : unsigned = 4.
    cert_compare_property : unsigned = 5.
    cert_compare_public_key : unsigned = 6.
    cert_compare_hash : unsigned = cert_compare_sha1_hash.
    cert_compare_name_str_a : unsigned = 7.
    cert_compare_name_str_w : unsigned = 8.
    cert_compare_key_spec : unsigned = 9.
    cert_compare_enhkey_usage : unsigned = 10.
    cert_compare_ctl_usage : unsigned = cert_compare_enhkey_usage.
    cert_compare_subject_cert : unsigned = 11.
    cert_compare_issuer_of : unsigned = 12.
    cert_compare_existing : unsigned = 13.
    cert_compare_signature_hash : unsigned = 14.
    cert_compare_key_identifier : unsigned = 15.
    cert_compare_cert_id : unsigned = 16.
    cert_compare_cross_cert_dist_points : unsigned = 17.
    cert_compare_pubkey_md5_hash : unsigned = 18.
    cert_compare_subject_info_access : unsigned = 19.
    %+-------------------------------------------------------------------------
    %  dwFindType
    %
    %  The dwFindType definition consists of two components:
    %   - comparison function
    %   - certificate information flag
    %--------------------------------------------------------------------------
    cert_find_any : unsigned = 0x0.
    %_compare_any << cert_compare_shift)
    cert_find_sha1_hash : unsigned = 0x10000.
    %_compare_sha1_hash << cert_compare_shift)
    cert_find_md5_hash : unsigned = 0x10000.
    %_compare_md5_hash << cert_compare_shift)
    cert_find_signature_hash : unsigned = 0xE0000.
    %_compare_signature_hash << cert_compare_shift)
    cert_find_key_identifier : unsigned = 0xF0000.
    %_compare_key_identifier << cert_compare_shift)
    cert_find_hash : unsigned = cert_find_sha1_hash.
    cert_find_property : unsigned = 0x50000.
    %_compare_property << cert_compare_shift)
    cert_find_public_key : unsigned = 0x60000.
    %_compare_public_key << cert_compare_shift)
    cert_find_subject_name : unsigned = 0x20007.
    %_compare_name << cert_compare_shift | cert_info_subject_flag)
    cert_find_subject_attr : unsigned = 0x30007.
    %_compare_attr << cert_compare_shift | cert_info_subject_flag)
    cert_find_issuer_name : unsigned = 0x20004.
    %_compare_name << cert_compare_shift | cert_info_issuer_flag)
    cert_find_issuer_attr : unsigned = 0x30004.
    %_compare_attr << cert_compare_shift | cert_info_issuer_flag)
    cert_find_subject_str_a : unsigned = 0x70007.
    %_compare_name_str_a << cert_compare_shift | cert_info_subject_flag)
    cert_find_subject_str_w : unsigned = 0x80007.
    %_compare_name_str_w << cert_compare_shift | cert_info_subject_flag)
    cert_find_subject_str : unsigned = cert_find_subject_str_w.
    cert_find_issuer_str_a : unsigned = 0x70004.
    %_compare_name_str_a << cert_compare_shift | cert_info_issuer_flag)
    cert_find_issuer_str_w : unsigned = 0x80004.
    %_compare_name_str_w << cert_compare_shift | cert_info_issuer_flag)
    cert_find_issuer_str : unsigned = cert_find_issuer_str_w.
    cert_find_key_spec : unsigned = 0x90000.
    %_compare_key_spec << cert_compare_shift)
    cert_find_enhkey_usage : unsigned = 0xA0000.
    %_compare_enhkey_usage << cert_compare_shift)
    cert_find_ctl_usage : unsigned = cert_find_enhkey_usage.
    cert_find_subject_cert : unsigned = 0xB0000.
    %_compare_subject_cert << cert_compare_shift)
    cert_find_issuer_of : unsigned = 0xC0000.
    %_compare_issuer_of << cert_compare_shift)
    cert_find_existing : unsigned = 0xD0000.
    %_compare_existing << cert_compare_shift)
    cert_find_cert_id : unsigned = 0x100000.
    %_compare_cert_id << cert_compare_shift)
    cert_find_cross_cert_dist_points : unsigned = 0x110000.
    %_compare_cross_cert_dist_points << cert_compare_shift)
    cert_find_pubkey_md5_hash : unsigned = 0x120000.
    %_compare_pubkey_md5_hash << cert_compare_shift)
    cert_find_subject_info_access : unsigned = 0x130000.
    %_compare_subject_info_access << cert_compare_shift)

constants
    at_keyexchange : unsigned = 1.
    at_signature : unsigned = 2.

constants
    % Certificate Add disposition flags
    cert_store_add_new : unsigned = 1.
    cert_store_add_use_existing : unsigned = 2.
    cert_store_add_replace_existing : unsigned = 3.
    cert_store_add_always : unsigned = 4.
    cert_store_add_replace_existing_inherit_properties : unsigned = 5.
    cert_store_add_newer : unsigned = 6.
    cert_store_add_newer_inherit_properties : unsigned = 7.

constants
    cert_store_all_context_flag : unsigned = 0x0.
    cert_store_certificate_context_flag : unsigned = 0x1.
    cert_store_crl_context_flag : unsigned = 0x2.
    cert_store_ctl_context_flag : unsigned = 0x4.
    cert_store_certificate_context : unsigned = 1.
    cert_store_crl_context : unsigned = 2.
    cert_store_ctl_context : unsigned = 3.

constants
    % Exportable Key BLOB types
    simpleblob : unsigned8 = 0x1.
    publickeyblob : unsigned8 = 0x6.
    privatekeyblob : unsigned8 = 0x7.
    plaintextkeyblob : unsigned8 = 0x8.
    opaquekeyblob : unsigned8 = 0x9.
    publickeyblobex : unsigned8 = 0xA.
    symmetricwrapkeyblob : unsigned8 = 0xB.
    keystateblob : unsigned8 = 0xC.
    cur_blob_version : unsigned8 = 2.

constants
    % Key Set params
    kp_iv : unsigned = 1.
    % initialization vector
    kp_salt : unsigned = 2.
    % salt value
    kp_padding : unsigned = 3.
    % padding values
    kp_mode : unsigned = 4.
    % mode of the cipher
    kp_mode_bits : unsigned = 5.
    % number of bits to feedback
    kp_permissions : unsigned = 6.
    % key permissions dword
    kp_algid : unsigned = 7.
    % key algorithm
    kp_blocklen : unsigned = 8.
    % block size of the cipher
    kp_keylen : unsigned = 9.
    % length of key in bits
    kp_salt_ex : unsigned = 10.
    % length of salt in bytes
    kp_p : unsigned = 11.
    % dss/diffie-hellman p value
    kp_g : unsigned = 12.
    % dss/diffie-hellman g value
    kp_q : unsigned = 13.
    % dss q value
    kp_x : unsigned = 14.
    % diffie-hellman x value
    kp_y : unsigned = 15.
    % y value
    kp_ra : unsigned = 16.
    % fortezza ra value
    kp_rb : unsigned = 17.
    % fortezza rb value
    kp_info : unsigned = 18.
    % for putting information into an rsa envelope
    kp_effective_keylen : unsigned = 19.
    % setting and getting rc2 effective key length
    kp_schannel_alg : unsigned = 20.
    % for setting the secure channel algorithms
    kp_client_random : unsigned = 21.
    % for setting the secure channel client random data
    kp_server_random : unsigned = 22.
    % for setting the secure channel server random data
    kp_rp : unsigned = 23.
    kp_precomp_md5 : unsigned = 24.
    kp_precomp_sha : unsigned = 25.
    kp_certificate : unsigned = 26.
    % for setting secure channel certificate data (pct1)
    kp_clear_key : unsigned = 27.
    % for setting secure channel clear key data (pct1)
    kp_pub_ex_len : unsigned = 28.
    kp_pub_ex_val : unsigned = 29.
    kp_keyval : unsigned = 30.
    kp_admin_pin : unsigned = 31.
    kp_keyexchange_pin : unsigned = 32.
    kp_signature_pin : unsigned = 33.
    kp_prehash : unsigned = 34.
    kp_rounds : unsigned = 35.
    kp_oaep_params : unsigned = 36.
    % for setting oaep params on rsa keys
    kp_cms_key_info : unsigned = 37.
    kp_cms_dh_key_info : unsigned = 38.
    kp_pub_params : unsigned = 39.
    % for setting public parameters
    kp_verify_params : unsigned = 40.
    % for verifying dsa and dh parameters
    kp_highest_version : unsigned = 41.
    % for tls protocol version setting
    kp_get_use_count : unsigned = 42.
    % for use with pp_crypt_count_key_use contexts
    kp_pin_id : unsigned = 43.
    kp_pin_info : unsigned = 44.

constants
    % KP_MODE
    crypt_mode_cbc : unsigned = 1.
    % cipher block chaining
    crypt_mode_ecb : unsigned = 2.
    % electronic code book
    crypt_mode_ofb : unsigned = 3.
    % output feedback mode
    crypt_mode_cfb : unsigned = 4.
    % cipher feedback mode
    crypt_mode_cts : unsigned = 5.
    % ciphertext stealing mode

constants
    ms_enh_rsa_aes_prov = "Microsoft Enhanced RSA and AES Cryptographic Provider".

domains
    %+-------------------------------------------------------------------------
    %  The CRYPT_SIGN_MESSAGE_PARA are used for signing messages using the
    %  specified signing certificate context.
    %
    %  Either the CERT_KEY_PROV_HANDLE_PROP_ID or CERT_KEY_PROV_INFO_PROP_ID must
    %  be set for each rgpSigningCert[]. Either one specifies the private
    %  signature key to use.
    %
    %  If any certificates and/or CRLs are to be included in the signed message,
    %  then, the MsgCert and MsgCrl parameters need to be updated. If the
    %  rgpSigningCerts are to be included, then, they must also be in the
    %  rgpMsgCert array.
    %
    %  cbSize must be set to the sizeof(CRYPT_SIGN_MESSAGE_PARA) or else
    %  LastError will be updated with E_INVALIDARG.
    %
    %  pvHashAuxInfo currently isn't used and must be set to NULL.
    %
    %  dwFlags normally is set to 0. However, if the encoded output
    %  is to be a CMSG_SIGNED inner content of an outer cryptographic message,
    %  such as a CMSG_ENVELOPED, then, the CRYPT_MESSAGE_BARE_CONTENT_OUT_FLAG
    %  should be set. If not set, then it would be encoded as an inner content
    %  type of CMSG_DATA.
    %
    %  dwInnerContentType is normally set to 0. It needs to be set if the
    %  ToBeSigned input is the encoded output of another cryptographic
    %  message, such as, an CMSG_ENVELOPED. When set, it's one of the cryptographic
    %  message types, for example, CMSG_ENVELOPED.
    %
    %  If the inner content of a nested cryptographic message is data (CMSG_DATA
    %  the default), then, neither dwFlags or dwInnerContentType need to be set.
    %
    %  For CMS messages, CRYPT_MESSAGE_ENCAPSULATED_CONTENT_OUT_FLAG may be
    %  set to encapsulate nonData inner content within an OCTET STRING.
    %
    %  For CMS messages, CRYPT_MESSAGE_KEYID_SIGNER_FLAG may be set to identify
    %  signers by their Key Identifier and not their Issuer and Serial Number.
    %
    %  The CRYPT_MESSAGE_SILENT_KEYSET_FLAG can be set to suppress any UI by the
    %  CSP. See CryptAcquireContext's CRYPT_SILENT flag for more details.
    %
    %  If HashEncryptionAlgorithm is present and not NULL its used instead of
    %  the SigningCert's PublicKeyInfo.Algorithm.
    %
    %  Note, for RSA, the hash encryption algorithm is normally the same as
    %  the public key algorithm. For DSA, the hash encryption algorithm is
    %  normally a DSS signature algorithm.
    %
    %  pvHashEncryptionAuxInfo currently isn't used and must be set to NULL if
    %  present in the data structure.
    %--------------------------------------------------------------------------
    %typedef struct _CRYPT_SIGN_MESSAGE_PARA {
    %    DWORD                       cbSize;
    %    DWORD                       dwMsgEncodingType;
    %    PCCERT_CONTEXT              pSigningCert;
    %    CRYPT_ALGORITHM_IDENTIFIER  HashAlgorithm;
    %    void                        *pvHashAuxInfo;
    %    DWORD                       cMsgCert;
    %    PCCERT_CONTEXT              *rgpMsgCert;
    %    DWORD                       cMsgCrl;
    %    PCCRL_CONTEXT               *rgpMsgCrl;
    %    DWORD                       cAuthAttr;
    %    PCRYPT_ATTRIBUTE            rgAuthAttr;
    %    DWORD                       cUnauthAttr;
    %    PCRYPT_ATTRIBUTE            rgUnauthAttr;
    %    DWORD                       dwFlags;
    %    DWORD                       dwInnerContentType;
    %
    %#ifdef CRYPT_SIGN_MESSAGE_PARA_HAS_CMS_FIELDS
    %    // This is also referred to as the SignatureAlgorithm
    %    CRYPT_ALGORITHM_IDENTIFIER  HashEncryptionAlgorithm;
    %    void                        *pvHashEncryptionAuxInfo;
    %#endif
    %} CRYPT_SIGN_MESSAGE_PARA, *PCRYPT_SIGN_MESSAGE_PARA;
    crypt_SignMessageParameters =
        crypt_SignMessageParameters(
            byteCount CbSize,
            unsigned DwMsgEncodingType,
            pcert_Context PSigningCert,
            crypt_AlgorithmIdentifier HashAlgorithm [inline],
            pointer PvHashAuxInfo,
            unsigned CMsgCert,
            memory::pPointer RgpMsgCert,
            unsigned CMsgCrl,
            pointer RgpMsgCrl,
            unsigned CAuthAttr,
            pointer RgAuthAttr,
            unsigned CUnauthAttr,
            pointer RgUnauthAttr,
            unsigned DwFlags,
            unsigned DwInnerContentType).
    %typedef struct _CRYPT_VERIFY_MESSAGE_PARA {
    %  DWORD                            cbSize;
    %  DWORD                            dwMsgAndCertEncodingType;
    %  HCRYPTPROV_LEGACY                hCryptProv;
    %  PFN_CRYPT_GET_SIGNER_CERTIFICATE pfnGetSignerCertificate;
    %  void                             *pvGetArg;
    %  PCCERT_STRONG_SIGN_PARA          pStrongSignPara;
    %} CRYPT_VERIFY_MESSAGE_PARA, *PCRYPT_VERIFY_MESSAGE_PARA;
    crypt_VerifyMessagePara =
        crypt_VerifyMessagePara(
            byteCount CbSize,
            unsigned DwMsgAndCertEncodingType,
            handle HCryptProv,
            pointer PfnGetSignerCertificate,
            pointer PvGetArg,
            pointer PStrongSignPara).
    pcrypt_VerifyMessagePara = pointer.

domains
    pcert_Context = pointer.
    pcert_Info = pointer.
    crypt_AlgorithmIdentifier = crypt_AlgorithmIdentifier(string8 ObjId, crypt_BLOB Parameters [inline]).
    crypt_BLOB = crypt_BLOB(byteCount CbData, pointer Data).
    crypt_Attribute = crypt_Attribute(string PszObjId, unsigned CValue, pointer RgValue).

domains
    cert_Context = cert_Context(unsigned DwCertEncodingType, pointer PBCertEncoded, unsigned CbCertEncoded, pcert_Info PCertIngo, handle Store).
    cert_Info =
        cert_Info(
            unsigned DwVersion,
            crypt_BLOB SerialNumber [inline],
            crypt_AlgorithmIdentifier SignatureAlgorithm [inline],
            crypt_BLOB Issuer [inline],
            time_native::filetime NotBefore [inline],
            time_native::filetime NotAfter [inline],
            crypt_BLOB Subject [inline],
            cert_PublicKeyInfo SubjectPublicKeyInfo [inline],
            crypt_BLOB IssuerUniqueId [inline],
            crypt_BLOB SubjectUniqueId [inline],
            unsigned CExtension,
            pointer RgExtension).
    cert_PublicKeyInfo = cert_PublicKeyInfo(crypt_AlgorithmIdentifier Algorithm [inline], crypt_BLOB PublicKey [inline]).

predicates
    %HCERTSTORE WINAPI CertOpenStore(
    %  _In_       LPCSTR            lpszStoreProvider,
    %  _In_       DWORD             dwMsgAndCertEncodingType,
    %  _In_       HCRYPTPROV_LEGACY hCryptProv,
    %  _In_       DWORD             dwFlags,
    %  _In_ const void              *pvPara
    %);
    certOpenStore : (string8 StoreProvider, unsigned MsgAndCertEncodingType, handle HCryptProv, unsigned Flags, pointer PvPara) -> handle
        language stdCall as "CertOpenStore".
    %BOOL WINAPI CertCloseStore(
    %  _In_ HCERTSTORE hCertStore,
    %  _In_ DWORD      dwFlags
    %);
    certCloseStore : (handle HStore, unsigned Flags) -> booleanInt language apiCall.
    %PCCERT_CONTEXT WINAPI CertFindCertificateInStore(
    %  _In_       HCERTSTORE     hCertStore,
    %  _In_       DWORD          dwCertEncodingType,
    %  _In_       DWORD          dwFindFlags,
    %  _In_       DWORD          dwFindType,
    %  _In_ const void           *pvFindPara,
    %  _In_       PCCERT_CONTEXT pPrevCertContext
    %);
    certFindCertificateInStore : (handle HCertStore, unsigned CertEncodingType, unsigned FindFlags, unsigned FindType, pointer Findparameters,
        pointer PrevCertContext) -> pointer PCert_Context language apiCall.
    %BOOL WINAPI CryptSignMessage(
    %  _In_          PCRYPT_SIGN_MESSAGE_PARA pSignPara,
    %  _In_          BOOL                     fDetachedSignature,
    %  _In_          DWORD                    cToBeSigned,
    %  _In_    const BYTE                     *rgpbToBeSigned[],
    %  _In_          DWORD                    rgcbToBeSigned[],
    %  _Out_         BYTE                     *pbSignedBlob,
    %  _Inout_       DWORD                    *pcbSignedBlob
    %);
    cryptSignMessage : (pointer SignParameters, booleanInt DetachedSignature, unsigned CToBeSigned, pointer RgpbToBeSigned, pointer RgcbToBeSigned,
        pointer PbSignedBlob, pointer PcbSignedBlob) -> booleanInt language apiCall.
    %BOOL WINAPI CryptSignHash(
    %  _In_    HCRYPTHASH hHash,
    %  _In_    DWORD      dwKeySpec,
    %  _In_    LPCTSTR    sDescription,
    %  _In_    DWORD      dwFlags,
    %  _Out_   BYTE       *pbSignature,
    %  _Inout_ DWORD      *pdwSigLen
    %);
    cryptSignHash : (handle HHash, unsigned DwKeySpec, string8 Desscription, unsigned Flags, pointer Signature, memory::pByteCount SignLen)
        -> booleanInt language stdCall as "CryptSignHashU".
    %BOOL WINAPI CryptAcquireCertificatePrivateKey(
    %  _In_     PCCERT_CONTEXT                  pCert,
    %  _In_     DWORD                           dwFlags,
    %  _In_opt_ void                            *pvParameters,
    %  _Out_    HCRYPTPROV_OR_NCRYPT_KEY_HANDLE *phCryptProvOrNCryptKey,
    %  _Out_    DWORD                           *pdwKeySpec,
    %  _Out_    BOOL                            *pfCallerFreeProvOrNCryptKey
    %);
    cryptAcquireCertificatePrivateKey : (pcert_Context PCert, unsigned DwFlags, pointer PvParameters, handle HCryptProviderOrNCryptKet [out],
        unsigned DwKeySpec [out], booleanInt CallerFreeProvOrNCryptKey [out]) -> booleanInt language apiCall.
    %BOOL WINAPI CryptGetUserKey(
    %  _In_  HCRYPTPROV hProv,
    %  _In_  DWORD      dwKeySpec,
    %  _Out_ HCRYPTKEY  *phUserKey
    %);
    cryptGetUserKey : (handle HCryptProvider, unsigned DwKeySpec, handle HUserKey [out]) -> booleanInt language apiCall.
    %BOOL WINAPI CryptExportKey(
    %  _In_    HCRYPTKEY hKey,
    %  _In_    HCRYPTKEY hExpKey,
    %  _In_    DWORD     dwBlobType,
    %  _In_    DWORD     dwFlags,
    %  _Out_   BYTE      *pbData,
    %  _Inout_ DWORD     *pdwDataLen
    %);
    cryptExportKey : (handle HKey, handle HExpKey, unsigned BlobType, unsigned Flags, pointer PData, byteCount PDataLen [out]) -> booleanInt
        language apiCall.
    %BOOL WINAPI CryptImportKey(
    %  _In_  HCRYPTPROV hProv,
    %  _In_  BYTE       *pbData,
    %  _In_  DWORD      dwDataLen,
    %  _In_  HCRYPTKEY  hPubKey,
    %  _In_  DWORD      dwFlags,
    %  _Out_ HCRYPTKEY  *phKey
    %);
    cryptImportKey : (handle HCryptProvider, pointer PData, byteCount DataLen, handle HPubKey, unsigned Flags, handle HKey [out]) -> booleanInt
        language apiCall.
    %BOOL WINAPI CryptVerifyMessageSignature(
    %  _In_            PCRYPT_VERIFY_MESSAGE_PARA pVerifyPara,
    %  _In_            DWORD                      dwSignerIndex,
    %  _In_      const BYTE                       *pbSignedBlob,
    %  _In_            DWORD                      cbSignedBlob,
    %  _Out_           BYTE                       *pbDecoded,
    %  _Inout_         DWORD                      *pcbDecoded,
    %  _Out_opt_       PCCERT_CONTEXT             *ppSignerCert
    %);
    cryptVerifyMessageSignature : (pcrypt_VerifyMessagePara PVerifyPara, unsigned DwSignerIndex, pointer PSignedBlob, byteCount CbSignedBlob,
        pointer PDecoded, byteCount PCbDecoded [out], pcert_Context PCignerCert) -> booleanInt language apiCall.
    %BOOL WINAPI CertAddSerializedElementToStore(
    %  _In_        HCERTSTORE hCertStore,
    %  _In_  const BYTE       *pbElement,
    %  _In_        DWORD      cbElement,
    %  _In_        DWORD      dwAddDisposition,
    %  _In_        DWORD      dwFlags,
    %  _In_        DWORD      dwContextTypeFlags,
    %  _Out_       DWORD      *pdwContextType,
    %  _Out_ const void       **ppvContext
    %);
    certAddSerializedElementToStore : (handle HCertStore, pointer PBElement, byteCount CbElement, unsigned AddDisposition, unsigned Flags,
        unsigned ContextTypeFlags, unsigned ContextType [out], pointer PPvContext [out]) -> booleanInt language apiCall.
    %BOOL WINAPI CertSerializeCertificateStoreElement(
    %  _In_    PCCERT_CONTEXT pCertContext,
    %  _In_    DWORD          dwFlags,
    %  _Out_   BYTE           *pbElement,
    %  _Inout_ DWORD          *pcbElement
    %);
    certSerializeCertificateStoreElement : (pcert_Context Pcert_Context, unsigned DwFlags, pointer PbElement, unsigned PcbElement [out]) -> booleanInt
        language apiCall.
    %PCCERT_CONTEXT WINAPI CertCreateCertificateContext(
    %  _In_       DWORD dwCertEncodingType,
    %  _In_ const BYTE  *pbCertEncoded,
    %  _In_       DWORD cbCertEncoded
    %);
    certCreateCertificateContext : (unsigned DwCertEncodingType, pointer PbCertEncoded, byteCount CbCertEncoded) -> pcert_Context language apiCall.
    %BOOL WINAPI CryptVerifySignature(
    %  _In_ HCRYPTHASH hHash,
    %  _In_ BYTE       *pbSignature,
    %  _In_ DWORD      dwSigLen,
    %  _In_ HCRYPTKEY  hPubKey,
    %  _In_ LPCTSTR    sDescription,
    %  _In_ DWORD      dwFlags
    %);
    cryptVerifySignature : (handle HHash, pointer PSignature, unsigned DwSignLen, handle HPublicKey, string8 Description, unsigned Flags)
        -> booleanInt language stdcall as "CryptVerifySignatureU".
    %BOOL WINAPI CryptImportPublicKeyInfo(
    %  _In_  HCRYPTPROV            hCryptProv,
    %  _In_  DWORD                 dwCertEncodingType,
    %  _In_  PCERT_PUBLIC_KEY_INFO pInfo,
    %  _Out_ HCRYPTKEY             *phKey
    %);
    cryptImportPublicKeyInfo : (handle HCryptProv, unsigned CertEncodingType, cert_PublicKeyInfo PublicKeyInfo, handle HKey [out]) -> booleanInt
        language stdcall as "CryptImportPublicKeyInfo".
    %BOOL WINAPI CryptSetHashParam(
    %  _In_  HCRYPTHASH hHash,
    %  _In_  DWORD dwParam,
    %  _In_  const BYTE *pbData,
    %  _In_  DWORD dwFlags
    %);
    cryptSetHashParam : (handle HHash, unsigned Param, pointer PData, unsigned Flags) -> booleanInt language apiCall.
    %BOOL WINAPI CryptSetKeyParam(
    %  _In_       HCRYPTKEY hKey,
    %  _In_       DWORD     dwParam,
    %  _In_ const BYTE      *pbData,
    %  _In_       DWORD     dwFlags
    %);
    cryptSetKeyParam : (handle HCryptKey, unsigned DwParam, pointer PData, unsigned Flags) -> booleanInt language apiCall.
    %BOOL WINAPI CryptGetKeyParam(
    %  _In_    HCRYPTKEY hKey,
    %  _In_    DWORD     dwParam,
    %  _Out_   BYTE      *pbData,
    %  _Inout_ DWORD     *pdwDataLen,
    %  _In_    DWORD     dwFlags
    %);
    cryptGetKeyParam : (handle HKey, unsigned DwParam, pointer PbData, pointer PDwDataLen, unsigned Flags) -> booleanInt language apiCall.
    %BOOL WINAPI CryptGetProvParam(
    %  _In_    HCRYPTPROV hProv,
    %  _In_    DWORD      dwParam,
    %  _Out_   BYTE       *pbData,
    %  _Inout_ DWORD      *pdwDataLen,
    %  _In_    DWORD      dwFlags
    %);
    cryptGetProvParam : (handle HProv, unsigned DWParam, pointer PData, unsigned PDataLen [out], unsigned Flags) -> booleanInt language apiCall.

end class x509api_native
