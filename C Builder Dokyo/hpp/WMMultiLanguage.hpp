// CodeGear C++Builder
// Copyright (c) 1995, 2017 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMMultiLanguage.pas' rev: 32.00 (Windows)

#ifndef WmmultilanguageHPP
#define WmmultilanguageHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <Winapi.Windows.hpp>
#include <Winapi.ActiveX.hpp>
#include <System.Classes.hpp>
#include <Vcl.Graphics.hpp>
#include <Vcl.OleServer.hpp>
#include <System.Win.StdVCL.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmmultilanguage
{
//-- forward type declarations -----------------------------------------------
__interface IMLangString;
typedef System::DelphiInterface<IMLangString> _di_IMLangString;
__interface IMLangConvertCharset;
typedef System::DelphiInterface<IMLangConvertCharset> _di_IMLangConvertCharset;
__interface IMultiLanguage;
typedef System::DelphiInterface<IMultiLanguage> _di_IMultiLanguage;
struct tagDetectEncodingInfo;
struct tagMIMECPINFO;
struct tagMIMECSETINFO;
struct tagRFC1766INFO;
struct tagSCRIPTINFO;
struct tagUNICODERANGE;
struct tagSCRIPFONTINFO;
struct _LARGE_INTEGER;
struct _ULARGE_INTEGER;
struct _FILETIME;
struct tagSTATSTG;
struct __MIDL_IWinTypes_0009;
struct _RemotableHandle;
__interface IMLangStringBufW;
typedef System::DelphiInterface<IMLangStringBufW> _di_IMLangStringBufW;
__interface IMLangStringBufA;
typedef System::DelphiInterface<IMLangStringBufA> _di_IMLangStringBufA;
__interface IMLangStringWStr;
typedef System::DelphiInterface<IMLangStringWStr> _di_IMLangStringWStr;
__interface IMLangStringAStr;
typedef System::DelphiInterface<IMLangStringAStr> _di_IMLangStringAStr;
__interface IMLangLineBreakConsole;
typedef System::DelphiInterface<IMLangLineBreakConsole> _di_IMLangLineBreakConsole;
__interface IEnumCodePage;
typedef System::DelphiInterface<IEnumCodePage> _di_IEnumCodePage;
__interface IEnumRfc1766;
typedef System::DelphiInterface<IEnumRfc1766> _di_IEnumRfc1766;
__interface IEnumScript;
typedef System::DelphiInterface<IEnumScript> _di_IEnumScript;
__interface IMultiLanguage2;
typedef System::DelphiInterface<IMultiLanguage2> _di_IMultiLanguage2;
__interface ISequentialStream;
typedef System::DelphiInterface<ISequentialStream> _di_ISequentialStream;
__interface IStream;
typedef System::DelphiInterface<IStream> _di_IStream;
__interface IMLangCodePages;
typedef System::DelphiInterface<IMLangCodePages> _di_IMLangCodePages;
__interface IMLangFontLink;
typedef System::DelphiInterface<IMLangFontLink> _di_IMLangFontLink;
__interface IMLangFontLink2;
typedef System::DelphiInterface<IMLangFontLink2> _di_IMLangFontLink2;
__interface IMultiLanguage3;
typedef System::DelphiInterface<IMultiLanguage3> _di_IMultiLanguage3;
class DELPHICLASS CoCMLangString;
class DELPHICLASS TWMMLangString;
class DELPHICLASS CoCMLangConvertCharset;
class DELPHICLASS TWMMLangConvertCharset;
class DELPHICLASS CoCMultiLanguage;
class DELPHICLASS TWMMultiLanguage;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TMLSTR_FLAGS : unsigned int { MLSTR_READ = 0x1, MLSTR_WRITE };

enum DECLSPEC_DENUM TMIMECONTF : unsigned int { MIMECONTF_MAILNEWS = 0x1, MIMECONTF_BROWSER, MIMECONTF_MINIMAL = 0x4, MIMECONTF_IMPORT = 0x8, MIMECONTF_SAVABLE_MAILNEWS = 0x100, MIMECONTF_SAVABLE_BROWSER = 0x200, MIMECONTF_EXPORT = 0x400, MIMECONTF_PRIVCONVERTER = 0x10000, MIMECONTF_VALID = 0x20000, MIMECONTF_VALID_NLS = 0x40000, MIMECONTF_MIME_IE4 = 0x10000000, MIMECONTF_MIME_LATEST = 0x20000000, MIMECONTF_MIME_REGISTRY = 0x40000000 };

enum DECLSPEC_DENUM TMLCONVCHARF : unsigned int { MLCONVCHARF_NONE, MLCONVCHARF_AUTODETECT, MLCONVCHARF_NCR_ENTITIZE, MLCONVCHARF_NAME_ENTITIZE = 0x4, MLCONVCHARF_USEDEFCHAR = 0x8, MLCONVCHARF_NOBESTFITCHARS = 0x10 };

enum DECLSPEC_DENUM TMLCPF : unsigned int { MLDETECTF_MAILNEWS = 0x1, MLDETECTF_BROWSER, MLDETECTF_VALID = 0x4, MLDETECTF_VALID_NLS = 0x8, MLDETECTF_PRESERVE_ORDER = 0x10, MLDETECTF_PREFERRED_ONLY = 0x20, MLDETECTF_FILTER_SPECIALCHAR = 0x40 };

enum DECLSPEC_DENUM TMLDETECTCP : unsigned int { MLDETECTCP_NONE, MLDETECTCP_7BIT, MLDETECTCP_8BIT, MLDETECTCP_DBCS = 0x4, MLDETECTCP_HTML = 0x8 };

enum DECLSPEC_DENUM TSCRIPTFONTCONTF : unsigned int { SCRIPTCONTF_FIXED_FONT = 0x1, SCRIPTCONTF_PROPORTIONAL_FONT, SCRIPTCONTF_SCRIPT_USER = 0x10000, SCRIPTCONTF_SCRIPT_HIDE = 0x20000, SCRIPTCONTF_SCRIPT_SYSTEM = 0x40000 };

enum DECLSPEC_DENUM TSCRIPTCONTF : unsigned int { sidDefault, sidMerge, sidAsciiSym, sidAsciiLatin, sidLatin, sidGreek, sidCyrillic, sidArmenian, sidHebrew, sidArabic, sidDevanagari, sidBengali, sidGurmukhi, sidGujarati, sidOriya, sidTamil, sidTelugu, sidKannada, sidMalayalam, sidThai, sidLao, sidTibetan, sidGeorgian, sidHangul, sidKana, sidBopomofo, sidHan, sidEthiopic, sidCanSyllabic, sidCherokee, sidYi, sidBraille, sidRunic, sidOgham, sidSinhala, sidSyriac, sidBurmese, sidKhmer, sidThaana, sidMongolian, sidLim, sidFEFirst = 23, sidFELast = 26 };

typedef _di_IMLangString CMLangString;

typedef _di_IMLangConvertCharset CMLangConvertCharset;

typedef _di_IMultiLanguage CMultiLanguage;

typedef _RemotableHandle *wireHWND;

typedef _RemotableHandle *wireHDC;

typedef _RemotableHandle *wireHFONT;

typedef System::Word *PWord1;

typedef System::Int8 *PShortint1;

typedef GUID *PUserType1;

typedef System::Byte *PByte1;

typedef unsigned *PSYSUINT1;

#pragma pack(push,1)
struct DECLSPEC_DRECORD tagDetectEncodingInfo
{
public:
	unsigned nLangID;
	unsigned nCodePage;
	int nDocPercent;
	int nConfidence;
};
#pragma pack(pop)


typedef tagDetectEncodingInfo TDetectEncodingInfo;

typedef tagDetectEncodingInfo *PDetectEncodingInfo;

#pragma pack(push,1)
struct DECLSPEC_DRECORD tagMIMECPINFO
{
public:
	unsigned dwFlags;
	unsigned uiCodePage;
	unsigned uiFamilyCodePage;
	System::StaticArray<System::WideChar, 64> wszDescription;
	System::StaticArray<System::WideChar, 50> wszWebCharset;
	System::StaticArray<System::WideChar, 50> wszHeaderCharset;
	System::StaticArray<System::WideChar, 50> wszBodyCharset;
	System::StaticArray<System::WideChar, 32> wszFixedWidthFont;
	System::StaticArray<System::WideChar, 32> wszProportionalFont;
	System::Byte bGDICharset;
};
#pragma pack(pop)


typedef tagMIMECPINFO TMimecpInfo;

typedef tagMIMECPINFO *PMimecpInfo;

#pragma pack(push,1)
struct DECLSPEC_DRECORD tagMIMECSETINFO
{
public:
	unsigned uiCodePage;
	unsigned uiInternetEncoding;
	System::StaticArray<System::WideChar, 50> wszCharset;
};
#pragma pack(pop)


typedef tagMIMECSETINFO TMimecSetInfo;

typedef tagMIMECSETINFO *PMimecSetInfo;

#pragma pack(push,1)
struct DECLSPEC_DRECORD tagRFC1766INFO
{
public:
	unsigned lcid;
	System::StaticArray<System::WideChar, 6> wszRfc1766;
	System::StaticArray<System::WideChar, 32> wszLocaleName;
};
#pragma pack(pop)


typedef tagRFC1766INFO TRFC1766Info;

typedef tagRFC1766INFO *PRFC1766Info;

#pragma pack(push,1)
struct DECLSPEC_DRECORD tagSCRIPTINFO
{
public:
	System::Byte ScriptId;
	unsigned uiCodePage;
	System::StaticArray<System::WideChar, 48> wszDescription;
	System::StaticArray<System::WideChar, 32> wszFixedWidthFont;
	System::StaticArray<System::WideChar, 32> wszProportionalFont;
};
#pragma pack(pop)


typedef tagSCRIPTINFO TScriptInfo;

typedef tagSCRIPTINFO *PScriptInfo;

#pragma pack(push,1)
struct DECLSPEC_DRECORD tagUNICODERANGE
{
public:
	System::WideChar wcFrom;
	System::WideChar wcTo;
};
#pragma pack(pop)


typedef tagUNICODERANGE TUnicodeRange;

typedef tagUNICODERANGE *PUnicodeRange;

#pragma pack(push,1)
struct DECLSPEC_DRECORD tagSCRIPFONTINFO
{
public:
	__int64 scripts;
	System::StaticArray<System::WideChar, 32> wszFont;
};
#pragma pack(pop)


typedef tagSCRIPFONTINFO TScriptFontInfo;

typedef tagSCRIPFONTINFO *PScriptFontInfo;

#pragma pack(push,1)
struct DECLSPEC_DRECORD _LARGE_INTEGER
{
public:
	__int64 QuadPart;
};
#pragma pack(pop)


#pragma pack(push,1)
struct DECLSPEC_DRECORD _ULARGE_INTEGER
{
public:
	unsigned __int64 QuadPart;
};
#pragma pack(pop)


#pragma pack(push,1)
struct DECLSPEC_DRECORD _FILETIME
{
public:
	unsigned dwLowDateTime;
	unsigned dwHighDateTime;
};
#pragma pack(pop)


#pragma pack(push,1)
struct DECLSPEC_DRECORD tagSTATSTG
{
public:
	System::WideChar *pwcsName;
	unsigned type_;
	_ULARGE_INTEGER cbSize;
	_FILETIME mtime;
	_FILETIME ctime;
	_FILETIME atime;
	unsigned grfMode;
	unsigned grfLocksSupported;
	GUID clsid;
	unsigned grfStateBits;
	unsigned reserved;
};
#pragma pack(pop)


typedef tagSTATSTG TStatsTG;

typedef tagSTATSTG *PStatsTG;

struct DECLSPEC_DRECORD __MIDL_IWinTypes_0009
{
	
public:
	union
	{
		struct 
		{
			int hRemote;
		};
		struct 
		{
			int hInproc;
		};
		
	};
};


#pragma pack(push,1)
struct DECLSPEC_DRECORD _RemotableHandle
{
public:
	int fContext;
	__MIDL_IWinTypes_0009 u;
};
#pragma pack(pop)


__interface  INTERFACE_UUID("{D24ACD21-BA72-11D0-B188-00AA0038C969}") IMLangStringBufW  : public System::IInterface 
{
	virtual HRESULT __stdcall GetStatus(/* out */ int &plFlags, /* out */ int &pcchBuf) = 0 ;
	virtual HRESULT __stdcall LockBuf(int cchOffset, int cchMaxLock, /* out */ PWord1 &ppszBuf, /* out */ int &pcchBuf) = 0 ;
	virtual HRESULT __stdcall UnlockBuf(System::Word &pszBuf, int cchOffset, int cchWrite) = 0 ;
	virtual HRESULT __stdcall Insert(int cchOffset, int cchMaxInsert, /* out */ int &pcchActual) = 0 ;
	virtual HRESULT __stdcall Delete(int cchOffset, int cchDelete) = 0 ;
};

__interface  INTERFACE_UUID("{D24ACD23-BA72-11D0-B188-00AA0038C969}") IMLangStringBufA  : public System::IInterface 
{
	virtual HRESULT __stdcall GetStatus(/* out */ int &plFlags, /* out */ int &pcchBuf) = 0 ;
	virtual HRESULT __stdcall LockBuf(int cchOffset, int cchMaxLock, /* out */ PShortint1 &ppszBuf, /* out */ int &pcchBuf) = 0 ;
	virtual HRESULT __stdcall UnlockBuf(System::Int8 &pszBuf, int cchOffset, int cchWrite) = 0 ;
	virtual HRESULT __stdcall Insert(int cchOffset, int cchMaxInsert, /* out */ int &pcchActual) = 0 ;
	virtual HRESULT __stdcall Delete(int cchOffset, int cchDelete) = 0 ;
};

__interface  INTERFACE_UUID("{C04D65CE-B70D-11D0-B188-00AA0038C969}") IMLangString  : public System::IInterface 
{
	virtual HRESULT __stdcall Sync(int fNoAccess) = 0 ;
	virtual HRESULT __stdcall GetLength(/* out */ int &plLen) = 0 ;
	virtual HRESULT __stdcall SetMLStr(int lDestPos, int lDestLen, const System::_di_IInterface pSrcMLStr, int lSrcPos, int lSrcLen) = 0 ;
	virtual HRESULT __stdcall GetMLStr(int lSrcPos, int lSrcLen, const System::_di_IInterface pUnkOuter, unsigned dwClsContext, GUID &piid, /* out */ System::_di_IInterface &ppDestMLStr, /* out */ int &plDestPos, /* out */ int &plDestLen) = 0 ;
};

__interface  INTERFACE_UUID("{C04D65D0-B70D-11D0-B188-00AA0038C969}") IMLangStringWStr  : public IMLangString 
{
	virtual HRESULT __stdcall SetWStr(int lDestPos, int lDestLen, System::Word &pszSrc, int cchSrc, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall SetStrBufW(int lDestPos, int lDestLen, const _di_IMLangStringBufW pSrcBuf, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall GetWStr(int lSrcPos, int lSrcLen, /* out */ System::Word &pszDest, int cchDest, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall GetStrBufW(int lSrcPos, int lSrcMaxLen, /* out */ _di_IMLangStringBufW &ppDestBuf, /* out */ int &plDestLen) = 0 ;
	virtual HRESULT __stdcall LockWStr(int lSrcPos, int lSrcLen, int lFlags, int cchRequest, /* out */ PWord1 &ppszDest, /* out */ int &pcchDest, /* out */ int &plDestLen) = 0 ;
	virtual HRESULT __stdcall UnlockWStr(System::Word &pszSrc, int cchSrc, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall SetLocale(int lDestPos, int lDestLen, unsigned locale) = 0 ;
	virtual HRESULT __stdcall GetLocale(int lSrcPos, int lSrcMaxLen, /* out */ unsigned &plocale, /* out */ int &plLocalePos, /* out */ int &plLocaleLen) = 0 ;
};

__interface  INTERFACE_UUID("{C04D65D2-B70D-11D0-B188-00AA0038C969}") IMLangStringAStr  : public IMLangString 
{
	virtual HRESULT __stdcall SetAStr(int lDestPos, int lDestLen, unsigned uCodePage, System::Int8 &pszSrc, int cchSrc, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall SetStrBufA(int lDestPos, int lDestLen, unsigned uCodePage, const _di_IMLangStringBufA pSrcBuf, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall GetAStr(int lSrcPos, int lSrcLen, unsigned uCodePageIn, /* out */ unsigned &puCodePageOut, /* out */ System::Int8 &pszDest, int cchDest, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall GetStrBufA(int lSrcPos, int lSrcMaxLen, /* out */ unsigned &puDestCodePage, /* out */ _di_IMLangStringBufA &ppDestBuf, /* out */ int &plDestLen) = 0 ;
	virtual HRESULT __stdcall LockAStr(int lSrcPos, int lSrcLen, int lFlags, unsigned uCodePageIn, int cchRequest, /* out */ unsigned &puCodePageOut, /* out */ PShortint1 &ppszDest, /* out */ int &pcchDest, /* out */ int &plDestLen) = 0 ;
	virtual HRESULT __stdcall UnlockAStr(System::Int8 &pszSrc, int cchSrc, /* out */ int &pcchActual, /* out */ int &plActualLen) = 0 ;
	virtual HRESULT __stdcall SetLocale(int lDestPos, int lDestLen, unsigned locale) = 0 ;
	virtual HRESULT __stdcall GetLocale(int lSrcPos, int lSrcMaxLen, /* out */ unsigned &plocale, /* out */ int &plLocalePos, /* out */ int &plLocaleLen) = 0 ;
};

__interface  INTERFACE_UUID("{F5BE2EE1-BFD7-11D0-B188-00AA0038C969}") IMLangLineBreakConsole  : public System::IInterface 
{
	virtual HRESULT __stdcall BreakLineML(const _di_IMLangString pSrcMLStr, int lSrcPos, int lSrcLen, int cMinColumns, int cMaxColumns, /* out */ int &plLineLen, /* out */ int &plSkipLen) = 0 ;
	virtual HRESULT __stdcall BreakLineW(unsigned locale, System::Word &pszSrc, int cchSrc, int cMaxColumns, /* out */ int &pcchLine, /* out */ int &pcchSkip) = 0 ;
	virtual HRESULT __stdcall BreakLineA(unsigned locale, unsigned uCodePage, System::Int8 &pszSrc, int cchSrc, int cMaxColumns, /* out */ int &pcchLine, /* out */ int &pcchSkip) = 0 ;
};

__interface  INTERFACE_UUID("{275C23E3-3747-11D0-9FEA-00AA003F8646}") IEnumCodePage  : public System::IInterface 
{
	virtual HRESULT __stdcall Clone(/* out */ _di_IEnumCodePage &ppEnum) = 0 ;
	virtual HRESULT __stdcall Next(unsigned celt, /* out */ tagMIMECPINFO &rgelt, /* out */ unsigned &pceltFetched) = 0 ;
	virtual HRESULT __stdcall Reset(void) = 0 ;
	virtual HRESULT __stdcall Skip(unsigned celt) = 0 ;
};

__interface  INTERFACE_UUID("{3DC39D1D-C030-11D0-B81B-00C04FC9B31F}") IEnumRfc1766  : public System::IInterface 
{
	virtual HRESULT __stdcall Clone(/* out */ _di_IEnumRfc1766 &ppEnum) = 0 ;
	virtual HRESULT __stdcall Next(unsigned celt, /* out */ tagRFC1766INFO &rgelt, /* out */ unsigned &pceltFetched) = 0 ;
	virtual HRESULT __stdcall Reset(void) = 0 ;
	virtual HRESULT __stdcall Skip(unsigned celt) = 0 ;
};

__interface  INTERFACE_UUID("{AE5F1430-388B-11D2-8380-00C04F8F5DA1}") IEnumScript  : public System::IInterface 
{
	virtual HRESULT __stdcall Clone(/* out */ _di_IEnumScript &ppEnum) = 0 ;
	virtual HRESULT __stdcall Next(unsigned celt, /* out */ tagSCRIPTINFO &rgelt, /* out */ unsigned &pceltFetched) = 0 ;
	virtual HRESULT __stdcall Reset(void) = 0 ;
	virtual HRESULT __stdcall Skip(unsigned celt) = 0 ;
};

__interface  INTERFACE_UUID("{D66D6F98-CDAA-11D0-B822-00C04FC9B31F}") IMLangConvertCharset  : public System::IInterface 
{
	virtual HRESULT __stdcall Initialize(unsigned uiSrcCodePage, unsigned uiDstCodePage, unsigned dwProperty) = 0 ;
	virtual HRESULT __stdcall GetSourceCodePage(/* out */ unsigned &puiSrcCodePage) = 0 ;
	virtual HRESULT __stdcall GetDestinationCodePage(/* out */ unsigned &puiDstCodePage) = 0 ;
	virtual HRESULT __stdcall GetProperty(/* out */ unsigned &pdwProperty) = 0 ;
	virtual HRESULT __stdcall DoConversion(System::Byte &pSrcStr, unsigned &pcSrcSize, System::Byte &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall DoConversionToUnicode(System::Int8 &pSrcStr, unsigned &pcSrcSize, System::Word &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall DoConversionFromUnicode(System::Word &pSrcStr, unsigned &pcSrcSize, System::Int8 &pDstStr, unsigned &pcDstSize) = 0 ;
};

__interface  INTERFACE_UUID("{275C23E1-3747-11D0-9FEA-00AA003F8646}") IMultiLanguage  : public System::IInterface 
{
	virtual HRESULT __stdcall GetNumberOfCodePageInfo(/* out */ unsigned &pcCodePage) = 0 ;
	virtual HRESULT __stdcall GetCodePageInfo(unsigned uiCodePage, /* out */ tagMIMECPINFO &pCodePageInfo) = 0 ;
	virtual HRESULT __stdcall GetFamilyCodePage(unsigned uiCodePage, /* out */ unsigned &puiFamilyCodePage) = 0 ;
	virtual HRESULT __stdcall EnumCodePages(unsigned grfFlags, /* out */ _di_IEnumCodePage &ppEnumCodePage) = 0 ;
	virtual HRESULT __stdcall GetCharsetInfo(const System::WideString Charset, /* out */ tagMIMECSETINFO &pCharsetInfo) = 0 ;
	virtual HRESULT __stdcall IsConvertible(unsigned dwSrcEncoding, unsigned dwDstEncoding) = 0 ;
	virtual HRESULT __stdcall ConvertString(unsigned &pdwMode, unsigned dwSrcEncoding, unsigned dwDstEncoding, System::Byte &pSrcStr, unsigned &pcSrcSize, System::Byte &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall ConvertStringToUnicode(unsigned &pdwMode, unsigned dwEncoding, System::Int8 &pSrcStr, unsigned &pcSrcSize, System::Word &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall ConvertStringFromUnicode(unsigned &pdwMode, unsigned dwEncoding, System::Word &pSrcStr, unsigned &pcSrcSize, System::Int8 &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall ConvertStringReset(void) = 0 ;
	virtual HRESULT __stdcall GetRfc1766FromLcid(unsigned locale, /* out */ System::WideString &pbstrRfc1766) = 0 ;
	virtual HRESULT __stdcall GetLcidFromRfc1766(/* out */ unsigned &plocale, const System::WideString bstrRfc1766) = 0 ;
	virtual HRESULT __stdcall EnumRfc1766(/* out */ _di_IEnumRfc1766 &ppEnumRfc1766) = 0 ;
	virtual HRESULT __stdcall GetRfc1766Info(unsigned locale, /* out */ tagRFC1766INFO &pRfc1766Info) = 0 ;
	virtual HRESULT __stdcall CreateConvertCharset(unsigned uiSrcCodePage, unsigned uiDstCodePage, unsigned dwProperty, /* out */ _di_IMLangConvertCharset &ppMLangConvertCharset) = 0 ;
};

__interface  INTERFACE_UUID("{DCCFC164-2B38-11D2-B7EC-00C04F8F5D9A}") IMultiLanguage2  : public System::IInterface 
{
	virtual HRESULT __stdcall GetNumberOfCodePageInfo(/* out */ unsigned &pcCodePage) = 0 ;
	virtual HRESULT __stdcall GetCodePageInfo(unsigned uiCodePage, System::Word LangId, /* out */ tagMIMECPINFO &pCodePageInfo) = 0 ;
	virtual HRESULT __stdcall GetFamilyCodePage(unsigned uiCodePage, /* out */ unsigned &puiFamilyCodePage) = 0 ;
	virtual HRESULT __stdcall EnumCodePages(unsigned grfFlags, System::Word LangId, /* out */ _di_IEnumCodePage &ppEnumCodePage) = 0 ;
	virtual HRESULT __stdcall GetCharsetInfo(const System::WideString Charset, /* out */ tagMIMECSETINFO &pCharsetInfo) = 0 ;
	virtual HRESULT __stdcall IsConvertible(unsigned dwSrcEncoding, unsigned dwDstEncoding) = 0 ;
	virtual HRESULT __stdcall ConvertString(unsigned &pdwMode, unsigned dwSrcEncoding, unsigned dwDstEncoding, System::Byte &pSrcStr, unsigned &pcSrcSize, System::Byte &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall ConvertStringToUnicode(unsigned &pdwMode, unsigned dwEncoding, System::Int8 &pSrcStr, unsigned &pcSrcSize, System::Word &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall ConvertStringFromUnicode(unsigned &pdwMode, unsigned dwEncoding, System::Word &pSrcStr, unsigned &pcSrcSize, System::Int8 &pDstStr, unsigned &pcDstSize) = 0 ;
	virtual HRESULT __stdcall ConvertStringReset(void) = 0 ;
	virtual HRESULT __stdcall GetRfc1766FromLcid(unsigned locale, /* out */ System::WideString &pbstrRfc1766) = 0 ;
	virtual HRESULT __stdcall GetLcidFromRfc1766(/* out */ unsigned &plocale, const System::WideString bstrRfc1766) = 0 ;
	virtual HRESULT __stdcall EnumRfc1766(System::Word LangId, /* out */ _di_IEnumRfc1766 &ppEnumRfc1766) = 0 ;
	virtual HRESULT __stdcall GetRfc1766Info(unsigned locale, System::Word LangId, /* out */ tagRFC1766INFO &pRfc1766Info) = 0 ;
	virtual HRESULT __stdcall CreateConvertCharset(unsigned uiSrcCodePage, unsigned uiDstCodePage, unsigned dwProperty, /* out */ _di_IMLangConvertCharset &ppMLangConvertCharset) = 0 ;
	virtual HRESULT __stdcall ConvertStringInIStream(unsigned &pdwMode, unsigned dwFlag, System::Word &lpFallBack, unsigned dwSrcEncoding, unsigned dwDstEncoding, const _di_ISequentialStream pstmIn, const _di_ISequentialStream pstmOut) = 0 ;
	virtual HRESULT __stdcall ConvertStringToUnicodeEx(unsigned &pdwMode, unsigned dwEncoding, System::Int8 &pSrcStr, unsigned &pcSrcSize, System::Word &pDstStr, unsigned &pcDstSize, unsigned dwFlag, System::Word &lpFallBack) = 0 ;
	virtual HRESULT __stdcall ConvertStringFromUnicodeEx(unsigned &pdwMode, unsigned dwEncoding, System::Word &pSrcStr, unsigned &pcSrcSize, System::Int8 &pDstStr, unsigned &pcDstSize, unsigned dwFlag, System::Word &lpFallBack) = 0 ;
	virtual HRESULT __stdcall DetectCodepageInIStream(unsigned dwFlag, unsigned dwPrefWinCodePage, const _di_ISequentialStream pstmIn, tagDetectEncodingInfo &lpEncoding, int &pnScores) = 0 ;
	virtual HRESULT __stdcall DetectInputCodepage(unsigned dwFlag, unsigned dwPrefWinCodePage, System::Int8 &pSrcStr, int &pcSrcSize, tagDetectEncodingInfo &lpEncoding, int &pnScores) = 0 ;
	virtual HRESULT __stdcall ValidateCodePage(unsigned uiCodePage, _RemotableHandle &hwnd) = 0 ;
	virtual HRESULT __stdcall GetCodePageDescription(unsigned uiCodePage, unsigned lcid, System::WideChar * lpWideCharStr, int cchWideChar) = 0 ;
	virtual HRESULT __stdcall IsCodePageInstallable(unsigned uiCodePage) = 0 ;
	virtual HRESULT __stdcall SetMimeDBSource(TMIMECONTF dwSource) = 0 ;
	virtual HRESULT __stdcall GetNumberOfScripts(/* out */ unsigned &pnScripts) = 0 ;
	virtual HRESULT __stdcall EnumScripts(unsigned dwFlags, System::Word LangId, /* out */ _di_IEnumScript &ppEnumScript) = 0 ;
	virtual HRESULT __stdcall ValidateCodePageEx(unsigned uiCodePage, _RemotableHandle &hwnd, unsigned dwfIODControl) = 0 ;
};

__interface  INTERFACE_UUID("{0C733A30-2A1C-11CE-ADE5-00AA0044773D}") ISequentialStream  : public System::IInterface 
{
	virtual HRESULT __stdcall RemoteRead(/* out */ System::Byte &pv, unsigned cb, /* out */ unsigned &pcbRead) = 0 ;
	virtual HRESULT __stdcall RemoteWrite(System::Byte &pv, unsigned cb, /* out */ unsigned &pcbWritten) = 0 ;
};

__interface  INTERFACE_UUID("{0000000C-0000-0000-C000-000000000046}") IStream  : public ISequentialStream 
{
	virtual HRESULT __stdcall RemoteSeek(const _LARGE_INTEGER dlibMove, unsigned dwOrigin, /* out */ _ULARGE_INTEGER &plibNewPosition) = 0 ;
	virtual HRESULT __stdcall SetSize(const _ULARGE_INTEGER libNewSize) = 0 ;
	virtual HRESULT __stdcall RemoteCopyTo(const _di_ISequentialStream pstm, const _ULARGE_INTEGER cb, /* out */ _ULARGE_INTEGER &pcbRead, /* out */ _ULARGE_INTEGER &pcbWritten) = 0 ;
	virtual HRESULT __stdcall Commit(unsigned grfCommitFlags) = 0 ;
	virtual HRESULT __stdcall Revert(void) = 0 ;
	virtual HRESULT __stdcall LockRegion(const _ULARGE_INTEGER libOffset, const _ULARGE_INTEGER cb, unsigned dwLockType) = 0 ;
	virtual HRESULT __stdcall UnlockRegion(const _ULARGE_INTEGER libOffset, const _ULARGE_INTEGER cb, unsigned dwLockType) = 0 ;
	virtual HRESULT __stdcall Stat(/* out */ tagSTATSTG &pstatstg, unsigned grfStatFlag) = 0 ;
	virtual HRESULT __stdcall Clone(/* out */ _di_ISequentialStream &ppstm) = 0 ;
};

__interface  INTERFACE_UUID("{359F3443-BD4A-11D0-B188-00AA0038C969}") IMLangCodePages  : public System::IInterface 
{
	virtual HRESULT __stdcall GetCharCodePages(System::Word chSrc, /* out */ unsigned &pdwCodePages) = 0 ;
	virtual HRESULT __stdcall GetStrCodePages(System::Word &pszSrc, int cchSrc, unsigned dwPriorityCodePages, /* out */ unsigned &pdwCodePages, /* out */ int &pcchCodePages) = 0 ;
	virtual HRESULT __stdcall CodePageToCodePages(unsigned uCodePage, /* out */ unsigned &pdwCodePages) = 0 ;
	virtual HRESULT __stdcall CodePagesToCodePage(unsigned dwCodePages, unsigned uDefaultCodePage, /* out */ unsigned &puCodePage) = 0 ;
};

__interface  INTERFACE_UUID("{359F3441-BD4A-11D0-B188-00AA0038C969}") IMLangFontLink  : public IMLangCodePages 
{
	virtual HRESULT __stdcall GetFontCodePages(_RemotableHandle &hDC, _RemotableHandle &hFont, /* out */ unsigned &pdwCodePages) = 0 ;
	virtual HRESULT __stdcall MapFont(_RemotableHandle &hDC, unsigned dwCodePages, _RemotableHandle &hSrcFont, /* out */ wireHFONT &phDestFont) = 0 ;
	virtual HRESULT __stdcall ReleaseFont(_RemotableHandle &hFont) = 0 ;
	virtual HRESULT __stdcall ResetFontMapping(void) = 0 ;
};

__interface  INTERFACE_UUID("{DCCFC162-2B38-11D2-B7EC-00C04F8F5D9A}") IMLangFontLink2  : public IMLangCodePages 
{
	virtual HRESULT __stdcall GetFontCodePages(_RemotableHandle &hDC, _RemotableHandle &hFont, /* out */ unsigned &pdwCodePages) = 0 ;
	virtual HRESULT __stdcall ReleaseFont(_RemotableHandle &hFont) = 0 ;
	virtual HRESULT __stdcall ResetFontMapping(void) = 0 ;
	virtual HRESULT __stdcall MapFont(_RemotableHandle &hDC, unsigned dwCodePages, System::Word chSrc, /* out */ wireHFONT &pFont) = 0 ;
	virtual HRESULT __stdcall GetFontUnicodeRanges(_RemotableHandle &hDC, unsigned &puiRanges, /* out */ tagUNICODERANGE &pUranges) = 0 ;
	virtual HRESULT __stdcall GetScriptFontInfo(System::Byte sid, unsigned dwFlags, unsigned &puiFonts, /* out */ tagSCRIPFONTINFO &pScriptFont) = 0 ;
	virtual HRESULT __stdcall CodePageToScriptID(unsigned uiCodePage, /* out */ System::Byte &pSid) = 0 ;
};

__interface  INTERFACE_UUID("{4E5868AB-B157-4623-9ACC-6A1D9CAEBE04}") IMultiLanguage3  : public IMultiLanguage2 
{
	virtual HRESULT __stdcall DetectOutboundCodePage(unsigned dwFlags, System::WideChar * lpWideCharStr, unsigned cchWideChar, unsigned &puiPreferredCodePages, unsigned nPreferredCodePages, unsigned &puiDetectedCodePages, unsigned &pnDetectedCodePages, System::Word &lpSpecialChar) = 0 ;
	virtual HRESULT __stdcall DetectOutboundCodePageInIStream(unsigned dwFlags, const _di_ISequentialStream pStrIn, unsigned &puiPreferredCodePages, unsigned nPreferredCodePages, unsigned &puiDetectedCodePages, unsigned &pnDetectedCodePages, System::Word &lpSpecialChar) = 0 ;
};

#pragma pack(push,4)
class PASCALIMPLEMENTATION CoCMLangString : public System::TObject
{
	typedef System::TObject inherited;
	
public:
	__classmethod _di_IMLangString __fastcall Create();
	__classmethod _di_IMLangString __fastcall CreateRemote(const System::UnicodeString MachineName);
public:
	/* TObject.Create */ inline __fastcall CoCMLangString(void) : System::TObject() { }
	/* TObject.Destroy */ inline __fastcall virtual ~CoCMLangString(void) { }
	
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TWMMLangString : public Vcl::Oleserver::TOleServer
{
	typedef Vcl::Oleserver::TOleServer inherited;
	
private:
	_di_IMLangString FIntf;
	_di_IMLangString __fastcall GetDefaultInterface(void);
	
protected:
	virtual void __fastcall InitServerData(void);
	
public:
	__fastcall virtual TWMMLangString(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMMLangString(void);
	virtual void __fastcall Connect(void);
	void __fastcall ConnectTo(_di_IMLangString svrIntf);
	virtual void __fastcall Disconnect(void);
	HRESULT __fastcall Sync(int fNoAccess);
	HRESULT __fastcall GetLength(/* out */ int &plLen);
	HRESULT __fastcall SetMLStr(int lDestPos, int lDestLen, const System::_di_IInterface pSrcMLStr, int lSrcPos, int lSrcLen);
	HRESULT __fastcall GetMLStr(int lSrcPos, int lSrcLen, const System::_di_IInterface pUnkOuter, unsigned dwClsContext, GUID &piid, /* out */ System::_di_IInterface &ppDestMLStr, /* out */ int &plDestPos, /* out */ int &plDestLen);
	__property _di_IMLangString DefaultInterface = {read=GetDefaultInterface};
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION CoCMLangConvertCharset : public System::TObject
{
	typedef System::TObject inherited;
	
public:
	__classmethod _di_IMLangConvertCharset __fastcall Create();
	__classmethod _di_IMLangConvertCharset __fastcall CreateRemote(const System::UnicodeString MachineName);
public:
	/* TObject.Create */ inline __fastcall CoCMLangConvertCharset(void) : System::TObject() { }
	/* TObject.Destroy */ inline __fastcall virtual ~CoCMLangConvertCharset(void) { }
	
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TWMMLangConvertCharset : public Vcl::Oleserver::TOleServer
{
	typedef Vcl::Oleserver::TOleServer inherited;
	
private:
	_di_IMLangConvertCharset FIntf;
	_di_IMLangConvertCharset __fastcall GetDefaultInterface(void);
	
protected:
	virtual void __fastcall InitServerData(void);
	
public:
	__fastcall virtual TWMMLangConvertCharset(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMMLangConvertCharset(void);
	virtual void __fastcall Connect(void);
	void __fastcall ConnectTo(_di_IMLangConvertCharset svrIntf);
	virtual void __fastcall Disconnect(void);
	HRESULT __fastcall Initialize(unsigned uiSrcCodePage, unsigned uiDstCodePage, unsigned dwProperty);
	HRESULT __fastcall GetSourceCodePage(/* out */ unsigned &puiSrcCodePage);
	HRESULT __fastcall GetDestinationCodePage(/* out */ unsigned &puiDstCodePage);
	HRESULT __fastcall GetProperty(/* out */ unsigned &pdwProperty);
	HRESULT __fastcall DoConversion(System::Byte &pSrcStr, unsigned &pcSrcSize, System::Byte &pDstStr, unsigned &pcDstSize);
	HRESULT __fastcall DoConversionToUnicode(System::Int8 &pSrcStr, unsigned &pcSrcSize, System::Word &pDstStr, unsigned &pcDstSize);
	HRESULT __fastcall DoConversionFromUnicode(System::Word &pSrcStr, unsigned &pcSrcSize, System::Int8 &pDstStr, unsigned &pcDstSize);
	__property _di_IMLangConvertCharset DefaultInterface = {read=GetDefaultInterface};
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION CoCMultiLanguage : public System::TObject
{
	typedef System::TObject inherited;
	
public:
	__classmethod _di_IMultiLanguage __fastcall Create();
	__classmethod _di_IMultiLanguage __fastcall CreateRemote(const System::UnicodeString MachineName);
public:
	/* TObject.Create */ inline __fastcall CoCMultiLanguage(void) : System::TObject() { }
	/* TObject.Destroy */ inline __fastcall virtual ~CoCMultiLanguage(void) { }
	
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TWMMultiLanguage : public Vcl::Oleserver::TOleServer
{
	typedef Vcl::Oleserver::TOleServer inherited;
	
private:
	_di_IMultiLanguage FIntf;
	_di_IMultiLanguage __fastcall GetDefaultInterface(void);
	
protected:
	virtual void __fastcall InitServerData(void);
	
public:
	__fastcall virtual TWMMultiLanguage(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMMultiLanguage(void);
	virtual void __fastcall Connect(void);
	void __fastcall ConnectTo(_di_IMultiLanguage svrIntf);
	virtual void __fastcall Disconnect(void);
	HRESULT __fastcall GetNumberOfCodePageInfo(/* out */ unsigned &pcCodePage);
	HRESULT __fastcall GetCodePageInfo(unsigned uiCodePage, /* out */ tagMIMECPINFO &pCodePageInfo);
	HRESULT __fastcall GetFamilyCodePage(unsigned uiCodePage, /* out */ unsigned &puiFamilyCodePage);
	HRESULT __fastcall EnumCodePages(unsigned grfFlags, /* out */ _di_IEnumCodePage &ppEnumCodePage);
	HRESULT __fastcall GetCharsetInfo(const System::WideString Charset, /* out */ tagMIMECSETINFO &pCharsetInfo);
	HRESULT __fastcall IsConvertible(unsigned dwSrcEncoding, unsigned dwDstEncoding);
	HRESULT __fastcall ConvertString(unsigned &pdwMode, unsigned dwSrcEncoding, unsigned dwDstEncoding, System::Byte &pSrcStr, unsigned &pcSrcSize, System::Byte &pDstStr, unsigned &pcDstSize);
	HRESULT __fastcall ConvertStringToUnicode(unsigned &pdwMode, unsigned dwEncoding, System::Int8 &pSrcStr, unsigned &pcSrcSize, System::Word &pDstStr, unsigned &pcDstSize);
	HRESULT __fastcall ConvertStringFromUnicode(unsigned &pdwMode, unsigned dwEncoding, System::Word &pSrcStr, unsigned &pcSrcSize, System::Int8 &pDstStr, unsigned &pcDstSize);
	HRESULT __fastcall ConvertStringReset(void);
	HRESULT __fastcall GetRfc1766FromLcid(unsigned locale, /* out */ System::WideString &pbstrRfc1766);
	HRESULT __fastcall GetLcidFromRfc1766(/* out */ unsigned &plocale, const System::WideString bstrRfc1766);
	HRESULT __fastcall EnumRfc1766(/* out */ _di_IEnumRfc1766 &ppEnumRfc1766);
	HRESULT __fastcall GetRfc1766Info(unsigned locale, /* out */ tagRFC1766INFO &pRfc1766Info);
	HRESULT __fastcall CreateConvertCharset(unsigned uiSrcCodePage, unsigned uiDstCodePage, unsigned dwProperty, /* out */ _di_IMLangConvertCharset &ppMLangConvertCharset);
	__property _di_IMultiLanguage DefaultInterface = {read=GetDefaultInterface};
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 MultiLanguageMajorVersion = System::Int8(0x0);
static const System::Int8 MultiLanguageMinorVersion = System::Int8(0x2);
static const System::Int8 MAX_MIMECP_NAME = System::Int8(0x40);
static const System::Int8 MAX_MIMECSET_NAME = System::Int8(0x32);
static const System::Int8 MAX_SCRIPT_NAME = System::Int8(0x30);
static const System::Int8 MAX_SCRIPTFONT_NAME = System::Int8(0x20);
static const System::Int8 MAX_MIMEFACE_NAME = System::Int8(0x20);
static const System::Int8 MAX_RFC1766_NAME = System::Int8(0x6);
static const System::Int8 MAX_LOCALE_NAME = System::Int8(0x20);
extern DELPHI_PACKAGE GUID LIBID_MultiLanguage;
extern DELPHI_PACKAGE GUID IID_IMLangStringBufW;
extern DELPHI_PACKAGE GUID IID_IMLangStringBufA;
extern DELPHI_PACKAGE GUID IID_IMLangString;
extern DELPHI_PACKAGE GUID IID_IMLangStringWStr;
extern DELPHI_PACKAGE GUID IID_IMLangStringAStr;
extern DELPHI_PACKAGE GUID CLASS_CMLangString;
extern DELPHI_PACKAGE GUID IID_IMLangLineBreakConsole;
extern DELPHI_PACKAGE GUID IID_IEnumCodePage;
extern DELPHI_PACKAGE GUID IID_IEnumRfc1766;
extern DELPHI_PACKAGE GUID IID_IEnumScript;
extern DELPHI_PACKAGE GUID IID_IMLangConvertCharset;
extern DELPHI_PACKAGE GUID CLASS_CMLangConvertCharset;
extern DELPHI_PACKAGE GUID IID_IMultiLanguage;
extern DELPHI_PACKAGE GUID IID_IMultiLanguage2;
extern DELPHI_PACKAGE GUID IID_ISequentialStream;
extern DELPHI_PACKAGE GUID IID_IStream;
extern DELPHI_PACKAGE GUID IID_IMLangCodePages;
extern DELPHI_PACKAGE GUID IID_IMLangFontLink;
extern DELPHI_PACKAGE GUID IID_IMLangFontLink2;
extern DELPHI_PACKAGE GUID IID_IMultiLanguage3;
extern DELPHI_PACKAGE GUID CLASS_CMultiLanguage;
}	/* namespace Wmmultilanguage */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMMULTILANGUAGE)
using namespace Wmmultilanguage;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmmultilanguageHPP
