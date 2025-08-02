// CodeGear C++Builder
// Copyright (c) 1995, 2017 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMUtils.pas' rev: 32.00 (Windows)

#ifndef WmutilsHPP
#define WmutilsHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <System.Variants.hpp>
#include <Winapi.Windows.hpp>
#include <System.SysUtils.hpp>
#include <Winapi.ActiveX.hpp>
#include <System.Classes.hpp>
#include <Winapi.MMSystem.hpp>
#include <Winapi.DirectShow9.hpp>
#include <Winapi.WMF9.hpp>
#include <Winapi.DirectDraw.hpp>
#include <Winapi.DxDiag.hpp>
#include <Winapi.Messages.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Graphics.hpp>
#include <Winapi.WinSock.hpp>
#include <System.Types.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmutils
{
//-- forward type declarations -----------------------------------------------
__interface IDivXFilterInterface;
typedef System::DelphiInterface<IDivXFilterInterface> _di_IDivXFilterInterface;
__interface ISonyBasicTimecode;
typedef System::DelphiInterface<ISonyBasicTimecode> _di_ISonyBasicTimecode;
struct TGSVideoParams;
struct TGSVideoConformingParams;
__interface IGSVideoConfirming;
typedef System::DelphiInterface<IGSVideoConfirming> _di_IGSVideoConfirming;
struct TGSAudioParams;
struct TGSAudioConformingParams;
struct TGSAudioParams2;
struct TGSAudioConformingParams2;
__interface IGSAudioConfirming;
typedef System::DelphiInterface<IGSAudioConfirming> _di_IGSAudioConfirming;
__interface IGSAudioConfirming2;
typedef System::DelphiInterface<IGSAudioConfirming2> _di_IGSAudioConfirming2;
__interface IMLAudioMixer;
typedef System::DelphiInterface<IMLAudioMixer> _di_IMLAudioMixer;
__interface IAudioMixer;
typedef System::DelphiInterface<IAudioMixer> _di_IAudioMixer;
struct TVORBISFORMAT;
struct TWMDVDTimecode;
struct TSquareFrameFormat;
class DELPHICLASS EDirectShowException;
class DELPHICLASS EWMToolException;
struct TFilCatNode;
class DELPHICLASS TSysDevEnum;
struct TMixerInfo;
class DELPHICLASS TMixerDevEnum;
struct TWaveInInfo;
class DELPHICLASS TWaveInDevEnum;
class DELPHICLASS TFilterList;
class DELPHICLASS TPinList;
class DELPHICLASS TMediaType;
class DELPHICLASS TEnumMediaType;
class DELPHICLASS TPersistentMemory;
class DELPHICLASS TBaseFilter;
class DELPHICLASS TPointerList;
__interface IDxDiagProvider;
typedef System::DelphiInterface<IDxDiagProvider> _di_IDxDiagProvider;
__interface IDxDiagContainer;
typedef System::DelphiInterface<IDxDiagContainer> _di_IDxDiagContainer;
class DELPHICLASS TMediaBuffer;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TFrameTypes : unsigned char { ftProgressive, ftTopFF, ftBottomFF };

__interface  INTERFACE_UUID("{D132EE97-3E38-4030-8B17-59163B30A1F5}") IDivXFilterInterface  : public System::IInterface 
{
	virtual HRESULT __stdcall get_PPLevel(/* out */ int &PPLevel) = 0 ;
	virtual HRESULT __stdcall put_PPLevel(int PPLevel) = 0 ;
	virtual HRESULT __stdcall put_DefaultPPLevel(void) = 0 ;
	virtual HRESULT __stdcall put_MaxDelayAllowed(int maxdelayallowed) = 0 ;
	virtual HRESULT __stdcall put_Brightness(int brightness) = 0 ;
	virtual HRESULT __stdcall put_Contrast(int contrast) = 0 ;
	virtual HRESULT __stdcall put_Saturation(int saturation) = 0 ;
	virtual HRESULT __stdcall get_MaxDelayAllowed(/* out */ int &maxdelayallowed) = 0 ;
	virtual HRESULT __stdcall get_Brightness(/* out */ int &brightness) = 0 ;
	virtual HRESULT __stdcall get_Contrast(/* out */ int &contrast) = 0 ;
	virtual HRESULT __stdcall get_Saturation(/* out */ int &saturation) = 0 ;
	virtual HRESULT __stdcall put_AspectRatio(int x, int y) = 0 ;
	virtual HRESULT __stdcall get_AspectRatio(/* out */ int &x, /* out */ int &y) = 0 ;
};

__interface  INTERFACE_UUID("{A7A6312B-2E1F-4CD6-A728-B3C92C15EF5D}") ISonyBasicTimecode  : public System::IInterface 
{
	virtual HRESULT __stdcall GetConnectionTimecode(/* out */ tagTIMECODE_SAMPLE &pTimecodeSample) = 0 ;
	virtual HRESULT __stdcall GetCurrentTimecode(/* out */ tagTIMECODE_SAMPLE &pTimecodeSample) = 0 ;
	virtual HRESULT __stdcall get_Timecode(/* out */ tagTIMECODE_SAMPLE &pTimecodeSample) = 0 ;
	virtual HRESULT __stdcall getTimecodeString(/* out */ System::WideChar * &pTimecodeString) = 0 ;
};

enum DECLSPEC_DENUM TGSSpeedChangeAlgorithms : unsigned char { saDropNCopy, saBlend };

enum DECLSPEC_DENUM TGSResizeMethods : unsigned char { rmStretch, rmInscribe, rmCircumscribe };

enum DECLSPEC_DENUM TGSResizeAlgorithms : unsigned char { raLanczos, raBicubic, raBilinear };

enum DECLSPEC_DENUM TGSDeinterlaceAlgorithms : unsigned char { daBlend, daCAVT };

struct DECLSPEC_DRECORD TGSVideoParams
{
public:
	int Width;
	int Height;
	int AspectX;
	int AspectY;
	__int64 FrameDuration;
	int Interlaced;
	int TopFieldFirst;
	int BottomUp;
	System::Types::TRect Region;
};


typedef TGSVideoParams *PGSVideoParams;

struct DECLSPEC_DRECORD TGSVideoConformingParams
{
public:
	TGSVideoParams VideoParams;
	int UseSize;
	int UseRegion;
	int UseAspect;
	TGSResizeMethods ResizeMethods;
	TGSResizeAlgorithms ResizeAlgorithms;
	int UseFrameDuration;
	TGSSpeedChangeAlgorithms SpeedChangeAlgorithms;
	int UseInterlaced;
	TGSDeinterlaceAlgorithms DeinterlaceAlgorithms;
	int UseVideoInfo2;
	int EnableRGB32Output;
	int EnableRGB24Output;
	int EnableYV12Output;
	int EnableYUY2Output;
};


typedef TGSVideoConformingParams *PGSVideoConformingParams;

__interface  INTERFACE_UUID("{0E4071DD-534E-416E-A5D0-3733CCEC9C43}") IGSVideoConfirming  : public System::IInterface 
{
	virtual HRESULT __stdcall SetInputParamsForcing(PGSVideoConformingParams pParams) = 0 ;
	virtual HRESULT __stdcall GetInputParamsForcing(/* out */ TGSVideoConformingParams &pParams) = 0 ;
	virtual HRESULT __stdcall SetParams(PGSVideoConformingParams pParams) = 0 ;
	virtual HRESULT __stdcall GetParams(/* out */ TGSVideoConformingParams &pParams) = 0 ;
	virtual HRESULT __stdcall GetInputVideoParams(/* out */ TGSVideoParams &pParams) = 0 ;
};

enum DECLSPEC_DENUM TGSMixerModes : unsigned char { mmAsIs, mmCustom };

struct DECLSPEC_DRECORD TGSAudioParams
{
public:
	int SampleRate;
	int ChannelsCount;
};


typedef TGSAudioParams *PGSAudioParams;

struct DECLSPEC_DRECORD TGSAudioConformingParams
{
public:
	TGSAudioParams Params;
	int UseSampleRate;
	int UseChannelsCount;
	TGSMixerModes MixerMode;
};


typedef TGSAudioConformingParams *PGSAudioConformingParams;

enum DECLSPEC_DENUM TGSBitsPerSampleFormats : unsigned char { bpsf8Integer = 0x1, bpsf16Integer, bpsf24Integer = 0x4, bpsf32Integer = 0x8, bpsf32Float = 0x10 };

struct DECLSPEC_DRECORD TGSAudioParams2
{
public:
	int SampleRate;
	int ChannelsCount;
	TGSBitsPerSampleFormats Format;
};


typedef TGSAudioParams2 *PGSAudioParams2;

struct DECLSPEC_DRECORD TGSAudioConformingParams2
{
public:
	TGSAudioParams2 Params;
	int UseSampleRate;
	int UseChannelsCount;
	int UseFormat;
	TGSMixerModes MixerMode;
	int AllowedInputFormats;
};


typedef TGSAudioConformingParams2 *PGSAudioConformingParams2;

__interface  INTERFACE_UUID("{2B91F6BD-7CCB-467F-B650-72838761DF71}") IGSAudioConfirming  : public System::IInterface 
{
	virtual HRESULT __stdcall SetParams(PGSAudioConformingParams pParams) = 0 ;
	virtual HRESULT __stdcall GetParams(/* out */ TGSAudioConformingParams &pParams) = 0 ;
	virtual HRESULT __stdcall GetInputAudioParams(/* out */ TGSAudioParams &pParams) = 0 ;
	virtual HRESULT __stdcall SetMatrix(int OutChannelIndex, int InChannelIndex, double pValue) = 0 ;
	virtual HRESULT __stdcall GetMatrix(int OutChannelIndex, int InChannelIndex, /* out */ double &pValue) = 0 ;
};

__interface  INTERFACE_UUID("{D4BB55EC-81CC-4765-A939-F4F85E729A0B}") IGSAudioConfirming2  : public IGSAudioConfirming 
{
	virtual HRESULT __stdcall SetParams2(PGSAudioConformingParams2 pParams2) = 0 ;
	virtual HRESULT __stdcall GetParams2(/* out */ TGSAudioConformingParams2 &pParams2) = 0 ;
	virtual HRESULT __stdcall GetInputAudioParams2(/* out */ TGSAudioParams2 &pParams) = 0 ;
};

enum DECLSPEC_DENUM TMLAudioMixerMode : unsigned char { AM_STEREO_TO_STEREO, AM_MONO_TO_STEREO, AM_MONO_TO_MONO, AM_CUSTOM };

__interface  INTERFACE_UUID("{2F20BB48-8D2B-4D09-AC15-0ACC8DDE8BD5}") IMLAudioMixer  : public System::IInterface 
{
	virtual HRESULT __stdcall SetMode(TMLAudioMixerMode eMode) = 0 ;
	virtual HRESULT __stdcall GetMode(/* out */ TMLAudioMixerMode &eMode) = 0 ;
	virtual HRESULT __stdcall GetInputPinCount(/* out */ int &pnCount) = 0 ;
	virtual HRESULT __stdcall GetOutputPinCount(/* out */ int &pnCount) = 0 ;
	virtual HRESULT __stdcall QueryInputPinConnected(int nInputPin, /* out */ bool &pbConnected) = 0 ;
	virtual HRESULT __stdcall QueryOutputPinConnected(int nOutputPin, /* out */ bool &pbConnected) = 0 ;
	virtual HRESULT __stdcall GetOutputChannels(int nOutputPin, /* out */ int &pnChannels, /* out */ int &pnChannelMask, /* out */ int &pnFrequency, /* out */ int &pnBitsPerSample) = 0 ;
	virtual HRESULT __stdcall SetOutputChannels(int nOutputPin, int pnChannels, int pnChannelMask, int pnFrequency, int pnBitsPerSample) = 0 ;
	virtual HRESULT __stdcall GetInputChannels(int nInputPin, /* out */ int &pnChannels, /* out */ int &pnChannelMask, /* out */ int &pnFrequency, /* out */ int &pnBitsPerSample) = 0 ;
	virtual HRESULT __stdcall GetGain(int nInputPin, int nInputChannel, int nOutputPin, int nOutputChannel, /* out */ double &dblGain) = 0 ;
	virtual HRESULT __stdcall SetGain(int nInputPin, int nInputChannel, int nOutputPin, int nOutputChannel, double dblGain) = 0 ;
	virtual HRESULT __stdcall SetRangeCompression(int nOutputPin, int nOutputChannel, double dblThreshold, double dblRatio) = 0 ;
	virtual HRESULT __stdcall GetRangeCompression(int nOutputPin, int nOutputChannel, /* out */ double &dblThreshold, /* out */ double &dblRatio) = 0 ;
	virtual HRESULT __stdcall SetEOSUsage(bool bWaitAll) = 0 ;
	virtual HRESULT __stdcall GetEOSUsage(/* out */ bool &bWaitAll) = 0 ;
	virtual HRESULT __stdcall SetDelay(int nDelay) = 0 ;
	virtual HRESULT __stdcall GetDelay(/* out */ int &pnDelay) = 0 ;
	virtual HRESULT __stdcall FillGaps(bool bFill, int nMasterPin) = 0 ;
	virtual HRESULT __stdcall IsGapsFilling(/* out */ bool &bFill, /* out */ int &nMasterPin) = 0 ;
};

enum DECLSPEC_DENUM TAudioMixerDefaultMode : unsigned char { DM_MONO, DM_STEREO, DM_5_1, DM_7_1, DM_CUSTOM };

__interface  INTERFACE_UUID("{67F96898-3B42-4599-90C6-9B237C9D43D7}") IAudioMixer  : public System::IInterface 
{
	virtual HRESULT __stdcall SetPassthru(bool Passthru) = 0 ;
	virtual HRESULT __stdcall GetPassthru(/* out */ bool &Passthru) = 0 ;
	virtual HRESULT __stdcall SetDefaultMode(TAudioMixerDefaultMode DefaultMode) = 0 ;
	virtual HRESULT __stdcall GetDefaultMode(/* out */ TAudioMixerDefaultMode &DefaultMode) = 0 ;
	virtual HRESULT __stdcall GetInputCount(/* out */ int &Pins) = 0 ;
	virtual HRESULT __stdcall GetInputChannels(int PinNum, /* out */ System::Word &Channels) = 0 ;
	virtual HRESULT __stdcall QueryInputConnected(int PinNum, /* out */ bool &Connected) = 0 ;
	virtual HRESULT __stdcall GetOutputCount(/* out */ int &Pins) = 0 ;
	virtual HRESULT __stdcall SetOutputChannels(System::Word PinNum, System::Word Channels) = 0 ;
	virtual HRESULT __stdcall GetOutputChannels(int PinNum, /* out */ System::Word &Channels) = 0 ;
	virtual HRESULT __stdcall SetOutputSampleRate(unsigned PinNum, unsigned SampleRate) = 0 ;
	virtual HRESULT __stdcall GetOutputSampleRate(int PinNum, /* out */ unsigned &SampleRate) = 0 ;
	virtual HRESULT __stdcall SetOutputBits(System::Word PinNum, System::Word Bits) = 0 ;
	virtual HRESULT __stdcall GetOutputBits(int PinNum, /* out */ System::Word &Bits) = 0 ;
	virtual HRESULT __stdcall QueryOutputConnected(int PinNum, /* out */ bool &Connected) = 0 ;
	virtual HRESULT __stdcall SetGain(int InPinNum, int InChannelNum, int OutPinNum, int OutCahnnelNum, double Gain) = 0 ;
	virtual HRESULT __stdcall GetGain(int InPinNum, int InChannelNum, int OutPinNum, int OutCahnnelNum, /* out */ double &Gain) = 0 ;
	virtual HRESULT __stdcall SetRangeCompression(int PinNum, int ChannelNum, double Threshold, double Ratio) = 0 ;
	virtual HRESULT __stdcall GetRangeCompression(int PinNum, int ChannelNum, /* out */ double &Threshold, /* out */ double &Ratio) = 0 ;
	virtual HRESULT __stdcall SetWaitAllEOS(bool WaitAll) = 0 ;
	virtual HRESULT __stdcall GetWaitAllEOS(/* out */ bool &WaitAll) = 0 ;
	virtual HRESULT __stdcall SetDelay(bool DontCorecctDelay, System::Word Delay) = 0 ;
	virtual HRESULT __stdcall GetDelay(/* out */ bool &DontCorecctDelay, /* out */ System::Word &Delay) = 0 ;
	virtual HRESULT __stdcall SetFillGaps(bool Fill, int MasterPinNum) = 0 ;
	virtual HRESULT __stdcall GetFillGaps(/* out */ bool &Fill, /* out */ int &MasterPinNum) = 0 ;
};

struct DECLSPEC_DRECORD TVORBISFORMAT
{
public:
	System::Word nChannels;
	unsigned nSamplesPerSec;
	unsigned nMinBitsPerSec;
	unsigned nAvgBitsPerSec;
	unsigned nMaxBitsPerSec;
	double fQuality;
};


enum DECLSPEC_DENUM TWMProfiles8 : unsigned char { wmp_V80_255VideoPDA, wmp_V80_150VideoPDA, wmp_V80_28856VideoMBR, wmp_V80_100768VideoMBR, wmp_V80_288100VideoMBR, wmp_V80_288Video, wmp_V80_56Video, wmp_V80_100Video, wmp_V80_256Video, wmp_V80_384Video, wmp_V80_768Video, wmp_V80_700NTSCVideo, wmp_V80_1400NTSCVideo, wmp_V80_384PALVideo, wmp_V80_700PALVideo, wmp_V80_288MonoAudio, wmp_V80_288StereoAudio, wmp_V80_32StereoAudio, wmp_V80_48StereoAudio, wmp_V80_64StereoAudio, wmp_V80_96StereoAudio, wmp_V80_128StereoAudio, wmp_V80_288VideoOnly, wmp_V80_56VideoOnly, wmp_V80_FAIRVBRVideo, wmp_V80_HIGHVBRVideo, wmp_V80_BESTVBRVideo };

typedef System::StaticArray<System::UnicodeString, 27> Wmutils__1;

struct DECLSPEC_DRECORD TWMDVDTimecode
{
public:
	System::Byte Hours1;
	System::Byte Hours10;
	System::Byte Minutes1;
	System::Byte Minutes10;
	System::Byte Seconds1;
	System::Byte Seconds10;
	System::Byte Frames1;
	System::Byte Frames10;
	System::Byte FrameRateCode;
};


enum DECLSPEC_DENUM TPropertyPage : unsigned char { ppDefault, ppVFWCapDisplay, ppVFWCapFormat, ppVFWCapSource, ppVFWCompConfig, ppVFWCompAbout };

enum DECLSPEC_DENUM TSquareFrameSize : unsigned char { SF_601_NTSC_4x3, SF_601_NTSC_16x9, SF_DV_NTSC_4x3, SF_DV_NTSC_16x9, SF_601_DV_PAL_4x3, SF_601_DV_PAL_16x9, SF_720, SF_1080, SF_2K, SF_4K };

struct DECLSPEC_DRECORD TSquareFrameFormat
{
public:
	TSquareFrameSize FrameSize;
	System::Word Width;
	System::Word Height;
};


typedef System::StaticArray<System::UnicodeString, 10> Wmutils__2;

#pragma pack(push,4)
class PASCALIMPLEMENTATION EDirectShowException : public System::Sysutils::Exception
{
	typedef System::Sysutils::Exception inherited;
	
public:
	int ErrorCode;
public:
	/* Exception.Create */ inline __fastcall EDirectShowException(const System::UnicodeString Msg) : System::Sysutils::Exception(Msg) { }
	/* Exception.CreateFmt */ inline __fastcall EDirectShowException(const System::UnicodeString Msg, const System::TVarRec *Args, const int Args_High) : System::Sysutils::Exception(Msg, Args, Args_High) { }
	/* Exception.CreateRes */ inline __fastcall EDirectShowException(NativeUInt Ident)/* overload */ : System::Sysutils::Exception(Ident) { }
	/* Exception.CreateRes */ inline __fastcall EDirectShowException(System::PResStringRec ResStringRec)/* overload */ : System::Sysutils::Exception(ResStringRec) { }
	/* Exception.CreateResFmt */ inline __fastcall EDirectShowException(NativeUInt Ident, const System::TVarRec *Args, const int Args_High)/* overload */ : System::Sysutils::Exception(Ident, Args, Args_High) { }
	/* Exception.CreateResFmt */ inline __fastcall EDirectShowException(System::PResStringRec ResStringRec, const System::TVarRec *Args, const int Args_High)/* overload */ : System::Sysutils::Exception(ResStringRec, Args, Args_High) { }
	/* Exception.CreateHelp */ inline __fastcall EDirectShowException(const System::UnicodeString Msg, int AHelpContext) : System::Sysutils::Exception(Msg, AHelpContext) { }
	/* Exception.CreateFmtHelp */ inline __fastcall EDirectShowException(const System::UnicodeString Msg, const System::TVarRec *Args, const int Args_High, int AHelpContext) : System::Sysutils::Exception(Msg, Args, Args_High, AHelpContext) { }
	/* Exception.CreateResHelp */ inline __fastcall EDirectShowException(NativeUInt Ident, int AHelpContext)/* overload */ : System::Sysutils::Exception(Ident, AHelpContext) { }
	/* Exception.CreateResHelp */ inline __fastcall EDirectShowException(System::PResStringRec ResStringRec, int AHelpContext)/* overload */ : System::Sysutils::Exception(ResStringRec, AHelpContext) { }
	/* Exception.CreateResFmtHelp */ inline __fastcall EDirectShowException(System::PResStringRec ResStringRec, const System::TVarRec *Args, const int Args_High, int AHelpContext)/* overload */ : System::Sysutils::Exception(ResStringRec, Args, Args_High, AHelpContext) { }
	/* Exception.CreateResFmtHelp */ inline __fastcall EDirectShowException(NativeUInt Ident, const System::TVarRec *Args, const int Args_High, int AHelpContext)/* overload */ : System::Sysutils::Exception(Ident, Args, Args_High, AHelpContext) { }
	/* Exception.Destroy */ inline __fastcall virtual ~EDirectShowException(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION EWMToolException : public System::Sysutils::Exception
{
	typedef System::Sysutils::Exception inherited;
	
public:
	int ErrorCode;
public:
	/* Exception.Create */ inline __fastcall EWMToolException(const System::UnicodeString Msg) : System::Sysutils::Exception(Msg) { }
	/* Exception.CreateFmt */ inline __fastcall EWMToolException(const System::UnicodeString Msg, const System::TVarRec *Args, const int Args_High) : System::Sysutils::Exception(Msg, Args, Args_High) { }
	/* Exception.CreateRes */ inline __fastcall EWMToolException(NativeUInt Ident)/* overload */ : System::Sysutils::Exception(Ident) { }
	/* Exception.CreateRes */ inline __fastcall EWMToolException(System::PResStringRec ResStringRec)/* overload */ : System::Sysutils::Exception(ResStringRec) { }
	/* Exception.CreateResFmt */ inline __fastcall EWMToolException(NativeUInt Ident, const System::TVarRec *Args, const int Args_High)/* overload */ : System::Sysutils::Exception(Ident, Args, Args_High) { }
	/* Exception.CreateResFmt */ inline __fastcall EWMToolException(System::PResStringRec ResStringRec, const System::TVarRec *Args, const int Args_High)/* overload */ : System::Sysutils::Exception(ResStringRec, Args, Args_High) { }
	/* Exception.CreateHelp */ inline __fastcall EWMToolException(const System::UnicodeString Msg, int AHelpContext) : System::Sysutils::Exception(Msg, AHelpContext) { }
	/* Exception.CreateFmtHelp */ inline __fastcall EWMToolException(const System::UnicodeString Msg, const System::TVarRec *Args, const int Args_High, int AHelpContext) : System::Sysutils::Exception(Msg, Args, Args_High, AHelpContext) { }
	/* Exception.CreateResHelp */ inline __fastcall EWMToolException(NativeUInt Ident, int AHelpContext)/* overload */ : System::Sysutils::Exception(Ident, AHelpContext) { }
	/* Exception.CreateResHelp */ inline __fastcall EWMToolException(System::PResStringRec ResStringRec, int AHelpContext)/* overload */ : System::Sysutils::Exception(ResStringRec, AHelpContext) { }
	/* Exception.CreateResFmtHelp */ inline __fastcall EWMToolException(System::PResStringRec ResStringRec, const System::TVarRec *Args, const int Args_High, int AHelpContext)/* overload */ : System::Sysutils::Exception(ResStringRec, Args, Args_High, AHelpContext) { }
	/* Exception.CreateResFmtHelp */ inline __fastcall EWMToolException(NativeUInt Ident, const System::TVarRec *Args, const int Args_High, int AHelpContext)/* overload */ : System::Sysutils::Exception(Ident, Args, Args_High, AHelpContext) { }
	/* Exception.Destroy */ inline __fastcall virtual ~EWMToolException(void) { }
	
};

#pragma pack(pop)

typedef TFilCatNode *PFilCatNode;

struct DECLSPEC_DRECORD TFilCatNode
{
public:
	System::ShortString FriendlyName;
	GUID CLSID;
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TSysDevEnum : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	GUID FGUID;
	System::Classes::TList* FCategories;
	System::Classes::TList* FFilters;
	TFilCatNode *ACategory;
	void __fastcall GetCat(System::Classes::TList* catlist, const GUID &CatGUID);
	int __fastcall GetCountCategories(void);
	int __fastcall GetCountFilters(void);
	TFilCatNode __fastcall GetCategory(int item);
	TFilCatNode __fastcall GetFilter(int item);
	
public:
	void __fastcall SelectGUIDCategory(const GUID &GUID);
	void __fastcall SelectIndexCategory(int index);
	__property int CountCategories = {read=GetCountCategories, nodefault};
	__property int CountFilters = {read=GetCountFilters, nodefault};
	__property TFilCatNode Categories[int item] = {read=GetCategory};
	__property TFilCatNode Filters[int item] = {read=GetFilter};
	int __fastcall FilterIndexOfFriendlyName(const System::UnicodeString FriendlyName);
	_di_IBaseFilter __fastcall GetBaseFilter(int index)/* overload */;
	_di_IBaseFilter __fastcall GetBaseFilter(const GUID &GUID)/* overload */;
	_di_IMoniker __fastcall GetMoniker(int index);
	__fastcall TSysDevEnum(void)/* overload */;
	__fastcall TSysDevEnum(const GUID &guid)/* overload */;
	__fastcall virtual ~TSysDevEnum(void);
};

#pragma pack(pop)

typedef TMixerInfo *PMixerInfo;

struct DECLSPEC_DRECORD TMixerInfo
{
public:
	System::Word ManufactureID;
	System::Word ProductID;
	unsigned DriverVersion;
	System::ShortString ProductName;
	unsigned SupportBits;
	unsigned DestinationsCount;
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TMixerDevEnum : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	System::Classes::TList* FMixerInfos;
	int __fastcall GetCount(void);
	PMixerInfo __fastcall GetMixerInfo(int Item);
	void __fastcall SetMixerInfoList(System::Classes::TList* MixerInfoList);
	
public:
	__fastcall TMixerDevEnum(void)/* overload */;
	__fastcall virtual ~TMixerDevEnum(void);
	__property int Count = {read=GetCount, nodefault};
	__property PMixerInfo Items[int Item] = {read=GetMixerInfo};
};

#pragma pack(pop)

typedef TWaveInInfo *PWaveInInfo;

struct DECLSPEC_DRECORD TWaveInInfo
{
public:
	System::Word ManufactureID;
	System::Word ProductID;
	unsigned DriverVersion;
	System::ShortString ProductName;
	unsigned SupportFormat;
	System::Word Channels;
	System::Word Reserved1;
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TWaveInDevEnum : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	System::Classes::TList* FWaveInInfos;
	int __fastcall GetCount(void);
	PWaveInInfo __fastcall GetWaveInInfo(int Item);
	void __fastcall SetWaveInInfoList(System::Classes::TList* WaveInInfoList);
	
public:
	__fastcall TWaveInDevEnum(void)/* overload */;
	__fastcall virtual ~TWaveInDevEnum(void);
	__property int Count = {read=GetCount, nodefault};
	__property PWaveInInfo Items[int Item] = {read=GetWaveInInfo};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TFilterList : public System::Classes::TInterfaceList
{
	typedef System::Classes::TInterfaceList inherited;
	
public:
	_di_IBaseFilter operator[](int Index) { return this->Items[Index]; }
	
private:
	_di_IFilterGraph Graph;
	_di_IBaseFilter __fastcall GetFilter(int Index);
	void __fastcall PutFilter(int Index, _di_IBaseFilter Item);
	_FilterInfo __fastcall GetFilterInfo(int index);
	
public:
	__fastcall TFilterList(_di_IFilterGraph FilterGraph)/* overload */;
	__fastcall virtual ~TFilterList(void);
	void __fastcall Update(void);
	void __fastcall Assign(_di_IFilterGraph FilterGraph);
	HIDESBASE _di_IBaseFilter __fastcall First(void);
	HIDESBASE int __fastcall IndexOf(_di_IBaseFilter Item);
	HIDESBASE int __fastcall Add(_di_IBaseFilter Item);
	HIDESBASE void __fastcall Insert(int Index, _di_IBaseFilter Item);
	HIDESBASE _di_IBaseFilter __fastcall Last(void);
	HIDESBASE int __fastcall Remove(_di_IBaseFilter Item);
	__property _di_IBaseFilter Items[int Index] = {read=GetFilter, write=PutFilter/*, default*/};
	__property _FilterInfo FilterInfo[int Index] = {read=GetFilterInfo};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TPinList : public System::Classes::TInterfaceList
{
	typedef System::Classes::TInterfaceList inherited;
	
public:
	_di_IPin operator[](int Index) { return this->Items[Index]; }
	
private:
	_di_IBaseFilter Filter;
	_di_IPin __fastcall GetPin(int Index);
	void __fastcall PutPin(int Index, _di_IPin Item);
	_PinInfo __fastcall GetPinInfo(int index);
	bool __fastcall GetConnected(int Index);
	
public:
	__fastcall TPinList(_di_IBaseFilter BaseFilter)/* overload */;
	__fastcall virtual ~TPinList(void);
	void __fastcall Update(void);
	void __fastcall Assign(_di_IBaseFilter BaseFilter);
	HIDESBASE _di_IPin __fastcall First(void);
	HIDESBASE int __fastcall IndexOf(_di_IPin Item);
	HIDESBASE int __fastcall Add(_di_IPin Item);
	HIDESBASE void __fastcall Insert(int Index, _di_IPin Item);
	HIDESBASE _di_IPin __fastcall Last(void);
	HIDESBASE int __fastcall Remove(_di_IPin Item);
	__property _di_IPin Items[int Index] = {read=GetPin, write=PutPin/*, default*/};
	__property _PinInfo PinInfo[int Index] = {read=GetPinInfo};
	__property bool Connected[int Index] = {read=GetConnected};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TMediaType : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	GUID __fastcall GetMajorType(void);
	void __fastcall SetMajorType(const GUID &MT);
	GUID __fastcall GetSubType(void);
	void __fastcall SetSubType(const GUID &ST);
	void __fastcall SetFormatType(const GUID &GUID);
	GUID __fastcall GetFormatType(void);
	void __fastcall ReadData(System::Classes::TStream* Stream);
	void __fastcall WriteData(System::Classes::TStream* Stream);
	
protected:
	virtual void __fastcall DefineProperties(System::Classes::TFiler* Filer);
	
public:
	_AMMediaType *AMMediaType;
	__fastcall virtual ~TMediaType(void);
	__fastcall TMediaType(void)/* overload */;
	__fastcall TMediaType(const GUID &majortype)/* overload */;
	__fastcall TMediaType(Winapi::Directshow9::PAMMediaType mediatype)/* overload */;
	__fastcall TMediaType(TMediaType* MTClass)/* overload */;
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	void __fastcall Read(Winapi::Directshow9::PAMMediaType mediatype);
	bool __fastcall Equal(TMediaType* MTClass)/* overload */;
	bool __fastcall NotEqual(TMediaType* MTClass)/* overload */;
	bool __fastcall IsValid(void);
	bool __fastcall IsFixedSize(void);
	bool __fastcall IsTemporalCompressed(void);
	unsigned __fastcall GetSampleSize(void);
	void __fastcall SetSampleSize(unsigned SZ);
	void __fastcall SetVariableSize(void);
	void __fastcall SetTemporalCompression(bool bCompressed);
	void * __fastcall Format(void);
	unsigned __fastcall FormatLength(void);
	bool __fastcall SetFormat(void * pFormat, unsigned length);
	void __fastcall ResetFormatBuffer(void);
	void * __fastcall AllocFormatBuffer(unsigned length);
	void * __fastcall ReallocFormatBuffer(unsigned length);
	void __fastcall InitMediaType(void);
	bool __fastcall MatchesPartial(TMediaType* ppartial);
	bool __fastcall IsPartiallySpecified(void);
	__property GUID MajorType = {read=GetMajorType, write=SetMajorType};
	__property GUID SubType = {read=GetSubType, write=SetSubType};
	__property GUID FormatType = {read=GetFormatType, write=SetFormatType};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TEnumMediaType : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	System::Classes::TList* FList;
	TMediaType* __fastcall GetItem(int Index);
	void __fastcall SetItem(int Index, TMediaType* Item);
	System::UnicodeString __fastcall GetMediaDescription(int Index);
	int __fastcall GetCount(void);
	
public:
	__fastcall TEnumMediaType(void)/* overload */;
	__fastcall TEnumMediaType(_di_IPin Pin)/* overload */;
	__fastcall TEnumMediaType(_di_IEnumMediaTypes EnumMT)/* overload */;
	__fastcall TEnumMediaType(System::Sysutils::TFileName FileName)/* overload */;
	__fastcall virtual ~TEnumMediaType(void);
	void __fastcall Assign(_di_IPin Pin)/* overload */;
	void __fastcall Assign(_di_IEnumMediaTypes EnumMT)/* overload */;
	void __fastcall Assign(System::Sysutils::TFileName FileName)/* overload */;
	int __fastcall Add(TMediaType* Item);
	void __fastcall Clear(void);
	void __fastcall Delete(int Index);
	__property TMediaType* Items[int Index] = {read=GetItem, write=SetItem};
	__property System::UnicodeString MediaDescription[int Index] = {read=GetMediaDescription};
	__property int Count = {read=GetCount, nodefault};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TPersistentMemory : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	void *FData;
	unsigned FDataLength;
	void __fastcall ReadData(System::Classes::TStream* Stream);
	void __fastcall WriteData(System::Classes::TStream* Stream);
	bool __fastcall Equal(TPersistentMemory* Memory);
	void __fastcall AllocateMemory(unsigned ALength);
	
protected:
	virtual void __fastcall AssignTo(System::Classes::TPersistent* Dest);
	virtual void __fastcall DefineProperties(System::Classes::TFiler* Filer);
	
public:
	__property unsigned DataLength = {read=FDataLength, write=AllocateMemory, nodefault};
	__property void * Data = {read=FData};
	__fastcall virtual TPersistentMemory(void);
	__fastcall virtual ~TPersistentMemory(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TBaseFilter : public TPersistentMemory
{
	typedef TPersistentMemory inherited;
	
private:
	void __fastcall SetMoniker(_di_IMoniker Moniker);
	_di_IMoniker __fastcall GetMoniker(void);
	
public:
	__property _di_IMoniker Moniker = {read=GetMoniker, write=SetMoniker};
	System::OleVariant __fastcall PropertyBag(System::UnicodeString Name);
	_di_IBaseFilter __fastcall CreateFilter(void);
public:
	/* TPersistentMemory.Create */ inline __fastcall virtual TBaseFilter(void) : TPersistentMemory() { }
	/* TPersistentMemory.Destroy */ inline __fastcall virtual ~TBaseFilter(void) { }
	
};

#pragma pack(pop)

typedef void __fastcall (__closure *TPListFreeItemNotify)(void * Value);

class PASCALIMPLEMENTATION TPointerList : public System::TObject
{
	typedef System::TObject inherited;
	
public:
	void * operator[](int Index) { return this->Pointer[Index]; }
	
private:
	TPListFreeItemNotify FOnFreeItem;
	System::Classes::TList* Items;
	
protected:
	void * __fastcall GetPointer(int Index);
	int __fastcall GetCount(void);
	
public:
	__fastcall TPointerList(void);
	__fastcall virtual ~TPointerList(void);
	void __fastcall Clear(void);
	void __fastcall Add(void * Value);
	__property int Count = {read=GetCount, nodefault};
	__property void * Pointer[int Index] = {read=GetPointer/*, default*/};
	__property TPListFreeItemNotify OnFreeItem = {read=FOnFreeItem, write=FOnFreeItem};
};


typedef _DXDIAG_INIT_PARAMS *PDXDIAG_INIT_PARAMS;

typedef _DXDIAG_INIT_PARAMS TDxDiagInitParams;

__interface  INTERFACE_UUID("{9C6B4CB0-23F8-49CC-A3ED-45A55000A6D2}") IDxDiagProvider  : public System::IInterface 
{
	virtual HRESULT __stdcall Initialize(PDXDIAG_INIT_PARAMS pParams) = 0 ;
	virtual HRESULT __stdcall GetRootContainer(/* out */ _di_IDxDiagContainer &ppInstance) = 0 ;
};

__interface  INTERFACE_UUID("{7D0F462F-4064-4862-BC7F-933E5058C10F}") IDxDiagContainer  : public System::IInterface 
{
	virtual HRESULT __stdcall GetNumberOfChildContainers(/* out */ unsigned &pdwCount) = 0 ;
	virtual HRESULT __stdcall EnumChildContainerNames(unsigned dwIndex, System::WideChar * pwszContainer, unsigned cchContainer) = 0 ;
	virtual HRESULT __stdcall GetChildContainer(System::WideChar * pwszContainer, /* out */ _di_IDxDiagContainer &ppInstance) = 0 ;
	virtual HRESULT __stdcall GetNumberOfProps(/* out */ unsigned &pdwCount) = 0 ;
	virtual HRESULT __stdcall EnumPropNames(unsigned dwIndex, System::WideChar * pwszPropName, unsigned cchPropName) = 0 ;
	virtual HRESULT __stdcall GetProp(System::WideChar * pwszPropName, /* out */ System::OleVariant &pvarProp) = 0 ;
};

#pragma pack(push,4)
class PASCALIMPLEMENTATION TMediaBuffer : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	int FRefCount;
	unsigned FLength;
	unsigned FMaxLength;
	System::Byte *FData;
	
public:
	__fastcall TMediaBuffer(unsigned MaxLen);
	__fastcall virtual ~TMediaBuffer(void);
	__classmethod HRESULT __fastcall CreateBuffer(unsigned MaxLen, const GUID &IID, /* out */ void *Obj);
	HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	int __stdcall _AddRef(void);
	int __stdcall _Release(void);
	HRESULT __stdcall SetLength(unsigned cbLength);
	HRESULT __stdcall GetMaxLength(/* out */ unsigned &pcbMaxLength);
	HRESULT __stdcall GetBufferAndLength(/* out */ System::PByte &ppBuffer, /* out */ unsigned &pcbLength);
private:
	void *__IMediaBuffer;	// IMediaBuffer 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {00000000-0000-0000-C000-000000000046}
	operator System::_di_IInterface()
	{
		System::_di_IInterface intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator System::IInterface*(void) { return (System::IInterface*)&__IMediaBuffer; }
	#endif
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {59EFF8B9-938C-4A26-82F2-95CB84CDC837}
	operator _di_IMediaBuffer()
	{
		_di_IMediaBuffer intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IMediaBuffer*(void) { return (IMediaBuffer*)&__IMediaBuffer; }
	#endif
	
};

#pragma pack(pop)

//-- var, const, procedure ---------------------------------------------------
extern DELPHI_PACKAGE GUID IID_IPropertyBag;
extern DELPHI_PACKAGE GUID IID_ISpecifyPropertyPages;
extern DELPHI_PACKAGE GUID IID_IPersistStream;
extern DELPHI_PACKAGE GUID IID_IMoniker;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_MP42;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_DIVX;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_VOXWARE;
extern DELPHI_PACKAGE unsigned MiliSecPerDay;
extern DELPHI_PACKAGE __int64 MAX_TIME;
extern DELPHI_PACKAGE System::StaticArray<unsigned, 3> bits555;
extern DELPHI_PACKAGE System::StaticArray<unsigned, 3> bits565;
extern DELPHI_PACKAGE System::StaticArray<unsigned, 3> bits888;
extern DELPHI_PACKAGE GUID CLSID_DIVX;
extern DELPHI_PACKAGE GUID CLSID_DivX_U;
extern DELPHI_PACKAGE GUID CLSID_DivX_;
extern DELPHI_PACKAGE GUID CLSID_DivX__U;
extern DELPHI_PACKAGE GUID CLSID_dx50;
extern DELPHI_PACKAGE GUID CLSID_DX50_;
extern DELPHI_PACKAGE GUID CLSID_div6;
extern DELPHI_PACKAGE GUID CLSID_DIV6_;
extern DELPHI_PACKAGE GUID CLSID_div5;
extern DELPHI_PACKAGE GUID CLSID_DIV5_;
extern DELPHI_PACKAGE GUID CLSID_div4;
extern DELPHI_PACKAGE GUID CLSID_DIV4_;
extern DELPHI_PACKAGE GUID CLSID_div3;
extern DELPHI_PACKAGE GUID CLSID_DIV3_;
extern DELPHI_PACKAGE GUID CLSID_DIVXCodec;
extern DELPHI_PACKAGE GUID IID_IIDivXFilterInterface;
extern DELPHI_PACKAGE GUID CLSID_DivXPropertiesPage;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_WVC1;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_WMAUDIO2;
extern DELPHI_PACKAGE GUID CLSID_FileSourceAsync;
extern DELPHI_PACKAGE GUID CLSID_WMAudioDecoderDMO;
extern DELPHI_PACKAGE GUID CLSID_WavDest;
extern DELPHI_PACKAGE GUID CLSID_WavParser;
extern DELPHI_PACKAGE GUID CLSID_MP3Dest;
extern DELPHI_PACKAGE GUID CLSID_WaveformDest;
extern DELPHI_PACKAGE GUID IID_IWaveformDest;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_Waveform;
extern DELPHI_PACKAGE GUID CLSID_PeakmeterDest;
extern DELPHI_PACKAGE GUID IID_IPeakmeterDest;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_Peakmeter;
extern DELPHI_PACKAGE GUID CLSID_SonyMXFSplitter;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_SonyMXF;
extern DELPHI_PACKAGE GUID CLSID_SonyMpegDecoder;
extern DELPHI_PACKAGE GUID CLSID_SonyTimecodeRenderer;
extern DELPHI_PACKAGE GUID CLSID_SonyAudioMixer;
extern DELPHI_PACKAGE GUID IID_ISonyBasicTimecode;
extern DELPHI_PACKAGE GUID MEDIATYPE_SonyTimecode;
extern DELPHI_PACKAGE GUID CLSID_GDCLMP4Splitter;
extern DELPHI_PACKAGE GUID CLSID_MonogramMP4Splitter;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_H264_AAC_MP4;
extern DELPHI_PACKAGE GUID CLSID_GSVideoConfirming;
extern DELPHI_PACKAGE GUID CLSID_GSVideoConfirmingProp;
extern DELPHI_PACKAGE GUID IID_IGSVideoConfirming;
extern DELPHI_PACKAGE GUID CLSID_GSAudioConfirming;
extern DELPHI_PACKAGE GUID CLSID_GSAudioConfirmingProp;
extern DELPHI_PACKAGE GUID IID_IGSAudioConfirming;
extern DELPHI_PACKAGE GUID IID_IGSAudioConfirming2;
extern DELPHI_PACKAGE GUID CLSID_MainConceptMXFDemultiplexer;
extern DELPHI_PACKAGE GUID CLSID_MainConceptDecoder;
extern DELPHI_PACKAGE GUID CLSID_AudioTypeConverter;
extern DELPHI_PACKAGE GUID CLSID_MLAudioMixer;
extern DELPHI_PACKAGE GUID IID_IMLAudioMixer;
extern DELPHI_PACKAGE GUID CLSID_AudioMixer;
extern DELPHI_PACKAGE GUID CLSID_AudioMixerPropertyPage;
extern DELPHI_PACKAGE GUID IID_IAudioMixer;
extern DELPHI_PACKAGE GUID CLSID_GSAudioMultiplexerFilter;
extern DELPHI_PACKAGE GUID CLSID_GSFileSourceAyncFilter;
extern DELPHI_PACKAGE double FrameRate23_98;
extern DELPHI_PACKAGE double FrameRate23_976;
extern DELPHI_PACKAGE double FrameRate29_97;
extern DELPHI_PACKAGE double FrameRate30_00;
extern DELPHI_PACKAGE double FrameRate59_94;
extern DELPHI_PACKAGE double FrameRate60_00;
static const unsigned JPGHeader = unsigned(0xe0ffd8ff);
static const int GIFHeader = int(0x38464947);
static const int BMPHeader = int(0x38764d42);
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_AVC1;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_dvc;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_FLV1;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_FMP4;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_H263;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_H264;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_H265;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_HEVC;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_HVC1;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_XVID;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_I420;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_PCM;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_ADTS;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_AMR;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_MP2;
extern DELPHI_PACKAGE GUID CLSID_OggSplitter;
extern DELPHI_PACKAGE GUID CLSID_OggSplitPropPage;
extern DELPHI_PACKAGE GUID CLSID_OggMux;
extern DELPHI_PACKAGE GUID CLSID_OggMuxPropPage;
extern DELPHI_PACKAGE GUID CLSID_VorbisEnc;
extern DELPHI_PACKAGE GUID CLSID_VorbisEncPropPage;
extern DELPHI_PACKAGE GUID CLSID_VorbisDec;
extern DELPHI_PACKAGE GUID CLSID_OggDSAboutPage;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_Ogg;
extern DELPHI_PACKAGE GUID MEDIASUBTYPE_Vorbis;
extern DELPHI_PACKAGE GUID FORMAT_VorbisFormat;
/*static const System::Int8 WAVE_FORMAT_UNKNOWN = System::Int8(0x0);
static const System::Int8 WAVE_FORMAT_ADPCM = System::Int8(0x2);
static const System::Int8 WAVE_FORMAT_IEEE_FLOAT = System::Int8(0x3);
static const System::Int8 WAVE_FORMAT_VSELP = System::Int8(0x4);
static const System::Int8 WAVE_FORMAT_IBM_CVSD = System::Int8(0x5);
static const System::Int8 WAVE_FORMAT_ALAW = System::Int8(0x6);
static const System::Int8 WAVE_FORMAT_MULAW = System::Int8(0x7);
static const System::Int8 WAVE_FORMAT_DTS = System::Int8(0x8);
static const System::Int8 WAVE_FORMAT_OKI_ADPCM = System::Int8(0x10);
static const System::Int8 WAVE_FORMAT_DVI_ADPCM = System::Int8(0x11);
static const System::Int8 WAVE_FORMAT_MEDIASPACE_ADPCM = System::Int8(0x12);
static const System::Int8 WAVE_FORMAT_SIERRA_ADPCM = System::Int8(0x13);
static const System::Int8 WAVE_FORMAT_G723_ADPCM = System::Int8(0x14);
static const System::Int8 WAVE_FORMAT_DIGISTD = System::Int8(0x15);
static const System::Int8 WAVE_FORMAT_DIGIFIX = System::Int8(0x16);
static const System::Int8 WAVE_FORMAT_DIALOGIC_OKI_ADPCM = System::Int8(0x17);
static const System::Int8 WAVE_FORMAT_MEDIAVISION_ADPCM = System::Int8(0x18);
static const System::Int8 WAVE_FORMAT_CU_CODEC = System::Int8(0x19);
static const System::Int8 WAVE_FORMAT_YAMAHA_ADPCM = System::Int8(0x20);
static const System::Int8 WAVE_FORMAT_SONARC = System::Int8(0x21);
static const System::Int8 WAVE_FORMAT_DSPGROUP_TRUESPEECH = System::Int8(0x22);
static const System::Int8 WAVE_FORMAT_ECHOSC1 = System::Int8(0x23);
static const System::Int8 WAVE_FORMAT_AUDIOFILE_AF36 = System::Int8(0x24);
static const System::Int8 WAVE_FORMAT_APTX = System::Int8(0x25);
static const System::Int8 WAVE_FORMAT_AUDIOFILE_AF10 = System::Int8(0x26);
static const System::Int8 WAVE_FORMAT_PROSODY_1612 = System::Int8(0x27);
static const System::Int8 WAVE_FORMAT_LRC = System::Int8(0x28);
static const System::Int8 WAVE_FORMAT_DOLBY_AC2 = System::Int8(0x30);
static const System::Int8 WAVE_FORMAT_GSM610 = System::Int8(0x31);
static const System::Int8 WAVE_FORMAT_MSNAUDIO = System::Int8(0x32);
static const System::Int8 WAVE_FORMAT_ANTEX_ADPCME = System::Int8(0x33);
static const System::Int8 WAVE_FORMAT_CONTROL_RES_VQLPC = System::Int8(0x34);
static const System::Int8 WAVE_FORMAT_DIGIREAL = System::Int8(0x35);
static const System::Int8 WAVE_FORMAT_DIGIADPCM = System::Int8(0x36);
static const System::Int8 WAVE_FORMAT_CONTROL_RES_CR10 = System::Int8(0x37);
static const System::Int8 WAVE_FORMAT_NMS_VBXADPCM = System::Int8(0x38);
static const System::Int8 WAVE_FORMAT_ROLAND_RDAC = System::Int8(0x39);
static const System::Int8 WAVE_FORMAT_ECHOSC3 = System::Int8(0x3a);
static const System::Int8 WAVE_FORMAT_ROCKWELL_ADPCM = System::Int8(0x3b);
static const System::Int8 WAVE_FORMAT_ROCKWELL_DIGITALK = System::Int8(0x3c);
static const System::Int8 WAVE_FORMAT_XEBEC = System::Int8(0x3d);
static const System::Int8 WAVE_FORMAT_G721_ADPCM = System::Int8(0x40);
static const System::Int8 WAVE_FORMAT_G728_CELP = System::Int8(0x41);
static const System::Int8 WAVE_FORMAT_MSG723 = System::Int8(0x42);
static const System::Int8 WAVE_FORMAT_MPEG = System::Int8(0x50);
static const System::Int8 WAVE_FORMAT_RT24 = System::Int8(0x52);
static const System::Int8 WAVE_FORMAT_PAC = System::Int8(0x53);
static const System::Int8 WAVE_FORMAT_MPEGLAYER3 = System::Int8(0x55);
static const System::Int8 WAVE_FORMAT_LUCENT_G723 = System::Int8(0x59);
static const System::Int8 WAVE_FORMAT_CIRRUS = System::Int8(0x60);
static const System::Int8 WAVE_FORMAT_ESPCM = System::Int8(0x61);
static const System::Int8 WAVE_FORMAT_VOXWARE = System::Int8(0x62);
static const System::Int8 WAVE_FORMAT_CANOPUS_ATRAC = System::Int8(0x63);
static const System::Int8 WAVE_FORMAT_G726_ADPCM = System::Int8(0x64);
static const System::Int8 WAVE_FORMAT_G722_ADPCM = System::Int8(0x65);
static const System::Int8 WAVE_FORMAT_DSAT = System::Int8(0x66);
static const System::Int8 WAVE_FORMAT_DSAT_DISPLAY = System::Int8(0x67);
static const System::Int8 WAVE_FORMAT_VOXWARE_BYTE_ALIGNED = System::Int8(0x69);
static const System::Int8 WAVE_FORMAT_VOXWARE_AC8 = System::Int8(0x70);
static const System::Int8 WAVE_FORMAT_VOXWARE_AC10 = System::Int8(0x71);
static const System::Int8 WAVE_FORMAT_VOXWARE_AC16 = System::Int8(0x72);
static const System::Int8 WAVE_FORMAT_VOXWARE_AC20 = System::Int8(0x73);
static const System::Int8 WAVE_FORMAT_VOXWARE_RT24 = System::Int8(0x74);
static const System::Int8 WAVE_FORMAT_VOXWARE_RT29 = System::Int8(0x75);
static const System::Int8 WAVE_FORMAT_VOXWARE_RT29HW = System::Int8(0x76);
static const System::Int8 WAVE_FORMAT_VOXWARE_VR12 = System::Int8(0x77);
static const System::Int8 WAVE_FORMAT_VOXWARE_VR18 = System::Int8(0x78);
static const System::Int8 WAVE_FORMAT_VOXWARE_TQ40 = System::Int8(0x79);
static const System::Byte WAVE_FORMAT_SOFTSOUND = System::Byte(0x80);
static const System::Byte WAVE_FORMAT_VOXWARE_TQ60 = System::Byte(0x81);
static const System::Byte WAVE_FORMAT_MSRT24 = System::Byte(0x82);
static const System::Byte WAVE_FORMAT_G729A = System::Byte(0x83);
static const System::Byte WAVE_FORMAT_MVI_MVI2 = System::Byte(0x84);
static const System::Byte WAVE_FORMAT_DF_G726 = System::Byte(0x85);
static const System::Byte WAVE_FORMAT_DF_GSM610 = System::Byte(0x86);
static const System::Byte WAVE_FORMAT_ISIAUDIO = System::Byte(0x88);
static const System::Byte WAVE_FORMAT_ONLIVE = System::Byte(0x89);
static const System::Byte WAVE_FORMAT_SBC24 = System::Byte(0x91);
static const System::Byte WAVE_FORMAT_DOLBY_AC3_SPDIF = System::Byte(0x92);
static const System::Byte WAVE_FORMAT_MEDIASONIC_G723 = System::Byte(0x93);
static const System::Byte WAVE_FORMAT_PROSODY_8KBPS = System::Byte(0x94);
static const System::Byte WAVE_FORMAT_ZYXEL_ADPCM = System::Byte(0x97);
static const System::Byte WAVE_FORMAT_PHILIPS_LPCBB = System::Byte(0x98);
static const System::Byte WAVE_FORMAT_PACKED = System::Byte(0x99);
static const System::Byte WAVE_FORMAT_MALDEN_PHONYTALK = System::Byte(0xa0);
static const System::Word WAVE_FORMAT_RHETOREX_ADPCM = System::Word(0x100);
static const System::Word WAVE_FORMAT_IRAT = System::Word(0x101);
static const System::Word WAVE_FORMAT_VIVO_G723 = System::Word(0x111);
static const System::Word WAVE_FORMAT_VIVO_SIREN = System::Word(0x112);
static const System::Word WAVE_FORMAT_DIGITAL_G723 = System::Word(0x123);
static const System::Word WAVE_FORMAT_SANYO_LD_ADPCM = System::Word(0x125);
static const System::Word WAVE_FORMAT_SIPROLAB_ACEPLNET = System::Word(0x130);
static const System::Word WAVE_FORMAT_SIPROLAB_ACELP4800 = System::Word(0x131);
static const System::Word WAVE_FORMAT_SIPROLAB_ACELP8V3 = System::Word(0x132);
static const System::Word WAVE_FORMAT_SIPROLAB_G729 = System::Word(0x133);
static const System::Word WAVE_FORMAT_SIPROLAB_G729A = System::Word(0x134);
static const System::Word WAVE_FORMAT_SIPROLAB_KELVIN = System::Word(0x135);
static const System::Word WAVE_FORMAT_G726ADPCM = System::Word(0x140);
static const System::Word WAVE_FORMAT_QUALCOMM_PUREVOICE = System::Word(0x150);
static const System::Word WAVE_FORMAT_QUALCOMM_HALFRATE = System::Word(0x151);
static const System::Word WAVE_FORMAT_TUBGSM = System::Word(0x155);
static const System::Word WAVE_FORMAT_MSAUDIO1 = System::Word(0x160);
static const System::Word WAVE_FORMAT_CREATIVE_ADPCM = System::Word(0x200);
static const System::Word WAVE_FORMAT_CREATIVE_FASTSPEECH8 = System::Word(0x202);
static const System::Word WAVE_FORMAT_CREATIVE_FASTSPEECH10 = System::Word(0x203);
static const System::Word WAVE_FORMAT_UHER_ADPCM = System::Word(0x210);
static const System::Word WAVE_FORMAT_QUARTERDECK = System::Word(0x220);
static const System::Word WAVE_FORMAT_ILINK_VC = System::Word(0x230);
static const System::Word WAVE_FORMAT_RAW_SPORT = System::Word(0x240);
static const System::Word WAVE_FORMAT_IPI_HSX = System::Word(0x250);
static const System::Word WAVE_FORMAT_IPI_RPELP = System::Word(0x251);
static const System::Word WAVE_FORMAT_CS2 = System::Word(0x260);
static const System::Word WAVE_FORMAT_SONY_SCX = System::Word(0x270);
static const System::Word WAVE_FORMAT_FM_TOWNS_SND = System::Word(0x300);
static const System::Word WAVE_FORMAT_BTV_DIGITAL = System::Word(0x400);
static const System::Word WAVE_FORMAT_QDESIGN_MUSIC = System::Word(0x450);
static const System::Word WAVE_FORMAT_VME_VMPCM = System::Word(0x680);
static const System::Word WAVE_FORMAT_TPC = System::Word(0x681);
static const System::Word WAVE_FORMAT_OLIGSM = System::Word(0x1000);
static const System::Word WAVE_FORMAT_OLIADPCM = System::Word(0x1001);
static const System::Word WAVE_FORMAT_OLICELP = System::Word(0x1002);
static const System::Word WAVE_FORMAT_OLISBC = System::Word(0x1003);
static const System::Word WAVE_FORMAT_OLIOPR = System::Word(0x1004);
static const System::Word WAVE_FORMAT_LH_CODEC = System::Word(0x1100);
static const System::Word WAVE_FORMAT_NORRIS = System::Word(0x1400);
static const System::Word WAVE_FORMAT_SOUNDSPACE_MUSICOMPRESS = System::Word(0x1500);
static const System::Word WAVE_FORMAT_DVM = System::Word(0x2000);
static const System::Word WAVE_FORMAT_ASF_AUDIO = System::Word(0x161);
static const System::Word WAVE_FORMAT_ASF_AUDIO9_PRO = System::Word(0x162);
static const System::Word WAVE_FORMAT_ASF_AUDIO9_LOSS = System::Word(0x163);
static const System::Word WAVE_FORMAT_ASF_GSM_AMR = System::Word(0x7a21);
static const System::Word WAVE_FORMAT_ASF_GSM_AMR_SID = System::Word(0x7a22);*/
#define WAVE_FORMAT_NAME_UNKNOWN L"Microsoft Unknown Wave Format"
#define WAVE_FORMAT_NAME_PCM L"Microsoft PCM Format"
#define WAVE_FORMAT_NAME_ADPCM L"Microsoft ADPCM Format"
#define WAVE_FORMAT_NAME_IEEE_FLOAT L"IEEE Float"
#define WAVE_FORMAT_NAME_VSELP L"Compaq Computer's VSELP"
#define WAVE_FORMAT_NAME_IBM_CVSD L"IBM CVSD"
#define WAVE_FORMAT_NAME_ALAW L"Microsoft ALAW"
#define WAVE_FORMAT_NAME_MULAW L"Microsoft MULAW"
#define WAVE_FORMAT_NAME_DTS L"Microsoft Corporation"
#define WAVE_FORMAT_NAME_OKI_ADPCM L"OKI ADPCM"
#define WAVE_FORMAT_NAME_DVI_ADPCM L"Intel's DVI ADPCM"
#define WAVE_FORMAT_NAME_MEDIASPACE_ADPCM L"Videologic's MediaSpace ADPCM"
#define WAVE_FORMAT_NAME_SIERRA_ADPCM L"Sierra ADPCM"
#define WAVE_FORMAT_NAME_G723_ADPCM L"G.723 ADPCM"
#define WAVE_FORMAT_NAME_DIGISTD L"DSP Solution's DIGISTD"
#define WAVE_FORMAT_NAME_DIGIFIX L"DSP Solution's DIGIFIX"
#define WAVE_FORMAT_NAME_DIALOGIC_OKI_ADPCM L"Dialogic OKI ADPCM"
#define WAVE_FORMAT_NAME_MEDIAVISION_ADPCM L"MediaVision ADPCM"
#define WAVE_FORMAT_NAME_CU_CODEC L"Hewlett-Packard CU"
#define WAVE_FORMAT_NAME_YAMAHA_ADPCM L"Yamaha ADPCM"
#define WAVE_FORMAT_NAME_SONARC L"Speech Compression's Sonarc"
#define WAVE_FORMAT_NAME_DSPGROUP_TRUESPEECH L"DSP Group's True Speech"
#define WAVE_FORMAT_NAME_ECHOSC1 L"Echo Speech's EchoSC1"
#define WAVE_FORMAT_NAME_AUDIOFILE_AF36 L"Audiofile AF36"
#define WAVE_FORMAT_NAME_APTX L"Audio Processing Technology APTX"
#define WAVE_FORMAT_NAME_AUDIOFILE_AF10 L"AudioFile AF10"
#define WAVE_FORMAT_NAME_PROSODY_1612 L"Prosody 1612"
#define WAVE_FORMAT_NAME_LRC L"Merging Technologies S.A. LRC"
#define WAVE_FORMAT_NAME_DOLBY_AC2 L"Dolby AC2"
#define WAVE_FORMAT_NAME_GSM610 L"GSM610"
#define WAVE_FORMAT_NAME_MSNAUDIO L"MSNAudio"
#define WAVE_FORMAT_NAME_ANTEX_ADPCME L"Antex Electronics ADPCME"
#define WAVE_FORMAT_NAME_CONTROL_RES_VQLPC L"Control Resources VQLPC"
#define WAVE_FORMAT_NAME_DIGIREAL L"Digireal"
#define WAVE_FORMAT_NAME_DIGIADPCM L"DigiADPCM"
#define WAVE_FORMAT_NAME_CONTROL_RES_CR10 L"Control Resources CR10"
#define WAVE_FORMAT_NAME_NMS_VBXADPCM L"Natural MicroSystems VBXADPCM"
#define WAVE_FORMAT_NAME_ROLAND_RDAC L"Roland RDAC"
#define WAVE_FORMAT_NAME_ECHOSC3 L"EchoSC3"
#define WAVE_FORMAT_NAME_ROCKWELL_ADPCM L"Rockwell ADPCM"
#define WAVE_FORMAT_NAME_ROCKWELL_DIGITALK L"RRockwell Digit LK"
#define WAVE_FORMAT_NAME_XEBEC L"Xebec"
#define WAVE_FORMAT_NAME_G721_ADPCM L"Antex Electronics G.721"
#define WAVE_FORMAT_NAME_G728_CELP L"G.728 CELP"
#define WAVE_FORMAT_NAME_MSG723 L"MSG723"
#define WAVE_FORMAT_NAME_MPEG L"MPEG"
#define WAVE_FORMAT_NAME_RT24 L"RT24"
#define WAVE_FORMAT_NAME_PAC L"PAC"
#define WAVE_FORMAT_NAME_MPEGLAYER3 L"MPEG Layer 3"
#define WAVE_FORMAT_NAME_LUCENT_G723 L"Lucent G.723"
#define WAVE_FORMAT_NAME_CIRRUS L"Cirrus Logic"
#define WAVE_FORMAT_NAME_ESPCM L"ESPCM"
#define WAVE_FORMAT_NAME_VOXWARE L"Voxware"
#define WAVE_FORMAT_NAME_CANOPUS_ATRAC L"Canopus Atrac"
#define WAVE_FORMAT_NAME_G726_ADPCM L"G.726 ADPCM"
#define WAVE_FORMAT_NAME_G722_ADPCM L"G.722 ADPCM"
#define WAVE_FORMAT_NAME_DSAT L"DSAT"
#define WAVE_FORMAT_NAME_DSAT_DISPLAY L"DSAT Display"
#define WAVE_FORMAT_NAME_VOXWARE_BYTE_ALIGNED L"Voxware Byte Aligned"
#define WAVE_FORMAT_NAME_VOXWARE_AC8 L"Voxware AC8"
#define WAVE_FORMAT_NAME_VOXWARE_AC10 L"Voxware AC10"
#define WAVE_FORMAT_NAME_VOXWARE_AC16 L"Voxware AC16"
#define WAVE_FORMAT_NAME_VOXWARE_AC20 L"Voxware AC20"
#define WAVE_FORMAT_NAME_VOXWARE_RT24 L"Voxware MetaVoice"
#define WAVE_FORMAT_NAME_VOXWARE_RT29 L"Voxware MetaSound"
#define WAVE_FORMAT_NAME_VOXWARE_RT29HW L"Voxware RT29HW"
#define WAVE_FORMAT_NAME_VOXWARE_VR12 L"Voxware VR12"
#define WAVE_FORMAT_NAME_VOXWARE_VR18 L"Voxware VR18"
#define WAVE_FORMAT_NAME_VOXWARE_TQ40 L"Voxware TQ40"
#define WAVE_FORMAT_NAME_SOFTSOUND L"Softsound"
#define WAVE_FORMAT_NAME_VOXWARE_TQ60 L"Voxware TQ60"
#define WAVE_FORMAT_NAME_MSRT24 L"MSRT24"
#define WAVE_FORMAT_NAME_G729A L"G.729A"
#define WAVE_FORMAT_NAME_MVI_MVI2 L"MVI MV12"
#define WAVE_FORMAT_NAME_DF_G726 L"DataFusion G.726"
#define WAVE_FORMAT_NAME_DF_GSM610 L"DataFusion GSM610"
#define WAVE_FORMAT_NAME_ISIAUDIO L"ISIAudio"
#define WAVE_FORMAT_NAME_ONLIVE L"Onlive"
#define WAVE_FORMAT_NAME_SBC24 L"SBC24"
#define WAVE_FORMAT_NAME_DOLBY_AC3_SPDIF L"Dolby AC3 SPDIF"
#define WAVE_FORMAT_NAME_MEDIASONIC_G723 L"MediaSonic"
#define WAVE_FORMAT_NAME_PROSODY_8KBPS L"Aculab plc"
#define WAVE_FORMAT_NAME_ZYXEL_ADPCM L"ZyXEL ADPCM"
#define WAVE_FORMAT_NAME_PHILIPS_LPCBB L"Philips Speech Processing"
#define WAVE_FORMAT_NAME_PACKED L"Studer Professional Audio AG"
#define WAVE_FORMAT_NAME_MALDEN_PHONYTALK L"Malden Electronics"
#define WAVE_FORMAT_NAME_RHETOREX_ADPCM L"Rhetorex ADPCM"
#define WAVE_FORMAT_NAME_IRAT L"BeCubed Software's IRAT"
#define WAVE_FORMAT_NAME_VIVO_G723 L"Vivo G.723"
#define WAVE_FORMAT_NAME_VIVO_SIREN L"Vivo Siren"
#define WAVE_FORMAT_NAME_DIGITAL_G723 L"Digital G.723"
#define WAVE_FORMAT_NAME_SANYO_LD_ADPCM L"Sanyo Electric ADPCM"
#define WAVE_FORMAT_NAME_SIPROLAB_ACEPLNET L"Sipro Lab Telecom ACEPLNET"
#define WAVE_FORMAT_NAME_SIPROLAB_ACELP4800 L"Sipro Lab Telecom ACELP4800"
#define WAVE_FORMAT_NAME_SIPROLAB_ACELP8V3 L"Sipro Lab Telecom ACELP8V3"
#define WAVE_FORMAT_NAME_SIPROLAB_G729 L"Sipro Lab Telecom G729"
#define WAVE_FORMAT_NAME_SIPROLAB_G729A L"Sipro Lab Telecom G729A"
#define WAVE_FORMAT_NAME_SIPROLAB_KELVIN L"Sipro Lab Telecom KELVIN"
#define WAVE_FORMAT_NAME_G726ADPCM L"Dictaphone G726 ADPCM"
#define WAVE_FORMAT_NAME_QUALCOMM_PUREVOICE L"Qualcomm PUREVOICE"
#define WAVE_FORMAT_NAME_QUALCOMM_HALFRATE L"Qualcomm HALFRATE"
#define WAVE_FORMAT_NAME_TUBGSM L"Ring Zero Systems TUBGSM"
#define WAVE_FORMAT_NAME_MSAUDIO1 L"Microsoft Soft Audio1"
#define WAVE_FORMAT_NAME_CREATIVE_ADPCM L"Creative ADPCM"
#define WAVE_FORMAT_NAME_CREATIVE_FASTSPEECH8 L"Creative FastSpeech8"
#define WAVE_FORMAT_NAME_CREATIVE_FASTSPEECH10 L"Creative FastSpeech10"
#define WAVE_FORMAT_NAME_UHER_ADPCM L"UHER informatic GmbH ADPCM"
#define WAVE_FORMAT_NAME_QUARTERDECK L"Quarterdeck"
#define WAVE_FORMAT_NAME_ILINK_VC L"I-link VC"
#define WAVE_FORMAT_NAME_RAW_SPORT L"Aureal Semiconductor ROW SPORT"
#define WAVE_FORMAT_NAME_IPI_HSX L"Interactive Products HSX"
#define WAVE_FORMAT_NAME_IPI_RPELP L"Interactive Products RPELP"
#define WAVE_FORMAT_NAME_CS2 L"Consistent Software CS2"
#define WAVE_FORMAT_NAME_SONY_SCX L"Sony SCX"
#define WAVE_FORMAT_NAME_FM_TOWNS_SND L"Fujitsu FM Towns Snd"
#define WAVE_FORMAT_NAME_BTV_DIGITAL L"Brooktree BTV Digital"
#define WAVE_FORMAT_NAME_QDESIGN_MUSIC L"QDesign Music"
#define WAVE_FORMAT_NAME_VME_VMPCM L"VME VMPCM"
#define WAVE_FORMAT_NAME_TPC L"AT&T Labs; Inc."
#define WAVE_FORMAT_NAME_OLIGSM L"OLIGSM"
#define WAVE_FORMAT_NAME_OLIADPCM L"OLIADPCM"
#define WAVE_FORMAT_NAME_OLICELP L"OLICELP"
#define WAVE_FORMAT_NAME_OLISBC L"OLISBC"
#define WAVE_FORMAT_NAME_OLIOPR L"OLIOPR"
#define WAVE_FORMAT_NAME_LH_CODEC L"LH Codec"
#define WAVE_FORMAT_NAME_NORRIS L"Norris"
#define WAVE_FORMAT_NAME_SOUNDSPACE_MUSICOMPRESS L"Soundspace Music Compression"
#define WAVE_FORMAT_NAME_DVM L"VM"
#define WAVE_FORMAT_NAME_ASF_AUDIO L"Windows Media Audio 7, 8, 9"
#define WAVE_FORMAT_NAME_ASF_AUDIO9_PRO L"Windows Media Audio 9 Professional"
#define WAVE_FORMAT_NAME_ASF_AUDIO9_LOSS L"Windows Media Audio 9 Lossless"
#define WAVE_FORMAT_NAME_ASF_GSM_AMR L"Windows Media Audio Fixed bit rate, no SID"
#define WAVE_FORMAT_NAME_ASF_GSM_AMR_SID L"Windows Media Audio Variable bit rate, including SID"
static const int FOURCC_3IV1 = int(0x31564933);
static const int FOURCC_3IV2 = int(0x32564933);
static const int FOURCC_8BPS = int(0x53504238);
static const int FOURCC_AASC = int(0x43534141);
static const int FOURCC_ABYR = int(0x52594241);
static const int FOURCC_ADV1 = int(0x31564441);
static const int FOURCC_ADVJ = int(0x4a564441);
static const int FOURCC_AEMI = int(0x494d4541);
static const int FOURCC_AFLI = int(0x494c4641);
static const int FOURCC_AFLC = int(0x434c4641);
static const int FOURCC_AJPG = int(0x47504a41);
static const int FOURCC_AMPG = int(0x47504d41);
static const int FOURCC_ANIM = int(0x4d494e41);
static const int FOURCC_AP41 = int(0x31345041);
static const int FOURCC_ASLC = int(0x434c5341);
static const int FOURCC_ASV1 = int(0x31565341);
static const int FOURCC_ASV2 = int(0x32565341);
static const int FOURCC_ASVX = int(0x58565341);
static const int FOURCC_AUR2 = int(0x32525541);
static const int FOURCC_AURA = int(0x41525541);
static const int FOURCC_AVC1 = int(0x31435653);
static const int FOURCC_AVRN = int(0x6e525641);
static const int FOURCC_BA81 = int(0x31384142);
static const int FOURCC_BINK = int(0x4b4e4942);
static const int FOURCC_BLZ0 = int(0x305a4c42);
static const int FOURCC_BT20 = int(0x30325442);
static const int FOURCC_BTCV = int(0x56435442);
static const int FOURCC_BW10 = int(0x30515742);
static const int FOURCC_BYR1 = int(0x31525942);
static const int FOURCC_BYR2 = int(0x32525942);
static const int FOURCC_CC12 = int(0x32314343);
static const int FOURCC_CDVC = int(0x43564443);
static const int FOURCC_CFCC = int(0x43434643);
static const int FOURCC_CGDI = int(0x49444743);
static const int FOURCC_CHAM = int(0x4d414843);
static const int FOURCC_CMYK = int(0x4b594d43);
static const int FOURCC_CJPG = int(0x47504a43);
static const int FOURCC_CPLA = int(0x414c5043);
static const int FOURCC_CRAM = int(0x4d415243);
static const int FOURCC_CSCD = int(0x44435343);
static const int FOURCC_CTRX = int(0x58525443);
static const int FOURCC_CVID = int(0x44495643);
static const int FOURCC_CWLT = int(0x544c5743);
static const int FOURCC_CXY1 = int(0x31595843);
static const int FOURCC_CXY2 = int(0x32595843);
static const int FOURCC_CYUV = int(0x56555943);
static const int FOURCC_CYUY = int(0x59555943);
static const int FOURCC_D261 = int(0x31363244);
static const int FOURCC_D263 = int(0x33363244);
static const int FOURCC_davc = int(0x63766164);
static const int FOURCC_DCL1 = int(0x314c4344);
static const int FOURCC_DCL2 = int(0x324c4344);
static const int FOURCC_DCL3 = int(0x334c4344);
static const int FOURCC_DCL4 = int(0x344c4344);
static const int FOURCC_DCL5 = int(0x354c4344);
static const int FOURCC_DIV3 = int(0x33564944);
static const int FOURCC_DIV4 = int(0x34564944);
static const int FOURCC_DIV5 = int(0x35564944);
static const int FOURCC_DIVX = int(0x58564944);
static const int FOURCC_divx1 = int(0x78766964);
static const int FOURCC_DM4V = int(0x56344d44);
static const int FOURCC_dmb1 = int(0x31626d64);
static const int FOURCC_DMB2 = int(0x32424d44);
static const int FOURCC_DMK2 = int(0x324b4d44);
static const int FOURCC_DSVD = int(0x44565344);
static const int FOURCC_DUCK = int(0x4b435544);
static const int FOURCC_dv25 = int(0x35327664);
static const int FOURCC_dv50 = int(0x30357664);
static const int FOURCC_DVAN = int(0x4e415644);
static const int FOURCC_DVCS = int(0x53435644);
static const int FOURCC_DVE2 = int(0x32455644);
static const int FOURCC_dvh1 = int(0x31687664);
static const int FOURCC_dvhd = int(0x64687664);
static const int FOURCC_dvsd1 = int(0x64737664);
static const int FOURCC_DVSD = int(0x44535644);
static const int FOURCC_dvsl = int(0x6c737664);
static const int FOURCC_DVX1 = int(0x31585644);
static const int FOURCC_DVX2 = int(0x32585644);
static const int FOURCC_DVX3 = int(0x33585644);
static const int FOURCC_DX50 = int(0x30355844);
static const int FOURCC_DXGM = int(0x4d475844);
static const int FOURCC_DXTn = int(0x6e545844);
static const int FOURCC_DXTC = int(0x43545844);
static const int FOURCC_ELK0 = int(0x304b4c45);
static const int FOURCC_EKQ0 = int(0x30514b45);
static const int FOURCC_EM2V = int(0x56324d45);
static const int FOURCC_ES07 = int(0x37305345);
static const int FOURCC_ESCP = int(0x50435345);
static const int FOURCC_ETV1 = int(0x31565445);
static const int FOURCC_ETV2 = int(0x32565445);
static const int FOURCC_ETV3 = int(0x33565445);
static const int FOURCC_FFV1 = int(0x31564646);
static const int FOURCC_FLJP = int(0x504a4c46);
static const int FOURCC_FMP4 = int(0x34504d46);
static const int FOURCC_FMVC = int(0x43564d46);
static const int FOURCC_FPS1 = int(0x31535046);
static const int FOURCC_FRWA = int(0x41575246);
static const int FOURCC_FRWD = int(0x44575246);
static const int FOURCC_FVF1 = int(0x31465646);
static const int FOURCC_GEOX = int(0x584f4547);
static const int FOURCC_GJPG = int(0x47504a47);
static const int FOURCC_GLZW = int(0x575a4c47);
static const int FOURCC_GPEG = int(0x47455047);
static const int FOURCC_GWLT = int(0x544c5747);
static const int FOURCC_H260 = int(0x30363248);
static const int FOURCC_H261 = int(0x31363248);
static const int FOURCC_H262 = int(0x32363248);
static const int FOURCC_H263 = int(0x33363248);
static const int FOURCC_H264 = int(0x34363248);
static const int FOURCC_H265 = int(0x35363248);
static const int FOURCC_H266 = int(0x36363248);
static const int FOURCC_H267 = int(0x37363248);
static const int FOURCC_H268 = int(0x38363248);
static const int FOURCC_H269 = int(0x39363248);
static const int FOURCC_HDYC = int(0x43594448);
static const int FOURCC_HDV1 = int(0x31564448);
static const int FOURCC_HDV2 = int(0x32564448);
static const int FOURCC_HFYU = int(0x55594648);
static const int FOURCC_HMCR = int(0x52434d48);
static const int FOURCC_HMRR = int(0x52524d48);
static const int FOURCC_i263 = int(0x33363269);
static const int FOURCC_IAN = int(0x204e4149);
static const int FOURCC_ICLB = int(0x424c4349);
static const int FOURCC_IGOR = int(0x524f4749);
static const int FOURCC_IJPG = int(0x47504a49);
static const int FOURCC_ILVC = int(0x43564c49);
static const int FOURCC_ILVR = int(0x52564c49);
static const int FOURCC_IPDV = int(0x56445049);
static const int FOURCC_IR21 = int(0x31325249);
static const int FOURCC_IRAW = int(0x57415249);
static const int FOURCC_ISME = int(0x454d5349);
static const int FOURCC_IV30 = int(0x30335649);
static const int FOURCC_IV31 = int(0x31335649);
static const int FOURCC_IV32 = int(0x32335649);
static const int FOURCC_IV33 = int(0x33335649);
static const int FOURCC_IV34 = int(0x34335649);
static const int FOURCC_IV35 = int(0x35335649);
static const int FOURCC_IV36 = int(0x36335649);
static const int FOURCC_IV37 = int(0x37335649);
static const int FOURCC_IV38 = int(0x38335649);
static const int FOURCC_IV39 = int(0x39335649);
static const int FOURCC_IV40 = int(0x30345649);
static const int FOURCC_IV41 = int(0x31345649);
static const int FOURCC_IV42 = int(0x32345649);
static const int FOURCC_IV43 = int(0x33345649);
static const int FOURCC_IV44 = int(0x34345649);
static const int FOURCC_IV45 = int(0x35345649);
static const int FOURCC_IV46 = int(0x36345649);
static const int FOURCC_IV47 = int(0x37345649);
static const int FOURCC_IV48 = int(0x38345649);
static const int FOURCC_IV49 = int(0x39345649);
static const int FOURCC_IV50 = int(0x30355649);
static const int FOURCC_JBYR = int(0x5259424a);
static const int FOURCC_jpeg = int(0x6765706a);
static const int FOURCC_JPGL = int(0x4c47504a);
static const int FOURCC_KMVC = int(0x43564d4b);
static const int FOURCC_L261 = int(0x3136324c);
static const int FOURCC_L263 = int(0x3336324c);
static const int FOURCC_LBYR = int(0x5259424c);
static const int FOURCC_LCMW = int(0x574d434c);
static const int FOURCC_LCW2 = int(0x3257434c);
static const int FOURCC_LEAD = int(0x4441454c);
static const int FOURCC_LGRY = int(0x5952474c);
static const int FOURCC_LJ11 = int(0x31314a4c);
static const int FOURCC_LJ22 = int(0x32324a4c);
static const int FOURCC_LJ2K = int(0x4b324a4c);
static const int FOURCC_LJ44 = int(0x34344a4c);
static const int FOURCC_Ljpg = int(0x67706a4c);
static const int FOURCC_LMP2 = int(0x32504d4c);
static const int FOURCC_LMP4 = int(0x34504d4c);
static const int FOURCC_LSVC = int(0x4356534c);
static const int FOURCC_LSVM = int(0x4d56534c);
static const int FOURCC_LSVX = int(0x5856534c);
static const int FOURCC_LZO1 = int(0x314f5a4c);
static const int FOURCC_M261 = int(0x3136324d);
static const int FOURCC_M263 = int(0x3336324d);
static const int FOURCC_M4CC = int(0x4343344d);
static const int FOURCC_m4cc1 = int(0x6363346d);
static const int FOURCC_M4S2 = int(0x3253344d);
static const int FOURCC_MC12 = int(0x3231434d);
static const int FOURCC_MCAM = int(0x4d41434d);
static const int FOURCC_MJ2C = int(0x43324a4d);
static const int FOURCC_mJPG1 = int(0x47504a6d);
static const int FOURCC_MJPG = int(0x47504a4d);
static const int FOURCC_MMES = int(0x53454d4d);
static const int FOURCC_MP2A = int(0x4132504d);
static const int FOURCC_MP2T = int(0x5432504d);
static const int FOURCC_MP2V = int(0x5632504d);
static const int FOURCC_MP42 = int(0x3234504d);
static const int FOURCC_MP43 = int(0x3334504d);
static const int FOURCC_MP4A = int(0x4134504d);
static const int FOURCC_MP4S = int(0x5334504d);
static const int FOURCC_MP4T = int(0x5434504d);
static const int FOURCC_mp4v1 = int(0x7634706d);
static const int FOURCC_MP4V = int(0x5634504d);
static const int FOURCC_MPEG = int(0x4745504d);
static const int FOURCC_MPG4 = int(0x3447504d);
static const int FOURCC_MPGI = int(0x4947504d);
static const int FOURCC_MRCA = int(0x4143524d);
static const int FOURCC_MRLE = int(0x454c524d);
static const int FOURCC_MSVC = int(0x4356534d);
static const int FOURCC_MSZH = int(0x485a534d);
static const int FOURCC_MTX1 = int(0x3158544d);
static const int FOURCC_MTX2 = int(0x3258544d);
static const int FOURCC_MTX3 = int(0x3358544d);
static const int FOURCC_MTX4 = int(0x3458544d);
static const int FOURCC_MTX5 = int(0x3558544d);
static const int FOURCC_MTX6 = int(0x3658544d);
static const int FOURCC_MTX7 = int(0x3758544d);
static const int FOURCC_MTX8 = int(0x3858544d);
static const int FOURCC_MTX9 = int(0x3958544d);
static const int FOURCC_MVI1 = int(0x3149564d);
static const int FOURCC_MVI2 = int(0x3249564d);
static const int FOURCC_MWV1 = int(0x3156574d);
static const int FOURCC_nAVI = int(0x4956416e);
static const int FOURCC_NDSC = int(0x4353444e);
static const int FOURCC_ndsm = int(0x6d73646e);
static const int FOURCC_NDSP = int(0x5053444e);
static const int FOURCC_ndsp1 = int(0x7073646e);
static const int FOURCC_NDSS = int(0x5353444e);
static const int FOURCC_ndss1 = int(0x7373644e);
static const int FOURCC_NDXC = int(0x4358444e);
static const int FOURCC_NDXH = int(0x4858444e);
static const int FOURCC_NDXP = int(0x5058444e);
static const int FOURCC_NDXS = int(0x5358444e);
static const int FOURCC_NTN1 = int(0x314e544e);
static const int FOURCC_NTN2 = int(0x324e544e);
static const int FOURCC_NVDS = int(0x5344564e);
static const int FOURCC_NVHS = int(0x5348564e);
static const int FOURCC_NHVU = int(0x5556484e);
static const int FOURCC_NVS0 = int(0x3053564e);
static const int FOURCC_NVS1 = int(0x3153564e);
static const int FOURCC_NVS2 = int(0x3253564e);
static const int FOURCC_NVS3 = int(0x3353564e);
static const int FOURCC_NVS4 = int(0x3453564e);
static const int FOURCC_NVS5 = int(0x3553564e);
static const int FOURCC_NVT0 = int(0x3054564e);
static const int FOURCC_NVT1 = int(0x3154564e);
static const int FOURCC_NVT2 = int(0x3254564e);
static const int FOURCC_NVT3 = int(0x3354564e);
static const int FOURCC_NVT4 = int(0x3454564e);
static const int FOURCC_NVT5 = int(0x3554564e);
static const int FOURCC_PDVC = int(0x43564450);
static const int FOURCC_PGVV = int(0x56564750);
static const int FOURCC_PHMO = int(0x4f4d4850);
static const int FOURCC_PIM1 = int(0x314d4950);
static const int FOURCC_PIM2 = int(0x324d4950);
static const int FOURCC_pimj = int(0x6a6d6970);
static const int FOURCC_PIXL = int(0x4c584950);
static const int FOURCC_PJPG = int(0x47504a50);
static const int FOURCC_PVEZ = int(0x5a455650);
static const int FOURCC_PVMM = int(0x4d4d5650);
static const int FOURCC_PVW2 = int(0x32575650);
static const int FOURCC_QPEG = int(0x51455051);
static const int FOURCC_qpeq1 = int(0x71657071);
static const int FOURCC_raw = int(0x20776172);
static const int FOURCC_RGBT = int(0x54424752);
static const int FOURCC_rle1 = int(0x20656c72);
static const int FOURCC_RLE = int(0x20454c52);
static const int FOURCC_RLE4 = int(0x34454c52);
static const int FOURCC_RLE8 = int(0x38454c52);
static const int FOURCC_RMP4 = int(0x34504d52);
static const int FOURCC_RPZA = int(0x415a5052);
static const int FOURCC_RT21 = int(0x31325452);
static const int FOURCC_rv20 = int(0x30327672);
static const int FOURCC_rv30 = int(0x30337672);
static const int FOURCC_RV40 = int(0x30345652);
static const int FOURCC_RVX = int(0x20785652);
static const int FOURCC_s422 = int(0x32323473);
static const int FOURCC_SAN3 = int(0x334e4153);
static const int FOURCC_SDCC = int(0x43434453);
static const int FOURCC_SEDG = int(0x47444553);
static const int FOURCC_SFMC = int(0x434d4653);
static const int FOURCC_SMC = int(0x20434d53);
static const int FOURCC_SMP4 = int(0x34504d53);
static const int FOURCC_SMSC = int(0x43534d53);
static const int FOURCC_SMSD = int(0x44534d53);
static const int FOURCC_smsv = int(0x76736d73);
static const int FOURCC_SP40 = int(0x30345053);
static const int FOURCC_SP44 = int(0x34345053);
static const int FOURCC_SPIG = int(0x47495053);
static const int FOURCC_SQZ2 = int(0x325a5153);
static const int FOURCC_SV10 = int(0x30315653);
static const int FOURCC_STVA = int(0x41565453);
static const int FOURCC_STVB = int(0x42565453);
static const int FOURCC_STVC = int(0x43565453);
static const int FOURCC_STVX = int(0x58565453);
static const int FOURCC_STVY = int(0x59565453);
static const int FOURCC_SVQ1 = int(0x31515653);
static const int FOURCC_SVQ3 = int(0x33515653);
static const int FOURCC_TLMS = int(0x534d4c54);
static const int FOURCC_TLST = int(0x54534c54);
static const int FOURCC_TM20 = int(0x30324d54);
static const int FOURCC_TM2X = int(0x58324d54);
static const int FOURCC_TMIC = int(0x43494d54);
static const int FOURCC_TMOT = int(0x544f4d54);
static const int FOURCC_TR20 = int(0x30325254);
static const int FOURCC_TSCC = int(0x43435354);
static const int FOURCC_TV10 = int(0x30315654);
static const int FOURCC_TVJP = int(0x504a5654);
static const int FOURCC_TVMJ = int(0x4a4d5654);
static const int FOURCC_TY2C = int(0x43325954);
static const int FOURCC_TY2N = int(0x4e325954);
static const int FOURCC_TY0N = int(0x4e305954);
static const int FOURCC_UCOD = int(0x444f4355);
static const int FOURCC_ULTI = int(0x49544c55);
static const int FOURCC_v210 = int(0x30313276);
static const int FOURCC_V261 = int(0x31363256);
static const int FOURCC_V655 = int(0x35353656);
static const int FOURCC_VCR1 = int(0x31524356);
static const int FOURCC_VCR2 = int(0x32524356);
static const int FOURCC_VCR3 = int(0x33524356);
static const int FOURCC_VCR4 = int(0x34524356);
static const int FOURCC_VCR5 = int(0x35524356);
static const int FOURCC_VCR6 = int(0x36524356);
static const int FOURCC_VCR7 = int(0x37524356);
static const int FOURCC_VCR8 = int(0x38524356);
static const int FOURCC_VCR9 = int(0x39524356);
static const int FOURCC_VDCT = int(0x54434456);
static const int FOURCC_VDOM = int(0x4d4f4456);
static const int FOURCC_VDOW = int(0x574f4456);
static const int FOURCC_VDTZ = int(0x5a544456);
static const int FOURCC_VGPX = int(0x58504756);
static const int FOURCC_VIFP = int(0x50464956);
static const int FOURCC_VIDS = int(0x53444956);
static const int FOURCC_VIVO = int(0x4f564956);
static const int FOURCC_VIXL = int(0x4c584956);
static const int FOURCC_VLV1 = int(0x31564c56);
static const int FOURCC_VP30 = int(0x30335056);
static const int FOURCC_VP31 = int(0x31335056);
static const int FOURCC_VP40 = int(0x30345056);
static const int FOURCC_VP50 = int(0x30355056);
static const int FOURCC_VP60 = int(0x30365056);
static const int FOURCC_VP61 = int(0x31365056);
static const int FOURCC_VP62 = int(0x32365056);
static const int FOURCC_VQC1 = int(0x31435156);
static const int FOURCC_VQC2 = int(0x32435156);
static const int FOURCC_VQJC = int(0x434a5156);
static const int FOURCC_vssv = int(0x76737376);
static const int FOURCC_VUUU = int(0x55555556);
static const int FOURCC_VX1K = int(0x4b315856);
static const int FOURCC_VX2K = int(0x4b325856);
static const int FOURCC_VXSP = int(0x50535856);
static const int FOURCC_VYU9 = int(0x39555956);
static const int FOURCC_VYUY = int(0x59555956);
static const int FOURCC_WBVC = int(0x43564257);
static const int FOURCC_WHAM = int(0x4d414857);
static const int FOURCC_WINX = int(0x584e4957);
static const int FOURCC_WJPG = int(0x47504a57);
static const int FOURCC_WMV1 = int(0x31564d57);
static const int FOURCC_WMV2 = int(0x32564d57);
static const int FOURCC_WMV3 = int(0x33564d57);
static const int FOURCC_WMVA = int(0x41564d57);
static const int FOURCC_WNV1 = int(0x31564e57);
static const int FOURCC_WVC1 = int(0x31435657);
static const int FOURCC_x263 = int(0x33363278);
static const int FOURCC_X264 = int(0x34363258);
static const int FOURCC_XVID = int(0x44495658);
static const int FOURCC_XLV0 = int(0x30565658);
static const int FOURCC_XMPG = int(0x47504d58);
static const int FOURCC_XWV0 = int(0x30564d58);
static const int FOURCC_XWV1 = int(0x31564d58);
static const int FOURCC_XWV2 = int(0x32564d58);
static const int FOURCC_XWV3 = int(0x33564d58);
static const int FOURCC_XWV4 = int(0x34564d58);
static const int FOURCC_XWV5 = int(0x35564d58);
static const int FOURCC_XWV6 = int(0x36564d58);
static const int FOURCC_XWV7 = int(0x37564d58);
static const int FOURCC_XWV8 = int(0x38564d58);
static const int FOURCC_XWV9 = int(0x39564d58);
static const int FOURCC_XXAN = int(0x4e414358);
static const int FOURCC_Y16 = int(0x20363159);
static const int FOURCC_Y411 = int(0x31313459);
static const int FOURCC_Y41P = int(0x50313459);
static const int FOURCC_Y444 = int(0x34343459);
static const int FOURCC_Y8 = int(0x20203859);
static const int FOURCC_YC12 = int(0x32314359);
static const int FOURCC_YUV8 = int(0x38565559);
static const int FOURCC_YUV9 = int(0x39565559);
static const int FOURCC_YUVP = int(0x50565559);
static const int FOURCC_YUY2 = int(0x32595559);
static const int FOURCC_YUYV = int(0x56595559);
static const int FOURCC_YV12 = int(0x32315659);
static const int FOURCC_YV16 = int(0x36315659);
static const int FOURCC_YV92 = int(0x32395659);
static const int FOURCC_ZLIB = int(0x42494c5a);
static const int FOURCC_ZMBV = int(0x56424d5a);
static const int FOURCC_ZPEG = int(0x4745505a);
static const int FOURCC_ZyGo = int(0x6f67795a);
static const int FOURCC_ZYYY = int(0x5959595a);
static const int FOURCC_AVD1 = int(0x31445641);
static const int FOURCC_AVDJ = int(0x4a445641);
static const int FOURCC_AVdn = int(0x6e645641);
static const int FOURCC_AVdv = int(0x76645641);
static const int FOURCC_AV1x = int(0x78315641);
static const int FOURCC_dvc = int(0x20637664);
static const int FOURCC_dvcp = int(0x70637664);
static const int FOURCC_FLV1 = int(0x31564c46);
static const int FOURCC_HVC1 = int(0x31435648);
static const int FOURCC_s263 = int(0x33363273);
#define FOURCC_NAME_3IV1 L"3ivx"
#define FOURCC_NAME_3IV2 L"3ivx"
#define FOURCC_NAME_8BPS L"Planar RGB Codec"
#define FOURCC_NAME_AASC L"Autodesk Animator codec"
#define FOURCC_NAME_ABYR L"Kensington codec"
#define FOURCC_NAME_ADV1 L"WaveCodec"
#define FOURCC_NAME_ADVJ L"Avid M-JPEG"
#define FOURCC_NAME_AEMI L"Array VideoONE MPEG1-I Capture"
#define FOURCC_NAME_AFLI L"Autodesk Animator codec FLI"
#define FOURCC_NAME_AFLC L"Autodesk Animator codec FLC"
#define FOURCC_NAME_AJPG L"22fps JPEG-based codec used for movie capture by some digi"\
	L"tal cameras"
#define FOURCC_NAME_AMPG L"Array VideoONE MPEG"
#define FOURCC_NAME_ANIM L"Intel RDX"
#define FOURCC_NAME_AP41 L"AngelPotion Definitive"
#define FOURCC_NAME_ASLC L"Alparysoft Lossless Codec"
#define FOURCC_NAME_ASV1 L"Asus Video"
#define FOURCC_NAME_ASV2 L"Asus Video (2)"
#define FOURCC_NAME_ASVX L"Asus Video 2.0"
#define FOURCC_NAME_AUR2 L"Aura 2 Codec - YUV 422"
#define FOURCC_NAME_AURA L"Aura 1 Codec - YUV 411"
#define FOURCC_NAME_AVC1 L"Advanced Video Coding"
#define FOURCC_NAME_AVRN L"Avid M-JPEG"
#define FOURCC_NAME_BA81 L"Raw 8bit RGB Bayer"
#define FOURCC_NAME_BINK L"Bink Video"
#define FOURCC_NAME_BLZ0 L"MPEG-4 codec used in WarCraft 3 movies"
#define FOURCC_NAME_BT20 L"Prosumer Video"
#define FOURCC_NAME_BTCV L"Composite Video Codec"
#define FOURCC_NAME_BW10 L"Broadway MPEG Capture/Compression"
#define FOURCC_NAME_BYR1 L"Raw 8bit RGB Bayer"
#define FOURCC_NAME_BYR2 L"Raw 16bit RGB Bayer"
#define FOURCC_NAME_CC12 L"YUV12 Codec"
#define FOURCC_NAME_CDVC L"Canopus DV Codec"
#define FOURCC_NAME_CFCC L"DPS Perception"
#define FOURCC_NAME_CGDI L"Camcorder Video"
#define FOURCC_NAME_CHAM L"Caviara Champagne"
#define FOURCC_NAME_CMYK L"Uncompressed CMYK"
#define FOURCC_NAME_CJPG L"WebCam JPEG"
#define FOURCC_NAME_CPLA L"YUV 4:2:0"
#define FOURCC_NAME_CRAM L"Microsoft Video 1"
#define FOURCC_NAME_CSCD L"CamStudio Codec"
#define FOURCC_NAME_CTRX L"Citrix Scalable Video Codec"
#define FOURCC_NAME_CVID L"Cinepak"
#define FOURCC_NAME_CWLT L"Color WLT DIB"
#define FOURCC_NAME_CXY1 L"Conexant YUV 4:1:1"
#define FOURCC_NAME_CXY2 L"Conexant YUV 4:2:2"
#define FOURCC_NAME_CYUV L"Creative YUV"
#define FOURCC_NAME_CYUY L"ATI Technologies YUY"
#define FOURCC_NAME_D261 L"H.261"
#define FOURCC_NAME_D263 L"H.263"
#define FOURCC_NAME_davc L"MPEG-4/H.264"
#define FOURCC_NAME_DCL1 L"Data Connection Conferencing Codec"
#define FOURCC_NAME_DCL2 L"Data Connection Multimedia Conferencing Codec"
#define FOURCC_NAME_DCL3 L"Data Connection Enhanced Conferencing Codec"
#define FOURCC_NAME_DCL4 L"Data Connection Extended Conferencing Codec"
#define FOURCC_NAME_DCL5 L"Data Connection Media Conferencing Codec"
#define FOURCC_NAME_DIV3 L"DivX MPEG-4 Low motion codec"
#define FOURCC_NAME_DIV4 L"DivX MPEG-4 Fast motion codec"
#define FOURCC_NAME_DIV5 L"Apparently almost as old as DIV3 and DIV4. Changing DIV5 A"\
	L"VI's FOURCC to DIV3 or DIV4 seems to allow them to play ju"\
	L"st fine"
#define FOURCC_NAME_DIVX L"DivX OpenDivX"
#define FOURCC_NAME_divx1 L"Apparently used interchangeably with \"DIVX\""
#define FOURCC_NAME_DM4V L"MPEG4 codec compatible with DivX4 and 5"
#define FOURCC_NAME_dmb1 L"Rainbow Runner hardware compression"
#define FOURCC_NAME_DMB2 L"MJPEG codec used by Paradigm"
#define FOURCC_NAME_DMK2 L"Movies generated by a ViewSonic V36 PDA appear to be AVI f"\
	L"iles using this video codec"
#define FOURCC_NAME_DSVD L"DV Codec"
#define FOURCC_NAME_DUCK L"TrueMotion S"
#define FOURCC_NAME_dv25 L"DVCPRO"
#define FOURCC_NAME_dv50 L"DVCPRO 50"
static const System::WideChar FOURCC_NAME_DVAN = (System::WideChar)(0x3f);
#define FOURCC_NAME_DVCS L"DV Video"
#define FOURCC_NAME_DVE2 L"DVE-2 Videoconferencing Codec"
#define FOURCC_NAME_dvh1 L"SMPTE 370M"
#define FOURCC_NAME_dvhd L"50Mbps Consumer DV"
#define FOURCC_NAME_dvsd1 L"MiroVideo DV300 SW only CoDec"
#define FOURCC_NAME_DVSD L"25Mbps Consumer DV"
#define FOURCC_NAME_dvsl L"12.5Mbps Consumer DV"
#define FOURCC_NAME_DVX1 L"DVX1000SP Video Decoder"
#define FOURCC_NAME_DVX2 L"DVX2000S Video Decoder"
#define FOURCC_NAME_DVX3 L"DVX3000S Video Decoder"
#define FOURCC_NAME_DX50 L"DivX MPEG-4 version 5"
#define FOURCC_NAME_DXGM L"The movies in the game \"Lord of the Rings: Return of the "\
	L"King\" are encoded in this format"
#define FOURCC_NAME_DXTn L"DirectX Compressed Texture"
#define FOURCC_NAME_DXTC L"DirectX Texture Compression"
#define FOURCC_NAME_ELK0 L"Codec used by some Elsa graphics cards"
#define FOURCC_NAME_EKQ0 L"Elsa Quick Codec"
#define FOURCC_NAME_EM2V L"Etymonix MPEG-2 Video"
#define FOURCC_NAME_ES07 L"Eyestream 7 Codec"
#define FOURCC_NAME_ESCP L"Escape Codec"
#define FOURCC_NAME_ETV1 L"eTreppid Video Codec"
#define FOURCC_NAME_ETV2 L"eTreppid Video Codec"
#define FOURCC_NAME_ETV3 L"eTreppid Video Codec"
#define FOURCC_NAME_FFV1 L"FFMPEG Codec"
#define FOURCC_NAME_FLJP L"Field Encoded Motion JPEG"
#define FOURCC_NAME_FMP4 L"FFMpeg"
#define FOURCC_NAME_FMVC L"FM Screen Capture Codec"
#define FOURCC_NAME_FPS1 L"Fraps Codec"
#define FOURCC_NAME_FRWA L"Forward Motion JPEG with alpha channel"
#define FOURCC_NAME_FRWD L"Forward Motion JPEG"
#define FOURCC_NAME_FVF1 L"Fractal Video Frame"
#define FOURCC_NAME_GEOX L"GEOMPEG4"
#define FOURCC_NAME_GJPG L"GT891x Codec"
#define FOURCC_NAME_GLZW L"Motion LZW"
#define FOURCC_NAME_GPEG L"Motion JPEG"
#define FOURCC_NAME_GWLT L"Greyscale WLT DIB"
#define FOURCC_NAME_H260 L"ITU H.260"
#define FOURCC_NAME_H261 L"ITU H.261"
#define FOURCC_NAME_H262 L"ITU H.262"
#define FOURCC_NAME_H263 L"ITU H.263"
#define FOURCC_NAME_H264 L"ITU H.264"
#define FOURCC_NAME_H265 L"ITU H.265"
#define FOURCC_NAME_H266 L"ITU H.266"
#define FOURCC_NAME_H267 L"ITU H.267"
#define FOURCC_NAME_H268 L"ITU H.268"
#define FOURCC_NAME_H269 L"ITU H.269"
#define FOURCC_NAME_HDYC L"Raw YUV 4:2:2"
#define FOURCC_NAME_HDV1 L"JVC records at 19 megabits per second in MPEG-2 with a res"\
	L"olution of 1280x720(progressive)"
#define FOURCC_NAME_HDV2 L"Sony and Canon records in MPEG-2 at 25 megabits per second"\
	L" with a resolution of 1920x1080(interlaced)"
#define FOURCC_NAME_HFYU L"Huffman Lossless Codec"
#define FOURCC_NAME_HMCR L"Rendition Motion Compensation Format"
#define FOURCC_NAME_HMRR L"Rendition Motion Compensation Format"
#define FOURCC_NAME_i263 L"ITU H.263"
#define FOURCC_NAME_IAN L"Indeo 4 Codec"
#define FOURCC_NAME_ICLB L"CellB Videoconferencing Codec"
#define FOURCC_NAME_IGOR L"Power DVD"
#define FOURCC_NAME_IJPG L"Intergraph JPEG"
#define FOURCC_NAME_ILVC L"Layered Video"
#define FOURCC_NAME_ILVR L"ITU H.263+ Codec"
#define FOURCC_NAME_IPDV L"Giga AVI DV Codec"
#define FOURCC_NAME_IR21 L"Indeo 2.1"
#define FOURCC_NAME_IRAW L"Intel Uncompressed UYUV"
#define FOURCC_NAME_ISME L"May be installed by Roxio DVD Creator 6"
#define FOURCC_NAME_IV30 L"Indeo 3.0"
#define FOURCC_NAME_IV31 L"Indeo 3.1"
#define FOURCC_NAME_IV32 L"Indeo 3.2"
#define FOURCC_NAME_IV33 L"Indeo 3.3"
#define FOURCC_NAME_IV34 L"Indeo 3.4"
#define FOURCC_NAME_IV35 L"Indeo 3.5"
#define FOURCC_NAME_IV36 L"Indeo 3.6"
#define FOURCC_NAME_IV37 L"Indeo 3.7"
#define FOURCC_NAME_IV38 L"Indeo 3.8"
#define FOURCC_NAME_IV39 L"Indeo 3.9"
#define FOURCC_NAME_IV40 L"Indeo Interactive 4.0"
#define FOURCC_NAME_IV41 L"Indeo Interactive 4.1"
#define FOURCC_NAME_IV42 L"Indeo Interactive 4.2"
#define FOURCC_NAME_IV43 L"Indeo Interactive 4.3"
#define FOURCC_NAME_IV44 L"Indeo Interactive 4.4"
#define FOURCC_NAME_IV45 L"Indeo Interactive 4.5"
#define FOURCC_NAME_IV46 L"Indeo Interactive 4.6"
#define FOURCC_NAME_IV47 L"Indeo Interactive 4.7"
#define FOURCC_NAME_IV48 L"Indeo Interactive 4.8"
#define FOURCC_NAME_IV49 L"Indeo Interactive 4.9"
#define FOURCC_NAME_IV50 L"Indeo Interactive 5.0"
#define FOURCC_NAME_JBYR L"Kensington"
#define FOURCC_NAME_jpeg L"JPEG Still Image"
#define FOURCC_NAME_JPGL L"PICVideo\u2122 Lossless JPEG Codec"
#define FOURCC_NAME_KMVC L"Karl Morton's Video Codec (presumably)"
#define FOURCC_NAME_L261 L"LEAD H.261"
#define FOURCC_NAME_L263 L"LEAD H.263"
#define FOURCC_NAME_LBYR L"Creative WebCam codec"
#define FOURCC_NAME_LCMW L"LEAD MCMW Video Codec"
#define FOURCC_NAME_LCW2 L"LEAD MJPEG2000"
#define FOURCC_NAME_LEAD L"LEAD Video Codec"
#define FOURCC_NAME_LGRY L"Grayscale Image"
#define FOURCC_NAME_LJ11 L"LEAD JPEG 4:1:1"
#define FOURCC_NAME_LJ22 L"LEAD JPEG 4:2:2"
#define FOURCC_NAME_LJ2K L"LEAD MJPEG 2000"
#define FOURCC_NAME_LJ44 L"LEAD JPEG 4:4:4"
#define FOURCC_NAME_Ljpg L"LEAD MJPEG CoDec"
#define FOURCC_NAME_LMP2 L"LEAD MPEG-2 Video Codec"
#define FOURCC_NAME_LMP4 L"LEAD MPEG-4 Video Codec"
#define FOURCC_NAME_LSVC L"Lightning Strike Video Codec Old Version"
#define FOURCC_NAME_LSVM L"Lightning Strike Video Codec Old Version"
#define FOURCC_NAME_LSVX L"Lightning Strike Video Codec"
#define FOURCC_NAME_LZO1 L"Lempel-Ziv-Oberhumer Codec"
#define FOURCC_NAME_M261 L"H.261"
#define FOURCC_NAME_M263 L"H.263"
#define FOURCC_NAME_M4CC L"MPEG-4"
#define FOURCC_NAME_m4cc1 L"MPEG-4"
#define FOURCC_NAME_M4S2 L"MPEG-4(automatic WMP download) compliant to MPEG-4 version"\
	L" 2 simple profile"
#define FOURCC_NAME_MC12 L"Motion Compensation Format"
#define FOURCC_NAME_MCAM L"Motion Compensation Format"
#define FOURCC_NAME_MJ2C L"Motion JPEG 2000"
#define FOURCC_NAME_mJPG1 L"Motion JPEG including Huffman Tables"
#define FOURCC_NAME_MJPG L"Motion JPEG"
#define FOURCC_NAME_MMES L"MPEG-2 ES"
#define FOURCC_NAME_MP2A L"Eval download MPEG-2 Audio"
#define FOURCC_NAME_MP2T L"Eval download MPEG-2 Transport Stream"
#define FOURCC_NAME_MP2V L"Eval download MPEG-2 Video"
#define FOURCC_NAME_MP42 L"MPEG-4(automatic WMP download) Windows Media Codecs 8.0 fo"\
	L"r IT Professionals"
#define FOURCC_NAME_MP43 L"MPEG-4(automatic WMP download)"
#define FOURCC_NAME_MP4A L"Eval download MPEG-4 Audio"
#define FOURCC_NAME_MP4S L"MPEG-4(automatic WMP download) first ISO standard codec"
#define FOURCC_NAME_MP4T L"Eval download MPEG-4 Transport Stream"
#define FOURCC_NAME_mp4v1 L"MPEG-4 Video"
#define FOURCC_NAME_MP4V L"Eval download MPEG-4 Video"
#define FOURCC_NAME_MPEG L"MPEG Video"
#define FOURCC_NAME_MPG4 L"MPEG-4 Video High Speed Compressor"
#define FOURCC_NAME_MPGI L"Editable MPEG codec"
#define FOURCC_NAME_MRCA L"MrCodec"
#define FOURCC_NAME_MRLE L"Microsoft RLE"
#define FOURCC_NAME_MSVC L"Microsoft Video 1"
#define FOURCC_NAME_MSZH L"AVImszh"
#define FOURCC_NAME_MTX1 L"Matrox 1"
#define FOURCC_NAME_MTX2 L"Matrox 2"
#define FOURCC_NAME_MTX3 L"Matrox 3"
#define FOURCC_NAME_MTX4 L"Matrox 4"
#define FOURCC_NAME_MTX5 L"Matrox 5"
#define FOURCC_NAME_MTX6 L"Matrox 6"
#define FOURCC_NAME_MTX7 L"Matrox 7"
#define FOURCC_NAME_MTX8 L"Matrox 8"
#define FOURCC_NAME_MTX9 L"Matrox 9"
#define FOURCC_NAME_MVI1 L"Motion Pixels MVI1 Codec"
#define FOURCC_NAME_MVI2 L"Motion Pixels MVI2 Codec"
#define FOURCC_NAME_MWV1 L"Aware Motion Wavelets"
#define FOURCC_NAME_nAVI L"SMR Codec (hack of Microsoft Mpeg-4)"
#define FOURCC_NAME_NDSC L"Nero Digital Cinema"
#define FOURCC_NAME_ndsm L"Nero MPEG-4"
#define FOURCC_NAME_NDSP L"Nero Digital Portable"
#define FOURCC_NAME_ndsp1 L"Nero Digital Portable"
#define FOURCC_NAME_NDSS L"Nero Digital Standard"
#define FOURCC_NAME_ndss1 L"Nero Digital Standard"
#define FOURCC_NAME_NDXC L"Nero Digital AVC Cinema"
#define FOURCC_NAME_NDXH L"Nero Digital AVC HDTV"
#define FOURCC_NAME_NDXP L"Nero Digital AVC Portable"
#define FOURCC_NAME_NDXS L"Nero Digital AVC Standard"
#define FOURCC_NAME_NTN1 L"Video Compression 1"
#define FOURCC_NAME_NTN2 L"Video Compression 2"
#define FOURCC_NAME_NVDS L"NVidia Texture Format"
#define FOURCC_NAME_NVHS L"NVidia Texture Format"
#define FOURCC_NAME_NHVU L"NVidia Texture Format"
#define FOURCC_NAME_NVS0 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 0"
#define FOURCC_NAME_NVS1 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 1"
#define FOURCC_NAME_NVS2 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 2"
#define FOURCC_NAME_NVS3 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 3"
#define FOURCC_NAME_NVS4 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 4"
#define FOURCC_NAME_NVS5 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 5"
#define FOURCC_NAME_NVT0 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 0"
#define FOURCC_NAME_NVT1 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 1"
#define FOURCC_NAME_NVT2 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 2"
#define FOURCC_NAME_NVT3 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 3"
#define FOURCC_NAME_NVT4 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 4"
#define FOURCC_NAME_NVT5 L"GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 5"
#define FOURCC_NAME_PDVC L"DVC codec"
#define FOURCC_NAME_PGVV L"Radius Video Vision"
#define FOURCC_NAME_PHMO L"Photomotion"
#define FOURCC_NAME_PIM1 L"Pinnacle MPEG-1 based codec"
#define FOURCC_NAME_PIM2 L"Pinnacle DC1000 firewire video editing card supports this "\
	L"format"
#define FOURCC_NAME_pimj L"Pegasus Lossless JPEG"
#define FOURCC_NAME_PIXL L"Video XL"
#define FOURCC_NAME_PJPG L"PA MJPEG"
#define FOURCC_NAME_PVEZ L"PowerEZ"
#define FOURCC_NAME_PVMM L"PacketVideo Corporation MPEG-4"
#define FOURCC_NAME_PVW2 L"Pegasus Wavelet 2000 Compression"
#define FOURCC_NAME_QPEG L"QPEG"
#define FOURCC_NAME_qpeq1 L"QPEG 1.1"
#define FOURCC_NAME_raw L"Raw RGB"
#define FOURCC_NAME_RGBT L"Raw RGB 32Bit"
#define FOURCC_NAME_rle1 L"Apple Animation"
#define FOURCC_NAME_RLE L"Run Length Encoder"
#define FOURCC_NAME_RLE4 L"4bpp Run Length Encoder"
#define FOURCC_NAME_RLE8 L"8bpp Run Length Encoder"
#define FOURCC_NAME_RMP4 L"MPEG-4 AS Profile Codec"
#define FOURCC_NAME_RPZA L"Apple Video"
#define FOURCC_NAME_RT21 L"Real Time Video 2.1"
#define FOURCC_NAME_rv20 L"RealVideo G2"
#define FOURCC_NAME_rv30 L"RealVideo 8"
#define FOURCC_NAME_RV40 L"RealVideo 10"
#define FOURCC_NAME_RVX L"RDX"
#define FOURCC_NAME_s422 L"VideoCap C210 YUV Codec"
#define FOURCC_NAME_SAN3 L"DivX 3"
#define FOURCC_NAME_SDCC L"Digital Camera Codec"
#define FOURCC_NAME_SEDG L"Samsung MPEG-4"
#define FOURCC_NAME_SFMC L"Surface Fitting Method"
#define FOURCC_NAME_SMC L"Apple Graphics"
#define FOURCC_NAME_SMP4 L"Samsung VP-ms15 Digicam"
#define FOURCC_NAME_SMSC L"Proprietary codec"
#define FOURCC_NAME_SMSD L"Proprietary codec"
#define FOURCC_NAME_smsv L"Wavelet Video"
#define FOURCC_NAME_SP40 L"uncompressed YUV format"
#define FOURCC_NAME_SP44 L"Presumably a precursor to SP54"
#define FOURCC_NAME_SPIG L"Spigot"
#define FOURCC_NAME_SQZ2 L"VXTreme Video Codec V2"
#define FOURCC_NAME_SV10 L"Video R1"
#define FOURCC_NAME_STVA L"ST CMOS Imager Data (Bayer)"
#define FOURCC_NAME_STVB L"ST CMOS Imager Data (Nudged Bayer)"
#define FOURCC_NAME_STVC L"ST CMOS Imager Data (Bunched)"
#define FOURCC_NAME_STVX L"ST CMOS Imager Data (Extended CODEC Data Format)"
#define FOURCC_NAME_STVY L"ST CMOS Imager Data (Extended CODEC Data Format with Corre"\
	L"ction Data)"
#define FOURCC_NAME_SVQ1 L"Sorenson Video 1"
#define FOURCC_NAME_SVQ3 L"Sorenson Video 3"
#define FOURCC_NAME_TLMS L"Motion Intraframe Codec"
#define FOURCC_NAME_TLST L"Motion Intraframe Codec"
#define FOURCC_NAME_TM20 L"TrueMotion 2.0"
#define FOURCC_NAME_TM2X L"TrueMotion 2X"
#define FOURCC_NAME_TMIC L"Motion Intraframe Codec"
#define FOURCC_NAME_TMOT L"TrueMotion S"
#define FOURCC_NAME_TR20 L"TrueMotion RT 2.0"
#define FOURCC_NAME_TSCC L"TechSmith Screen Capture Codec"
#define FOURCC_NAME_TV10 L"Tecomac Low-Bit Rate Codec"
#define FOURCC_NAME_TVJP L"Pinnacle Targa 2000 board"
#define FOURCC_NAME_TVMJ L"Pinnacle Targa 2000 board"
#define FOURCC_NAME_TY2C L"Trident Decompression Driver"
#define FOURCC_NAME_TY2N L"Trident Microsystems"
#define FOURCC_NAME_TY0N L"Trident Microsystems"
#define FOURCC_NAME_UCOD L"ClearVideo"
#define FOURCC_NAME_ULTI L"Ultimotion"
#define FOURCC_NAME_v210 L"10-bit 4:2:2 Component YCbCr"
#define FOURCC_NAME_V261 L"Lucent VX2000S"
#define FOURCC_NAME_V655 L"YUV 4:2:2"
#define FOURCC_NAME_VCR1 L"ATI Video Codec 1"
#define FOURCC_NAME_VCR2 L"ATI Video Codec 2"
#define FOURCC_NAME_VCR3 L"ATI Video Codec 3"
#define FOURCC_NAME_VCR4 L"ATI Video Codec 4"
#define FOURCC_NAME_VCR5 L"ATI Video Codec 5"
#define FOURCC_NAME_VCR6 L"ATI Video Codec 6"
#define FOURCC_NAME_VCR7 L"ATI Video Codec 7"
#define FOURCC_NAME_VCR8 L"ATI Video Codec 8"
#define FOURCC_NAME_VCR9 L"ATI Video Codec 9"
#define FOURCC_NAME_VDCT L"VideoMaker Pro DIB"
#define FOURCC_NAME_VDOM L"VDOWave"
#define FOURCC_NAME_VDOW L"VDOLive"
#define FOURCC_NAME_VDTZ L"VideoTizer YUV Codec"
#define FOURCC_NAME_VGPX L"VideoGramPix"
#define FOURCC_NAME_VIFP L"VFAPI Codec"
#define FOURCC_NAME_VIDS L"YUV 4:2:2 CCIR 601 for V422"
#define FOURCC_NAME_VIVO L"Vivo H.263"
#define FOURCC_NAME_VIXL L"Video XL"
#define FOURCC_NAME_VLV1 L"VideoLogic's Captivator product"
#define FOURCC_NAME_VP30 L"VP3"
#define FOURCC_NAME_VP31 L"VP31"
#define FOURCC_NAME_VP40 L"VP4"
#define FOURCC_NAME_VP50 L"VP5"
#define FOURCC_NAME_VP60 L"VP6"
#define FOURCC_NAME_VP61 L"VP61"
#define FOURCC_NAME_VP62 L"VP62"
#define FOURCC_NAME_VQC1 L"VideoQuest Codec 1"
#define FOURCC_NAME_VQC2 L"VideoQuest Codec 2"
#define FOURCC_NAME_VQJC L"VQJC Decompression"
#define FOURCC_NAME_vssv L"VSS Video"
static const System::WideChar FOURCC_NAME_VUUU = (System::WideChar)(0x3f);
#define FOURCC_NAME_VX1K L"VX1000S Video Codec"
#define FOURCC_NAME_VX2K L"VX2000S Video Codec"
#define FOURCC_NAME_VXSP L"VX1000SP Video Codec"
#define FOURCC_NAME_VYU9 L"ATI YUV"
#define FOURCC_NAME_VYUY L"ATI YUV"
#define FOURCC_NAME_WBVC L"W9960"
#define FOURCC_NAME_WHAM L"Microsoft Video 1"
#define FOURCC_NAME_WINX L"Winnov Software Compression"
#define FOURCC_NAME_WJPG L"Winbond JPEG"
#define FOURCC_NAME_WMV1 L"Windows Media Video 7"
#define FOURCC_NAME_WMV2 L"Windows Media Video 8"
#define FOURCC_NAME_WMV3 L"Windows Media Video 9"
#define FOURCC_NAME_WMVA L"Windows Media Video 9 Advanced Profile"
#define FOURCC_NAME_WNV1 L"Winnov Hardware Compression"
#define FOURCC_NAME_WVC1 L"SMPTE VC1"
#define FOURCC_NAME_x263 L"H.263 codec. This one is apparently used by an IBM-branded"\
	L" webcam"
#define FOURCC_NAME_X264 L"H.264"
#define FOURCC_NAME_XVID L"XVID MPEG-4"
#define FOURCC_NAME_XLV0 L"XL Video Decoder"
#define FOURCC_NAME_XMPG L"XING MPEG"
#define FOURCC_NAME_XWV0 L"XiWave Video Codec 0"
#define FOURCC_NAME_XWV1 L"XiWave Video Codec 1"
#define FOURCC_NAME_XWV2 L"XiWave Video Codec 2"
#define FOURCC_NAME_XWV3 L"XiWave Video Codec 3"
#define FOURCC_NAME_XWV4 L"XiWave Video Codec 4"
#define FOURCC_NAME_XWV5 L"XiWave Video Codec 5"
#define FOURCC_NAME_XWV6 L"XiWave Video Codec 6"
#define FOURCC_NAME_XWV7 L"XiWave Video Codec 7"
#define FOURCC_NAME_XWV8 L"XiWave Video Codec 8"
#define FOURCC_NAME_XWV9 L"XiWave Video Codec 9"
#define FOURCC_NAME_XXAN L"Wing Commander 3 and 4 movies"
#define FOURCC_NAME_Y16 L"16bpp Grayscale Video"
#define FOURCC_NAME_Y411 L"YUV 4:1:1"
#define FOURCC_NAME_Y41P L"Brooktree YUV 4:1:1"
#define FOURCC_NAME_Y444 L"Format provided by the Windows 2000 drivers for the iRez S"\
	L"tealth Fire camera. Seems to be a copy of IYU2"
#define FOURCC_NAME_Y8 L"Grayscale video"
#define FOURCC_NAME_YC12 L"YUV 12 codec"
#define FOURCC_NAME_YUV8 L"Caviar YUV8"
#define FOURCC_NAME_YUV9 L"YUV9 Raw Format"
#define FOURCC_NAME_YUVP L"An uncompressed YCrCb 4:2:2 format using 10-bit precision "\
	L"components ordered Y0 U0 Y1 V0"
#define FOURCC_NAME_YUY2 L"Raw, uncompressed YUV 4:2:2"
#define FOURCC_NAME_YUYV L"Compressed YUV format"
#define FOURCC_NAME_YV12 L"YUV 4:2:0 Planar"
#define FOURCC_NAME_YV16 L"YUV 4:2:2 Planar"
#define FOURCC_NAME_YV92 L"Intel's Smart Video Recorder"
#define FOURCC_NAME_ZLIB L"generic lossless codec"
#define FOURCC_NAME_ZMBV L"The DoxBox Project"
#define FOURCC_NAME_ZPEG L"Video Zipper"
#define FOURCC_NAME_ZyGo L"ZyGoVideo"
static const System::WideChar FOURCC_NAME_ZYYY = (System::WideChar)(0x3f);
#define FOURCC_NAME_AVD1 L"Avid DVCPro HD"
#define FOURCC_NAME_AVDJ L"Avid Meridian JFIF Compressed Independent JPEG Group"
#define FOURCC_NAME_AVdn L"Avid DNxHD"
#define FOURCC_NAME_AVdv L"Avid DV25 & 50"
#define FOURCC_NAME_AV1x L"Avid 1:1x MXF Uncompressed"
#define FOURCC_NAME_dvc L"Apple QuickTime DV (DVCPRO NTSC)"
#define FOURCC_NAME_dvcp L"Apple QuickTime DV (DVCPRO PAL)"
#define FOURCC_NAME_FLV1 L"Sorenson Spark"
#define FOURCC_NAME_HVC1 L"High Efficiency Video Coding"
#define FOURCC_NAME_s263 L"H.263"
extern DELPHI_PACKAGE System::StaticArray<GUID, 27> WMProfiles8;
extern DELPHI_PACKAGE Wmutils__1 WMProfilesNames8;
extern DELPHI_PACKAGE Wmutils__2 SquareFrameSizeNames;
extern DELPHI_PACKAGE System::StaticArray<TSquareFrameFormat, 10> SquareFrameFormats;
//static const System::Int8 DXDIAG_DX9_SDK_VERSION = System::Int8(0x6f);
//static const HRESULT DXDIAG_E_INSUFFICIENT_BUFFER = HRESULT(-2147024774);
extern DELPHI_PACKAGE GUID CLSID_DxDiagProvider;
extern DELPHI_PACKAGE GUID IID_IDxDiagProvider;
extern DELPHI_PACKAGE GUID IID_IDxDiagContainer;
static const unsigned RESOLUTION = unsigned(0x1);
static const int ADVISE_CACHE = int(4);
static const __int64 MILLISECONDS = 0x00000000000003e8LL;
static const __int64 NANOSECONDS_ = 0x000000003b9aca00LL;
static const __int64 UNITS = 0x0000000000989680LL;
static const __int64 TimeZero = 0LL;
extern DELPHI_PACKAGE GUID IID_IDirectDrawKernel;
extern DELPHI_PACKAGE GUID IID_IDirectDrawSurfaceKernel;
extern DELPHI_PACKAGE TWMProfiles8 __fastcall ProfileFromGUID(const GUID &GUID);
extern DELPHI_PACKAGE unsigned __fastcall GetBitmapSize(Winapi::Windows::PBitmapInfoHeader Header);
extern DELPHI_PACKAGE GUID __stdcall GetTrueColorType(Winapi::Windows::PBitmapInfoHeader bmiHeader);
extern DELPHI_PACKAGE GUID __stdcall GetBitmapSubtype(Winapi::Windows::PBitmapInfoHeader bmiHeader);
extern DELPHI_PACKAGE void __fastcall FreeAndNil(void *Obj);
extern DELPHI_PACKAGE HRESULT __fastcall AddGraphToRot(_di_IFilterGraph Graph, /* out */ int &ID);
extern DELPHI_PACKAGE HRESULT __fastcall RemoveGraphFromRot(int ID);
extern DELPHI_PACKAGE TWMDVDTimecode __fastcall IntToTimeCode(int x);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetEventCodeDef(int code);
extern DELPHI_PACKAGE void __fastcall DeleteMediaType(Winapi::Directshow9::PAMMediaType pmt);
extern DELPHI_PACKAGE Winapi::Directshow9::PAMMediaType __fastcall CreateMediaType(Winapi::Directshow9::PAMMediaType pSrc);
extern DELPHI_PACKAGE void __fastcall CopyMediaType(Winapi::Directshow9::PAMMediaType pmtTarget, Winapi::Directshow9::PAMMediaType pmtSource);
extern DELPHI_PACKAGE void __fastcall FreeMediaType(Winapi::Directshow9::PAMMediaType mt);
extern DELPHI_PACKAGE HRESULT __fastcall CreateAudioMediaType(Winapi::Mmsystem::PWaveFormatEx pwfx, Winapi::Directshow9::PAMMediaType pmt, bool bSetFormat);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetWaveFormatName(System::Word WaveFormat);
extern DELPHI_PACKAGE GUID __fastcall FOURCCMap(unsigned Fourcc);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetFOURCC(unsigned Fourcc);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetFOURCCName(unsigned Fourcc);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetErrorString(HRESULT hr);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetMediaTypeDescription(Winapi::Directshow9::PAMMediaType MediaType);
extern DELPHI_PACKAGE HRESULT __fastcall ShowFilterPropertyPage(NativeUInt parent, _di_IBaseFilter Filter, TPropertyPage PropertyPage = (TPropertyPage)(0x0));
extern DELPHI_PACKAGE bool __fastcall HaveFilterPropertyPage(_di_IBaseFilter Filter, TPropertyPage PropertyPage = (TPropertyPage)(0x0));
extern DELPHI_PACKAGE HRESULT __fastcall ShowPinPropertyPage(NativeUInt parent, _di_IPin Pin);
extern DELPHI_PACKAGE unsigned __fastcall RefTimeToMiliSec(__int64 RefTime);
extern DELPHI_PACKAGE double __fastcall RefTimeToSampleTime(__int64 RefTime);
extern DELPHI_PACKAGE __int64 __fastcall MiliSecToRefTime(__int64 Milisec);
extern DELPHI_PACKAGE __int64 __fastcall SampleTimeToRefTime(double SampleTime);
extern DELPHI_PACKAGE int __fastcall GetBitmapFormatSize(const tagBITMAPINFOHEADER &Header);
extern DELPHI_PACKAGE System::Types::TRect __fastcall GetSourceRectFromMediaType(const _AMMediaType &MediaType);
extern DELPHI_PACKAGE System::Types::TRect __fastcall StretchRect(const System::Types::TRect &R, const System::Types::TRect &IR);
extern DELPHI_PACKAGE HRESULT __fastcall CheckDSError(HRESULT HR);
extern DELPHI_PACKAGE System::UnicodeString __fastcall WMWaveOutGetErrorText(int Error);
extern DELPHI_PACKAGE System::UnicodeString __fastcall WMWaveInGetErrorText(int Error);
extern DELPHI_PACKAGE bool __fastcall IsValidTimeCode(System::UnicodeString ATC, double AFrameRate = 2.997000E+01);
extern DELPHI_PACKAGE System::UnicodeString __fastcall FrameToTimeCode(int AFrame, double AFrameRate = 2.997000E+01);
extern DELPHI_PACKAGE double __fastcall FrameToSampleTime(int AFrame, double AFrameRate = 2.997000E+01);
extern DELPHI_PACKAGE System::UnicodeString __fastcall SampleTimeToTimeCode(double ASampleTime, double AFrameRate = 2.997000E+01);
extern DELPHI_PACKAGE int __fastcall SampleTimeToFrame(double ASampleTime, double AFrameRate = 2.997000E+01);
extern DELPHI_PACKAGE double __fastcall TimeCodeToSampleTime(System::UnicodeString ATC, double AFrameRate = 2.997000E+01);
extern DELPHI_PACKAGE int __fastcall TimeCodeToFrame(System::UnicodeString ATC, double AFrameRate = 2.997000E+01);
extern DELPHI_PACKAGE _di_IMoniker __fastcall GetMonikerByCLSID(const GUID &CLSID);
extern DELPHI_PACKAGE void __fastcall DrawParentImage(Vcl::Controls::TControl* Control, Vcl::Graphics::TCanvas* Dest);
extern DELPHI_PACKAGE void __fastcall DrawBlendLine(Vcl::Graphics::TCanvas* ACanvas, int ALeft, int ATop, int AWidth, int AHeight, System::Uitypes::TColor ABlendColor, double ABlendFactor);
extern DELPHI_PACKAGE void __fastcall Frame3DBorder(Vcl::Graphics::TCanvas* Canvas, const System::Types::TRect &Rect, System::Uitypes::TColor TopColor, System::Uitypes::TColor BottomColor, int Width);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetLocalIPAddress(void);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetDXSDKMediaPath(void);
extern DELPHI_PACKAGE HBITMAP __fastcall CopyScreenToBitmap(const System::Types::TRect &Rect, System::PByte pData, Winapi::Windows::PBitmapInfo pHeader);
extern DELPHI_PACKAGE System::Types::TRect __fastcall GetResizeRegion(int ASrcWidth, int ASrcHeight, int ADstWidth, int ADstHeight, double APixelAspectRatio);
extern DELPHI_PACKAGE HRESULT __fastcall FindRenderer(_di_IGraphBuilder pGB, const System::PGUID mediatype, /* out */ _di_IBaseFilter &ppFilter);
extern DELPHI_PACKAGE HRESULT __fastcall FindAudioRenderer(_di_IGraphBuilder pGB, /* out */ _di_IBaseFilter &ppFilter);
extern DELPHI_PACKAGE HRESULT __fastcall FindVideoRenderer(_di_IGraphBuilder pGB, /* out */ _di_IBaseFilter &ppFilter);
extern DELPHI_PACKAGE HRESULT __fastcall CountFilterPins(_di_IBaseFilter pFilter, /* out */ unsigned &pulInPins, /* out */ unsigned &pulOutPins)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall CountFilterPins(_di_IBaseFilter pFilter, _PinDirection pPinDir, /* out */ unsigned &pulPins)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall CountFilterPins(_di_IBaseFilter pFilter, const GUID &AFormatType, /* out */ unsigned &pulInPins, /* out */ unsigned &pulOutPins)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall CountFilterPins(_di_IBaseFilter pFilter, _PinDirection pPinDir, const GUID &AFormatType, /* out */ unsigned &pulPins)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall CountTotalFilterPins(_di_IBaseFilter pFilter, /* out */ unsigned &pulPins);
extern DELPHI_PACKAGE HRESULT __fastcall GetPin(_di_IBaseFilter pFilter, _PinDirection dirrequired, int iNum, /* out */ _di_IPin &ppPin)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall GetPin(_di_IBaseFilter pFilter, _PinDirection dirrequired, int iNum, const GUID &formattype, /* out */ _di_IPin &ppPin)/* overload */;
extern DELPHI_PACKAGE _di_IPin __fastcall GetInPin(_di_IBaseFilter pFilter, int nPin);
extern DELPHI_PACKAGE _di_IPin __fastcall GetOutPin(_di_IBaseFilter pFilter, int nPin);
extern DELPHI_PACKAGE HRESULT __fastcall ConnectFilters(_di_IGraphBuilder pGraph, _di_IBaseFilter pUpstream, int pUpstreamPinNum, _di_IBaseFilter pDownstream, int pDownstreamPinNum)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall ConnectFilters(_di_IGraphBuilder pGraph, _di_IBaseFilter pUpstream, _di_IBaseFilter pDownstream, const GUID &formattype)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall FindPinOnFilter(const _di_IBaseFilter AFilter, const _PinDirection APinDir, /* out */ _di_IPin &APin)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall FindPinOnFilter(const _di_IBaseFilter AFilter, const _PinDirection APinDir, const unsigned APinNo, /* out */ _di_IPin &APin)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall FindPinOnFilter(const _di_IBaseFilter AFilter, const _PinDirection APinDir, const GUID &AFormatType, /* out */ _di_IPin &APin)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall FindPinOnFilter(const _di_IBaseFilter AFilter, const _PinDirection APinDir, const unsigned APinNo, const GUID &AFormatType, /* out */ _di_IPin &APin)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall FindOtherSplitterPin(_di_IPin pPinIn, const GUID &guid, int nStream, /* out */ _di_IPin &ppSplitPin);
extern DELPHI_PACKAGE HRESULT __fastcall SeekNextFrame(_di_IMediaSeeking pSeeking, double FPS, int Frame);
extern DELPHI_PACKAGE void __fastcall ShowFilenameByCLSID(const GUID &clsid, /* out */ System::UnicodeString &szFilename);
extern DELPHI_PACKAGE HRESULT __fastcall GetFileDurationString(_di_IMediaSeeking pMS, /* out */ System::UnicodeString &szDuration);
extern DELPHI_PACKAGE bool __fastcall CanFrameStep(_di_IGraphBuilder pGB);
extern DELPHI_PACKAGE void __fastcall UtilDeleteMediaType(Winapi::Directshow9::PAMMediaType pmt);
extern DELPHI_PACKAGE void __fastcall UtilFreeMediaType(Winapi::Directshow9::PAMMediaType pmt);
extern DELPHI_PACKAGE HRESULT __fastcall SaveGraphFile(_di_IGraphBuilder pGraph, System::UnicodeString wszPath);
extern DELPHI_PACKAGE HRESULT __fastcall LoadGraphFile(_di_IGraphBuilder pGraph, const System::UnicodeString wszName);
extern DELPHI_PACKAGE HRESULT __fastcall GetDXVersion(unsigned &pdwDirectXVersion, /* out */ System::UnicodeString &strDirectXVersion);
extern DELPHI_PACKAGE int __fastcall GetGCD(int AX, int AY);
extern DELPHI_PACKAGE int __fastcall GetLCD(int AX, int AY);
extern DELPHI_PACKAGE float __fastcall GetAspectRatio(unsigned AWidth, unsigned AHeight);
extern DELPHI_PACKAGE void __fastcall CalcAspectRatio(unsigned AWidth, unsigned AHeight, unsigned &AX, unsigned &AY, float &ARatio);
extern DELPHI_PACKAGE float __fastcall GetPixelAspectRatio(unsigned AFrameX, unsigned AFrameY, unsigned ADisplayX, unsigned ADisplayY);
extern DELPHI_PACKAGE __int64 __fastcall MILLISECONDS_TO_100NS_UNITS(__int64 Ms);
extern DELPHI_PACKAGE __int64 __fastcall llMulDiv(__int64 a, __int64 b, __int64 c, __int64 d);
extern DELPHI_PACKAGE HRESULT __fastcall HRESULT_FROM_WIN32(unsigned x);
extern DELPHI_PACKAGE HRESULT __fastcall AmGetLastErrorToHResult(void);
extern DELPHI_PACKAGE bool __fastcall IsEqualObject(System::_di_IInterface pFirst, System::_di_IInterface pSecond);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetGUIDString(const GUID &GUID);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetMediaSubTypeName(const GUID &SubType);
extern DELPHI_PACKAGE int __fastcall GetBasicAudioVolume(int Value);
extern DELPHI_PACKAGE int __fastcall SetBasicAudioVolume(int Value);
extern DELPHI_PACKAGE int __fastcall GetBasicAudioPan(int Value);
extern DELPHI_PACKAGE int __fastcall SetBasicAudioPan(int Value);
extern DELPHI_PACKAGE System::Word __fastcall MPEGHeaderBitsGetSectionLength(Winapi::Directshow9::PMPEGHeaderBits Header);
extern DELPHI_PACKAGE System::Word __fastcall MPEGHeaderBitsGetReserved(Winapi::Directshow9::PMPEGHeaderBits Header);
extern DELPHI_PACKAGE System::Word __fastcall MPEGHeaderBitsGetPrivateIndicator(Winapi::Directshow9::PMPEGHeaderBits Header);
extern DELPHI_PACKAGE System::Word __fastcall MPEGHeaderBitsGetSectionSyntaxIndicator(Winapi::Directshow9::PMPEGHeaderBits Header);
extern DELPHI_PACKAGE void __fastcall MPEGHeaderBitsSetSectionLength(Winapi::Directshow9::PMPEGHeaderBits Header, System::Word AValue);
extern DELPHI_PACKAGE void __fastcall MPEGHeaderBitsSetReserved(Winapi::Directshow9::PMPEGHeaderBits Header, System::Word AValue);
extern DELPHI_PACKAGE void __fastcall MPEGHeaderBitsSetPrivateIndicator(Winapi::Directshow9::PMPEGHeaderBits Header, System::Word AValue);
extern DELPHI_PACKAGE void __fastcall MPEGHeaderBitsSetSectionSyntaxIndicator(Winapi::Directshow9::PMPEGHeaderBits Header, System::Word AValue);
extern DELPHI_PACKAGE System::Word __fastcall PIDBitsGetReserved(Winapi::Directshow9::PPIDBits PIDBits);
extern DELPHI_PACKAGE System::Word __fastcall PIDBitsGetProgramId(Winapi::Directshow9::PPIDBits PIDBits);
extern DELPHI_PACKAGE void __fastcall PIDBitsSetReserved(Winapi::Directshow9::PPIDBits PIDBits, System::Word AValue);
extern DELPHI_PACKAGE void __fastcall PIDBitsSetProgramId(Winapi::Directshow9::PPIDBits PIDBits, System::Word AValue);
extern DELPHI_PACKAGE System::Byte __fastcall MPEGHeaderVersionBitsGetCurrentNextIndicator(Winapi::Directshow9::PMPEGHeaderVersionBits MPEGHeaderVersionBits);
extern DELPHI_PACKAGE System::Byte __fastcall MPEGHeaderVersionBitsGetVersionNumber(Winapi::Directshow9::PMPEGHeaderVersionBits MPEGHeaderVersionBits);
extern DELPHI_PACKAGE System::Byte __fastcall MPEGHeaderVersionBitsGetReserved(Winapi::Directshow9::PMPEGHeaderVersionBits MPEGHeaderVersionBits);
extern DELPHI_PACKAGE void __fastcall MPEGHeaderVersionBitsSetCurrentNextIndicator(Winapi::Directshow9::PMPEGHeaderVersionBits MPEGHeaderVersionBits, System::Byte AValue);
extern DELPHI_PACKAGE void __fastcall MPEGHeaderVersionBitsSetVersionNumber(Winapi::Directshow9::PMPEGHeaderVersionBits MPEGHeaderVersionBits, System::Byte AValue);
extern DELPHI_PACKAGE void __fastcall MPEGHeaderVersionBitsSetReserved(Winapi::Directshow9::PMPEGHeaderVersionBits MPEGHeaderVersionBits, System::Byte AValue);
extern DELPHI_PACKAGE HRESULT __fastcall GetSonyXDCAMStartMediaTime(System::WideString AFileName, __int64 &AStartPos, __int64 &ADuration, double &AFrameRate);
extern DELPHI_PACKAGE void __fastcall YUY2ToRGB24(const int AWidth, const int AHeight, void * AYUY2Buf, void * ARGB24Buf);
extern DELPHI_PACKAGE void __fastcall NV12ToRGB24(const int AWidth, const int AHeight, void * ANV12Buf, void * ARGB24Buf);
extern DELPHI_PACKAGE HRGN __fastcall BitmapToRegion(Vcl::Graphics::TBitmap* ABitmap, System::Uitypes::TColor ATransparentColor = (System::Uitypes::TColor)(0x0), System::Byte ARedTol = (System::Byte)(0x1), System::Byte AGreenTol = (System::Byte)(0x1), System::Byte ABlueTol = (System::Byte)(0x1));
extern DELPHI_PACKAGE void __fastcall FillWord(void *X, int Count, System::Word Value);
extern DELPHI_PACKAGE void __fastcall FillDWORD(void *X, int Count, unsigned Value);
extern DELPHI_PACKAGE void __fastcall FillDouble(void *X, int Count, double Value);
}	/* namespace Wmutils */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMUTILS)
using namespace Wmutils;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmutilsHPP
