// CodeGear C++Builder
// Copyright (c) 1995, 2017 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMTools.pas' rev: 32.00 (Windows)

#ifndef WmtoolsHPP
#define WmtoolsHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <Winapi.Windows.hpp>
#include <System.Classes.hpp>
#include <System.SysUtils.hpp>
#include <Winapi.Messages.hpp>
#include <Vcl.Graphics.hpp>
#include <Vcl.Forms.hpp>
#include <Vcl.Controls.hpp>
#include <Winapi.ActiveX.hpp>
#include <Winapi.DirectShow9.hpp>
#include <Winapi.DirectDraw.hpp>
#include <WMUtils.hpp>
#include <Vcl.ComCtrls.hpp>
#include <Winapi.MMSystem.hpp>
#include <System.Math.hpp>
#include <Vcl.Consts.hpp>
#include <Vcl.ExtCtrls.hpp>
#include <System.Contnrs.hpp>
#include <Winapi.MultiMon.hpp>
#include <Vcl.Dialogs.hpp>
#include <Vcl.ActnList.hpp>
#include <System.Win.Registry.hpp>
#include <System.SyncObjs.hpp>
#include <System.Generics.Collections.hpp>
#include <Winapi.Direct3D9.hpp>
#include <Winapi.WMF9.hpp>
#include <Winapi.DXTypes.hpp>
#include <System.UITypes.hpp>
#include <Vcl.Menus.hpp>
#include <System.Types.hpp>
#include <System.Generics.Defaults.hpp>
#include <System.Actions.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmtools
{
//-- forward type declarations -----------------------------------------------
__interface IWMFilter;
typedef System::DelphiInterface<IWMFilter> _di_IWMFilter;
__interface IWMEvent;
typedef System::DelphiInterface<IWMEvent> _di_IWMEvent;
class DELPHICLASS TWMFilterGraph;
class DELPHICLASS TWMFilter;
class DELPHICLASS TWMProfile;
class DELPHICLASS TBufferPassCallback;
class DELPHICLASS TWMASFWriter;
class DELPHICLASS TWMASFTrimmer;
class DELPHICLASS TWMASFCutter;
class DELPHICLASS TWMASFProp;
class DELPHICLASS TVMROptions;
class DELPHICLASS TAbstractAllocator;
class DELPHICLASS TWMVideoScreen;
class DELPHICLASS TWMSampleGrabber;
class DELPHICLASS TWMTrackBar;
class DELPHICLASS TColorControl;
class DELPHICLASS TWMVideoScreenEx2Caps;
class DELPHICLASS TOverlayCallback;
class DELPHICLASS TWMVideoScreenEx2;
class DELPHICLASS TVMRBitmap;
struct MIXERCONTROLDETAILS_LISTTEXT;
class DELPHICLASS TMixerControls;
class DELPHICLASS TMixerConnection;
class DELPHICLASS TMixerConnections;
class DELPHICLASS TMixerDestination;
class DELPHICLASS TMixerDestinations;
class DELPHICLASS TWMMixer;
class DELPHICLASS TAudioBuffer;
class DELPHICLASS TCallBackAudioIn;
class DELPHICLASS TCallBackAudioOut;
class DELPHICLASS TWMAudioIO;
class DELPHICLASS TWMAudioInThread;
class DELPHICLASS TWMAudioIn;
class DELPHICLASS TWMAudioOutThread;
class DELPHICLASS TWMAudioOut;
class DELPHICLASS TWMVUMeter;
class DELPHICLASS TWMImageButtonActionLink;
class DELPHICLASS TWMImageButton;
class DELPHICLASS TWMImageSpeedButtonActionLink;
class DELPHICLASS TWMImageSpeedButton;
class DELPHICLASS TWMVolumeProgressBar;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TVideoMode : unsigned int { vmNormal, vmVMR7, vmVMR9 };

enum DECLSPEC_DENUM TFilterGraphMode : unsigned int { fgmNormal, fgmCapture, fgmDVD, fgmRenderEngine };

typedef int TVMRRenderDevice;

enum DECLSPEC_DENUM TGraphState : unsigned int { gsUninitialized, gsStopped, gsPaused, gsPlaying };

enum DECLSPEC_DENUM TSeekingCap : unsigned int { CanSeekAbsolute, CanSeekForwards, CanSeekBackwards, CanGetCurrentPos, CanGetStopPos, CanGetDuration, CanPlayBackwards, CanDoSegments, Source };

typedef System::Set<TSeekingCap, TSeekingCap::CanSeekAbsolute, TSeekingCap::Source> TSeekingCaps;

enum DECLSPEC_DENUM TVMRPreference : unsigned int { vpForceOffscreen, vpForceOverlays, vpForceMixer, vpDoNotRenderColorKeyAndBorder, vpRestrictToInitialMonitor, vpPreferAGPMemWhenMixing };

typedef System::Set<TVMRPreference, TVMRPreference::vpForceOffscreen, TVMRPreference::vpPreferAGPMemWhenMixing> TVMRPreferences;

typedef TVMRPreferences *PVMRPreferences;

typedef void __fastcall (__closure *TOnWMEvent)(System::Classes::TComponent* sender, int Event, int Param1, int Param2);

typedef void __fastcall (__closure *TOnGraphBufferingData)(System::TObject* sender, bool Buffering);

typedef void __fastcall (__closure *TOnGraphComplete)(System::TObject* sender, HRESULT Result, _di_IBaseFilter Renderer);

typedef void __fastcall (__closure *TOnGraphDeviceLost)(System::TObject* sender, System::_di_IInterface Device, bool Removed);

typedef void __fastcall (__closure *TOnGraphEndOfSegment)(System::TObject* sender, __int64 StreamTime, unsigned NumSegment);

typedef void __fastcall (__closure *TOnDSResult)(System::TObject* sender, HRESULT Result);

typedef void __fastcall (__closure *TOnGraphFullscreenLost)(System::TObject* sender, _di_IBaseFilter Renderer);

typedef void __fastcall (__closure *TOnGraphOleEvent)(System::TObject* sender, System::WideString String1, System::WideString String2);

typedef void __fastcall (__closure *TOnGraphOpeningFile)(System::TObject* sender, bool opening);

typedef void __fastcall (__closure *TOnGraphSNDDevError)(System::TObject* sender, _tagSND_DEVICE_ERROR OccurWhen, unsigned ErrorCode);

typedef void __fastcall (__closure *TOnGraphStreamControl)(System::TObject* sender, _di_IPin PinSender, unsigned Cookie);

typedef void __fastcall (__closure *TOnGraphStreamError)(System::TObject* sender, HRESULT Operation, unsigned Value);

typedef void __fastcall (__closure *TOnGraphVideoSizeChanged)(System::TObject* sender, System::Word Width, System::Word height);

typedef void __fastcall (__closure *TOnGraphTimeCodeAvailable)(System::TObject* sender, _di_IBaseFilter From, unsigned DeviceID);

typedef void __fastcall (__closure *TOnGraphEXTDeviceModeChange)(System::TObject* sender, unsigned NewMode, unsigned DeviceID);

typedef void __fastcall (__closure *TOnGraphVMRRenderDevice)(System::TObject* sender, int RenderDevice);

typedef void __fastcall (__closure *TOnDVDAudioStreamChange)(System::TObject* sender, int stream, int lcid, System::UnicodeString Lang);

typedef void __fastcall (__closure *TOnDVDCurrentTime)(System::TObject* sender, int Hours, int minutes, int seconds, int frames, int frate);

typedef void __fastcall (__closure *TOnDVDTitleChange)(System::TObject* sender, int title);

typedef void __fastcall (__closure *TOnDVDChapterStart)(System::TObject* sender, int chapter);

typedef void __fastcall (__closure *TOnDVDValidUOPSChange)(System::TObject* sender, int UOPS);

typedef void __fastcall (__closure *TOnDVDChange)(System::TObject* sender, int total, int current);

typedef void __fastcall (__closure *TOnDVDStillOn)(System::TObject* sender, bool NoButtonAvailable, int seconds);

typedef void __fastcall (__closure *TOnDVDSubpictureStreamChange)(System::TObject* sender, int SubNum, int lcid, System::UnicodeString Lang);

typedef void __fastcall (__closure *TOnDVDPlaybackRateChange)(System::TObject* sender, float rate);

typedef void __fastcall (__closure *TOnDVDParentalLevelChange)(System::TObject* sender, int level);

typedef void __fastcall (__closure *TOnDVDAnglesAvailable)(System::TObject* sender, bool available);

typedef void __fastcall (__closure *TOnDVDButtonAutoActivated)(System::TObject* sender, unsigned Button);

typedef void __fastcall (__closure *TOnDVDCMD)(System::TObject* sender, unsigned CmdID);

typedef void __fastcall (__closure *TOnDVDCurrentHMSFTime)(System::TObject* sender, tagDVD_HMSF_TIMECODE HMSFTimeCode, const Wmutils::TWMDVDTimecode &TimeCode);

typedef void __fastcall (__closure *TOnDVDKaraokeMode)(System::TObject* sender, bool Played);

typedef void __fastcall (__closure *TOnBuffer)(System::TObject* sender, double SampleTime, void * pBuffer, int BufferLen);

typedef bool __fastcall (__closure *TOnSelectedFilter)(_di_IMoniker Moniker, System::WideString FilterName, const GUID &ClassID);

typedef bool __fastcall (__closure *TOnCreatedFilter)(_di_IBaseFilter Filter, const GUID &ClassID);

typedef bool __fastcall (__closure *TOnUnableToRender)(_di_IPin Pin);

enum DECLSPEC_DENUM TFilterOperation : unsigned int { foAdding, foAdded, foRemoving, foRemoved, foRefresh };

__interface  INTERFACE_UUID("{887F94DA-29E9-44C6-B48E-1FBF0FB59878}") IWMFilter  : public System::IInterface 
{
	virtual _di_IBaseFilter __fastcall GetFilter(void) = 0 ;
	virtual System::UnicodeString __fastcall GetName(void) = 0 ;
	virtual void __fastcall NotifyFilter(TFilterOperation Operation, int Param = 0x0) = 0 ;
};

enum DECLSPEC_DENUM TMediaControlEvent : unsigned int { mcePlay, mcePause, mceStop, mceStopWhenReady, mceFileRendering, mceFileRendered, mceDVDRendering, mceDVDRendered, mceActive };

__interface  INTERFACE_UUID("{6C0DCD7B-1A98-44EF-A6D5-E23CBC24E620}") IWMEvent  : public System::IInterface 
{
	virtual void __fastcall GraphControlEvent(int Event, NativeInt Param1, NativeInt Param2) = 0 ;
	virtual void __fastcall MediaControlEvent(TMediaControlEvent Event, int Param = 0x0) = 0 ;
};

class PASCALIMPLEMENTATION TWMFilterGraph : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	bool FActive;
	bool FAutoCreate;
	NativeUInt FHandle;
	TFilterGraphMode FMode;
	int FVolume;
	int FBalance;
	double FRate;
	bool FLinearVolume;
	System::Classes::TInterfaceList* FFilters;
	System::Classes::TInterfaceList* FGraphControlEvents;
	_di_IGraphBuilder FFilterGraph;
	_di_ICaptureGraphBuilder2 FCaptureGraph;
	_di_IDvdGraphBuilder FDVDGraph;
	_di_IMediaEventEx FMediaEventEx;
	bool FGraphEdit;
	int FGraphEditID;
	System::UnicodeString FLogFileName;
	System::Classes::TFileStream* FLogFile;
	System::Classes::TNotifyEvent FOnActivate;
	TOnWMEvent FOnWMEvent;
	TOnGraphBufferingData FOnGraphBufferingData;
	System::Classes::TNotifyEvent FOnGraphClockChanged;
	TOnGraphComplete FOnGraphComplete;
	TOnGraphDeviceLost FOnGraphDeviceLost;
	TOnGraphEndOfSegment FOnGraphEndOfSegment;
	TOnDSResult FOnGraphErrorStillPlaying;
	TOnDSResult FOnGraphErrorAbort;
	TOnGraphFullscreenLost FOnGraphFullscreenLost;
	System::Classes::TNotifyEvent FOnGraphChanged;
	TOnGraphOleEvent FOnGraphOleEvent;
	TOnGraphOpeningFile FOnGraphOpeningFile;
	System::Classes::TNotifyEvent FOnGraphPaletteChanged;
	TOnDSResult FOnGraphPaused;
	System::Classes::TNotifyEvent FOnGraphQualityChange;
	TOnGraphSNDDevError FOnGraphSNDDevInError;
	TOnGraphSNDDevError FOnGraphSNDDevOutError;
	System::Classes::TNotifyEvent FOnGraphStepComplete;
	TOnGraphStreamControl FOnGraphStreamControlStarted;
	TOnGraphStreamControl FOnGraphStreamControlStopped;
	TOnGraphStreamError FOnGraphStreamErrorStillPlaying;
	TOnGraphStreamError FOnGraphStreamErrorStopped;
	System::Classes::TNotifyEvent FOnGraphUserAbort;
	TOnGraphVideoSizeChanged FOnGraphVideoSizeChanged;
	TOnGraphTimeCodeAvailable FOnGraphTimeCodeAvailable;
	TOnGraphEXTDeviceModeChange FOnGraphEXTDeviceModeChange;
	System::Classes::TNotifyEvent FOnGraphClockUnset;
	TOnGraphVMRRenderDevice FOnGraphVMRRenderDevice;
	TOnDVDAudioStreamChange FOnDVDAudioStreamChange;
	TOnDVDCurrentTime FOnDVDCurrentTime;
	TOnDVDTitleChange FOnDVDTitleChange;
	TOnDVDChapterStart FOnDVDChapterStart;
	TOnDVDChange FOnDVDAngleChange;
	TOnDVDValidUOPSChange FOnDVDValidUOPSChange;
	TOnDVDChange FOnDVDButtonChange;
	System::Classes::TNotifyEvent FOnDVDChapterAutoStop;
	TOnDVDStillOn FOnDVDStillOn;
	System::Classes::TNotifyEvent FOnDVDStillOff;
	TOnDVDSubpictureStreamChange FOnDVDSubpictureStreamChange;
	System::Classes::TNotifyEvent FOnDVDNoFP_PGC;
	TOnDVDPlaybackRateChange FOnDVDPlaybackRateChange;
	TOnDVDParentalLevelChange FOnDVDParentalLevelChange;
	System::Classes::TNotifyEvent FOnDVDPlaybackStopped;
	TOnDVDAnglesAvailable FOnDVDAnglesAvailable;
	System::Classes::TNotifyEvent FOnDVDPlayPeriodAutoStop;
	TOnDVDButtonAutoActivated FOnDVDButtonAutoActivated;
	TOnDVDCMD FOnDVDCMDStart;
	TOnDVDCMD FOnDVDCMDEnd;
	System::Classes::TNotifyEvent FOnDVDDiscEjected;
	System::Classes::TNotifyEvent FOnDVDDiscInserted;
	TOnDVDCurrentHMSFTime FOnDVDCurrentHMSFTime;
	TOnDVDKaraokeMode FOnDVDKaraokeMode;
	System::Classes::TNotifyEvent FOnDVDWarningInvalidDVD1_0Disc;
	System::Classes::TNotifyEvent FOnDVDWarningFormatNotSupported;
	System::Classes::TNotifyEvent FOnDVDWarningIllegalNavCommand;
	System::Classes::TNotifyEvent FOnDVDWarningOpen;
	System::Classes::TNotifyEvent FOnDVDWarningSeek;
	System::Classes::TNotifyEvent FOnDVDWarningRead;
	System::Classes::TNotifyEvent FOnDVDDomainFirstPlay;
	System::Classes::TNotifyEvent FOnDVDDomainVideoManagerMenu;
	System::Classes::TNotifyEvent FOnDVDDomainVideoTitleSetMenu;
	System::Classes::TNotifyEvent FOnDVDDomainTitle;
	System::Classes::TNotifyEvent FOnDVDDomainStop;
	System::Classes::TNotifyEvent FOnDVDErrorUnexpected;
	System::Classes::TNotifyEvent FOnDVDErrorCopyProtectFail;
	System::Classes::TNotifyEvent FOnDVDErrorInvalidDVD1_0Disc;
	System::Classes::TNotifyEvent FOnDVDErrorInvalidDiscRegion;
	System::Classes::TNotifyEvent FOnDVDErrorLowParentalLevel;
	System::Classes::TNotifyEvent FOnDVDErrorMacrovisionFail;
	System::Classes::TNotifyEvent FOnDVDErrorIncompatibleSystemAndDecoderRegions;
	System::Classes::TNotifyEvent FOnDVDErrorIncompatibleDiscAndDecoderRegions;
	TOnSelectedFilter FOnSelectedFilter;
	TOnCreatedFilter FOnCreatedFilter;
	TOnUnableToRender FOnUnableToRender;
	void __fastcall HandleEvents(void);
	void __fastcall WndProc(Winapi::Messages::TMessage &Msg);
	void __fastcall SetActive(bool Value);
	void __fastcall SetFilterGraph(_di_IGraphBuilder Value);
	void __fastcall SetFilterGraphMode(TFilterGraphMode Value);
	void __fastcall SetFilterGraphEdit(bool AEnabled);
	void __fastcall RemoveAllFilters(void);
	void __fastcall AddAllFilters(void);
	void __fastcall GraphControlEvents(int Event, NativeInt Param1, NativeInt Param2);
	void __fastcall MediaControlEvents(TMediaControlEvent Event, int Param = 0x0);
	void __fastcall SetLogFile(System::UnicodeString FileName);
	TGraphState __fastcall GetState(void);
	void __fastcall SetState(TGraphState Value);
	void __fastcall SetVolume(int Volume);
	void __fastcall SetBalance(int Balance);
	TSeekingCaps __fastcall GetSeekCaps(void);
	void __fastcall SetRate(double Rate);
	int __fastcall GetDuration(void);
	void __fastcall SetLinearVolume(bool AEnabled);
	void __fastcall UpdateGraph(void);
	HRESULT __stdcall SelectedFilter(_di_IMoniker pMon);
	HRESULT __stdcall CreatedFilter(_di_IBaseFilter pFil);
	HRESULT __fastcall UnableToRender(int ph1, int ph2, _di_IPin pPin);
	
protected:
	virtual void __fastcall DoEvent(int Event, NativeInt Param1, NativeInt Param2);
	void __fastcall RemoveFilter(_di_IWMFilter WMFilter);
	void __fastcall AddFilter(_di_IWMFilter WMFilter);
	void __fastcall RemoveControlEvent(_di_IWMEvent Event);
	void __fastcall AddControlEvent(_di_IWMEvent Event);
	HRESULT __stdcall QueryService(const GUID &rsid, const GUID &iid, /* out */ void *Obj);
	
public:
	__fastcall virtual TWMFilterGraph(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMFilterGraph(void);
	virtual void __fastcall Loaded(void);
	void __fastcall Initialize(void);
	void __fastcall Uninitialize(void);
	virtual HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	HRESULT __stdcall FindInterface(System::PGUID pCategory, System::PGUID pType, _di_IBaseFilter pf, const GUID &riid, /* out */ void *ppint);
	HRESULT __stdcall RenderStream(System::PGUID pCategory, System::PGUID pType, System::_di_IInterface pSource, _di_IBaseFilter pfCompressor, _di_IBaseFilter pfRenderer);
	HRESULT __stdcall ControlStream(System::PGUID pCategory, System::PGUID pType, _di_IBaseFilter pFilter, Winapi::Dxtypes::PReferenceTime pstart, Winapi::Dxtypes::PReferenceTime pstop, System::Word wStartCookie, System::Word wStopCookie);
	bool __fastcall Play(void);
	bool __fastcall Pause(void);
	bool __fastcall Stop(void);
	bool __fastcall StopWhenReady(void);
	void __fastcall DisconnectFilters(void);
	void __fastcall ClearGraph(void);
	HRESULT __fastcall RenderFile(System::WideString FileName);
	HRESULT __fastcall RenderFileEx(System::WideString FileName);
	HRESULT __fastcall RenderDVD(/* out */ AM_DVD_RENDERSTATUS &Status, System::WideString FileName = System::WideString(), int Mode = 0x1);
	void __fastcall DVDSaveBookmark(System::WideString BookMarkFile);
	void __fastcall DVDRestoreBookmark(System::WideString BookMarkFile);
	__property int Duration = {read=GetDuration, nodefault};
	__property double Rate = {read=FRate, write=SetRate};
	__property TSeekingCaps SeekCapabilities = {read=GetSeekCaps, nodefault};
	__property int Balance = {read=FBalance, write=SetBalance, nodefault};
	__property int Volume = {read=FVolume, write=SetVolume, nodefault};
	__property TGraphState State = {read=GetState, write=SetState, nodefault};
	__property _di_IGraphBuilder FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
	
__published:
	__property bool Active = {read=FActive, write=SetActive, default=0};
	__property bool AutoCreate = {read=FAutoCreate, write=FAutoCreate, default=0};
	__property bool GraphEdit = {read=FGraphEdit, write=SetFilterGraphEdit, nodefault};
	__property bool LinearVolume = {read=FLinearVolume, write=SetLinearVolume, nodefault};
	__property System::UnicodeString LogFile = {read=FLogFileName, write=SetLogFile};
	__property TFilterGraphMode Mode = {read=FMode, write=SetFilterGraphMode, default=0};
	__property System::Classes::TNotifyEvent OnActivate = {read=FOnActivate, write=FOnActivate};
	__property TOnWMEvent OnWMEvent = {read=FOnWMEvent, write=FOnWMEvent};
	__property TOnGraphBufferingData OnGraphBufferingData = {read=FOnGraphBufferingData, write=FOnGraphBufferingData};
	__property System::Classes::TNotifyEvent OnGraphClockChanged = {read=FOnGraphClockChanged, write=FOnGraphClockChanged};
	__property TOnGraphComplete OnGraphComplete = {read=FOnGraphComplete, write=FOnGraphComplete};
	__property TOnGraphDeviceLost OnGraphDeviceLost = {read=FOnGraphDeviceLost, write=FOnGraphDeviceLost};
	__property TOnGraphEndOfSegment OnGraphEndOfSegment = {read=FOnGraphEndOfSegment, write=FOnGraphEndOfSegment};
	__property TOnDSResult OnGraphErrorStillPlaying = {read=FOnGraphErrorStillPlaying, write=FOnGraphErrorStillPlaying};
	__property TOnDSResult OnGraphErrorAbort = {read=FOnGraphErrorAbort, write=FOnGraphErrorAbort};
	__property TOnGraphFullscreenLost OnGraphFullscreenLost = {read=FOnGraphFullscreenLost, write=FOnGraphFullscreenLost};
	__property System::Classes::TNotifyEvent OnGraphChanged = {read=FOnGraphChanged, write=FOnGraphChanged};
	__property TOnGraphOleEvent OnGraphOleEvent = {read=FOnGraphOleEvent, write=FOnGraphOleEvent};
	__property TOnGraphOpeningFile OnGraphOpeningFile = {read=FOnGraphOpeningFile, write=FOnGraphOpeningFile};
	__property System::Classes::TNotifyEvent OnGraphPaletteChanged = {read=FOnGraphPaletteChanged, write=FOnGraphPaletteChanged};
	__property TOnDSResult OnGraphPaused = {read=FOnGraphPaused, write=FOnGraphPaused};
	__property System::Classes::TNotifyEvent OnGraphQualityChange = {read=FOnGraphQualityChange, write=FOnGraphQualityChange};
	__property TOnGraphSNDDevError OnGraphSNDDevInError = {read=FOnGraphSNDDevInError, write=FOnGraphSNDDevInError};
	__property TOnGraphSNDDevError OnGraphSNDDevOutError = {read=FOnGraphSNDDevOutError, write=FOnGraphSNDDevOutError};
	__property System::Classes::TNotifyEvent OnGraphStepComplete = {read=FOnGraphStepComplete, write=FOnGraphStepComplete};
	__property TOnGraphStreamControl OnGraphStreamControlStarted = {read=FOnGraphStreamControlStarted, write=FOnGraphStreamControlStarted};
	__property TOnGraphStreamControl OnGraphStreamControlStopped = {read=FOnGraphStreamControlStopped, write=FOnGraphStreamControlStopped};
	__property TOnGraphStreamError OnGraphStreamErrorStillPlaying = {read=FOnGraphStreamErrorStillPlaying, write=FOnGraphStreamErrorStillPlaying};
	__property TOnGraphStreamError OnGraphStreamErrorStopped = {read=FOnGraphStreamErrorStopped, write=FOnGraphStreamErrorStopped};
	__property System::Classes::TNotifyEvent OnGraphUserAbort = {read=FOnGraphUserAbort, write=FOnGraphUserAbort};
	__property TOnGraphVideoSizeChanged OnGraphVideoSizeChanged = {read=FOnGraphVideoSizeChanged, write=FOnGraphVideoSizeChanged};
	__property TOnGraphTimeCodeAvailable OnGraphTimeCodeAvailable = {read=FOnGraphTimeCodeAvailable, write=FOnGraphTimeCodeAvailable};
	__property TOnGraphEXTDeviceModeChange OnGraphEXTDeviceModeChange = {read=FOnGraphEXTDeviceModeChange, write=FOnGraphEXTDeviceModeChange};
	__property System::Classes::TNotifyEvent OnGraphClockUnset = {read=FOnGraphClockUnset, write=FOnGraphClockUnset};
	__property TOnGraphVMRRenderDevice OnGraphVMRRenderDevice = {read=FOnGraphVMRRenderDevice, write=FOnGraphVMRRenderDevice};
	__property TOnDVDAudioStreamChange OnDVDAudioStreamChange = {read=FOnDVDAudioStreamChange, write=FOnDVDAudioStreamChange};
	__property TOnDVDCurrentTime OnDVDCurrentTime = {read=FOnDVDCurrentTime, write=FOnDVDCurrentTime};
	__property TOnDVDTitleChange OnDVDTitleChange = {read=FOnDVDTitleChange, write=FOnDVDTitleChange};
	__property TOnDVDChapterStart OnDVDChapterStart = {read=FOnDVDChapterStart, write=FOnDVDChapterStart};
	__property TOnDVDChange OnDVDAngleChange = {read=FOnDVDAngleChange, write=FOnDVDAngleChange};
	__property TOnDVDValidUOPSChange OnDVDValidUOPSChange = {read=FOnDVDValidUOPSChange, write=FOnDVDValidUOPSChange};
	__property TOnDVDChange OnDVDButtonChange = {read=FOnDVDButtonChange, write=FOnDVDButtonChange};
	__property System::Classes::TNotifyEvent OnDVDChapterAutoStop = {read=FOnDVDChapterAutoStop, write=FOnDVDChapterAutoStop};
	__property TOnDVDStillOn OnDVDStillOn = {read=FOnDVDStillOn, write=FOnDVDStillOn};
	__property System::Classes::TNotifyEvent OnDVDStillOff = {read=FOnDVDStillOff, write=FOnDVDStillOff};
	__property TOnDVDSubpictureStreamChange OnDVDSubpictureStreamChange = {read=FOnDVDSubpictureStreamChange, write=FOnDVDSubpictureStreamChange};
	__property System::Classes::TNotifyEvent OnDVDNoFP_PGC = {read=FOnDVDNoFP_PGC, write=FOnDVDNoFP_PGC};
	__property TOnDVDPlaybackRateChange OnDVDPlaybackRateChange = {read=FOnDVDPlaybackRateChange, write=FOnDVDPlaybackRateChange};
	__property TOnDVDParentalLevelChange OnDVDParentalLevelChange = {read=FOnDVDParentalLevelChange, write=FOnDVDParentalLevelChange};
	__property System::Classes::TNotifyEvent OnDVDPlaybackStopped = {read=FOnDVDPlaybackStopped, write=FOnDVDPlaybackStopped};
	__property TOnDVDAnglesAvailable OnDVDAnglesAvailable = {read=FOnDVDAnglesAvailable, write=FOnDVDAnglesAvailable};
	__property System::Classes::TNotifyEvent OnDVDPlayPeriodAutoStop = {read=FOnDVDPlayPeriodAutoStop, write=FOnDVDPlayPeriodAutoStop};
	__property TOnDVDButtonAutoActivated OnDVDButtonAutoActivated = {read=FOnDVDButtonAutoActivated, write=FOnDVDButtonAutoActivated};
	__property TOnDVDCMD OnDVDCMDStart = {read=FOnDVDCMDStart, write=FOnDVDCMDStart};
	__property TOnDVDCMD OnDVDCMDEnd = {read=FOnDVDCMDEnd, write=FOnDVDCMDEnd};
	__property System::Classes::TNotifyEvent OnDVDDiscEjected = {read=FOnDVDDiscEjected, write=FOnDVDDiscEjected};
	__property System::Classes::TNotifyEvent OnDVDDiscInserted = {read=FOnDVDDiscInserted, write=FOnDVDDiscInserted};
	__property TOnDVDCurrentHMSFTime OnDVDCurrentHMSFTime = {read=FOnDVDCurrentHMSFTime, write=FOnDVDCurrentHMSFTime};
	__property TOnDVDKaraokeMode OnDVDKaraokeMode = {read=FOnDVDKaraokeMode, write=FOnDVDKaraokeMode};
	__property System::Classes::TNotifyEvent OnDVDDomainFirstPlay = {read=FOnDVDDomainFirstPlay, write=FOnDVDDomainFirstPlay};
	__property System::Classes::TNotifyEvent OnDVDDomainVideoManagerMenu = {read=FOnDVDDomainVideoManagerMenu, write=FOnDVDDomainVideoManagerMenu};
	__property System::Classes::TNotifyEvent OnDVDDomainVideoTitleSetMenu = {read=FOnDVDDomainVideoTitleSetMenu, write=FOnDVDDomainVideoTitleSetMenu};
	__property System::Classes::TNotifyEvent OnDVDDomainTitle = {read=FOnDVDDomainTitle, write=FOnDVDDomainTitle};
	__property System::Classes::TNotifyEvent OnDVDDomainStop = {read=FOnDVDDomainStop, write=FOnDVDDomainStop};
	__property System::Classes::TNotifyEvent OnDVDErrorUnexpected = {read=FOnDVDErrorUnexpected, write=FOnDVDErrorUnexpected};
	__property System::Classes::TNotifyEvent OnDVDErrorCopyProtectFail = {read=FOnDVDErrorCopyProtectFail, write=FOnDVDErrorCopyProtectFail};
	__property System::Classes::TNotifyEvent OnDVDErrorInvalidDVD1_0Disc = {read=FOnDVDErrorInvalidDVD1_0Disc, write=FOnDVDErrorInvalidDVD1_0Disc};
	__property System::Classes::TNotifyEvent OnDVDErrorInvalidDiscRegion = {read=FOnDVDErrorInvalidDiscRegion, write=FOnDVDErrorInvalidDiscRegion};
	__property System::Classes::TNotifyEvent OnDVDErrorLowParentalLevel = {read=FOnDVDErrorLowParentalLevel, write=FOnDVDErrorLowParentalLevel};
	__property System::Classes::TNotifyEvent OnDVDErrorMacrovisionFail = {read=FOnDVDErrorMacrovisionFail, write=FOnDVDErrorMacrovisionFail};
	__property System::Classes::TNotifyEvent OnDVDErrorIncompatibleSystemAndDecoderRegions = {read=FOnDVDErrorIncompatibleSystemAndDecoderRegions, write=FOnDVDErrorIncompatibleSystemAndDecoderRegions};
	__property System::Classes::TNotifyEvent OnDVDErrorIncompatibleDiscAndDecoderRegions = {read=FOnDVDErrorIncompatibleDiscAndDecoderRegions, write=FOnDVDErrorIncompatibleDiscAndDecoderRegions};
	__property System::Classes::TNotifyEvent OnDVDWarningInvalidDVD1_0Disc = {read=FOnDVDWarningInvalidDVD1_0Disc, write=FOnDVDWarningInvalidDVD1_0Disc};
	__property System::Classes::TNotifyEvent OnDVDWarningFormatNotSupported = {read=FOnDVDWarningFormatNotSupported, write=FOnDVDWarningFormatNotSupported};
	__property System::Classes::TNotifyEvent OnDVDWarningIllegalNavCommand = {read=FOnDVDWarningIllegalNavCommand, write=FOnDVDWarningIllegalNavCommand};
	__property System::Classes::TNotifyEvent OnDVDWarningOpen = {read=FOnDVDWarningOpen, write=FOnDVDWarningOpen};
	__property System::Classes::TNotifyEvent OnDVDWarningSeek = {read=FOnDVDWarningSeek, write=FOnDVDWarningSeek};
	__property System::Classes::TNotifyEvent OnDVDWarningRead = {read=FOnDVDWarningRead, write=FOnDVDWarningRead};
	__property TOnSelectedFilter OnSelectedFilter = {read=FOnSelectedFilter, write=FOnSelectedFilter};
	__property TOnCreatedFilter OnCreatedFilter = {read=FOnCreatedFilter, write=FOnCreatedFilter};
	__property TOnUnableToRender OnUnableToRender = {read=FOnUnableToRender, write=FOnUnableToRender};
private:
	void *__IServiceProvider;	// IServiceProvider 
	void *__IAMFilterGraphCallback;	// IAMFilterGraphCallback 
	void *__IAMGraphBuilderCallback;	// IAMGraphBuilderCallback 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {6D5140C1-7436-11CE-8034-00AA006009FA}
	operator _di_IServiceProvider()
	{
		_di_IServiceProvider intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IServiceProvider*(void) { return (IServiceProvider*)&__IServiceProvider; }
	#endif
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {56A868FD-0AD4-11CE-B0A3-0020AF0BA770}
	operator _di_IAMFilterGraphCallback()
	{
		_di_IAMFilterGraphCallback intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IAMFilterGraphCallback*(void) { return (IAMFilterGraphCallback*)&__IAMFilterGraphCallback; }
	#endif
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {4995F511-9DDB-4F12-BD3B-F04611807B79}
	operator _di_IAMGraphBuilderCallback()
	{
		_di_IAMGraphBuilderCallback intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IAMGraphBuilderCallback*(void) { return (IAMGraphBuilderCallback*)&__IAMGraphBuilderCallback; }
	#endif
	
};


class PASCALIMPLEMENTATION TWMFilter : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	TWMFilterGraph* FFilterGraph;
	Wmutils::TBaseFilter* FBaseFilter;
	_di_IBaseFilter FFilter;
	_di_IBaseFilter __fastcall GetFilter(void);
	System::UnicodeString __fastcall GetName(void);
	void __fastcall NotifyFilter(TFilterOperation Operation, int Param = 0x0);
	void __fastcall SetFilterGraph(TWMFilterGraph* AFilterGraph);
	
protected:
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	
public:
	__fastcall virtual TWMFilter(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMFilter(void);
	virtual HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	__property _di_IBaseFilter Filter = {read=GetFilter};
	
__published:
	__property Wmutils::TBaseFilter* BaseFilter = {read=FBaseFilter, write=FBaseFilter};
	__property TWMFilterGraph* FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
private:
	void *__IWMFilter;	// IWMFilter 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {887F94DA-29E9-44C6-B48E-1FBF0FB59878}
	operator _di_IWMFilter()
	{
		_di_IWMFilter intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMFilter*(void) { return (IWMFilter*)&__IWMFilter; }
	#endif
	
};


enum DECLSPEC_DENUM TWMProfileMode : unsigned int { pmSystem, pmCustom, pmProfile };

#pragma pack(push,4)
class PASCALIMPLEMENTATION TWMProfile : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	System::Classes::TComponent* FWMASFComponent;
	TWMProfileMode FMode;
	Wmutils::TWMProfiles8 FProfileSystem;
	System::WideString FProfileCustom;
	_di_IWMProfile FProfile;
	void __fastcall SetMode(TWMProfileMode Value);
	void __fastcall SetProfileSystem(Wmutils::TWMProfiles8 Value);
	void __fastcall SetProfileCustom(System::WideString Value);
	void __fastcall SetProfile(_di_IWMProfile Value);
	
public:
	__fastcall TWMProfile(void);
	__fastcall virtual ~TWMProfile(void);
	
__published:
	__property TWMProfileMode Mode = {read=FMode, write=SetMode, nodefault};
	__property Wmutils::TWMProfiles8 ProfileSystem = {read=FProfileSystem, write=SetProfileSystem, nodefault};
	__property System::WideString ProfileCustom = {read=FProfileCustom, write=SetProfileCustom};
	__property _di_IWMProfile Profile = {read=FProfile, write=SetProfile};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TBufferPassCallback : public System::TInterfacedObject
{
	typedef System::TInterfacedObject inherited;
	
public:
	System::TObject* AOwner;
	__fastcall virtual TBufferPassCallback(System::TObject* Owner);
	HRESULT __stdcall Notify(_di_INSSBuffer3 pNSSBuffer3, _di_IPin pPin, Winapi::Dxtypes::PReferenceTime prtStart, Winapi::Dxtypes::PReferenceTime prtEnd);
public:
	/* TObject.Destroy */ inline __fastcall virtual ~TBufferPassCallback(void) { }
	
private:
	void *__IAMWMBufferPassCallback;	// IAMWMBufferPassCallback 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {B25B8372-D2D2-44B2-8653-1B8DAE332489}
	operator _di_IAMWMBufferPassCallback()
	{
		_di_IAMWMBufferPassCallback intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IAMWMBufferPassCallback*(void) { return (IAMWMBufferPassCallback*)&__IAMWMBufferPassCallback; }
	#endif
	
};

#pragma pack(pop)

typedef void __fastcall (__closure *TOnBufferPassCallback)(System::TObject* Sender, _di_INSSBuffer3 pNSSBuffer3, _di_IPin pPin, Winapi::Dxtypes::PReferenceTime prtStart, Winapi::Dxtypes::PReferenceTime prtEnd);

class PASCALIMPLEMENTATION TWMASFWriter : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	TWMFilterGraph* FFilterGraph;
	_di_IBaseFilter FFilter;
	TWMProfile* FProfile;
	System::WideString FFileName;
	bool FAutoIndex;
	bool FMultiPass;
	bool FDontCompress;
	unsigned FPort;
	unsigned FMaxUsers;
	TBufferPassCallback* FBufferPassCallback;
	TOnBufferPassCallback FOnBufferPassCallback;
	TWMProfile* __fastcall GetProfile(void);
	System::WideString __fastcall GetFileName(void);
	_di_IBaseFilter __fastcall GetFilter(void);
	System::UnicodeString __fastcall GetName(void);
	void __fastcall SetProfile(TWMProfile* Value);
	void __fastcall SetFileName(System::WideString Value);
	void __fastcall SetAutoIndex(bool Value);
	void __fastcall SetMultiPass(bool Value);
	void __fastcall SetDontCompress(bool Value);
	void __fastcall SetPort(unsigned Value);
	void __fastcall SetMaxUsers(unsigned Value);
	void __fastcall NotifyFilter(TFilterOperation Operation, int Param = 0x0);
	void __fastcall SetFilterGraph(TWMFilterGraph* AFilterGraph);
	
protected:
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	
public:
	_di_IWMWriterAdvanced2 WriterAdvanced2;
	_di_IWMWriterNetworkSink WriterNetworkSink;
	_di_IPin AudioInput;
	_di_IPin VideoInput;
	_di_IAMStreamConfig AudioStreamConfig;
	_di_IAMStreamConfig VideoStreamConfig;
	__fastcall virtual TWMASFWriter(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMASFWriter(void);
	virtual void __fastcall Loaded(void);
	virtual HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	__property _di_IBaseFilter Filter = {read=GetFilter};
	
__published:
	__property TWMFilterGraph* FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
	__property TWMProfile* Profile = {read=GetProfile, write=SetProfile};
	__property System::WideString FileName = {read=GetFileName, write=SetFileName};
	__property unsigned Port = {read=FPort, write=SetPort, nodefault};
	__property unsigned MaxUsers = {read=FMaxUsers, write=SetMaxUsers, nodefault};
	__property bool AutoIndex = {read=FAutoIndex, write=SetAutoIndex, nodefault};
	__property bool MultiPass = {read=FMultiPass, write=SetMultiPass, default=0};
	__property bool DontCompress = {read=FDontCompress, write=SetDontCompress, default=0};
	__property TOnBufferPassCallback OnBufferPassCallback = {read=FOnBufferPassCallback, write=FOnBufferPassCallback};
private:
	void *__IWMFilter;	// IWMFilter 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {887F94DA-29E9-44C6-B48E-1FBF0FB59878}
	operator _di_IWMFilter()
	{
		_di_IWMFilter intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMFilter*(void) { return (IWMFilter*)&__IWMFilter; }
	#endif
	
};


typedef void __fastcall (__closure *TOnTrimProgressEvent)(System::Classes::TComponent* Sender, int Percent);

class PASCALIMPLEMENTATION TWMASFTrimmer : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	_di_IBaseFilter FFilter;
	TWMProfile* FProfile;
	System::WideString FFileName;
	bool FAutoIndex;
	bool FMultiPass;
	bool FDontCompress;
	unsigned FPort;
	unsigned FMaxUsers;
	_di_IMediaDet FMediaDet;
	double FTimeStart;
	double FTimeStop;
	bool FTrimming;
	TOnTrimProgressEvent FOnProgress;
	System::Classes::TNotifyEvent FOnEndTrim;
	TWMProfile* __fastcall GetProfile(void);
	System::WideString __fastcall GetFileName(void);
	_di_IBaseFilter __fastcall GetFilter(void);
	System::UnicodeString __fastcall GetName(void);
	void __fastcall SetProfile(TWMProfile* Value);
	void __fastcall SetFileName(System::WideString Value);
	void __fastcall SetAutoIndex(bool Value);
	void __fastcall SetMultiPass(bool Value);
	void __fastcall SetDontCompress(bool Value);
	void __fastcall SetPort(unsigned Value);
	void __fastcall SetMaxUsers(unsigned Value);
	void __fastcall SetTimeStart(double Value);
	void __fastcall SetTimeStop(double Value);
	
public:
	_di_IWMWriterAdvanced2 WriterAdvanced2;
	_di_IWMWriterNetworkSink WriterNetworkSink;
	_di_IPin AudioInput;
	_di_IPin VideoInput;
	_di_IAMStreamConfig AudioStreamConfig;
	_di_IAMStreamConfig VideoStreamConfig;
	int VideoStream;
	int AudioStream;
	__fastcall virtual TWMASFTrimmer(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMASFTrimmer(void);
	virtual void __fastcall Loaded(void);
	bool __fastcall TrimStart(void);
	bool __fastcall TrimCancel(void);
	__property _di_IBaseFilter Filter = {read=GetFilter};
	
__published:
	__property TWMProfile* Profile = {read=GetProfile, write=SetProfile};
	__property System::WideString FileName = {read=GetFileName, write=SetFileName};
	__property unsigned Port = {read=FPort, write=SetPort, nodefault};
	__property unsigned MaxUsers = {read=FMaxUsers, write=SetMaxUsers, nodefault};
	__property bool AutoIndex = {read=FAutoIndex, write=SetAutoIndex, nodefault};
	__property bool MultiPass = {read=FMultiPass, write=SetMultiPass, default=0};
	__property bool DontCompress = {read=FDontCompress, write=SetDontCompress, default=0};
	__property double TimeStart = {read=FTimeStart, write=SetTimeStart};
	__property double TimeStop = {read=FTimeStop, write=SetTimeStop};
	__property TOnTrimProgressEvent OnProgress = {read=FOnProgress, write=FOnProgress};
	__property System::Classes::TNotifyEvent OnEndTrim = {read=FOnEndTrim, write=FOnEndTrim};
};


typedef void __fastcall (__closure *TOnCutProgressEvent)(System::TObject* Sender, int Percent);

class PASCALIMPLEMENTATION TWMASFCutter : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
	
private:
	typedef System::DynamicArray<GUID> _TWMASFCutter__1;
	
	typedef System::DynamicArray<System::Word> _TWMASFCutter__2;
	
	
private:
	unsigned FStreamCount;
	_TWMASFCutter__1 FStreamTypeGUIDs;
	_TWMASFCutter__2 FStreamNumbers;
	_di_IWMProfile FProfile;
	_di_IWMHeaderInfo FReaderHeaderInfo;
	_di_IWMSyncReader FSyncReader;
	_di_IWMWriter FWriter;
	_di_IWMWriterAdvanced FWriterAdvanced;
	_di_IWMHeaderInfo FWriterHeaderInfo;
	System::Word FAudioStreamNumber;
	System::Word FVideoStreamNumber;
	__int64 FStart;
	__int64 FEnd;
	bool FIsCompressed;
	bool FIsAudioStream;
	bool FIsVideoStream;
	bool FRangeInFrames;
	TOnCutProgressEvent FOnProgressEvent;
	
protected:
	HRESULT __fastcall CopyAttribute(void);
	HRESULT __fastcall CopyCodecInfo(void);
	HRESULT __fastcall CopyScriptInHeader(void);
	HRESULT __fastcall GetProfileInfo(void);
	
public:
	__int64 m_qwTempTime;
	__int64 m_qwFirstTime;
	__int64 m_qwStartTime;
	__int64 pos;
	__fastcall virtual TWMASFCutter(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMASFCutter(void);
	HRESULT __fastcall GetStreamNumbers(_di_IWMProfile &AProfile);
	HRESULT __fastcall ReadWriteSamples(void);
	HRESULT __fastcall Open(const System::WideChar * AInputFile, const System::WideChar * AOutputFile);
	HRESULT __fastcall CreateWriter(const System::WideChar * AOutputFile, const System::WideChar * AOutputFile1, _di_IWMProfile &AProfile);
	HRESULT __fastcall SetParams(unsigned AStart, unsigned AEnd, bool AIsCompressed, bool AAudioPresent, bool AVideoPresent, bool ARangeInFrames);
	HRESULT __fastcall Close(void);
	
__published:
	__property TOnCutProgressEvent OnProgressEvent = {read=FOnProgressEvent, write=FOnProgressEvent};
};


class PASCALIMPLEMENTATION TWMASFProp : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	_di_IWMHeaderInfo FHeaderInfo;
	_di_IWMHeaderInfo3 FHeaderInfo3;
	_di_IWMMetadataEditor FMetaEditor;
	NativeUInt FOpenEvent;
	NativeUInt FCloseEvent;
	System::WideString FFileName;
	System::WideString FTitle;
	System::WideString FAuthor;
	System::WideString FCopyright;
	System::WideString FDescription;
	System::WideString FRating;
	System::WideString __fastcall GetTitle(void);
	System::WideString __fastcall GetAuthor(void);
	System::WideString __fastcall GetCopyright(void);
	System::WideString __fastcall GetDescription(void);
	System::WideString __fastcall GetRating(void);
	void __fastcall SetFileName(System::WideString Value);
	void __fastcall SetTitle(System::WideString Value);
	void __fastcall SetAuthor(System::WideString Value);
	void __fastcall SetCopyright(System::WideString Value);
	void __fastcall SetDescription(System::WideString Value);
	void __fastcall SetRating(System::WideString Value);
	HRESULT __fastcall Open(System::WideChar * AFileName);
	HRESULT __fastcall OpenFileWithEditor(System::WideChar * AFileName);
	HRESULT __fastcall Close(void);
	System::WideString __fastcall GetAttribute(System::WideString AAttrName);
	HRESULT __fastcall SetAttribute(System::WideString AAttrName, System::WideString AAttrValue);
	HRESULT __stdcall OnSample(unsigned dwOutputNum, __int64 cnsSampleTime, __int64 cnsSampleDuration, unsigned dwFlags, _di_INSSBuffer pSample, void * pvContext);
	HRESULT __stdcall OnStatus(WMT_STATUS Status, HRESULT hr, WMT_ATTR_DATATYPE dwType, System::PByte pValue, void * pvContext);
	HIDESBASE HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	
public:
	__fastcall virtual TWMASFProp(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMASFProp(void);
	__property System::WideString FileName = {read=FFileName, write=SetFileName};
	__property System::WideString Title = {read=GetTitle, write=SetTitle};
	__property System::WideString Author = {read=GetAuthor, write=SetAuthor};
	__property System::WideString Copyright = {read=GetCopyright, write=SetCopyright};
	__property System::WideString Description = {read=GetDescription, write=SetDescription};
	__property System::WideString Rating = {read=GetRating, write=SetRating};
private:
	void *__IWMReaderCallback;	// IWMReaderCallback 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {96406BD8-2B2B-11D3-B36B-00C04F6108FF}
	operator _di_IWMReaderCallback()
	{
		_di_IWMReaderCallback intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMReaderCallback*(void) { return (IWMReaderCallback*)&__IWMReaderCallback; }
	#endif
	
};


enum DECLSPEC_DENUM TVMRVideoMode : unsigned int { vmrWindowed, vmrWindowless, vmrRenderless };

#pragma pack(push,4)
class PASCALIMPLEMENTATION TVMROptions : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMVideoScreen* FOwner;
	unsigned FStreams;
	TVMRPreferences FPreferences;
	TVMRVideoMode FMode;
	bool FKeepAspectRatio;
	void __fastcall SetStreams(unsigned Streams);
	void __fastcall SetPreferences(TVMRPreferences Preferences);
	void __fastcall SetMode(TVMRVideoMode AMode);
	void __fastcall SetKeepAspectRatio(bool Keep);
	
public:
	__fastcall TVMROptions(TWMVideoScreen* AOwner);
	
__published:
	__property TVMRVideoMode Mode = {read=FMode, write=SetMode, nodefault};
	__property unsigned Streams = {read=FStreams, write=SetStreams, default=4};
	__property TVMRPreferences Preferences = {read=FPreferences, write=SetPreferences, default=4};
	__property bool KeepAspectRatio = {read=FKeepAspectRatio, write=SetKeepAspectRatio, default=1};
public:
	/* TPersistent.Destroy */ inline __fastcall virtual ~TVMROptions(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TAbstractAllocator : public System::TInterfacedObject
{
	typedef System::TInterfacedObject inherited;
	
public:
	__fastcall virtual TAbstractAllocator(/* out */ HRESULT &hr, NativeUInt wnd, _di_IDirect3D9 d3d, _di_IDirect3DDevice9 d3dd) = 0 ;
public:
	/* TObject.Destroy */ inline __fastcall virtual ~TAbstractAllocator(void) { }
	
};

#pragma pack(pop)

typedef System::TMetaClass* TAbstractAllocatorClass;

class PASCALIMPLEMENTATION TWMVideoScreen : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TVideoMode FMode;
	TVMROptions* FVMROptions;
	_di_IBaseFilter FFilter;
	_di_IVideoWindow FVideoWindow;
	_di_IVMRWindowlessControl FWindowLess7;
	_di_IVMRWindowlessControl9 FWindowLess9;
	bool FFullScreen;
	TWMFilterGraph* FFilterGraph;
	unsigned FWindowStyle;
	unsigned FWindowStyleEx;
	bool FTopMost;
	bool FIsFullScreen;
	System::Classes::TNotifyEvent FOnPaint;
	bool FKeepAspectRatio;
	TAbstractAllocatorClass FAllocatorClass;
	TAbstractAllocator* FCurrentAllocator;
	unsigned FRenderLessUserID;
	bool FIsVideoWindow;
	void __fastcall SetVideoMode(TVideoMode AMode);
	void __fastcall SetFilterGraph(TWMFilterGraph* AFilterGraph);
	void __fastcall SetFullScreen(bool Value);
	void __fastcall NotifyFilter(TFilterOperation Operation, int Param = 0x0);
	void __fastcall GraphControlEvent(int Event, NativeInt Param1, NativeInt Param2);
	System::UnicodeString __fastcall GetName(void);
	NativeUInt __fastcall GetVideoHandle(void);
	void __fastcall MediaControlEvent(TMediaControlEvent Event, int Param = 0x0);
	void __fastcall SetTopMost(bool TopMost);
	bool __fastcall GetVisible(void);
	HIDESBASE void __fastcall SetVisible(bool Vis);
	
protected:
	bool FIsVideoWindowOwner;
	virtual void __fastcall Loaded(void);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	DYNAMIC void __fastcall Resize(void);
	virtual void __fastcall ConstrainedResize(int &MinWidth, int &MinHeight, int &MaxWidth, int &MaxHeight);
	_di_IBaseFilter __fastcall GetFilter(void);
	virtual void __fastcall WndProc(Winapi::Messages::TMessage &Message);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall Paint(void);
	
public:
	virtual HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	__fastcall virtual TWMVideoScreen(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMVideoScreen(void);
	__classmethod bool __fastcall CheckVMR(TVideoMode AMode);
	bool __fastcall VMRGetBitmap(System::Classes::TStream* Stream);
	bool __fastcall CheckInputPinsConnected(void);
	void __fastcall SetAllocator(TAbstractAllocatorClass Allocator, unsigned UserID);
	__property _di_IBaseFilter Filter = {read=GetFilter};
	__property bool IsVideoWindowOwner = {read=FIsVideoWindowOwner, write=FIsVideoWindowOwner, nodefault};
	
__published:
	__property System::Classes::TNotifyEvent OnPaint = {read=FOnPaint, write=FOnPaint};
	__property bool FullScreenTopMost = {read=FTopMost, write=SetTopMost, default=0};
	__property TVideoMode Mode = {read=FMode, write=SetVideoMode, default=0};
	__property TWMFilterGraph* FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
	__property NativeUInt VideoHandle = {read=GetVideoHandle, nodefault};
	__property TVMROptions* VMROptions = {read=FVMROptions, write=FVMROptions};
	__property bool FullScreen = {read=FFullScreen, write=SetFullScreen, default=0};
	__property Color = {default=-16777211};
	__property bool Visible = {read=GetVisible, write=SetVisible, default=1};
	__property ShowHint;
	__property Anchors = {default=3};
	__property Canvas;
	__property PopupMenu;
	__property Align = {default=0};
	__property TabStop = {default=1};
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEnter;
	__property OnExit;
	__property OnKeyDown;
	__property OnKeyPress;
	__property OnKeyUp;
	__property OnCanResize;
	__property OnClick;
	__property OnConstrainedResize;
	__property OnDblClick;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnMouseWheel;
	__property OnMouseWheelDown;
	__property OnMouseWheelUp;
	__property OnResize;
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMVideoScreen(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
private:
	void *__IWMEvent;	// IWMEvent 
	void *__IWMFilter;	// IWMFilter 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {6C0DCD7B-1A98-44EF-A6D5-E23CBC24E620}
	operator _di_IWMEvent()
	{
		_di_IWMEvent intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMEvent*(void) { return (IWMEvent*)&__IWMEvent; }
	#endif
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {887F94DA-29E9-44C6-B48E-1FBF0FB59878}
	operator _di_IWMFilter()
	{
		_di_IWMFilter intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMFilter*(void) { return (IWMFilter*)&__IWMFilter; }
	#endif
	
};


class PASCALIMPLEMENTATION TWMSampleGrabber : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	TOnBuffer FOnBuffer;
	_di_IBaseFilter FBaseFilter;
	TWMFilterGraph* FFilterGraph;
	Wmutils::TMediaType* FMediaType;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	_di_IBaseFilter __fastcall GetFilter(void);
	System::UnicodeString __fastcall GetName(void);
	void __fastcall NotifyFilter(TFilterOperation operation, int Param = 0x0);
	void __fastcall SetFilterGraph(TWMFilterGraph* AFilterGraph);
	HRESULT __stdcall SampleCB(double SampleTime, _di_IMediaSample pSample);
	HRESULT __stdcall BufferCB(double SampleTime, System::PByte pBuffer, int BufferLen);
	
protected:
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	
public:
	_di_ISampleGrabber SampleGrabber;
	_di_IPin InPutPin;
	_di_IPin OutPutPin;
	__fastcall virtual TWMSampleGrabber(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMSampleGrabber(void);
	void __fastcall UpdateMediaType(void);
	virtual HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	void __fastcall SetBMPCompatible(Winapi::Directshow9::PAMMediaType Source, unsigned SetDefault);
	bool __fastcall GetBitmap(Vcl::Graphics::TBitmap* Bitmap, void * Buffer, int BufferLen)/* overload */;
	bool __fastcall GetBitmap(Vcl::Graphics::TBitmap* Bitmap, void * Buffer, int BufferLen, int Width, int Height)/* overload */;
	bool __fastcall GetBitmap(Vcl::Graphics::TBitmap* Bitmap)/* overload */;
	bool __fastcall GetBitmap(Vcl::Graphics::TBitmap* Bitmap, int Width, int Height)/* overload */;
	__classmethod bool __fastcall CheckFilter();
	__property _di_IBaseFilter Filter = {read=GetFilter};
	
__published:
	__property TOnBuffer OnBuffer = {read=FOnBuffer, write=FOnBuffer};
	__property TWMFilterGraph* FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
	__property Wmutils::TMediaType* MediaType = {read=FMediaType, write=FMediaType};
private:
	void *__ISampleGrabberCB;	// ISampleGrabberCB 
	void *__IWMFilter;	// IWMFilter 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {0579154A-2B53-4994-B0D0-E773148EFF85}
	operator _di_ISampleGrabberCB()
	{
		_di_ISampleGrabberCB intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator ISampleGrabberCB*(void) { return (ISampleGrabberCB*)&__ISampleGrabberCB; }
	#endif
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {887F94DA-29E9-44C6-B48E-1FBF0FB59878}
	operator _di_IWMFilter()
	{
		_di_IWMFilter intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMFilter*(void) { return (IWMFilter*)&__IWMFilter; }
	#endif
	
};


enum DECLSPEC_DENUM TTrackBarDirection : unsigned int { bdLeftToRight, bdRightToLeft, bdTopToBottom, bdBottomToTop };

typedef void __fastcall (__closure *TMediaTimerEvent)(System::TObject* Sender, unsigned CurrentPos, unsigned StopPos);

class PASCALIMPLEMENTATION TWMTrackBar : public Vcl::Controls::TGraphicControl
{
	typedef Vcl::Controls::TGraphicControl inherited;
	
private:
	TWMFilterGraph* FFilterGraph;
	_di_IMediaSeeking FMediaSeeking;
	HWND FWindowHandle;
	unsigned FInterval;
	TMediaTimerEvent FOnTimer;
	bool FEnabled;
	bool FMouseDown;
	bool FMouseClickEnabled;
	int FMin;
	int FMax;
	int FPosition;
	System::Classes::TNotifyEvent FOnChange;
	System::Uitypes::TColor FBarBorderEnableColor;
	System::Uitypes::TColor FBarBorderDisableColor;
	int FBarBorderWidth;
	Vcl::Graphics::TPicture* FBarEnable;
	Vcl::Graphics::TPicture* FBarDisable;
	Vcl::Graphics::TPicture* FBarProgress;
	Vcl::Graphics::TPicture* FRail;
	bool FRailEndCenter;
	bool FRailEndVisible;
	System::Uitypes::TColor FRailEndEnableColor;
	System::Uitypes::TColor FRailEndDisableColor;
	bool FTransParent;
	TTrackBarDirection FDirection;
	int FRailMousePos;
	int FRailMouseGap;
	int FRailXPos;
	int FRailYPos;
	void __fastcall UpdateTimer(void);
	void __fastcall SetTimerEnabled(bool Value);
	void __fastcall SetInterval(unsigned Value);
	void __fastcall SetOnTimer(TMediaTimerEvent Value);
	void __fastcall SetFilterGraph(TWMFilterGraph* AFilterGraph);
	void __fastcall GraphControlEvent(int Event, NativeInt Param1, NativeInt Param2);
	void __fastcall MediaControlEvent(TMediaControlEvent Event, int Param = 0x0);
	void __fastcall TimerWndProc(Winapi::Messages::TMessage &Msg);
	__property bool TimerEnabled = {read=FEnabled, write=SetTimerEnabled, nodefault};
	void __fastcall PictureChanged(System::TObject* Sender);
	int __fastcall AutoWidth(void);
	int __fastcall AutoHeight(void);
	void __fastcall AdjustAutoSize(void);
	virtual void __fastcall SetAutoSize(bool Value);
	void __fastcall SetMin(int Value);
	void __fastcall SetMax(int Value);
	void __fastcall SetPosition(int Value);
	void __fastcall SetTransParent(bool Value);
	void __fastcall SetDirection(TTrackBarDirection Value);
	MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual bool __fastcall CanAutoSize(int &NewWidth, int &NewHeight);
	int __fastcall GetPositionByPos(int X, int Y);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall Timer(void);
	virtual void __fastcall DrawTick(void);
	virtual void __fastcall Paint(void);
	void __fastcall SetBarBorderEnableColor(System::Uitypes::TColor Value);
	void __fastcall SetBarBorderDisableColor(System::Uitypes::TColor Value);
	void __fastcall SetBarBorderWidth(int Value);
	void __fastcall SetBarEnable(Vcl::Graphics::TPicture* Value);
	void __fastcall SetBarDisable(Vcl::Graphics::TPicture* Value);
	void __fastcall SetBarProgress(Vcl::Graphics::TPicture* Value);
	void __fastcall SetRail(Vcl::Graphics::TPicture* Value);
	void __fastcall SetRailEndCenter(bool Value);
	void __fastcall SetRailEndVisible(bool Value);
	void __fastcall SetRailEndEnableColor(System::Uitypes::TColor Value);
	void __fastcall SetRailEndDisableColor(System::Uitypes::TColor Value);
	
public:
	__fastcall virtual TWMTrackBar(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMTrackBar(void);
	
__published:
	__property Anchors = {default=3};
	__property TWMFilterGraph* FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
	__property unsigned TimerInterval = {read=FInterval, write=SetInterval, default=1000};
	__property TMediaTimerEvent OnTimer = {read=FOnTimer, write=SetOnTimer};
	__property Color = {default=-16777211};
	__property bool TransParent = {read=FTransParent, write=SetTransParent, nodefault};
	__property AutoSize = {default=0};
	__property int Min = {read=FMin, write=SetMin, default=0};
	__property int Max = {read=FMax, write=SetMax, default=10};
	__property int Position = {read=FPosition, write=SetPosition, default=1};
	__property System::Classes::TNotifyEvent OnChange = {read=FOnChange, write=FOnChange};
	__property System::Uitypes::TColor BarBorderEnableColor = {read=FBarBorderEnableColor, write=SetBarBorderEnableColor, nodefault};
	__property System::Uitypes::TColor BarBorderDisableColor = {read=FBarBorderDisableColor, write=SetBarBorderDisableColor, nodefault};
	__property int BarBorderWidth = {read=FBarBorderWidth, write=SetBarBorderWidth, nodefault};
	__property Vcl::Graphics::TPicture* BarEnable = {read=FBarEnable, write=SetBarEnable};
	__property Vcl::Graphics::TPicture* BarDisable = {read=FBarDisable, write=SetBarDisable};
	__property Vcl::Graphics::TPicture* BarProgress = {read=FBarProgress, write=SetBarProgress};
	__property Vcl::Graphics::TPicture* Rail = {read=FRail, write=SetRail};
	__property bool RailEndCenter = {read=FRailEndCenter, write=SetRailEndCenter, nodefault};
	__property bool RailEndVisible = {read=FRailEndVisible, write=SetRailEndVisible, nodefault};
	__property System::Uitypes::TColor RailEndEnableCeolor = {read=FRailEndEnableColor, write=SetRailEndEnableColor, nodefault};
	__property System::Uitypes::TColor RailEndDisableCeolor = {read=FRailEndDisableColor, write=SetRailEndDisableColor, nodefault};
	__property TTrackBarDirection Direction = {read=FDirection, write=SetDirection, nodefault};
	__property bool MouseClickEnabled = {read=FMouseClickEnabled, write=FMouseClickEnabled, nodefault};
	__property Enabled = {default=1};
	__property Hint = {default=0};
	__property ParentShowHint = {default=1};
	__property ShowHint;
	__property Visible = {default=1};
	__property DragCursor = {default=-12};
	__property DragMode = {default=0};
	__property PopupMenu;
	__property OnClick;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDrag;
private:
	void *__IWMEvent;	// IWMEvent 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {6C0DCD7B-1A98-44EF-A6D5-E23CBC24E620}
	operator _di_IWMEvent()
	{
		_di_IWMEvent intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMEvent*(void) { return (IWMEvent*)&__IWMEvent; }
	#endif
	
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TColorControl : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	int FBrightness;
	int FContrast;
	int FHue;
	int FSaturation;
	int FSharpness;
	int FGamma;
	bool FUtilColor;
	_DDCOLORCONTROL FDefault;
	
protected:
	TWMVideoScreenEx2* FOwner;
	void __fastcall SetBrightness(int Value);
	void __fastcall SetContrast(int Value);
	void __fastcall SetHue(int Value);
	void __fastcall SetSaturation(int Value);
	void __fastcall SetSharpness(int Value);
	void __fastcall SetGamma(int Value);
	void __fastcall SetUtilColor(bool Value);
	int __fastcall GetBrightness(void);
	int __fastcall GetContrast(void);
	int __fastcall GetHue(void);
	int __fastcall GetSaturation(void);
	int __fastcall GetSharpness(void);
	int __fastcall GetGamma(void);
	bool __fastcall GetUtilColor(void);
	void __fastcall ReadDefault(void);
	void __fastcall UpdateColorControls(void);
	void __fastcall GetColorControls(void);
	
public:
	__fastcall virtual TColorControl(TWMVideoScreenEx2* AOwner);
	void __fastcall RestoreDefault(void);
	
__published:
	__property int Brightness = {read=GetBrightness, write=SetBrightness, nodefault};
	__property int Contrast = {read=GetContrast, write=SetContrast, nodefault};
	__property int Hue = {read=GetHue, write=SetHue, nodefault};
	__property int Saturation = {read=GetSaturation, write=SetSaturation, nodefault};
	__property int Sharpness = {read=GetSharpness, write=SetSharpness, nodefault};
	__property int Gamma = {read=GetGamma, write=SetGamma, nodefault};
	__property bool ColorEnable = {read=GetUtilColor, write=SetUtilColor, nodefault};
public:
	/* TPersistent.Destroy */ inline __fastcall virtual ~TColorControl(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TWMVideoScreenEx2Caps : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
protected:
	TWMVideoScreenEx2* Owner;
	bool __fastcall GetCanOverlay(void);
	bool __fastcall GetCanControlBrigtness(void);
	bool __fastcall GetCanControlContrast(void);
	bool __fastcall GetCanControlHue(void);
	bool __fastcall GetCanControlSaturation(void);
	bool __fastcall GetCanControlSharpness(void);
	bool __fastcall GetCanControlGamma(void);
	bool __fastcall GetCanControlUtilizedColor(void);
	
public:
	__fastcall virtual TWMVideoScreenEx2Caps(TWMVideoScreenEx2* AOwner);
	
__published:
	__property bool CanOverlayGraphic = {read=GetCanOverlay, nodefault};
	__property bool CanControlBrigtness = {read=GetCanControlBrigtness, nodefault};
	__property bool CanControlContrast = {read=GetCanControlContrast, nodefault};
	__property bool CanControlHue = {read=GetCanControlHue, nodefault};
	__property bool CanControlSaturation = {read=GetCanControlSaturation, nodefault};
	__property bool CanControlSharpness = {read=GetCanControlSharpness, nodefault};
	__property bool CanControlGamma = {read=GetCanControlGamma, nodefault};
	__property bool CanControlColorEnabled = {read=GetCanControlUtilizedColor, nodefault};
public:
	/* TPersistent.Destroy */ inline __fastcall virtual ~TWMVideoScreenEx2Caps(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TOverlayCallback : public System::TInterfacedObject
{
	typedef System::TInterfacedObject inherited;
	
public:
	System::TObject* AOwner;
	__fastcall virtual TOverlayCallback(System::TObject* Owner);
	HRESULT __stdcall OnUpdateOverlay(System::LongBool bBefore, unsigned dwFlags, System::LongBool bOldVisible, System::Types::TRect &prcOldSrc, System::Types::TRect &prcOldDest, System::LongBool bNewVisible, System::Types::TRect &prcNewSrc, System::Types::TRect &prcNewDest);
	HRESULT __stdcall OnUpdateColorKey(tagCOLORKEY &pKey, unsigned dwColor);
	HRESULT __stdcall OnUpdateSize(unsigned dwWidth, unsigned dwHeight, unsigned dwARWidth, unsigned dwARHeight);
public:
	/* TObject.Destroy */ inline __fastcall virtual ~TOverlayCallback(void) { }
	
private:
	void *__IDDrawExclModeVideoCallback;	// IDDrawExclModeVideoCallback 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {913C24A0-20AB-11D2-9038-00A0C9697298}
	operator _di_IDDrawExclModeVideoCallback()
	{
		_di_IDDrawExclModeVideoCallback intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IDDrawExclModeVideoCallback*(void) { return (IDDrawExclModeVideoCallback*)&__IDDrawExclModeVideoCallback; }
	#endif
	
};

#pragma pack(pop)

enum DECLSPEC_DENUM TRatioModes : unsigned int { rmStretched, rmLetterBox, rmCrop };

typedef void __fastcall (__closure *TOverlayVisibleEvent)(System::TObject* Sender, bool Visible);

typedef void __fastcall (__closure *TCursorVisibleEvent)(System::TObject* Sender, bool Visible);

class PASCALIMPLEMENTATION TWMVideoScreenEx2 : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	_di_IVideoWindow FVideoWindow;
	TWMFilterGraph* FFilterGraph;
	_di_IBaseFilter FBaseFilter;
	_di_IBaseFilter FOverlayMixer;
	_di_IBaseFilter FVideoRenderer;
	_di_IDDrawExclModeVideo FDDXM;
	bool FFullScreen;
	bool FTopMost;
	System::Uitypes::TColor FColorKey;
	unsigned FWindowStyle;
	unsigned FWindowStyleEx;
	System::Types::TRect FVideoRect;
	System::Classes::TNotifyEvent FOnPaint;
	System::Classes::TNotifyEvent FOnColorKey;
	TCursorVisibleEvent FOnCursorVisible;
	TOverlayVisibleEvent FOnOverlay;
	TColorControl* FColorControl;
	TWMVideoScreenEx2Caps* FCaps;
	int FZoom;
	TRatioModes FAspectMode;
	bool FNoScreenSaver;
	int FIdleCursor;
	Vcl::Forms::TMonitor* FMonitor;
	Vcl::Forms::TForm* FFullscreenControl;
	bool GraphWasUpdatet;
	Vcl::Controls::TWinControl* FOldParent;
	TOverlayCallback* OverlayCallback;
	bool GraphBuildOK;
	HWND FVideoWindowHandle;
	System::Types::TPoint LMousePos;
	unsigned LCursorMov;
	System::Uitypes::TCursor RememberCursor;
	System::LongBool IsHidden;
	bool FOverlayVisible;
	int OldDesktopColor;
	System::UnicodeString OldDesktopPic;
	bool FDesktopPlay;
	void __fastcall NotifyFilter(TFilterOperation Operation, int Param = 0x0);
	void __fastcall GraphControlEvent(int Event, NativeInt Param1, NativeInt Param2);
	System::UnicodeString __fastcall GetName(void);
	void __fastcall MediaControlEvent(TMediaControlEvent Event, int Param = 0x0);
	void __fastcall SetFilterGraph(TWMFilterGraph* AFilterGraph);
	void __fastcall SetTopMost(bool TopMost);
	void __fastcall SetZoom(int Value);
	HRESULT __fastcall UpdateGraph(void);
	HRESULT __fastcall GetVideoInfo(void);
	void __fastcall SetAspectMode(TRatioModes Value);
	void __fastcall FullScreenCloseQuery(System::TObject* Sender, bool &CanClose);
	void __fastcall SetVideoZOrder(void);
	
protected:
	bool FIsVideoWindowOwner;
	_di_IBaseFilter __fastcall GetFilter(void);
	DYNAMIC void __fastcall Resize(void);
	virtual void __fastcall Loaded(void);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	virtual void __fastcall WndProc(Winapi::Messages::TMessage &Message);
	virtual void __fastcall Paint(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall MyIdleHandler(System::TObject* Sender, bool &Done);
	void __fastcall RefreshVideoWindow(void);
	
public:
	__fastcall virtual TWMVideoScreenEx2(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMVideoScreenEx2(void);
	virtual HRESULT __stdcall QueryInterface(const GUID &IID, /* out */ void *Obj);
	void __fastcall ClearBack(void);
	void __fastcall StartDesktopPlayback(void)/* overload */;
	void __fastcall StartDesktopPlayBack(Vcl::Forms::TMonitor* OnMonitor)/* overload */;
	void __fastcall NormalPlayback(void);
	void __fastcall StartFullScreen(void)/* overload */;
	void __fastcall StartFullScreen(Vcl::Forms::TMonitor* OnMonitor)/* overload */;
	__property bool FullScreen = {read=FFullScreen, nodefault};
	__property bool DesktopPlayback = {read=FDesktopPlay, nodefault};
	__property Canvas;
	__property System::Uitypes::TColor ColorKey = {read=FColorKey, nodefault};
	__property TWMVideoScreenEx2Caps* Capabilities = {read=FCaps};
	__property bool OverlayVisible = {read=FOverlayVisible, nodefault};
	__property _di_IBaseFilter Filter = {read=GetFilter};
	__property bool IsVideoWindowOwner = {read=FIsVideoWindowOwner, write=FIsVideoWindowOwner, nodefault};
	
__published:
	__property TRatioModes AspectRatio = {read=FAspectMode, write=SetAspectMode, nodefault};
	__property int AutoHideCursor = {read=FIdleCursor, write=FIdleCursor, nodefault};
	__property int DigitalZoom = {read=FZoom, write=SetZoom, nodefault};
	__property TWMFilterGraph* FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
	__property bool FullScreenTopMost = {read=FTopMost, write=SetTopMost, default=0};
	__property System::Classes::TNotifyEvent OnColorKeyChanged = {read=FOnColorKey, write=FOnColorKey};
	__property TColorControl* ColorControl = {read=FColorControl, write=FColorControl};
	__property bool NoScreenSaver = {read=FNoScreenSaver, write=FNoScreenSaver, nodefault};
	__property TOverlayVisibleEvent OnOverlayVisible = {read=FOnOverlay, write=FOnOverlay};
	__property System::Classes::TNotifyEvent OnPaint = {read=FOnPaint, write=FOnPaint};
	__property TCursorVisibleEvent OnCursorShowHide = {read=FOnCursorVisible, write=FOnCursorVisible};
	__property Color = {default=-16777211};
	__property Visible = {default=1};
	__property ShowHint;
	__property Anchors = {default=3};
	__property PopupMenu;
	__property Align = {default=0};
	__property TabStop = {default=1};
	__property OnEnter;
	__property OnExit;
	__property OnKeyDown;
	__property OnKeyPress;
	__property OnKeyUp;
	__property OnCanResize;
	__property OnClick;
	__property OnConstrainedResize;
	__property OnDblClick;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnMouseWheel;
	__property OnMouseWheelDown;
	__property OnMouseWheelUp;
	__property OnResize;
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMVideoScreenEx2(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
private:
	void *__IWMEvent;	// IWMEvent 
	void *__IWMFilter;	// IWMFilter 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {6C0DCD7B-1A98-44EF-A6D5-E23CBC24E620}
	operator _di_IWMEvent()
	{
		_di_IWMEvent intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMEvent*(void) { return (IWMEvent*)&__IWMEvent; }
	#endif
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {887F94DA-29E9-44C6-B48E-1FBF0FB59878}
	operator _di_IWMFilter()
	{
		_di_IWMFilter intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMFilter*(void) { return (IWMFilter*)&__IWMFilter; }
	#endif
	
};


enum DECLSPEC_DENUM TVMRBitmapOption : unsigned int { vmrbDisable, vmrbSrcColorKey, vmrbSrcRect };

typedef System::Set<TVMRBitmapOption, TVMRBitmapOption::vmrbDisable, TVMRBitmapOption::vmrbSrcRect> TVMRBitmapOptions;

#pragma pack(push,4)
class PASCALIMPLEMENTATION TVMRBitmap : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	TWMVideoScreen* FVideoScreen;
	Vcl::Graphics::TCanvas* FCanvas;
	_VMR9AlphaBitmap FVMRALPHABITMAP;
	TVMRBitmapOptions FOptions;
	HBITMAP FBMPOld;
	void __fastcall SetOptions(TVMRBitmapOptions Options);
	void __fastcall ResetBitmap(void);
	void __fastcall SetAlpha(const float Value);
	void __fastcall SetColorKey(const unsigned Value);
	void __fastcall SetDest(const _VMR9NormalizedRect &Value);
	void __fastcall SetDestBottom(const float Value);
	void __fastcall SetDestLeft(const float Value);
	void __fastcall SetDestRight(const float Value);
	void __fastcall SetDestTop(const float Value);
	void __fastcall SetSource(const System::Types::TRect &Value);
	float __fastcall GetAlpha(void);
	unsigned __fastcall GetColorKey(void);
	_VMR9NormalizedRect __fastcall GetDest(void);
	float __fastcall GetDestBottom(void);
	float __fastcall GetDestLeft(void);
	float __fastcall GetDestRight(void);
	float __fastcall GetDestTop(void);
	System::Types::TRect __fastcall GetSource(void);
	
public:
	__fastcall TVMRBitmap(TWMVideoScreen* VideoScreen);
	__fastcall virtual ~TVMRBitmap(void);
	void __fastcall LoadBitmap(Vcl::Graphics::TBitmap* Bitmap);
	void __fastcall LoadEmptyBitmap(int Width, int Height, Vcl::Graphics::TPixelFormat PixelFormat, System::Uitypes::TColor Color);
	void __fastcall Draw(void);
	void __fastcall DrawTo(float Left, float Top, float Right, float Bottom, float Alpha, bool doUpdate = false);
	void __fastcall Update(void);
	__property Vcl::Graphics::TCanvas* Canvas = {read=FCanvas, write=FCanvas};
	__property float Alpha = {read=GetAlpha, write=SetAlpha};
	__property System::Types::TRect Source = {read=GetSource, write=SetSource};
	__property float DestLeft = {read=GetDestLeft, write=SetDestLeft};
	__property float DestTop = {read=GetDestTop, write=SetDestTop};
	__property float DestRight = {read=GetDestRight, write=SetDestRight};
	__property float DestBottom = {read=GetDestBottom, write=SetDestBottom};
	__property _VMR9NormalizedRect Dest = {read=GetDest, write=SetDest};
	__property unsigned ColorKey = {read=GetColorKey, write=SetColorKey, nodefault};
	__property TVMRBitmapOptions Options = {read=FOptions, write=SetOptions, nodefault};
};

#pragma pack(pop)

struct DECLSPEC_DRECORD MIXERCONTROLDETAILS_LISTTEXT
{
public:
	unsigned dwParam1;
	unsigned dwParam2;
	System::StaticArray<System::WideChar, 64> szName;
};


typedef System::StaticArray<MIXERCONTROLDETAILS_LISTTEXT, 1001> MixerListTextArray;

typedef void __fastcall (__closure *TMixerTimerEvent)(System::TObject* Sender);

typedef void __fastcall (__closure *TMixerChange)(System::TObject* Sender, NativeInt MixerHandle, int ID);

#pragma pack(push,4)
class PASCALIMPLEMENTATION TMixerControls : public System::TObject
{
	typedef System::TObject inherited;
	
public:
	Winapi::Mmsystem::PMixerControlW operator[](int Index) { return this->Control[Index]; }
	
private:
	void *FHeap;
	Wmutils::TPointerList* FControls;
	
protected:
	Winapi::Mmsystem::PMixerControlW __fastcall GetControl(int Index);
	int __fastcall GetCount(void);
	
public:
	__fastcall TMixerControls(TWMMixer* AMixer, const tagMIXERLINEW &AMixerLine);
	__fastcall virtual ~TMixerControls(void);
	__property Winapi::Mmsystem::PMixerControlW Control[int Index] = {read=GetControl/*, default*/};
	__property int Count = {read=GetCount, nodefault};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TMixerConnection : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	TWMMixer* FMixer;
	tagMIXERLINEW FMixerLine;
	TMixerControls* FControls;
	
public:
	__fastcall TMixerConnection(TWMMixer* AMixer, const tagMIXERLINEW &AMixerLine);
	__fastcall virtual ~TMixerConnection(void);
	__property TMixerControls* Controls = {read=FControls};
	__property tagMIXERLINEW MixerLine = {read=FMixerLine};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TMixerConnections : public System::TObject
{
	typedef System::TObject inherited;
	
public:
	TMixerConnection* operator[](int Index) { return this->Connection[Index]; }
	
private:
	TWMMixer* FMixer;
	Wmutils::TPointerList* FConnections;
	
protected:
	void __fastcall DoFreeItem(void * Value);
	TMixerConnection* __fastcall GetConnection(int Index);
	int __fastcall GetCount(void);
	
public:
	__fastcall TMixerConnections(TWMMixer* AMixer, const tagMIXERLINEW &AMixerLine);
	__fastcall virtual ~TMixerConnections(void);
	__property TMixerConnection* Connection[int Index] = {read=GetConnection/*, default*/};
	__property int Count = {read=GetCount, nodefault};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TMixerDestination : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	TWMMixer* FMixer;
	tagMIXERLINEW FMixerLine;
	TMixerControls* FControls;
	TMixerConnections* FConnections;
	
public:
	__fastcall TMixerDestination(TWMMixer* AMixer, const tagMIXERLINEW &AMixerLine);
	__fastcall virtual ~TMixerDestination(void);
	__property TMixerConnections* Connections = {read=FConnections};
	__property TMixerControls* Controls = {read=FControls};
	__property tagMIXERLINEW MixerLine = {read=FMixerLine};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TMixerDestinations : public System::TObject
{
	typedef System::TObject inherited;
	
public:
	TMixerDestination* operator[](int Index) { return this->Destination[Index]; }
	
private:
	Wmutils::TPointerList* FDestinations;
	
protected:
	TMixerDestination* __fastcall GetDestination(int Index);
	void __fastcall DoFreeItem(void * Value);
	int __fastcall GetCount(void);
	
public:
	__fastcall TMixerDestinations(TWMMixer* AMixer);
	__fastcall virtual ~TMixerDestinations(void);
	__property int Count = {read=GetCount, nodefault};
	__property TMixerDestination* Destination[int Index] = {read=GetDestination/*, default*/};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TWMMixer : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	HWND FWindowHandle;
	HWND FTimerHandle;
	bool FEnabled;
	unsigned FInterval;
	TMixerTimerEvent FOnTimer;
	TMixerDestinations* FDestinations;
	int FMixersCount;
	NativeInt FMixerHandle;
	int FMixerId;
	tagMIXERCAPSW FMixerCaps;
	unsigned FDriverVersion;
	System::UnicodeString FManufacturer;
	System::Word FProductId;
	int FNumberOfLine;
	System::UnicodeString FProductName;
	TMixerChange FOnLineChange;
	TMixerChange FOnControlChange;
	void __fastcall UpdateTimer(void);
	void __fastcall SetEnabled(bool Value);
	void __fastcall SetInterval(unsigned Value);
	void __fastcall SetOnTimer(TMixerTimerEvent Value);
	void __fastcall TimerWndProc(Winapi::Messages::TMessage &Msg);
	
protected:
	void __fastcall SetMixerId(int Value);
	void __fastcall MixerCallBack(Winapi::Messages::TMessage &Msg);
	void __fastcall CloseMixer(void);
	DYNAMIC void __fastcall Timer(void);
	
__published:
	__fastcall virtual TWMMixer(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMMixer(void);
	__property unsigned TimerInterval = {read=FInterval, write=SetInterval, default=25};
	__property TMixerTimerEvent OnTimer = {read=FOnTimer, write=SetOnTimer};
	__property bool Enabled = {read=FEnabled, write=SetEnabled, default=1};
	__property unsigned DriverVersion = {read=FDriverVersion, nodefault};
	__property System::Word ProductId = {read=FProductId, nodefault};
	__property int NumberOfLine = {read=FNumberOfLine, nodefault};
	__property System::UnicodeString Manufacturer = {read=FManufacturer};
	__property System::UnicodeString ProductName = {read=FProductName};
	__property int MixerId = {read=FMixerId, write=SetMixerId, nodefault};
	__property TMixerChange OnLineChange = {read=FOnLineChange, write=FOnLineChange};
	__property TMixerChange OnControlChange = {read=FOnControlChange, write=FOnControlChange};
	
public:
	bool __fastcall GetVolume(int ADestination, int AConnection, int &LeftVol, int &RightVol, int &Mute, bool &Stereo, bool &VolDisabled, bool &MuteDisabled, bool &MuteIsSelect);
	bool __fastcall SetVolume(int ADestination, int AConnection, int LeftVol, int RightVol, int Mute);
	bool __fastcall GetPeak(int ADestination, int AConnection, int &LeftPeak, int &RightPeak);
	bool __fastcall GetMute(int ADestination, int AConnection, bool &Mute);
	bool __fastcall SetMute(int ADestination, int AConnection, bool Mute);
	__property TMixerDestinations* Destinations = {read=FDestinations};
	__property tagMIXERCAPSW MixerCaps = {read=FMixerCaps};
	__property int MixerCount = {read=FMixersCount, nodefault};
	__property NativeInt MixerHandle = {read=FMixerHandle, nodefault};
};


enum DECLSPEC_DENUM TAudioCallbackType : unsigned int { acWindow, acCallback };

typedef bool __fastcall (__closure *TFillBufferEvent)(char * Buffer, int &Size);

#pragma pack(push,4)
class PASCALIMPLEMENTATION TAudioBuffer : public System::TObject
{
	typedef System::TObject inherited;
	
private:
	wavehdr_tag *FWaveHdr;
	int FSize;
	
public:
	__fastcall TAudioBuffer(Winapi::Mmsystem::PWaveHdr AWaveHdr, int ASize);
	__fastcall virtual ~TAudioBuffer(void);
	__property Winapi::Mmsystem::PWaveHdr WaveHdr = {read=FWaveHdr};
	__property int Size = {read=FSize, nodefault};
};

#pragma pack(pop)

typedef System::Generics::Collections::TList__1<TAudioBuffer*>* TAudioBufferQueue;

class PASCALIMPLEMENTATION TCallBackAudioIn : public Vcl::Controls::TWinControl
{
	typedef Vcl::Controls::TWinControl inherited;
	
private:
	TWMAudioIn* FAudioIn;
	MESSAGE void __fastcall MMWimData(Winapi::Messages::TMessage &Msg);
	MESSAGE void __fastcall MMWimOpen(Winapi::Messages::TMessage &Msg);
	MESSAGE void __fastcall MMWimClose(Winapi::Messages::TMessage &Msg);
	
public:
	__fastcall virtual TCallBackAudioIn(System::Classes::TComponent* AOwner);
	__property TWMAudioIn* AudioIn = {read=FAudioIn, write=FAudioIn};
public:
	/* TWinControl.CreateParented */ inline __fastcall TCallBackAudioIn(HWND ParentWindow) : Vcl::Controls::TWinControl(ParentWindow) { }
	/* TWinControl.Destroy */ inline __fastcall virtual ~TCallBackAudioIn(void) { }
	
};


class PASCALIMPLEMENTATION TCallBackAudioOut : public Vcl::Controls::TWinControl
{
	typedef Vcl::Controls::TWinControl inherited;
	
private:
	TWMAudioOut* FAudioOut;
	MESSAGE void __fastcall MMWomDone(Winapi::Messages::TMessage &Msg);
	MESSAGE void __fastcall MMWomOpen(Winapi::Messages::TMessage &Msg);
	MESSAGE void __fastcall MMWomClose(Winapi::Messages::TMessage &Msg);
	
public:
	__fastcall virtual TCallBackAudioOut(System::Classes::TComponent* AOwner);
	__property TWMAudioOut* AudioOut = {read=FAudioOut, write=FAudioOut};
public:
	/* TWinControl.CreateParented */ inline __fastcall TCallBackAudioOut(HWND ParentWindow) : Vcl::Controls::TWinControl(ParentWindow) { }
	/* TWinControl.Destroy */ inline __fastcall virtual ~TCallBackAudioOut(void) { }
	
};


class PASCALIMPLEMENTATION TWMAudioIO : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	bool FActive;
	int FBufferSize;
	int FRequestedBufferSize;
	int FNumBuffers;
	bool FPaused;
	WAVEFORMATEXTENSIBLE FWaveFmtEx;
	System::Classes::TNotifyEvent FOnOpen;
	System::Classes::TNotifyEvent FOnClose;
	unsigned FWaveDevice;
	System::StaticArray<NativeUInt, 4> FHandleWaveHeader;
	System::StaticArray<Winapi::Mmsystem::PWaveHdr, 4> FWaveHdr;
	System::StaticArray<char *, 4> FWaveBuffer;
	System::StaticArray<NativeUInt, 4> FHandleWaveBuffer;
	int FBufferIndex;
	bool FContinueProcessing;
	System::UnicodeString FErrorString;
	int __fastcall GetSamplesPerSec(void);
	int __fastcall GetChannels(void);
	void __fastcall SetActive(bool Value);
	void __fastcall SetNumBuffers(int Value);
	void __fastcall SetBufferSize(int Value);
	void __fastcall SetSamplesPerSec(int Value);
	void __fastcall SetChannels(int Value);
	void __fastcall SetBits(System::Word Value);
	void __fastcall SetCallbackType(TAudioCallbackType Value);
	void __fastcall MakeWaveFmtConsistent(void);
	
protected:
	TAudioCallbackType FCallbackType;
	int FFilledBuffers;
	int FQueuedBuffers;
	int FProcessedBuffers;
	bool __fastcall InitWaveHeaders(void);
	bool __fastcall AllocPCMBuffers(void);
	bool __fastcall FreePCMBuffers(void);
	bool __fastcall AllocWaveHeaders(void);
	void __fastcall FreeWaveHeaders(void);
	virtual bool __fastcall Setup(void);
	virtual bool __fastcall StartIt(void);
	virtual bool __fastcall QueueBuffer(Winapi::Mmsystem::PWaveHdr AWaveHdr, int ASize);
	virtual void __fastcall CloseWaveDevice(void);
	
public:
	__fastcall virtual TWMAudioIO(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMAudioIO(void);
	virtual bool __fastcall Start(void);
	virtual bool __fastcall StopAtOnce(void);
	virtual bool __fastcall StopGracefully(void);
	__property WAVEFORMATEXTENSIBLE WaveFmtEx = {read=FWaveFmtEx};
	__property System::Word ValidBitsPerSample = {read=FWaveFmtEx.Samples.wValidBitsPerSample, nodefault};
	__property System::UnicodeString ErrorString = {read=FErrorString};
	
__published:
	__property bool Active = {read=FActive, write=SetActive, nodefault};
	__property int BufferSize = {read=FBufferSize, write=SetBufferSize, default=8192};
	__property int NumBuffers = {read=FNumBuffers, write=SetNumBuffers, default=4};
	__property int SamplesPerSec = {read=GetSamplesPerSec, write=SetSamplesPerSec, default=22055};
	__property int Channels = {read=GetChannels, write=SetChannels, default=2};
	__property System::Word BitsPerSample = {read=FWaveFmtEx.Format.wBitsPerSample, write=SetBits, default=16};
	__property unsigned WaveDevice = {read=FWaveDevice, write=FWaveDevice, default=-1};
	__property TAudioCallbackType CallbackType = {read=FCallbackType, write=SetCallbackType, default=0};
	__property System::Classes::TNotifyEvent OnStart = {read=FOnOpen, write=FOnOpen};
	__property System::Classes::TNotifyEvent OnStop = {read=FOnClose, write=FOnClose};
};


class PASCALIMPLEMENTATION TWMAudioInThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMAudioIn* FAudioIn;
	System::Syncobjs::TCriticalSection* FAudioBufferLock;
	System::Generics::Collections::TList__1<TAudioBuffer*>* FAudioBufferQueue;
	void __fastcall DoProcess(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall virtual TWMAudioInThread(TWMAudioIn* AAudioIn);
	__fastcall virtual ~TWMAudioInThread(void);
	void __fastcall Add(Winapi::Mmsystem::PWaveHdr AWaveHdr);
	void __fastcall Clear(void);
};


class PASCALIMPLEMENTATION TWMAudioIn : public TWMAudioIO
{
	typedef TWMAudioIO inherited;
	
private:
	NativeInt FWaveHandle;
	TCallBackAudioIn* FCallBackAudioIn;
	TWMAudioInThread* FBufferThread;
	TFillBufferEvent FOnBufferFilled;
	bool __fastcall ProcessBuffer(Winapi::Mmsystem::PWaveHdr AWaveHdr, int ASize);
	
protected:
	virtual bool __fastcall Setup(void);
	virtual bool __fastcall StartIt(void);
	virtual bool __fastcall QueueBuffer(Winapi::Mmsystem::PWaveHdr AWaveHdr, int ASize);
	virtual void __fastcall CloseWaveDevice(void);
	
public:
	__fastcall virtual TWMAudioIn(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMAudioIn(void);
	virtual bool __fastcall StopAtOnce(void);
	double __fastcall ElapsedTime(void);
	
__published:
	__property TWMAudioInThread* BufferThread = {read=FBufferThread};
	__property TFillBufferEvent OnBufferFilled = {read=FOnBufferFilled, write=FOnBufferFilled};
};


class PASCALIMPLEMENTATION TWMAudioOutThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMAudioOut* FAudioOut;
	System::Syncobjs::TCriticalSection* FAudioBufferLock;
	System::Generics::Collections::TList__1<TAudioBuffer*>* FAudioBufferQueue;
	void __fastcall DoProcess(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall virtual TWMAudioOutThread(TWMAudioOut* AAudioOut);
	__fastcall virtual ~TWMAudioOutThread(void);
	void __fastcall Add(Winapi::Mmsystem::PWaveHdr AWaveHdr);
	void __fastcall Clear(void);
};


class PASCALIMPLEMENTATION TWMAudioOut : public TWMAudioIO
{
	typedef TWMAudioIO inherited;
	
private:
	NativeInt FWaveHandle;
	bool FPaused;
	TCallBackAudioOut* FCallBackAudioOut;
	TWMAudioOutThread* FBufferThread;
	TFillBufferEvent FOnFillBuffer;
	virtual bool __fastcall ReadBuffer(Winapi::Mmsystem::PWaveHdr AWaveHdr, int ASize);
	void __fastcall SetPaused(bool Value);
	HIDESBASE virtual void __fastcall CloseWaveDevice(void);
	
protected:
	virtual bool __fastcall Setup(void);
	virtual bool __fastcall StartIt(void);
	virtual bool __fastcall QueueBuffer(Winapi::Mmsystem::PWaveHdr AWaveHdr, int ASize);
	
public:
	__fastcall virtual TWMAudioOut(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMAudioOut(void);
	virtual bool __fastcall StopAtOnce(void);
	double __fastcall ElapsedTime(void);
	
__published:
	__property TWMAudioOutThread* BufferThread = {read=FBufferThread};
	__property bool Paused = {read=FPaused, write=SetPaused, default=0};
	__property TFillBufferEvent OnFillBuffer = {read=FOnFillBuffer, write=FOnFillBuffer};
};


enum DECLSPEC_DENUM TVUMeterStyle : unsigned int { vusVertical, vusHorizontal };

enum DECLSPEC_DENUM TVUMeterDirection : unsigned int { vudRightDown, vudLeftUp };

class PASCALIMPLEMENTATION TWMVUMeter : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	Vcl::Controls::TBevelCut FBevelStyle;
	System::Byte FBevelWidth;
	int FGreens;
	int FYellows;
	int FReds;
	int FOvers;
	int FGreensMax;
	int FYellowMax;
	int FRedMax;
	int FOverMax;
	int FMaxPosition;
	System::StaticArray<System::StaticArray<System::Uitypes::TColor, 2>, 4> FColor;
	bool FShowJustOne;
	bool FSepEqual;
	bool FSepMode;
	int FSepWidth;
	System::Uitypes::TColor FSepColor;
	TVUMeterStyle FStyle;
	TVUMeterDirection FDirection;
	int FPosition;
	bool FMaxDelayDisplay;
	System::Word FMaxDelayInterval;
	int FMaxDelayPosition;
	int FMaxDelayPreTick;
	int FMaxDelaySumTick;
	bool FMaxDelayPaintOn;
	Vcl::Graphics::TBitmap* FBmp;
	System::Variant FLevels;
	int FCurrent;
	float FValue;
	int __fastcall GetMaxPosition(void);
	void __fastcall SetBevelStyle(Vcl::Controls::TBevelCut Value);
	HIDESBASE void __fastcall SetBevelWidth(System::Byte Value);
	void __fastcall SetGreenColor(System::Uitypes::TColor Value);
	void __fastcall SetGreenMax(int Value);
	void __fastcall SetGreens(int Value);
	void __fastcall SetGreenBack(System::Uitypes::TColor Value);
	void __fastcall SetYellowColor(System::Uitypes::TColor Value);
	void __fastcall SetYellowMax(int Value);
	void __fastcall SetYellows(int Value);
	void __fastcall SetYellowBack(System::Uitypes::TColor Value);
	void __fastcall SetRedColor(System::Uitypes::TColor Value);
	void __fastcall SetRedMax(int Value);
	void __fastcall SetReds(int Value);
	void __fastcall SetRedBack(System::Uitypes::TColor Value);
	void __fastcall SetOverColor(System::Uitypes::TColor Value);
	void __fastcall SetOverMax(int Value);
	void __fastcall SetOvers(int Value);
	void __fastcall SetOverBack(System::Uitypes::TColor Value);
	void __fastcall SetShowJustOne(bool Value);
	void __fastcall SetSepEqual(bool Value);
	void __fastcall SetSepMode(bool Value);
	void __fastcall SetSepWidth(int Value);
	void __fastcall SetSepColor(System::Uitypes::TColor Value);
	void __fastcall SetStyle(TVUMeterStyle Value);
	void __fastcall SetDirection(TVUMeterDirection Value);
	void __fastcall SetPosition(int Value);
	void __fastcall SetMaxDelayDisplay(bool Value);
	void __fastcall SetMaxDelayInterval(System::Word Value);
	void __fastcall SetLevels(void);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall Paint(void);
	int __fastcall KompX(int X);
	int __fastcall KompY(int Y);
	int __fastcall GetLPos(int Value);
	int __fastcall GetMaxLPos(int Value);
	
public:
	__fastcall virtual TWMVUMeter(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMVUMeter(void);
	void __fastcall SetValue(float Value, bool MaxToo = false);
	__property float Value = {read=FValue};
	__property int MaxPosition = {read=GetMaxPosition, nodefault};
	__property int MaxDelayPosition = {read=FMaxDelayPosition, nodefault};
	
__published:
	__property Anchors = {default=3};
	__property DragCursor = {default=-12};
	__property DragMode = {default=0};
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDrag;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property Visible = {default=1};
	__property Vcl::Controls::TBevelCut BevelStyle = {read=FBevelStyle, write=SetBevelStyle, nodefault};
	__property System::Byte BevelWidth = {read=FBevelWidth, write=SetBevelWidth, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor GreenColor = {read=FColor[1][1], write=SetGreenColor, nodefault};
	__property int Greens = {read=FGreens, write=SetGreens, nodefault};
	__property int GreenMax = {read=FGreensMax, write=SetGreenMax, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor GreenBack = {read=FColor[1][0], write=SetGreenBack, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor YellowColor = {read=FColor[2][1], write=SetYellowColor, nodefault};
	__property int Yellows = {read=FYellows, write=SetYellows, nodefault};
	__property int YellowMax = {read=FYellowMax, write=SetYellowMax, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor YellowBack = {read=FColor[2][0], write=SetYellowBack, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor RedColor = {read=FColor[3][1], write=SetRedColor, nodefault};
	__property int Reds = {read=FReds, write=SetReds, nodefault};
	__property int RedMax = {read=FRedMax, write=SetRedMax, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor RedBack = {read=FColor[3][0], write=SetRedBack, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor OverColor = {read=FColor[4][1], write=SetOverColor, nodefault};
	__property int Overs = {read=FOvers, write=SetOvers, nodefault};
	__property int OverMax = {read=FOverMax, write=SetOverMax, nodefault};
	// [SKIPPED] __property System::Uitypes::TColor OverBack = {read=FColor[4][0], write=SetOverBack, nodefault};
	__property bool ShowJustOne = {read=FShowJustOne, write=SetShowJustOne, nodefault};
	__property bool SepEqual = {read=FSepEqual, write=SetSepEqual, nodefault};
	__property bool SepMode = {read=FSepMode, write=SetSepMode, nodefault};
	__property int SepWidth = {read=FSepWidth, write=SetSepWidth, nodefault};
	__property System::Uitypes::TColor SepColor = {read=FSepColor, write=SetSepColor, nodefault};
	__property TVUMeterStyle Style = {read=FStyle, write=SetStyle, nodefault};
	__property TVUMeterDirection Direction = {read=FDirection, write=SetDirection, nodefault};
	__property int Position = {read=FPosition, write=SetPosition, nodefault};
	__property bool MaxDelayDisplay = {read=FMaxDelayDisplay, write=SetMaxDelayDisplay, nodefault};
	__property System::Word MaxDelayInterval = {read=FMaxDelayInterval, write=SetMaxDelayInterval, nodefault};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMVUMeter(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMImageButtonActionLink : public Vcl::Controls::TControlActionLink
{
	typedef Vcl::Controls::TControlActionLink inherited;
	
protected:
	TWMImageButton* FClient;
	virtual void __fastcall AssignClient(System::TObject* AClient);
	virtual bool __fastcall IsCaptionLinked(void);
	virtual bool __fastcall IsCheckedLinked(void);
	virtual bool __fastcall IsGroupIndexLinked(void);
	virtual void __fastcall SetCaption(const System::UnicodeString Value);
	virtual void __fastcall SetGroupIndex(int Value);
	virtual void __fastcall SetChecked(bool Value);
	
public:
	__fastcall virtual TWMImageButtonActionLink(System::TObject* AClient);
public:
	/* TBasicActionLink.Destroy */ inline __fastcall virtual ~TWMImageButtonActionLink(void) { }
	
};


class PASCALIMPLEMENTATION TWMImageButton : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	Vcl::Graphics::TPicture* FPicture;
	Vcl::Graphics::TPicture* FEnableBitmap;
	Vcl::Graphics::TPicture* FDisableBitmap;
	Vcl::Graphics::TPicture* FDownBitmap;
	Vcl::Graphics::TPicture* FOverBitmap;
	System::Uitypes::TColor FEnableTextColor;
	System::Uitypes::TColor FDisableTextColor;
	System::Uitypes::TColor FDownTextColor;
	System::Uitypes::TColor FOverTextColor;
	bool FStretch;
	bool FCenter;
	bool FTransparent;
	bool FProportional;
	bool FDrawing;
	bool FAllowAllUp;
	bool FDown;
	int FGroupIndex;
	bool FPushed;
	bool FOvered;
	bool FMouseInControl;
	bool FDragging;
	bool FShowCaption;
	void *FWndProcInstance;
	int FDefProc;
	Vcl::Forms::TCustomForm* FParentForm;
	bool FActive;
	bool FCancel;
	bool FDefault;
	System::Uitypes::TModalResult FModalResult;
	System::Uitypes::TColor FFocusedRectColor;
	bool FFocusedRectVisible;
	bool FClicksDisabled;
	bool FClicked;
	bool FClickAllowed;
	void __fastcall PictureChanged(System::TObject* Sender);
	void __fastcall EnableBitmapChanged(System::TObject* Sender);
	void __fastcall DownBitmapChanged(System::TObject* Sender);
	void __fastcall OverBitmapChanged(System::TObject* Sender);
	void __fastcall DisableBitmapChanged(System::TObject* Sender);
	void __fastcall UpdateExclusive(void);
	void __fastcall SetCenter(bool Value);
	void __fastcall SetPicture(Vcl::Graphics::TPicture* Value);
	void __fastcall SetEnableBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetDisableBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetOverBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetDownBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetEnableTextColor(System::Uitypes::TColor Value);
	void __fastcall SetDisableTextColor(System::Uitypes::TColor Value);
	void __fastcall SetOverTextColor(System::Uitypes::TColor Value);
	void __fastcall SetDownTextColor(System::Uitypes::TColor Value);
	void __fastcall SetStretch(bool Value);
	void __fastcall SetTransparent(bool Value);
	void __fastcall SetProportional(bool Value);
	void __fastcall SetAllowAllUp(bool Value);
	void __fastcall SetDown(bool Value);
	void __fastcall SetPushed(bool Value);
	void __fastcall SetOvered(bool Value);
	void __fastcall SetGroupIndex(int Value);
	void __fastcall SetShowCaption(bool Value);
	void __fastcall SetFocusedRectColor(System::Uitypes::TColor Value);
	void __fastcall SetFocusedRectVisible(bool Value);
	void __fastcall SetDefault(bool Value);
	void __fastcall ParentFormWndProc(Winapi::Messages::TMessage &Message);
	void __fastcall UpdateTracking(void);
	HIDESBASE MESSAGE void __fastcall WMLButtonDblClk(Winapi::Messages::TWMMouse &Message);
	HIDESBASE MESSAGE void __fastcall CMMouseEnter(Winapi::Messages::TMessage &Msg);
	HIDESBASE MESSAGE void __fastcall CMMouseLeave(Winapi::Messages::TMessage &Msg);
	MESSAGE void __fastcall CMButtonPressed(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMDialogKey(Winapi::Messages::TWMKey &Message);
	HIDESBASE MESSAGE void __fastcall CMDialogChar(Winapi::Messages::TWMKey &Message);
	HIDESBASE MESSAGE void __fastcall CMFocusChanged(Vcl::Controls::TCMFocusChanged &Message);
	HIDESBASE MESSAGE void __fastcall CMEnabledChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMTextChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMFontChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMExit(Winapi::Messages::TWMNoParams &Message);
	
protected:
	virtual void __fastcall Loaded(void);
	virtual bool __fastcall CanAutoSize(int &NewWidth, int &NewHeight);
	System::Types::TRect __fastcall DestRect(void);
	bool __fastcall DoPaletteChange(void);
	DYNAMIC HPALETTE __fastcall GetPalette(void);
	virtual void __fastcall Paint(void);
	DYNAMIC void __fastcall ActionChange(System::TObject* Sender, bool CheckDefaults);
	DYNAMIC Vcl::Controls::TControlActionLinkClass __fastcall GetActionLinkClass(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall SetAutoSize(bool Value);
	virtual void __fastcall WndProc(Winapi::Messages::TMessage &Message);
	__property bool ClicksDisabled = {read=FClicksDisabled, write=FClicksDisabled, nodefault};
	
public:
	__fastcall virtual TWMImageButton(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMImageButton(void);
	virtual void __fastcall CreateWnd(void);
	DYNAMIC void __fastcall Click(void);
	__property Canvas;
	__property bool Overed = {read=FOvered, write=SetOvered, nodefault};
	__property bool Pushed = {read=FPushed, write=SetPushed, nodefault};
	
__published:
	__property Vcl::Graphics::TPicture* Picture = {read=FPicture, write=SetPicture};
	__property Action;
	__property Align = {default=0};
	__property Anchors = {default=3};
	__property AutoSize = {default=0};
	__property bool Center = {read=FCenter, write=SetCenter, default=0};
	__property DragCursor = {default=-12};
	__property DragMode = {default=0};
	__property Enabled = {default=1};
	__property ParentShowHint = {default=1};
	__property Vcl::Graphics::TPicture* EnableBitmap = {read=FEnableBitmap, write=SetEnableBitmap};
	__property Vcl::Graphics::TPicture* DisableBitmap = {read=FDisableBitmap, write=SetDisableBitmap};
	__property Vcl::Graphics::TPicture* DownBitmap = {read=FDownBitmap, write=SetDownBitmap};
	__property Vcl::Graphics::TPicture* OverBitmap = {read=FOverBitmap, write=SetOverBitmap};
	__property System::Uitypes::TColor EnableTextColor = {read=FEnableTextColor, write=SetEnableTextColor, nodefault};
	__property System::Uitypes::TColor DisableTextColor = {read=FDisableTextColor, write=SetDisableTextColor, nodefault};
	__property System::Uitypes::TColor DownTextColor = {read=FDownTextColor, write=SetDownTextColor, nodefault};
	__property System::Uitypes::TColor OverTextColor = {read=FOverTextColor, write=SetOverTextColor, nodefault};
	__property PopupMenu;
	__property bool Proportional = {read=FProportional, write=SetProportional, default=0};
	__property ShowHint;
	__property bool Stretch = {read=FStretch, write=SetStretch, default=0};
	__property bool Transparent = {read=FTransparent, write=SetTransparent, default=0};
	__property int GroupIndex = {read=FGroupIndex, write=SetGroupIndex, default=0};
	__property bool AllowAllUp = {read=FAllowAllUp, write=SetAllowAllUp, default=0};
	__property bool Down = {read=FDown, write=SetDown, default=0};
	__property ParentFont = {default=1};
	__property Font;
	__property Caption = {default=0};
	__property bool ShowCaption = {read=FShowCaption, write=SetShowCaption, default=0};
	__property System::Uitypes::TColor FocusedRectColor = {read=FFocusedRectColor, write=SetFocusedRectColor, nodefault};
	__property bool FocusedVisible = {read=FFocusedRectVisible, write=SetFocusedRectVisible, nodefault};
	__property bool Cancel = {read=FCancel, write=FCancel, default=0};
	__property bool Default = {read=FDefault, write=SetDefault, default=0};
	__property System::Uitypes::TModalResult ModalResult = {read=FModalResult, write=FModalResult, default=0};
	__property TabOrder = {default=-1};
	__property TabStop = {default=0};
	__property Visible = {default=1};
	__property OnClick;
	__property OnDblClick;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDrag;
	__property OnStartDrag;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMImageButton(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMImageSpeedButtonActionLink : public Vcl::Controls::TControlActionLink
{
	typedef Vcl::Controls::TControlActionLink inherited;
	
protected:
	TWMImageSpeedButton* FClient;
	virtual void __fastcall AssignClient(System::TObject* AClient);
	virtual bool __fastcall IsCaptionLinked(void);
	virtual bool __fastcall IsCheckedLinked(void);
	virtual bool __fastcall IsGroupIndexLinked(void);
	virtual void __fastcall SetCaption(const System::UnicodeString Value);
	virtual void __fastcall SetGroupIndex(int Value);
	virtual void __fastcall SetChecked(bool Value);
	
public:
	__fastcall virtual TWMImageSpeedButtonActionLink(System::TObject* AClient);
public:
	/* TBasicActionLink.Destroy */ inline __fastcall virtual ~TWMImageSpeedButtonActionLink(void) { }
	
};


class PASCALIMPLEMENTATION TWMImageSpeedButton : public Vcl::Controls::TGraphicControl
{
	typedef Vcl::Controls::TGraphicControl inherited;
	
private:
	Vcl::Graphics::TPicture* FPicture;
	Vcl::Graphics::TPicture* FEnableBitmap;
	Vcl::Graphics::TPicture* FDisableBitmap;
	Vcl::Graphics::TPicture* FDownBitmap;
	Vcl::Graphics::TPicture* FOverBitmap;
	System::Uitypes::TColor FEnableTextColor;
	System::Uitypes::TColor FDisableTextColor;
	System::Uitypes::TColor FDownTextColor;
	System::Uitypes::TColor FOverTextColor;
	bool FStretch;
	bool FCenter;
	bool FTransparent;
	bool FProportional;
	bool FDrawing;
	bool FAllowAllUp;
	bool FDown;
	int FGroupIndex;
	bool FPushed;
	bool FOvered;
	bool FMouseInControl;
	bool FDragging;
	bool FShowCaption;
	bool FClicked;
	Vcl::Graphics::TCanvas* __fastcall GetCanvas(void);
	void __fastcall PictureChanged(System::TObject* Sender);
	void __fastcall EnableBitmapChanged(System::TObject* Sender);
	void __fastcall DownBitmapChanged(System::TObject* Sender);
	void __fastcall OverBitmapChanged(System::TObject* Sender);
	void __fastcall DisableBitmapChanged(System::TObject* Sender);
	void __fastcall SetEnableTextColor(System::Uitypes::TColor Value);
	void __fastcall SetDisableTextColor(System::Uitypes::TColor Value);
	void __fastcall SetOverTextColor(System::Uitypes::TColor Value);
	void __fastcall SetDownTextColor(System::Uitypes::TColor Value);
	void __fastcall UpdateExclusive(void);
	void __fastcall SetCenter(bool Value);
	void __fastcall SetPicture(Vcl::Graphics::TPicture* Value);
	void __fastcall SetEnableBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetDisableBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetOverBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetDownBitmap(Vcl::Graphics::TPicture* Value);
	void __fastcall SetStretch(bool Value);
	void __fastcall SetTransparent(bool Value);
	void __fastcall SetProportional(bool Value);
	void __fastcall SetAllowAllUp(bool Value);
	void __fastcall SetDown(bool Value);
	void __fastcall SetPushed(bool Value);
	void __fastcall SetOvered(bool Value);
	void __fastcall SetGroupIndex(int Value);
	void __fastcall SetShowCaption(bool Value);
	void __fastcall UpdateTracking(void);
	HIDESBASE MESSAGE void __fastcall WMLButtonDblClk(Winapi::Messages::TWMMouse &Message);
	HIDESBASE MESSAGE void __fastcall CMMouseEnter(Winapi::Messages::TMessage &Msg);
	HIDESBASE MESSAGE void __fastcall CMMouseLeave(Winapi::Messages::TMessage &Msg);
	MESSAGE void __fastcall CMButtonPressed(Winapi::Messages::TMessage &Message);
	MESSAGE void __fastcall CMDialogChar(Winapi::Messages::TWMKey &Message);
	HIDESBASE MESSAGE void __fastcall CMEnabledChanged(Winapi::Messages::TMessage &Message);
	MESSAGE void __fastcall CMTextChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMFontChanged(Winapi::Messages::TMessage &Message);
	
protected:
	virtual void __fastcall Loaded(void);
	virtual bool __fastcall CanAutoSize(int &NewWidth, int &NewHeight);
	System::Types::TRect __fastcall DestRect(void);
	bool __fastcall DoPaletteChange(void);
	DYNAMIC HPALETTE __fastcall GetPalette(void);
	virtual void __fastcall Paint(void);
	DYNAMIC void __fastcall ActionChange(System::TObject* Sender, bool CheckDefaults);
	DYNAMIC Vcl::Controls::TControlActionLinkClass __fastcall GetActionLinkClass(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall SetAutoSize(bool Value);
	
public:
	__fastcall virtual TWMImageSpeedButton(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMImageSpeedButton(void);
	DYNAMIC void __fastcall Click(void);
	__property Vcl::Graphics::TCanvas* Canvas = {read=GetCanvas};
	__property bool Overed = {read=FOvered, write=SetOvered, nodefault};
	__property bool Pushed = {read=FPushed, write=SetPushed, nodefault};
	
__published:
	__property Action;
	__property Align = {default=0};
	__property Anchors = {default=3};
	__property AutoSize = {default=0};
	__property bool Center = {read=FCenter, write=SetCenter, default=0};
	__property DragCursor = {default=-12};
	__property DragMode = {default=0};
	__property Enabled = {default=1};
	__property ParentShowHint = {default=1};
	__property Vcl::Graphics::TPicture* EnableBitmap = {read=FEnableBitmap, write=SetEnableBitmap};
	__property Vcl::Graphics::TPicture* DisableBitmap = {read=FDisableBitmap, write=SetDisableBitmap};
	__property Vcl::Graphics::TPicture* DownBitmap = {read=FDownBitmap, write=SetDownBitmap};
	__property Vcl::Graphics::TPicture* OverBitmap = {read=FOverBitmap, write=SetOverBitmap};
	__property System::Uitypes::TColor EnableTextColor = {read=FEnableTextColor, write=SetEnableTextColor, nodefault};
	__property System::Uitypes::TColor DisableTextColor = {read=FDisableTextColor, write=SetDisableTextColor, nodefault};
	__property System::Uitypes::TColor DownTextColor = {read=FDownTextColor, write=SetDownTextColor, nodefault};
	__property System::Uitypes::TColor OverTextColor = {read=FOverTextColor, write=SetOverTextColor, nodefault};
	__property Vcl::Graphics::TPicture* Picture = {read=FPicture, write=SetPicture};
	__property PopupMenu;
	__property bool Proportional = {read=FProportional, write=SetProportional, default=0};
	__property ShowHint;
	__property bool Stretch = {read=FStretch, write=SetStretch, default=0};
	__property bool Transparent = {read=FTransparent, write=SetTransparent, default=0};
	__property int GroupIndex = {read=FGroupIndex, write=SetGroupIndex, default=0};
	__property bool AllowAllUp = {read=FAllowAllUp, write=SetAllowAllUp, default=0};
	__property bool Down = {read=FDown, write=SetDown, default=0};
	__property ParentFont = {default=1};
	__property Font;
	__property Caption = {default=0};
	__property bool ShowCaption = {read=FShowCaption, write=SetShowCaption, default=0};
	__property Visible = {default=1};
	__property OnClick;
	__property OnDblClick;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDrag;
	__property OnStartDrag;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
};


enum DECLSPEC_DENUM TColorScheme : unsigned int { csCustom, csDesert, csGrass, csSilver, csSky, csRose, csSun };

enum DECLSPEC_DENUM TVolumeProgressBarOrientation : unsigned int { vpbHrizontal, vpbVertical };

typedef void __fastcall (__closure *TVolumeProgressBarTimerEvent)(System::TObject* Sender, unsigned Volume);

class PASCALIMPLEMENTATION TWMVolumeProgressBar : public Vcl::Controls::TGraphicControl
{
	typedef Vcl::Controls::TGraphicControl inherited;
	
private:
	System::Uitypes::TColor FColorBorder;
	System::Uitypes::TColor FBackColorFace;
	System::Uitypes::TColor FBackColorGrad;
	System::Uitypes::TColor FForeColorFace;
	System::Uitypes::TColor FForeColorGrad;
	TColorScheme FColorcheme;
	int FPosition;
	int FMin;
	int FMax;
	int FStep;
	TVolumeProgressBarOrientation FOrientation;
	TWMFilterGraph* FFilterGraph;
	_di_IBasicAudio FBasicAudio;
	HWND FWindowHandle;
	HWND FHandle;
	unsigned FInterval;
	TVolumeProgressBarTimerEvent FOnTimer;
	bool FTimerEnabled;
	void __fastcall SeTColors(int Index, System::Uitypes::TColor Value);
	void __fastcall SetPosition(int Value);
	void __fastcall SetMin(int Value);
	void __fastcall SetMax(int Value);
	void __fastcall SetStep(int Value);
	void __fastcall SeTColorScheme(TColorScheme Value);
	void __fastcall SetOrientation(TVolumeProgressBarOrientation Value);
	void __fastcall GradientFillRect(Vcl::Graphics::TCanvas* Canvas, const System::Types::TRect &Rect, System::Uitypes::TColor StarTColor, System::Uitypes::TColor EndColor);
	void __fastcall UpdateTimer(void);
	void __fastcall SetTimerEnabled(bool Value);
	void __fastcall SetInterval(unsigned Value);
	void __fastcall SetOnTimer(TVolumeProgressBarTimerEvent Value);
	void __fastcall SetFilterGraph(TWMFilterGraph* AFilterGraph);
	void __fastcall GraphControlEvent(int Event, NativeInt Param1, NativeInt Param2);
	void __fastcall MediaControlEvent(TMediaControlEvent Event, int Param = 0x0);
	void __fastcall TimerWndProc(Winapi::Messages::TMessage &Message);
	void __fastcall AudioCallBack(Winapi::Messages::TMessage &Message);
	
protected:
	virtual void __fastcall Paint(void);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	DYNAMIC void __fastcall Timer(void);
	
public:
	__fastcall virtual TWMVolumeProgressBar(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMVolumeProgressBar(void);
	void __fastcall StepIt(void);
	__property bool TimerEnabled = {read=FTimerEnabled, write=SetTimerEnabled, nodefault};
	
__published:
	__property System::Uitypes::TColor ColorBorder = {read=FColorBorder, write=SeTColors, index=0, nodefault};
	__property System::Uitypes::TColor BackColorFace = {read=FBackColorFace, write=SeTColors, index=10, nodefault};
	__property System::Uitypes::TColor BackColorGrad = {read=FBackColorGrad, write=SeTColors, index=11, nodefault};
	__property System::Uitypes::TColor ForeColorFace = {read=FForeColorFace, write=SeTColors, index=20, nodefault};
	__property System::Uitypes::TColor ForeColorGrad = {read=FForeColorGrad, write=SeTColors, index=21, nodefault};
	__property TColorScheme ColorScheme = {read=FColorcheme, write=SeTColorScheme, nodefault};
	__property int Max = {read=FMax, write=SetMax, nodefault};
	__property int Min = {read=FMin, write=SetMin, nodefault};
	__property int Position = {read=FPosition, write=SetPosition, nodefault};
	__property int Step = {read=FStep, write=SetStep, nodefault};
	__property TVolumeProgressBarOrientation Orientation = {read=FOrientation, write=SetOrientation, nodefault};
	__property TWMFilterGraph* FilterGraph = {read=FFilterGraph, write=SetFilterGraph};
	__property unsigned TimerInterval = {read=FInterval, write=SetInterval, default=1000};
	__property TVolumeProgressBarTimerEvent OnTimer = {read=FOnTimer, write=SetOnTimer};
	__property Align = {default=0};
	__property Anchors = {default=3};
	__property Constraints;
	__property Cursor = {default=0};
	__property DragCursor = {default=-12};
	__property DragKind = {default=0};
	__property DragMode = {default=0};
	__property Enabled = {default=1};
	__property HelpContext = {default=0};
	__property HelpKeyword = {default=0};
	__property Hint = {default=0};
	__property ShowHint;
	__property OnContextPopup;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDock;
	__property OnEndDrag;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnStartDock;
	__property OnStartDrag;
	__property PopupMenu;
	__property OnClick;
private:
	void *__IWMEvent;	// IWMEvent 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {6C0DCD7B-1A98-44EF-A6D5-E23CBC24E620}
	operator _di_IWMEvent()
	{
		_di_IWMEvent intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IWMEvent*(void) { return (IWMEvent*)&__IWMEvent; }
	#endif
	
};


//-- var, const, procedure ---------------------------------------------------
static const System::Word WM_FILTERGRAPHNOTIFY = System::Word(0x83e9);
static const System::Word WM_FILTERGRAPHINSTANCE = System::Word(0x7ea);
static const System::Int8 MEDIASTATE_NONE = System::Int8(0x0);
static const System::Int8 MEDIASTATE_INIT = System::Int8(0x1);
static const System::Int8 MEDIASTATE_RUN = System::Int8(0x2);
static const System::Int8 MEDIASTATE_STOP = System::Int8(0x3);
static const System::Int8 MEDIASTATE_PAUSE = System::Int8(0x4);
static const System::Int8 AUDIO_IO_MAXBUFFERS = System::Int8(0x4);
//static const System::Int8 MIXER_LONG_NAME_CHARS = System::Int8(0x40);
static const System::Int8 rdOverlay = System::Int8(0x1);
static const System::Int8 rdVidMem = System::Int8(0x2);
static const System::Int8 rdSysMem = System::Int8(0x4);
static const System::Word CM_IMAGEBUTTONPRESSED = System::Word(0xb7d1);
static const System::Word CM_IMAGESPEEDBUTTONPRESSED = System::Word(0xb7d2);
}	/* namespace Wmtools */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMTOOLS)
using namespace Wmtools;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmtoolsHPP
