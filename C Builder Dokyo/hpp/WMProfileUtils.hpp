// CodeGear C++Builder
// Copyright (c) 1995, 2017 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMProfileUtils.pas' rev: 32.00 (Windows)

#ifndef WmprofileutilsHPP
#define WmprofileutilsHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <System.SysUtils.hpp>
#include <System.Classes.hpp>
#include <System.Variants.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.StdCtrls.hpp>
#include <Winapi.Windows.hpp>
#include <Winapi.Messages.hpp>
#include <Winapi.DirectShow9.hpp>
#include <Winapi.WMF9.hpp>
#include <Winapi.MMSystem.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmprofileutils
{
//-- forward type declarations -----------------------------------------------
struct TPixelFormat;
class DELPHICLASS TProfileObject;
class DELPHICLASS TStream;
class DELPHICLASS TMutex;
class DELPHICLASS TStreamPrioritizationObject;
class DELPHICLASS TBandwidthSharingObject;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TStreamType : unsigned char { ST_Unknown, ST_Audio, ST_Video, ST_Script, ST_Image, ST_Web, ST_File, ST_Arbitrary };

enum DECLSPEC_DENUM TVBRMode : unsigned char { VBR_OFF, VBR_QUALITYBASED, VBR_CONSTRAINED, VBR_UNCONSTRAINED };

enum DECLSPEC_DENUM TCodingMethod : unsigned char { CBR_1PASS, CBR_2PASS, VBR_1PASS_QUALITYBASED, VBR_2PASS_CONSTRAINED, VBR_2PASS_UNCONSTRAINED };

enum DECLSPEC_DENUM TMutexType : unsigned char { MT_Bitrate, MT_Language, MT_Presentation };

struct DECLSPEC_DRECORD TPixelFormat
{
public:
	GUID *GUIDFormat;
	unsigned FourCC;
	System::Word BitsPerPixel;
};


enum DECLSPEC_DENUM TComplexityType : unsigned char { CT_None, CT_LiveFast, CT_LiveNormal, CT_OfflineFast, CT_OfflineNormal, CT_OfflineSlow };

enum DECLSPEC_DENUM TDecoderComplexityType : unsigned char { DT_Auto, DT_MainProfile, DT_SimpleProfile, DT_ComplexProfile };

enum DECLSPEC_DENUM TFrameType : unsigned char { FT_Progressive, FT_Interlaced_BottomFieldFirst, FT_Interlaced_TopFieldFirst, FT_Deinterlace, FT_Inverse_Telecine_Auto, FT_Inverse_Telecine_AA_Bottom, FT_Inverse_Telecine_BB_Bottom, FT_Inverse_Telecine_BC_Bottom, FT_Inverse_Telecine_CD_Bottom, FT_Inverse_Telecine_DD_Bottom, FT_Inverse_Telecine_AA_Top, FT_Inverse_Telecine_BB_Top, FT_Inverse_Telecine_BC_Top, FT_Inverse_Telecine_CD_Top, FT_Inverse_Telecine_DD_Top };

enum DECLSPEC_DENUM TPixelAspectRatio : unsigned char { PAR_Square, PAR_D1_DV_NTSC, PAR_D1_DV_NTSC_Wide, PAR_D1_DV_PAL, PAR_D1_DV_PAL_Wide, PAR_Anamorphic, PAR_HD_Anamorphic, PAR_DVCPRO_HD };

enum DECLSPEC_DENUM TProfileObjectType : unsigned char { OT_Unknown, OT_Stream, OT_Mutex, OT_StreamPrioritization = 0x4, OT_BandwidthSharing = 0x8 };

#pragma pack(push,4)
class PASCALIMPLEMENTATION TProfileObject : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	TProfileObjectType FProfileObjectType;
	
public:
	__fastcall TProfileObject(void);
	__fastcall virtual ~TProfileObject(void);
	virtual HRESULT __fastcall NotifyObjectDeleted(TProfileObject* ProfileObject);
	virtual void __fastcall PrepareForDeletion(void);
	__property TProfileObjectType ProfileObjectType = {read=FProfileObjectType, nodefault};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TStream : public TProfileObject
{
	typedef TProfileObject inherited;
	
private:
	System::Classes::TList* FDependentObjects;
	System::UnicodeString FStreamName;
	TStreamType FStreamType;
	unsigned FStreamFormatIndex;
	unsigned FStreamFormatStringIndex;
	unsigned FStreamBufferWindow;
	unsigned FVideoWidth;
	unsigned FVideoHeight;
	unsigned FStreamBitrate;
	unsigned FVideoFPS;
	unsigned FVideoSecondsPerKeyframe;
	unsigned FVideoQuality;
	GUID FArbitraryType;
	TDecoderComplexityType FDecoderComplexityType;
	bool FIsVBR;
	TCodingMethod FCodingMethod;
	unsigned FVideoMaxBitrate;
	unsigned FVideoMaxBufferWindow;
	bool FIsSMPTE;
	bool FIsUncompressed;
	System::Word FStreamNumber;
	unsigned FStreamCodecIndex;
	unsigned FVBRQuality;
	unsigned FPixelFormatIndex;
	unsigned FPixelFormatStringIndex;
	unsigned FWaveFormatIndex;
	unsigned FWaveFormatStringIndex;
	TFrameType FFrameType;
	double FAspectRatio;
	unsigned FLanguageLCID;
	void __fastcall SetStreamName(System::UnicodeString Value);
	void __fastcall SetStreamType(TStreamType Value);
	void __fastcall SetStreamFormatIndex(unsigned Value);
	void __fastcall SetStreamFormatStringIndex(unsigned Value);
	void __fastcall SetStreamBufferWindow(unsigned Value);
	void __fastcall SetVideoWidth(unsigned Value);
	void __fastcall SetVideoHeight(unsigned Value);
	void __fastcall SetStreamBitrate(unsigned Value);
	void __fastcall SetVideoFPS(unsigned Value);
	void __fastcall SetVideoQuality(unsigned Value);
	void __fastcall SetVideoSecondsPerKeyframe(unsigned Value);
	void __fastcall SetArbitraryType(const GUID &Value);
	void __fastcall SetDecoderComplexityType(TDecoderComplexityType Value);
	void __fastcall SetIsVBR(bool Value);
	void __fastcall SetCodingMethod(TCodingMethod Value);
	void __fastcall SetVideoMaxBitrate(unsigned Value);
	void __fastcall SetVideoMaxBufferWindow(unsigned Value);
	void __fastcall SetIsSMPTE(bool Value);
	void __fastcall SetIsUncompressed(bool Value);
	void __fastcall SetStreamNumber(System::Word Value);
	void __fastcall SetStreamCodecIndex(unsigned Value);
	void __fastcall SetVBRQuality(unsigned Value);
	void __fastcall SetPixelFormatIndex(unsigned Value);
	void __fastcall SetPixelFormatStringIndex(unsigned Value);
	void __fastcall SetWaveFormatIndex(unsigned Value);
	void __fastcall SetWaveFormatStringIndex(unsigned Value);
	void __fastcall SetFrameType(TFrameType Value);
	void __fastcall SetAspectRatio(double Value);
	void __fastcall SetLanguageLCID(unsigned Value);
	
public:
	__fastcall TStream(void);
	__fastcall virtual ~TStream(void);
	virtual HRESULT __fastcall NotifyObjectDeleted(TProfileObject* ProfileObject);
	virtual void __fastcall PrepareForDeletion(void);
	HRESULT __fastcall AddDependent(TProfileObject* &ProfileObject);
	HRESULT __fastcall RemoveDependent(TProfileObject* &ProfileObject);
	unsigned __fastcall DependentCount(void);
	HRESULT __fastcall GetDependent(int Index, TProfileObject* &ProfileObject);
	__property ProfileObjectType;
	__property System::UnicodeString StreamName = {read=FStreamName, write=SetStreamName};
	__property TStreamType StreamType = {read=FStreamType, write=SetStreamType, nodefault};
	__property unsigned StreamFormatIndex = {read=FStreamFormatIndex, write=SetStreamFormatIndex, nodefault};
	__property unsigned StreamFormatStringIndex = {read=FStreamFormatStringIndex, write=SetStreamFormatStringIndex, nodefault};
	__property unsigned StreamBufferWindow = {read=FStreamBufferWindow, write=SetStreamBufferWindow, nodefault};
	__property unsigned VideoWidth = {read=FVideoWidth, write=SetVideoWidth, nodefault};
	__property unsigned VideoHeight = {read=FVideoHeight, write=SetVideoHeight, nodefault};
	__property unsigned StreamBitrate = {read=FStreamBitrate, write=SetStreamBitrate, nodefault};
	__property unsigned VideoFPS = {read=FVideoFPS, write=SetVideoFPS, nodefault};
	__property unsigned VideoQuality = {read=FVideoQuality, write=SetVideoQuality, nodefault};
	__property unsigned VideoSecondsPerKeyframe = {read=FVideoSecondsPerKeyframe, write=SetVideoSecondsPerKeyframe, nodefault};
	__property GUID ArbitraryType = {read=FArbitraryType, write=SetArbitraryType};
	__property TDecoderComplexityType DecoderComplexityType = {read=FDecoderComplexityType, write=SetDecoderComplexityType, nodefault};
	__property bool IsVBR = {read=FIsVBR, write=SetIsVBR, nodefault};
	__property TCodingMethod CodingMethod = {read=FCodingMethod, write=SetCodingMethod, nodefault};
	__property unsigned VideoMaxBitrate = {read=FVideoMaxBitrate, write=SetVideoMaxBitrate, nodefault};
	__property unsigned VideoMaxBufferWindow = {read=FVideoMaxBufferWindow, write=SetVideoMaxBufferWindow, nodefault};
	__property bool IsSMPTE = {read=FIsSMPTE, write=SetIsSMPTE, nodefault};
	__property bool IsUncompressed = {read=FIsUncompressed, write=SetIsUncompressed, nodefault};
	__property System::Word StreamNumber = {read=FStreamNumber, write=SetStreamNumber, nodefault};
	__property unsigned StreamCodecIndex = {read=FStreamCodecIndex, write=SetStreamCodecIndex, nodefault};
	__property unsigned VBRQuality = {read=FVBRQuality, write=SetVBRQuality, nodefault};
	__property unsigned PixelFormatIndex = {read=FPixelFormatIndex, write=SetPixelFormatIndex, nodefault};
	__property unsigned PixelFormatStringIndex = {read=FPixelFormatStringIndex, write=SetPixelFormatStringIndex, nodefault};
	__property unsigned WaveFormatIndex = {read=FWaveFormatIndex, write=SetWaveFormatIndex, nodefault};
	__property unsigned WaveFormatStringIndex = {read=FWaveFormatStringIndex, write=SetWaveFormatStringIndex, nodefault};
	__property TFrameType FrameType = {read=FFrameType, write=SetFrameType, nodefault};
	__property double AspectRatio = {read=FAspectRatio, write=SetAspectRatio};
	__property unsigned LanguageLCID = {read=FLanguageLCID, write=SetLanguageLCID, nodefault};
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TMutex : public TProfileObject
{
	typedef TProfileObject inherited;
	
private:
	System::Classes::TList* FStreamsInMutex;
	TMutexType FMutexType;
	void __fastcall SetMutexType(TMutexType Value);
	
public:
	__fastcall TMutex(void);
	__fastcall virtual ~TMutex(void);
	virtual HRESULT __fastcall NotifyObjectDeleted(TProfileObject* ProfileObject);
	virtual void __fastcall PrepareForDeletion(void);
	HRESULT __fastcall AddStream(TStream* Stream);
	HRESULT __fastcall RemoveStream(TStream* &Stream);
	bool __fastcall InObject(TStream* Stream);
	HRESULT __fastcall RemoveAllStreams(void);
	HRESULT __fastcall GetStream(int StreamIndex, TStream* &Stream);
	int __fastcall StreamCount(void);
	__property ProfileObjectType;
	__property TMutexType MutexType = {read=FMutexType, write=SetMutexType, nodefault};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TStreamPrioritizationObject : public TProfileObject
{
	typedef TProfileObject inherited;
	
private:
	System::Classes::TList* FStreamPriorities;
	System::Classes::TList* FMandatoryStreams;
	
public:
	__fastcall TStreamPrioritizationObject(void);
	__fastcall virtual ~TStreamPrioritizationObject(void);
	virtual HRESULT __fastcall NotifyObjectDeleted(TProfileObject* ProfileObject);
	virtual void __fastcall PrepareForDeletion(void);
	HRESULT __fastcall AddStream(TStream* Stream);
	HRESULT __fastcall SetStreamMandatory(TStream* &Stream, bool IsMandatory);
	HRESULT __fastcall ClearMandatoryStreams(void);
	HRESULT __fastcall GetStreamMandatory(TStream* Stream, bool &IsMandatory);
	HRESULT __fastcall IncreasePriority(TStream* Stream);
	HRESULT __fastcall DecreasePriority(TStream* Stream);
	HRESULT __fastcall GetStreamWithPriority(int PriorityIndex, TStream* &Stream);
	int __fastcall StreamCount(void);
	__property ProfileObjectType;
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TBandwidthSharingObject : public TProfileObject
{
	typedef TProfileObject inherited;
	
private:
	System::Classes::TList* FStreamsSharingBandwidth;
	unsigned FBufferWindow;
	GUID FBandwidthSharingType;
	unsigned FSharedBitrate;
	void __fastcall SetSharedBitrate(unsigned Value);
	void __fastcall SetBufferWindow(unsigned Value);
	void __fastcall SetBandwidthSharingType(const GUID &Value);
	
public:
	__fastcall TBandwidthSharingObject(void);
	__fastcall virtual ~TBandwidthSharingObject(void);
	virtual HRESULT __fastcall NotifyObjectDeleted(TProfileObject* ProfileObject);
	virtual void __fastcall PrepareForDeletion(void);
	HRESULT __fastcall AddStream(TStream* Stream);
	HRESULT __fastcall RemoveStream(TStream* &Stream);
	bool __fastcall InObject(TStream* Stream);
	HRESULT __fastcall RemoveAllStreams(void);
	HRESULT __fastcall GetStream(int StreamIndex, TStream* &Stream);
	int __fastcall StreamCount(void);
	__property ProfileObjectType;
	__property unsigned BufferWindow = {read=FBufferWindow, write=SetBufferWindow, nodefault};
	__property GUID BandwidthSharingType = {read=FBandwidthSharingType, write=SetBandwidthSharingType};
	__property unsigned SharedBitrate = {read=FSharedBitrate, write=SetSharedBitrate, nodefault};
};

#pragma pack(pop)

//-- var, const, procedure ---------------------------------------------------
extern DELPHI_PACKAGE System::ResourceString _IDS_Fatal_error;
#define Wmprofileutils_IDS_Fatal_error System::LoadResourceString(&Wmprofileutils::_IDS_Fatal_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_Audio;
#define Wmprofileutils_IDS_Audio System::LoadResourceString(&Wmprofileutils::_IDS_Audio)
extern DELPHI_PACKAGE System::ResourceString _IDS_Video;
#define Wmprofileutils_IDS_Video System::LoadResourceString(&Wmprofileutils::_IDS_Video)
extern DELPHI_PACKAGE System::ResourceString _IDS_Script;
#define Wmprofileutils_IDS_Script System::LoadResourceString(&Wmprofileutils::_IDS_Script)
extern DELPHI_PACKAGE System::ResourceString _IDS_Image;
#define Wmprofileutils_IDS_Image System::LoadResourceString(&Wmprofileutils::_IDS_Image)
extern DELPHI_PACKAGE System::ResourceString _IDS_Web;
#define Wmprofileutils_IDS_Web System::LoadResourceString(&Wmprofileutils::_IDS_Web)
extern DELPHI_PACKAGE System::ResourceString _IDS_File;
#define Wmprofileutils_IDS_File System::LoadResourceString(&Wmprofileutils::_IDS_File)
extern DELPHI_PACKAGE System::ResourceString _IDS_Stream_in_multiple_mutexes_error;
#define Wmprofileutils_IDS_Stream_in_multiple_mutexes_error System::LoadResourceString(&Wmprofileutils::_IDS_Stream_in_multiple_mutexes_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_Stream_remove_from_mutexes;
#define Wmprofileutils_IDS_Stream_remove_from_mutexes System::LoadResourceString(&Wmprofileutils::_IDS_Stream_remove_from_mutexes)
extern DELPHI_PACKAGE System::ResourceString _IDS_1Pass_CBR;
#define Wmprofileutils_IDS_1Pass_CBR System::LoadResourceString(&Wmprofileutils::_IDS_1Pass_CBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_2Pass_CBR;
#define Wmprofileutils_IDS_2Pass_CBR System::LoadResourceString(&Wmprofileutils::_IDS_2Pass_CBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_1Pass_Quality_based_VBR;
#define Wmprofileutils_IDS_1Pass_Quality_based_VBR System::LoadResourceString(&Wmprofileutils::_IDS_1Pass_Quality_based_VBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_2Pass_Constrained_VBR;
#define Wmprofileutils_IDS_2Pass_Constrained_VBR System::LoadResourceString(&Wmprofileutils::_IDS_2Pass_Constrained_VBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_2Pass_Unconstrained_VBR;
#define Wmprofileutils_IDS_2Pass_Unconstrained_VBR System::LoadResourceString(&Wmprofileutils::_IDS_2Pass_Unconstrained_VBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_Quality_based_VBR;
#define Wmprofileutils_IDS_Quality_based_VBR System::LoadResourceString(&Wmprofileutils::_IDS_Quality_based_VBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_Constrained_VBR;
#define Wmprofileutils_IDS_Constrained_VBR System::LoadResourceString(&Wmprofileutils::_IDS_Constrained_VBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_Unconstrained_VBR;
#define Wmprofileutils_IDS_Unconstrained_VBR System::LoadResourceString(&Wmprofileutils::_IDS_Unconstrained_VBR)
extern DELPHI_PACKAGE System::ResourceString _IDS_No_IWMCodecInfo3_error;
#define Wmprofileutils_IDS_No_IWMCodecInfo3_error System::LoadResourceString(&Wmprofileutils::_IDS_No_IWMCodecInfo3_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_Cant_create_profile_error;
#define Wmprofileutils_IDS_Cant_create_profile_error System::LoadResourceString(&Wmprofileutils::_IDS_Cant_create_profile_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_Profile_saved;
#define Wmprofileutils_IDS_Profile_saved System::LoadResourceString(&Wmprofileutils::_IDS_Profile_saved)
extern DELPHI_PACKAGE System::ResourceString _IDS_No_audio_formats_error;
#define Wmprofileutils_IDS_No_audio_formats_error System::LoadResourceString(&Wmprofileutils::_IDS_No_audio_formats_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_No_video_formats_error;
#define Wmprofileutils_IDS_No_video_formats_error System::LoadResourceString(&Wmprofileutils::_IDS_No_video_formats_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_Multiple_stream_types_in_mutex_error;
#define Wmprofileutils_IDS_Multiple_stream_types_in_mutex_error System::LoadResourceString(&Wmprofileutils::_IDS_Multiple_stream_types_in_mutex_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_Stream_directions;
#define Wmprofileutils_IDS_Stream_directions System::LoadResourceString(&Wmprofileutils::_IDS_Stream_directions)
extern DELPHI_PACKAGE System::ResourceString _IDS_String_load_error;
#define Wmprofileutils_IDS_String_load_error System::LoadResourceString(&Wmprofileutils::_IDS_String_load_error)
extern DELPHI_PACKAGE System::ResourceString _IDS_Mutex_directions;
#define Wmprofileutils_IDS_Mutex_directions System::LoadResourceString(&Wmprofileutils::_IDS_Mutex_directions)
extern DELPHI_PACKAGE System::ResourceString _IDS_Bandwidth_directions;
#define Wmprofileutils_IDS_Bandwidth_directions System::LoadResourceString(&Wmprofileutils::_IDS_Bandwidth_directions)
extern DELPHI_PACKAGE System::ResourceString _IDS_Prioritization_directions;
#define Wmprofileutils_IDS_Prioritization_directions System::LoadResourceString(&Wmprofileutils::_IDS_Prioritization_directions)
extern DELPHI_PACKAGE System::ResourceString _IDS_ComplexityLiveFast;
#define Wmprofileutils_IDS_ComplexityLiveFast System::LoadResourceString(&Wmprofileutils::_IDS_ComplexityLiveFast)
extern DELPHI_PACKAGE System::ResourceString _IDS_ComplexityLiveNormal;
#define Wmprofileutils_IDS_ComplexityLiveNormal System::LoadResourceString(&Wmprofileutils::_IDS_ComplexityLiveNormal)
extern DELPHI_PACKAGE System::ResourceString _IDS_ComplexityOfflineFast;
#define Wmprofileutils_IDS_ComplexityOfflineFast System::LoadResourceString(&Wmprofileutils::_IDS_ComplexityOfflineFast)
extern DELPHI_PACKAGE System::ResourceString _IDS_ComplexityOfflineNormal;
#define Wmprofileutils_IDS_ComplexityOfflineNormal System::LoadResourceString(&Wmprofileutils::_IDS_ComplexityOfflineNormal)
extern DELPHI_PACKAGE System::ResourceString _IDS_ComplexityOfflineSlow;
#define Wmprofileutils_IDS_ComplexityOfflineSlow System::LoadResourceString(&Wmprofileutils::_IDS_ComplexityOfflineSlow)
extern DELPHI_PACKAGE System::ResourceString _IDS_Progressive;
#define Wmprofileutils_IDS_Progressive System::LoadResourceString(&Wmprofileutils::_IDS_Progressive)
extern DELPHI_PACKAGE System::ResourceString _IDS_InterlacedTop;
#define Wmprofileutils_IDS_InterlacedTop System::LoadResourceString(&Wmprofileutils::_IDS_InterlacedTop)
extern DELPHI_PACKAGE System::ResourceString _IDS_InterlacedBottom;
#define Wmprofileutils_IDS_InterlacedBottom System::LoadResourceString(&Wmprofileutils::_IDS_InterlacedBottom)
extern DELPHI_PACKAGE System::ResourceString _IDS_Invalid_Bitrate;
#define Wmprofileutils_IDS_Invalid_Bitrate System::LoadResourceString(&Wmprofileutils::_IDS_Invalid_Bitrate)
extern DELPHI_PACKAGE System::ResourceString _IDS_Invalid_MaxBitrate;
#define Wmprofileutils_IDS_Invalid_MaxBitrate System::LoadResourceString(&Wmprofileutils::_IDS_Invalid_MaxBitrate)
extern DELPHI_PACKAGE System::ResourceString _IDS_Invalid_BufferWindow;
#define Wmprofileutils_IDS_Invalid_BufferWindow System::LoadResourceString(&Wmprofileutils::_IDS_Invalid_BufferWindow)
extern DELPHI_PACKAGE System::ResourceString _IDS_Invalid_KeyframeSecond;
#define Wmprofileutils_IDS_Invalid_KeyframeSecond System::LoadResourceString(&Wmprofileutils::_IDS_Invalid_KeyframeSecond)
extern DELPHI_PACKAGE System::StaticArray<TPixelFormat, 9> PixelFormats;
extern DELPHI_PACKAGE System::StaticArray<unsigned, 11> WaveFrequency;
extern DELPHI_PACKAGE System::StaticArray<unsigned, 16> KeyFrameSpacings;
extern DELPHI_PACKAGE System::StaticArray<unsigned, 15> BufferWindows;
static const System::Word VBR_OFFSET = System::Word(0x1388);
extern DELPHI_PACKAGE HRESULT __fastcall CopyMediaType(Winapi::Wmf9::PWMMediaType &Destination, const Winapi::Wmf9::PWMMediaType Source);
extern DELPHI_PACKAGE HRESULT __fastcall EnsureIWMCodecInfo3(_di_IWMCodecInfo3 &CodecInfo3);
extern DELPHI_PACKAGE HRESULT __fastcall SetCodecVBRSettings(_di_IWMCodecInfo3 &CodecInfo3, const GUID &CodecType, unsigned CodecIndex, System::LongBool VBR, unsigned VBRPasses);
extern DELPHI_PACKAGE HRESULT __fastcall SetStreamLanguage(_di_IWMStreamConfig &StreamConfig, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateUncompressedAudioMediaType(Winapi::Wmf9::PWMMediaType &PMediaType, unsigned SamplesPerSecond, System::Word NumChannels, System::Word BitsPerSample);
extern DELPHI_PACKAGE HRESULT __fastcall CreateVideoMediaType(Winapi::Wmf9::PWMMediaType &PMediaType, _di_IWMCodecInfo3 &CodecInfo3, unsigned CodecIndex, unsigned Width, unsigned Height, unsigned Bitrate, double FPS, System::LongBool VBR, unsigned NumberOfPasses);
extern DELPHI_PACKAGE HRESULT __fastcall CreateUncompressedVideoMediaType(Winapi::Wmf9::PWMMediaType &PMediaType, const GUID &FormatGUID, unsigned FourCC, System::Word BitsPerPixel, System::PByte PaletteData, unsigned PaletteDataSize, unsigned Width, unsigned Height, double FPS);
extern DELPHI_PACKAGE HRESULT __fastcall CreateScriptMediaType(Winapi::Wmf9::PWMMediaType &PMediaType);
extern DELPHI_PACKAGE HRESULT __fastcall CreateImageMediaType(Winapi::Wmf9::PWMMediaType &PMediaType, unsigned Width, unsigned Height, unsigned Bitrate);
extern DELPHI_PACKAGE HRESULT __fastcall CreateWebMediaType(Winapi::Wmf9::PWMMediaType &PMediaType);
extern DELPHI_PACKAGE HRESULT __fastcall CreateFileMediaType(Winapi::Wmf9::PWMMediaType &PMediaType);
extern DELPHI_PACKAGE HRESULT __fastcall CreateAudioStream(_di_IWMStreamConfig &StreamConfig, _di_IWMCodecInfo3 &CodecInfo3, _di_IWMProfile Profile, unsigned BufferWindow, unsigned CodecIndex, unsigned FormatIndex, TCodingMethod CodingMethod, unsigned VBRQuality, unsigned MaxBitrate, unsigned MaxBufferWindow, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateUncompressedAudioStream(_di_IWMStreamConfig &StreamConfig, _di_IWMProfile Profile, unsigned SamplesPerSecond, System::Word NumChannels, System::Word BitsPerSample, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateVideoStream(_di_IWMStreamConfig &StreamConfig, _di_IWMCodecInfo3 &CodecInfo3, _di_IWMProfile Profile, unsigned CodecIndex, unsigned Bitrate, unsigned BufferWindow, unsigned Width, unsigned Height, unsigned Quality, unsigned SecPerKey, TDecoderComplexityType DecoderComplexity, double FPS, TCodingMethod CodingMethod, unsigned VBRQuality, unsigned MaxBitrate, unsigned MaxBufferWindow, TFrameType FrameType, TPixelAspectRatio PixelAspectRatio, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateUncompressedVideoStream(_di_IWMStreamConfig &StreamConfig, _di_IWMProfile Profile, const GUID &FormatGUID, unsigned FourCC, System::Word BitsPerPixel, System::PByte PaletteData, unsigned PaletteDataSize, unsigned Width, unsigned Height, unsigned FPS, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateScriptStream(_di_IWMStreamConfig &StreamConfig, _di_IWMProfile Profile, unsigned Bitrate, unsigned BufferWindow, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateImageStream(_di_IWMStreamConfig &StreamConfig, _di_IWMProfile Profile, unsigned Bitrate, unsigned BufferWindow, unsigned Width, unsigned Height, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateWebStream(_di_IWMStreamConfig &StreamConfig, _di_IWMProfile Profile, unsigned Bitrate, unsigned BufferWindow, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateFileStream(_di_IWMStreamConfig &StreamConfig, _di_IWMProfile Profile, unsigned Bitrate, unsigned BufferWindow, System::Word MaxFilenameLength, unsigned Language);
extern DELPHI_PACKAGE HRESULT __fastcall CreateMediaTypeForFormat(Winapi::Wmf9::PWMMediaType &PMediaType, _di_IWMCodecInfo3 &CodecInfo3, _di_IWMStreamConfig &FormatConfig, const GUID &CodecType, unsigned CodecIndex, unsigned FormatIndex, System::LongBool VBR, unsigned VBRPasses)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall CreateMediaTypeForFormat(Winapi::Wmf9::PWMMediaType &PMediaType, _di_IWMCodecInfo3 &CodecInfo3, _di_IWMStreamConfig &FormatConfig, const GUID &CodecType, unsigned CodecIndex, unsigned FormatIndex)/* overload */;
extern DELPHI_PACKAGE HRESULT __fastcall WriteProfileAsPRX(System::WideChar * Filename, System::WideChar * ProfileData, unsigned ProfileDataLength);
extern DELPHI_PACKAGE HRESULT __fastcall AddSMPTEExtensionToStream(_di_IWMStreamConfig Stream);
extern DELPHI_PACKAGE HRESULT __fastcall GetUncompressedWaveFormatCount(unsigned &Count);
extern DELPHI_PACKAGE HRESULT __fastcall GetUncompressedWaveFormat(unsigned Index, unsigned &SamplesPerSecond, System::Word &NumChannels, System::Word &BitsPerSample);
extern DELPHI_PACKAGE HRESULT __fastcall GetUncompressedPixelFormatCount(unsigned &Count);
extern DELPHI_PACKAGE HRESULT __fastcall GetUncompressedPixelFormat(unsigned Index, GUID &FormatGUID, unsigned &FourCC, System::Word &BitsPerPixel);
}	/* namespace Wmprofileutils */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMPROFILEUTILS)
using namespace Wmprofileutils;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmprofileutilsHPP
