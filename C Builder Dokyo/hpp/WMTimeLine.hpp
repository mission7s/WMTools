// CodeGear C++Builder
// Copyright (c) 1995, 2017 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMTimeLine.pas' rev: 32.00 (Windows)

#ifndef WmtimelineHPP
#define WmtimelineHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <Vcl.Controls.hpp>
#include <System.Math.hpp>
#include <System.Classes.hpp>
#include <Winapi.Windows.hpp>
#include <Winapi.Messages.hpp>
#include <System.SysUtils.hpp>
#include <Vcl.Dialogs.hpp>
#include <Vcl.Graphics.hpp>
#include <Vcl.Forms.hpp>
#include <Vcl.ExtCtrls.hpp>
#include <Vcl.Mask.hpp>
#include <Winapi.MMSystem.hpp>
#include <Winapi.ActiveX.hpp>
#include <System.SyncObjs.hpp>
#include <Vcl.Themes.hpp>
#include <Winapi.DirectShow9.hpp>
#include <Winapi.WMF9.hpp>
#include <Vcl.Imaging.jpeg.hpp>
#include <Vcl.Imaging.GIFImg.hpp>
#include <Winapi.CommCtrl.hpp>
#include <System.Generics.Collections.hpp>
#include <WMUtils.hpp>
#include <WMTools.hpp>
#include <WMControls.hpp>
#include <LAVFilterCLSID.hpp>
#include <Vcl.StdCtrls.hpp>
#include <System.Generics.Defaults.hpp>
#include <System.Types.hpp>
#include <System.UITypes.hpp>
#include <Vcl.Menus.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmtimeline
{
//-- forward type declarations -----------------------------------------------
struct TCompositionInfo;
struct TThumbnailDrawInfo;
class DELPHICLASS TWMTimeLine;
class DELPHICLASS TTimeZoneProperty;
class DELPHICLASS TCompositionBarProperty;
class DELPHICLASS TZoomBarProperty;
class DELPHICLASS TGroupProperty;
class DELPHICLASS TVideoGroupProperty;
class DELPHICLASS TAudioGroupProperty;
class DELPHICLASS TDataGroupProperty;
class DELPHICLASS TTrackProperty;
class DELPHICLASS TVideoTrackProperty;
class DELPHICLASS TAudioTrackProperty;
class DELPHICLASS TDataTrackProperty;
class DELPHICLASS TTimeZone;
class DELPHICLASS TRailControl;
class DELPHICLASS TDragControl;
class DELPHICLASS TBottomLineControl;
class DELPHICLASS TGroup;
class DELPHICLASS TVideoGroup;
class DELPHICLASS TAudioGroup;
class DELPHICLASS TDataGroup;
class DELPHICLASS TThumbnail;
class DELPHICLASS TThumbnails;
struct TRiffChunk;
struct TFmtSubChunk;
struct TDataSubChunk;
class DELPHICLASS TMediaProperty;
class DELPHICLASS TThumbnailThread;
class DELPHICLASS TWaveCreateThread;
class DELPHICLASS TTransition;
class DELPHICLASS TTrackShadowedCollection;
class DELPHICLASS TTrack;
class DELPHICLASS TTracks;
class DELPHICLASS TComposition;
class DELPHICLASS TSubHintWindow;
class DELPHICLASS TVideoComposition;
class DELPHICLASS TAudioComposition;
class DELPHICLASS TDataComposition;
class DELPHICLASS TTimecodeBar;
class DELPHICLASS TGroupBar;
class DELPHICLASS TVideoGroupBar;
class DELPHICLASS TAudioGroupBar;
class DELPHICLASS TDataGroupBar;
class DELPHICLASS TCompositionBar;
class DELPHICLASS TVideoCompositionBar;
class DELPHICLASS TAudioCompositionBar;
class DELPHICLASS TDataCompositionBar;
class DELPHICLASS TControlBar;
class DELPHICLASS TScrollProperty;
class DELPHICLASS TScrollControl;
class DELPHICLASS TVertScrollControl;
class DELPHICLASS THorzScrollControl;
class DELPHICLASS THorzScrollBar;
class DELPHICLASS THorzScrollThread;
class DELPHICLASS TVideoVertScrollThread;
class DELPHICLASS TAudioVertScrollThread;
class DELPHICLASS TDataVertScrollThread;
class DELPHICLASS TTimeLineHint;
class DELPHICLASS TTrackHintThread;
class DELPHICLASS TInplaceEdit;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TGradientOrientation : unsigned char { grHorizontal, grVertical };

enum DECLSPEC_DENUM TTrimTrackType : unsigned char { ttHead, ttTail };

typedef void __fastcall (__closure *TTrackCustomDrawEvent)(System::TObject* Sender, TTrack* ATrack, Vcl::Graphics::TCanvas* ACanvas, const System::Types::TRect &ARect, bool &ACustomDraw);

typedef void __fastcall (__closure *TTrackHintEvent)(System::TObject* Sender, TTrack* Track, System::UnicodeString &HintStr);

typedef void __fastcall (__closure *TTrackDragOverEvent)(System::TObject* Sender, System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);

typedef void __fastcall (__closure *TTrackDragDropEvent)(System::TObject* Sender, System::TObject* Source, int X, int Y);

typedef void __fastcall (__closure *TTrackDragCancelEvent)(System::TObject* Sender, System::TObject* Source, int X, int Y);

typedef void __fastcall (__closure *TTrackTrimOverEvent)(System::TObject* Sender, int X, int Y);

typedef void __fastcall (__closure *TTrackTrimDropEvent)(System::TObject* Sender, int X, int Y);

typedef void __fastcall (__closure *TTrackTrimCancelEvent)(System::TObject* Sender, int X, int Y);

typedef void __fastcall (__closure *TTransitionTrimOverEvent)(System::TObject* Sender, int X, int Y);

typedef void __fastcall (__closure *TTransitionTrimDropEvent)(System::TObject* Sender, int X, int Y);

typedef void __fastcall (__closure *TTransitionTrimCancelEvent)(System::TObject* Sender, int X, int Y);

typedef void __fastcall (__closure *TTLFrameNumberNotifyEvent)(System::TObject* Sender, int FrameNumber);

typedef void __fastcall (__closure *TVideoGroupDrawEvent)(System::TObject* Sender, TVideoComposition* Panel, int Index);

typedef void __fastcall (__closure *TAudioGroupDrawEvent)(System::TObject* Sender, TAudioComposition* Panel, int Index);

typedef void __fastcall (__closure *TAudioTrackOutputEvent)(System::TObject* Sender, int Index, bool Output);

typedef void __fastcall (__closure *TDataGroupDrawEvent)(System::TObject* Sender, TDataComposition* Panel, int Index);

typedef void __fastcall (__closure *TTLHorzScrollEvent)(System::TObject* Sender, int ScrollPos);

typedef void __fastcall (__closure *TTLVertScrollEvent)(System::TObject* Sender, int ScrollPos);

typedef void __fastcall (__closure *TTLZoomChangeEvent)(System::TObject* Sender, int Position);

enum DECLSPEC_DENUM THitTest : unsigned char { htVideoBlank, htAudioBlank, htDataBlank, htVideoComp, htAudioComp, htDataComp, htVideoScroll, htAudioScroll, htDataScroll, htVideoBarBlank, htAudioBarBlank, htDataBarBlank, htVideoCompBar, htAudioCompBar, htDataCompBar, htAudioGroupBarVertSplit, htAudioGroupVertSplit, htDataGroupBarVertSplit, htDataGroupVertSplit, htVideoCompSplit, htAudioCompSplit, htDataCompSplit, htCompHorzSplit, htTrackHeadSizing, htTrackTailSizing, htTransitionHead, htTransitionHeadSizing, htTransitionTail, htTransitionTailSizing, htHorzScroll, htTimecodeBar, htTimeZone, htControlBar, htRail, htRailLine, htToLeft, htToRight, htToTop, htToBottom, htNowhere };

typedef System::Set<THitTest, THitTest::htVideoBlank, THitTest::htNowhere> THitTests;

enum DECLSPEC_DENUM TCompositionStyle : unsigned char { csExpand, csCollapse };

enum DECLSPEC_DENUM TVideoDisplayStyle : unsigned char { vsHeadOnly, vsHeadTail, vsFrames, vsNameOnly };

enum DECLSPEC_DENUM TAudioDisplayStyle : unsigned char { asWaveForm, asNameOnly };

enum DECLSPEC_DENUM TDataDisplayStyle : unsigned char { dsHeadOnly, dsHeadTail, dsFrames, dsNameOnly };

struct DECLSPEC_DRECORD TCompositionInfo
{
public:
	TCompositionBar* CompositionBar;
	TComposition* Composition;
};


typedef TCompositionInfo *PCompositionInfo;

struct DECLSPEC_DRECORD TThumbnailDrawInfo
{
public:
	int X;
	int Y;
	int W;
	int H;
	Vcl::Graphics::TBitmap* Bitmap;
};


typedef TThumbnailDrawInfo *PThumbnailDrawInfo;

enum DECLSPEC_DENUM TScrollType : unsigned char { ssNormal, ssMetro };

class PASCALIMPLEMENTATION TWMTimeLine : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
public:
	TVideoComposition* operator[](int Index) { return this->VideoCompositions[Index]; }
	
private:
	TCompositionBarProperty* FCompositionBarProperty;
	TZoomBarProperty* FZoomBarProperty;
	TVideoGroupProperty* FVideoGroupProperty;
	TAudioGroupProperty* FAudioGroupProperty;
	TDataGroupProperty* FDataGroupProperty;
	TVideoTrackProperty* FVideoTrackProperty;
	TAudioTrackProperty* FAudioTrackProperty;
	TDataTrackProperty* FDataTrackProperty;
	TTimeZone* FTimeZone;
	TTimeZoneProperty* FTimeZoneProperty;
	THorzScrollThread* FHorzScrollThread;
	TVideoVertScrollThread* FVideoVertScrollThread;
	TAudioVertScrollThread* FAudioVertScrollThread;
	TDataVertScrollThread* FDataVertScrollThread;
	TTrackHintThread* FTrackHintThread;
	System::Word FAspectRatioX;
	System::Word FAspectRatioY;
	System::Word FResolutionX;
	System::Word FResolutionY;
	System::Word FChannels;
	unsigned FSamplesPerSec;
	System::Word FBitsPerSample;
	bool FWorkAreaVisible;
	int FSaveHeight;
	int FHorzScrollWidth;
	int FHorzScrollHeight;
	int FVertScrollWidth;
	int FVertScrollHeight;
	HDC FLineDC;
	Vcl::Graphics::TBrush* FLineBrush;
	HBRUSH FLinePrevBrush;
	Vcl::Graphics::TBitmap* FLineBitmap;
	bool FLineDrawed;
	int FLineXPos;
	HDC FRailDC;
	Vcl::Graphics::TBrush* FRailBrush;
	HBRUSH FRailPrevBrush;
	Vcl::Graphics::TBitmap* FRailBitmap;
	Vcl::Graphics::TBitmap* FRailLineBitmap;
	bool FRailDrawed;
	bool FRailDrawPossible;
	System::Types::TRect FRailRect;
	System::Types::TRect FRailLineRect;
	int FRailXPos;
	bool FRailInnered;
	bool FRailPainted;
	bool FHorzScrolling;
	Vcl::Graphics::TBitmap* FDragSelectBitmap;
	System::Types::TRect FDragSelectRect;
	HDC FDragSelectDC;
	Vcl::Graphics::TBrush* FDragSelectBrush;
	HBRUSH FDragSelectPrevBrush;
	bool FDragSelectPossible;
	bool FDragSelectMode;
	bool FDragSelecting;
	HDC FDragDC;
	Vcl::Graphics::TBrush* FDragBrush;
	HBRUSH FDragPrevBrush;
	Vcl::Graphics::TBitmap* FDragBitmap;
	bool FDragDrawed;
	Vcl::Controls::TDragObject* FDragObject;
	HDC FVideoTrimDC;
	Vcl::Graphics::TBrush* FVideoTrimBrush;
	HBRUSH FVideoTrimPrevBrush;
	HDC FAudioTrimDC;
	Vcl::Graphics::TBrush* FAudioTrimBrush;
	HBRUSH FAudioTrimPrevBrush;
	HDC FDataTrimDC;
	Vcl::Graphics::TBrush* FDataTrimBrush;
	HBRUSH FDataTrimPrevBrush;
	HDC FSplitDC;
	Vcl::Graphics::TBrush* FSplitBrush;
	HBRUSH FSplitPrevBrush;
	int FSplitYPos;
	int FSplitXPos;
	System::Types::TRect FAudioGroupBarVertSplitRect;
	bool FAudioGroupBarVertSplitInnered;
	bool FAudioGroupBarVertSplitEnabled;
	System::Types::TRect FDataGroupBarVertSplitRect;
	bool FDataGroupBarVertSplitInnered;
	bool FDataGroupBarVertSplitEnabled;
	System::Types::TRect FAudioGroupVertSplitRect;
	bool FAudioGroupVertSplitInnered;
	bool FAudioGroupVertSplitEnabled;
	System::Types::TRect FDataGroupVertSplitRect;
	bool FDataGroupVertSplitInnered;
	bool FDataGroupVertSplitEnabled;
	TCompositionBar* FCompVertSplitBar;
	bool FCompVertSplitInnered;
	bool FVideoCompVertSplitEnabled;
	bool FAudioCompVertSplitEnabled;
	bool FDataCompVertSplitEnabled;
	int FNewCompHeight;
	System::Types::TRect FCompHorzSplitRect;
	bool FCompHorzSplitInnered;
	bool FCompHorzSplitEnabled;
	int FNewCompWidth;
	System::Types::TRect FNowhereTopRect;
	System::Types::TRect FNowhereBottomRect;
	int FFrameNumber;
	int FMarkIn;
	int FMarkOut;
	bool FFrameSelectEnabled;
	System::Classes::TList* FVideoCompositionList;
	System::Classes::TList* FAudioCompositionList;
	System::Classes::TList* FDataCompositionList;
	TRailControl* FRailControl;
	TDragControl* FDragControl;
	TVideoGroup* FVideoGroup;
	TAudioGroup* FAudioGroup;
	TDataGroup* FDataGroup;
	TTimecodeBar* FTimecodeBar;
	TVideoGroupBar* FVideoGroupBar;
	TAudioGroupBar* FAudioGroupBar;
	TDataGroupBar* FDataGroupBar;
	TControlBar* FControlBar;
	TVertScrollControl* FVideoVertScroll;
	TVertScrollControl* FAudioVertScroll;
	TVertScrollControl* FDataVertScroll;
	THorzScrollBar* FHorzScrollBar;
	THorzScrollControl* FHorzScrollControl;
	bool FTrackSelectEnabled;
	bool FDragTrackPossible;
	System::Types::TRect FDragOrgRect;
	TGroup* FDragSourceGroup;
	TComposition* FDragSourceComp;
	TComposition* FDragTargetComp;
	System::Types::TPoint FDragSourcePoint;
	System::Types::TPoint FDragTargetPoint;
	int FDragHotSpotX;
	int FDragSaveHotSpotX;
	int FDragFrames;
	int FDragXPos;
	int FDragSplitXPos;
	Vcl::Controls::TDragImageList* FDragImage;
	int FDragLeftOffet;
	int FDragRightOffset;
	bool FDragScrolled;
	bool FDragTracking;
	bool FDragAccept;
	bool FDragReCreateImage;
	bool FDragStart;
	bool FTrackTrimEnabled;
	TTrack* FTrimTrack;
	bool FTrimTrackPossible;
	TTrimTrackType FTrimTrackType;
	bool FTrimTracking;
	bool FTrimScrolled;
	bool FTrimTransitionPossible;
	bool FTrimTransitioning;
	TTransition* FTrimTransition;
	System::Classes::TList* FSelectedTrackList;
	System::Classes::TList* FSelectedTransitionList;
	System::Classes::TList* FDragTrackList;
	bool FLeftClicked;
	bool FClickMoved;
	void *FNewAppProc;
	void *FOldAppProc;
	System::Types::TPoint FLeftClickPoint;
	bool FViewSplitter;
	TTimeLineHint* FTimeLineHint;
	TScrollType FScrollType;
	TScrollProperty* FScrollProperty;
	double FHorzScrollRate;
	double FVideoVertScrollRate;
	double FAudioVertScrollRate;
	double FDataVertScrollRate;
	TTrackCustomDrawEvent FOnTrackCustomDrawEvent;
	TTrackHintEvent FOnTrackHintEvent;
	TTrackDragOverEvent FOnTrackDragOverEvent;
	TTrackDragDropEvent FOnTrackDragDropEvent;
	TTrackDragCancelEvent FOnTrackDragCancelEvent;
	TTrackTrimOverEvent FOnTrackTrimOverEvent;
	TTrackTrimDropEvent FOnTrackTrimDropEvent;
	TTrackTrimCancelEvent FOnTrackTrimCancelEvent;
	TTransitionTrimOverEvent FOnTransitionTrimOverEvent;
	TTransitionTrimDropEvent FOnTransitionTrimDropEvent;
	TTransitionTrimCancelEvent FOnTransitionTrimCancelEvent;
	TTLFrameNumberNotifyEvent FOnFrameNumberChangedEvent;
	TTLFrameNumberNotifyEvent FOnMarkInSelectedEvent;
	TTLFrameNumberNotifyEvent FOnMarkOutSelectedEvent;
	TTLFrameNumberNotifyEvent FOnFrameNumberSelectedEvent;
	TVideoGroupDrawEvent FOnVideoGroupDrawEvent;
	TAudioGroupDrawEvent FOnAudioGroupDrawEvent;
	TAudioTrackOutputEvent FOnAudioTrackOutputEvent;
	TDataGroupDrawEvent FOnDataGroupDrawEvent;
	TTLHorzScrollEvent FOnHorzScrollEvent;
	TTLVertScrollEvent FOnVideoGroupVertScrollEvent;
	TTLVertScrollEvent FOnAudioGroupVertScrollEvent;
	TTLVertScrollEvent FOnDataGroupVertScrollEvent;
	System::Classes::TNotifyEvent FOnSizeChangedEvent;
	TTLZoomChangeEvent FOnZoomChangeEvent;
	System::Classes::TNotifyEvent FOnZoomPrevClickEvent;
	System::Classes::TNotifyEvent FOnZoomNextClickEvent;
	
private:
	// __classmethod void __fastcall Create@();
	// __classmethod void __fastcall Destroy@();
	
private:
	TTimeZoneProperty* __fastcall GetTimeZoneProperty(void);
	TCompositionBarProperty* __fastcall GetCompositionBarProperty(void);
	TZoomBarProperty* __fastcall GetZoomBarProperty(void);
	TVideoGroupProperty* __fastcall GetVideoGroupProperty(void);
	TAudioGroupProperty* __fastcall GetAudioGroupProperty(void);
	TDataGroupProperty* __fastcall GetDataGroupProperty(void);
	TVideoTrackProperty* __fastcall GetVideoTrackProperty(void);
	TAudioTrackProperty* __fastcall GetAudioTrackProperty(void);
	TDataTrackProperty* __fastcall GetDataTrackProperty(void);
	TVideoComposition* __fastcall GetVideoComposition(int Index);
	TAudioComposition* __fastcall GetAudioComposition(int Index);
	TDataComposition* __fastcall GetDataComposition(int Index);
	TVideoCompositionBar* __fastcall GetVideoCompositionBar(int Index);
	TAudioCompositionBar* __fastcall GetAudioCompositionBar(int Index);
	TDataCompositionBar* __fastcall GetDataCompositionBar(int Index);
	int __fastcall GetHorzScrollPosition(void);
	int __fastcall GetHorzScrollRange(void);
	int __fastcall GetVideoVertScrollPosition(void);
	int __fastcall GetVideoVertScrollRange(void);
	int __fastcall GetAudioVertScrollPosition(void);
	int __fastcall GetAudioVertScrollRange(void);
	int __fastcall GetDataVertScrollPosition(void);
	int __fastcall GetDataVertScrollRange(void);
	int __fastcall GetViewMinFrameNumber(void);
	int __fastcall GetViewMaxFrameNumber(void);
	int __fastcall GetMaxFrameNumber(void);
	int __fastcall GetMinInPoint(void);
	int __fastcall GetMaxOutPoint(void);
	TScrollProperty* __fastcall GetScrollProperty(void);
	void __fastcall SetAspectRatioX(System::Word Value);
	void __fastcall SetAspectRatioY(System::Word Value);
	void __fastcall SetTimeZoneProperty(TTimeZoneProperty* const Value);
	void __fastcall SetCompositionBarProperty(TCompositionBarProperty* const Value);
	void __fastcall SetZoomBarProperty(TZoomBarProperty* const Value);
	void __fastcall SetVideoGroupProperty(TVideoGroupProperty* const Value);
	void __fastcall SetAudioGroupProperty(TAudioGroupProperty* const Value);
	void __fastcall SetDataGroupProperty(TDataGroupProperty* const Value);
	void __fastcall SetVideoTrackProperty(TVideoTrackProperty* const Value);
	void __fastcall SetAudioTrackProperty(TAudioTrackProperty* const Value);
	void __fastcall SetDataTrackProperty(TDataTrackProperty* const Value);
	void __fastcall SetFrameNumber(const int Value);
	void __fastcall SetMarkIn(int Value);
	void __fastcall SetMarkOut(int Value);
	void __fastcall SetVideoComposition(int Index, TVideoComposition* Value);
	void __fastcall SetAudioComposition(int Index, TAudioComposition* Value);
	void __fastcall SetDataComposition(int Index, TDataComposition* Value);
	void __fastcall SetVideoCompositionBar(int Index, TVideoCompositionBar* Value);
	void __fastcall SetAudioCompositionBar(int Index, TAudioCompositionBar* Value);
	void __fastcall SetDataCompositionBar(int Index, TDataCompositionBar* Value);
	void __fastcall SetWorkAreaVisible(bool Value);
	void __fastcall SetDragSelectRect(const System::Types::TRect &Value);
	void __fastcall SetScrollType(const TScrollType Value);
	void __fastcall SetScrollProperty(TScrollProperty* const AValue);
	void __fastcall IndexingVideoComposition(void);
	void __fastcall IndexingAudioComposition(void);
	void __fastcall IndexingDataComposition(void);
	void __fastcall CreateVideoComposition(int ACount);
	void __fastcall CreateAudioComposition(int ACount);
	void __fastcall CreateDataComposition(int ACount);
	void __fastcall UpdateScrollControl(void);
	void __fastcall UpdateScrollRange(void);
	void __fastcall UpdateHorzScrollPosition(int ADeltaPosition);
	void __fastcall AllocateLineDC(void);
	void __fastcall ReleaseLineDC(void);
	MESSAGE void __fastcall WMCreate(Winapi::Messages::TWMCreate &Message);
	HIDESBASE MESSAGE void __fastcall WMDestroy(Winapi::Messages::TWMNoParams &Message);
	HIDESBASE MESSAGE void __fastcall WMHScroll(Winapi::Messages::TWMScroll &Message);
	HIDESBASE MESSAGE void __fastcall WMSize(Winapi::Messages::TWMSize &Msg);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	HIDESBASE MESSAGE void __fastcall CMExit(Winapi::Messages::TWMNoParams &Message);
	HIDESBASE MESSAGE void __fastcall WMPaint(Winapi::Messages::TWMPaint &Message);
	
protected:
	virtual void __fastcall Paint(void);
	virtual void __fastcall AdjustClientRect(System::Types::TRect &Rect);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall CreateWnd(void);
	virtual void __fastcall DestroyWindowHandle(void);
	void __fastcall NewAppWndProc(Winapi::Messages::TMessage &Message);
	void __fastcall ClearTrackGap(void);
	void __fastcall CheckingTrackGap(int X, int Y);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall CMEnabledChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMMouseEnter(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMMouseLeave(Winapi::Messages::TMessage &Message);
	void __fastcall DragSelectePossibleAll(bool Value);
	void __fastcall DragTrackSelect(bool ANewSelect);
	void __fastcall DrawLinePrev(void);
	void __fastcall DrawLineNext(void);
	void __fastcall DrawRailPrev(void);
	void __fastcall DrawRailNext(void);
	void __fastcall DrawRail(void);
	void __fastcall DrawDragSelectRect(int ADrawXPos = 0xffffffff);
	void __fastcall DrawDragLinePrev(void);
	void __fastcall DrawDragLineNext(bool APrevSave = true);
	void __fastcall DrawTrackTrimRect(int ADrawXPos = 0xffffffff);
	void __fastcall DrawTransitionTrimRect(int ADrawXPos = 0xffffffff);
	void __fastcall DrawVertSplit(int ADrawXPos = 0xffffffff);
	void __fastcall CalcAudioGroupHightRate(int Y);
	void __fastcall CalcDataGroupHightRate(int Y);
	void __fastcall CalcGroupVertSplitSize(int Y);
	void __fastcall CalcCompVertSplitSize(int Y);
	void __fastcall DrawHorzSplit(int ADrawXPos = 0xffffffff);
	void __fastcall CalcCompHorzSplitSize(int X);
	System::Types::TRect __fastcall GetDragRect(void);
	void __fastcall CreateDragImage(const System::Types::TRect &ARect);
	DYNAMIC void __fastcall DoStartDrag(Vcl::Controls::TDragObject* &DragObject);
	void __fastcall DoDragEnter(System::TObject* Source, int X, int Y);
	void __fastcall DoDragOver(Vcl::Controls::TDragObject* Source, int X, int Y, bool CanDrop);
	void __fastcall DoDragDrop(System::TObject* Source, int X, int Y);
	void __fastcall DoDragCancel(System::TObject* Source, int X, int Y);
	void __fastcall DoDragLeave(System::TObject* Source, int X, int Y);
	DYNAMIC void __fastcall DoEndDrag(System::TObject* Target, int X, int Y);
	DYNAMIC void __fastcall DragOver(System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);
	TTrack* __fastcall FindTrackByGUID(const GUID &ATrackGUID);
	void __fastcall DoStartTrimTrack(int X, int Y);
	void __fastcall DoTrimTrackOver(int X, int Y);
	void __fastcall DoTrimTrackDrop(int X, int Y);
	void __fastcall DoTrimTrackCancel(int X, int Y);
	void __fastcall DoEndTrimTrack(int X, int Y);
	void __fastcall DoStartTrimTransition(int X, int Y);
	void __fastcall DoTrimTransitionOver(int X, int Y);
	void __fastcall DoTrimTransitionDrop(int X, int Y);
	void __fastcall DoTrimTransitionCancel(int X, int Y);
	void __fastcall DoEndTrimTransition(int X, int Y);
	DYNAMIC void __fastcall KeyDown(System::Word &Key, System::Classes::TShiftState Shift);
	void __fastcall CreateMetroScrollers(void);
	void __fastcall DestroyMetroScrollers(void);
	__property System::Classes::TList* VideoCompositionList = {read=FVideoCompositionList};
	__property System::Classes::TList* AudioCompositionList = {read=FAudioCompositionList};
	__property System::Classes::TList* DataCompositionList = {read=FDataCompositionList};
	
public:
	int FCnt;
	__fastcall virtual TWMTimeLine(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMTimeLine(void);
	virtual void __fastcall Invalidate(void);
	void __fastcall BeginUpdateCompositions(void);
	void __fastcall EndUpdateCompositions(void);
	TComposition* __fastcall AddVideoComposition(bool AAdjust = true);
	TComposition* __fastcall AddAudioComposition(bool AAdjust = true);
	TComposition* __fastcall AddDataComposition(bool AAdjust = true);
	TComposition* __fastcall InsertVideoComposition(int AIndex, bool AAdjust = true);
	TComposition* __fastcall InsertAudioComposition(int AIndex, bool AAdjust = true);
	TComposition* __fastcall InsertDataComposition(int AIndex, bool AAdjust = true);
	void __fastcall DeleteVideoComposition(int AIndex, bool AAdjust = true);
	void __fastcall DeleteAudioComposition(int AIndex, bool AAdjust = true);
	void __fastcall DeleteDataComposition(int AIndex, bool AAdjust = true);
	int __fastcall GetFrameNumberFromXPos(int X);
	int __fastcall GetXPosFromFrameNumber(int F);
	THitTests __fastcall GetHitTestInfoAt(int X, int Y);
	TGroup* __fastcall GetGroupAt(int X, int Y);
	TComposition* __fastcall GetCompositionAt(int X, int Y);
	TCompositionBar* __fastcall GetCompositionBarAt(int X, int Y);
	bool __fastcall MoveDragComp(TTrack* ATrack, int ACount);
	int __fastcall GetGapComp(TComposition* ASrcComp, TComposition* ADestComp);
	TComposition* __fastcall GetDragMinVideoComp(void);
	TComposition* __fastcall GetDragMinAudioComp(void);
	TComposition* __fastcall GetDragMinDataComp(void);
	int __fastcall GetDragGapComp(TComposition* ASrcComp, TComposition* ADestComp);
	TComposition* __fastcall GetDragMinComp(TComposition* AComp);
	TComposition* __fastcall GetDragMaxComp(TComposition* AComp);
	TTrack* __fastcall GetTrackAt(int X, int Y);
	bool __fastcall TrackInRect(TTrack* ATrack, const System::Types::TRect &ARect);
	void __fastcall TrackSeletedAll(bool Value);
	TTransition* __fastcall GetTransitionAt(int X, int Y);
	void __fastcall TransitionSeletedAll(bool Value);
	void __fastcall ZoomToFit(void);
	void __fastcall ViewSplitter(void);
	void __fastcall ViewAreaRepaint(void);
	void __fastcall ExternalDragTracksImport(void);
	__property int MarkIn = {read=FMarkIn, write=SetMarkIn, nodefault};
	__property int MarkOut = {read=FMarkOut, write=SetMarkOut, nodefault};
	__property int MinInPoint = {read=GetMinInPoint, nodefault};
	__property int MaxOutPoint = {read=GetMaxOutPoint, nodefault};
	__property bool FrameSelectEnabled = {read=FFrameSelectEnabled, write=FFrameSelectEnabled, nodefault};
	__property System::Word AspectRatioX = {read=FAspectRatioX, write=SetAspectRatioX, nodefault};
	__property System::Word AspectRatioY = {read=FAspectRatioY, write=SetAspectRatioY, nodefault};
	__property System::Word ResolutionX = {read=FResolutionX, write=FResolutionX, nodefault};
	__property System::Word ResolutionY = {read=FResolutionY, write=FResolutionY, nodefault};
	__property System::Word Channels = {read=FChannels, write=FChannels, nodefault};
	__property unsigned SamplesPerSec = {read=FSamplesPerSec, write=FSamplesPerSec, nodefault};
	__property System::Word BitsPerSample = {read=FBitsPerSample, write=FBitsPerSample, nodefault};
	__property TTimeLineHint* TimeLineHint = {read=FTimeLineHint};
	__property TTimeZone* TimeZone = {read=FTimeZone};
	__property TVideoGroup* VideoGroup = {read=FVideoGroup};
	__property TAudioGroup* AudioGroup = {read=FAudioGroup};
	__property TDataGroup* DataGroup = {read=FDataGroup};
	__property TTimecodeBar* TimecodeBar = {read=FTimecodeBar};
	__property TVideoGroupBar* VideoGroupBar = {read=FVideoGroupBar};
	__property TAudioGroupBar* AudioGroupBar = {read=FAudioGroupBar};
	__property TDataGroupBar* DataGroupBar = {read=FDataGroupBar};
	__property TControlBar* ControlBar = {read=FControlBar};
	__property THorzScrollBar* HorzScrollBar = {read=FHorzScrollBar};
	__property THorzScrollControl* HorzScrollControl = {read=FHorzScrollControl};
	__property TVertScrollControl* VideoVertScroll = {read=FVideoVertScroll};
	__property TVertScrollControl* AudioVertScroll = {read=FAudioVertScroll};
	__property TVertScrollControl* DataVertScroll = {read=FDataVertScroll};
	__property TDragControl* DragControl = {read=FDragControl};
	__property TRailControl* RailControl = {read=FRailControl};
	__property bool AudioGroupBarVertSplitEnabled = {read=FAudioGroupBarVertSplitEnabled, write=FAudioGroupBarVertSplitEnabled, nodefault};
	__property bool AudioGroupVertSplitEnabled = {read=FAudioGroupVertSplitEnabled, write=FAudioGroupVertSplitEnabled, nodefault};
	__property bool DataGroupBarVertSplitEnabled = {read=FDataGroupBarVertSplitEnabled, write=FDataGroupBarVertSplitEnabled, nodefault};
	__property bool DataGroupVertSplitEnabled = {read=FDataGroupVertSplitEnabled, write=FDataGroupVertSplitEnabled, nodefault};
	__property bool VideoCompVertSplitEnabled = {read=FVideoCompVertSplitEnabled, write=FVideoCompVertSplitEnabled, nodefault};
	__property bool AudioCompVertSplitEnabled = {read=FAudioCompVertSplitEnabled, write=FAudioCompVertSplitEnabled, nodefault};
	__property bool DataCompVertSplitEnabled = {read=FDataCompVertSplitEnabled, write=FDataCompVertSplitEnabled, nodefault};
	__property bool CompHorzSplitEnabled = {read=FCompHorzSplitEnabled, write=FCompHorzSplitEnabled, nodefault};
	__property TVideoComposition* VideoCompositions[int Index] = {read=GetVideoComposition, write=SetVideoComposition/*, default*/};
	__property TAudioComposition* AudioCompositions[int Index] = {read=GetAudioComposition, write=SetAudioComposition};
	__property TDataComposition* DataCompositions[int Index] = {read=GetDataComposition, write=SetDataComposition};
	__property TVideoCompositionBar* VideoCompositionBars[int Index] = {read=GetVideoCompositionBar, write=SetVideoCompositionBar};
	__property TAudioCompositionBar* AudioCompositionBars[int Index] = {read=GetAudioCompositionBar, write=SetAudioCompositionBar};
	__property TDataCompositionBar* DataCompositionBars[int Index] = {read=GetDataCompositionBar, write=SetDataCompositionBar};
	__property int LineXPos = {read=FLineXPos, write=FLineXPos, nodefault};
	__property int HorzScrollPosition = {read=GetHorzScrollPosition, nodefault};
	__property int HorzScrollRange = {read=GetHorzScrollRange, nodefault};
	__property int VideoVertScrollPosition = {read=GetVideoVertScrollPosition, nodefault};
	__property int VideoVertScrollRange = {read=GetVideoVertScrollRange, nodefault};
	__property int AudioVertScrollPosition = {read=GetAudioVertScrollPosition, nodefault};
	__property int AudioVertScrollRange = {read=GetAudioVertScrollRange, nodefault};
	__property int DataVertScrollPosition = {read=GetDataVertScrollPosition, nodefault};
	__property int DataVertScrollRange = {read=GetDataVertScrollRange, nodefault};
	__property bool TrackSelectEnabled = {read=FTrackSelectEnabled, write=FTrackSelectEnabled, nodefault};
	__property bool DragSelecting = {read=FDragSelecting, nodefault};
	__property System::Types::TRect DragSelectRect = {read=FDragSelectRect, write=SetDragSelectRect};
	__property bool TrackTrimEnabled = {read=FTrackTrimEnabled, write=FTrackTrimEnabled, nodefault};
	__property bool TrimTracking = {read=FTrimTracking, nodefault};
	__property bool TrimTransitioning = {read=FTrimTransitioning, nodefault};
	__property System::Classes::TList* SelectedTrackList = {read=FSelectedTrackList};
	__property System::Classes::TList* DragTrackList = {read=FDragTrackList};
	__property int ViewMinFrameNumber = {read=GetViewMinFrameNumber, nodefault};
	__property int ViewMaxFrameNumber = {read=GetViewMaxFrameNumber, nodefault};
	__property int MaxFrameNumber = {read=GetMaxFrameNumber, nodefault};
	__property bool DragTracking = {read=FDragTracking, nodefault};
	
__published:
	__property Align = {default=0};
	__property Anchors = {default=3};
	__property Color = {default=-16777211};
	__property Font;
	__property ParentFont = {default=1};
	__property ShowHint = {default=0};
	__property TabStop = {default=0};
	__property Visible = {default=1};
	__property OnClick;
	__property OnConstrainedResize;
	__property OnContextPopup;
	__property OnDblClick;
	__property OnDragOver;
	__property OnDragDrop;
	__property OnEndDock;
	__property OnEndDrag;
	__property OnMouseActivate;
	__property OnMouseDown;
	__property OnMouseEnter;
	__property OnMouseLeave;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnMouseWheel;
	__property OnMouseWheelDown;
	__property OnMouseWheelUp;
	__property OnResize;
	__property OnStartDock;
	__property OnStartDrag;
	__property int FrameNumber = {read=FFrameNumber, write=SetFrameNumber, nodefault};
	__property TTimeZoneProperty* TimeZoneProperty = {read=GetTimeZoneProperty, write=SetTimeZoneProperty};
	__property TCompositionBarProperty* CompositionBarProperty = {read=GetCompositionBarProperty, write=SetCompositionBarProperty};
	__property TZoomBarProperty* ZoomBarProperty = {read=GetZoomBarProperty, write=SetZoomBarProperty};
	__property TVideoGroupProperty* VideoGroupProperty = {read=GetVideoGroupProperty, write=SetVideoGroupProperty};
	__property TAudioGroupProperty* AudioGroupProperty = {read=GetAudioGroupProperty, write=SetAudioGroupProperty};
	__property TDataGroupProperty* DataGroupProperty = {read=GetDataGroupProperty, write=SetDataGroupProperty};
	__property TVideoTrackProperty* VideoTrackProperty = {read=GetVideoTrackProperty, write=SetVideoTrackProperty};
	__property TAudioTrackProperty* AudioTrackProperty = {read=GetAudioTrackProperty, write=SetAudioTrackProperty};
	__property TDataTrackProperty* DataTrackProperty = {read=GetDataTrackProperty, write=SetDataTrackProperty};
	__property bool WorkAreaVisible = {read=FWorkAreaVisible, write=SetWorkAreaVisible, nodefault};
	__property TScrollType ScrollType = {read=FScrollType, write=SetScrollType, default=0};
	__property TScrollProperty* ScrollProperty = {read=GetScrollProperty, write=SetScrollProperty};
	__property TTrackCustomDrawEvent OnTrackCustomDrawEvent = {read=FOnTrackCustomDrawEvent, write=FOnTrackCustomDrawEvent};
	__property TTrackHintEvent OnTrackHintEvent = {read=FOnTrackHintEvent, write=FOnTrackHintEvent};
	__property TTrackDragOverEvent OnTrackDragOverEvent = {read=FOnTrackDragOverEvent, write=FOnTrackDragOverEvent};
	__property TTrackDragDropEvent OnTrackDragDropEvent = {read=FOnTrackDragDropEvent, write=FOnTrackDragDropEvent};
	__property TTrackDragCancelEvent OnTrackDragCancelEvent = {read=FOnTrackDragCancelEvent, write=FOnTrackDragCancelEvent};
	__property TTrackTrimOverEvent OnTrackTrimOverEvent = {read=FOnTrackTrimOverEvent, write=FOnTrackTrimOverEvent};
	__property TTrackTrimDropEvent OnTrackTrimDropEvent = {read=FOnTrackTrimDropEvent, write=FOnTrackTrimDropEvent};
	__property TTrackTrimCancelEvent OnTrackTrimCancelEvent = {read=FOnTrackTrimCancelEvent, write=FOnTrackTrimCancelEvent};
	__property TTransitionTrimOverEvent OnTransitionTrimOverEvent = {read=FOnTransitionTrimOverEvent, write=FOnTransitionTrimOverEvent};
	__property TTransitionTrimDropEvent OnTransitionTrimDropEvent = {read=FOnTransitionTrimDropEvent, write=FOnTransitionTrimDropEvent};
	__property TTransitionTrimCancelEvent OnTransitionTrimCancelEvent = {read=FOnTransitionTrimCancelEvent, write=FOnTransitionTrimCancelEvent};
	__property TTLFrameNumberNotifyEvent OnFrameNumberChangedEvent = {read=FOnFrameNumberChangedEvent, write=FOnFrameNumberChangedEvent};
	__property TTLFrameNumberNotifyEvent OnMarkInSelectedEvent = {read=FOnMarkInSelectedEvent, write=FOnMarkInSelectedEvent};
	__property TTLFrameNumberNotifyEvent OnMarkOutSelectedEvent = {read=FOnMarkOutSelectedEvent, write=FOnMarkOutSelectedEvent};
	__property TTLFrameNumberNotifyEvent OnFrameNumberSelectedEvent = {read=FOnFrameNumberSelectedEvent, write=FOnFrameNumberSelectedEvent};
	__property TVideoGroupDrawEvent OnVideoGroupDrawEvent = {read=FOnVideoGroupDrawEvent, write=FOnVideoGroupDrawEvent};
	__property TAudioGroupDrawEvent OnAudioGroupDrawEvent = {read=FOnAudioGroupDrawEvent, write=FOnAudioGroupDrawEvent};
	__property TAudioTrackOutputEvent OnAudioTrackOutputEvent = {read=FOnAudioTrackOutputEvent, write=FOnAudioTrackOutputEvent};
	__property TDataGroupDrawEvent OnDataGroupDrawEvent = {read=FOnDataGroupDrawEvent, write=FOnDataGroupDrawEvent};
	__property TTLHorzScrollEvent OnHorzScrollEvent = {read=FOnHorzScrollEvent, write=FOnHorzScrollEvent};
	__property TTLVertScrollEvent OnVideoGroupVertScrollEvent = {read=FOnVideoGroupVertScrollEvent, write=FOnVideoGroupVertScrollEvent};
	__property TTLVertScrollEvent OnAudioGroupVertScrollEvent = {read=FOnAudioGroupVertScrollEvent, write=FOnAudioGroupVertScrollEvent};
	__property TTLVertScrollEvent OnDataGroupVertScrollEvent = {read=FOnDataGroupVertScrollEvent, write=FOnDataGroupVertScrollEvent};
	__property System::Classes::TNotifyEvent OnSizeChangedEvent = {read=FOnSizeChangedEvent, write=FOnSizeChangedEvent};
	__property TTLZoomChangeEvent OnZoomChangeEvent = {read=FOnZoomChangeEvent, write=FOnZoomChangeEvent};
	__property System::Classes::TNotifyEvent OnZoomPrevClickEvent = {read=FOnZoomPrevClickEvent, write=FOnZoomPrevClickEvent};
	__property System::Classes::TNotifyEvent OnZoomNextClickEvent = {read=FOnZoomNextClickEvent, write=FOnZoomNextClickEvent};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMTimeLine(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TTimeZoneProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FHeight;
	int FSaveHeightWorkArea;
	int FSaveHeightVisible;
	int FFrameStart;
	int FFrameCount;
	double FFrameRate;
	int FFrameStep;
	int FFrameGap;
	int FFrameSkip;
	bool FFrameDayReset;
	int FBarGap;
	int FBarLarge;
	int FBarSmall;
	System::Uitypes::TColor FBarColor;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FColorTo;
	System::Uitypes::TColor FMarkColor;
	System::Uitypes::TColor FMarkLineColor;
	Vcl::Graphics::TFont* FFont;
	Vcl::Graphics::TPicture* FRailImage;
	System::Uitypes::TColor FRailBarColor;
	bool FRailBarVisible;
	bool FSnap;
	bool FVisible;
	bool FUpdating;
	void __fastcall SetHeight(int Value);
	void __fastcall SetFrameStart(int Value);
	void __fastcall SetFrameCount(int Value);
	void __fastcall SetFrameRate(double Value);
	void __fastcall SetFrameStep(int Value);
	void __fastcall SetFrameGap(int Value);
	void __fastcall SetFrameSkip(int Value);
	void __fastcall SetFrameDayReset(bool Value);
	void __fastcall SetBarGap(int Value);
	void __fastcall SetBarLarge(int Value);
	void __fastcall SetBarSmall(int Value);
	void __fastcall SetBarColor(System::Uitypes::TColor Value);
	void __fastcall SetColor(System::Uitypes::TColor Value);
	void __fastcall SetColorTo(System::Uitypes::TColor Value);
	void __fastcall SetMarkColor(System::Uitypes::TColor Value);
	void __fastcall SetMarkLineColor(System::Uitypes::TColor Value);
	void __fastcall SetFont(Vcl::Graphics::TFont* Value);
	void __fastcall SetRailImage(Vcl::Graphics::TPicture* Value);
	void __fastcall SetRailBarColor(System::Uitypes::TColor Value);
	void __fastcall SetRailBarVisible(bool Value);
	void __fastcall SetSnap(bool Value);
	void __fastcall SetVisible(bool Value);
	void __fastcall FontChanged(System::TObject* Sender);
	
public:
	__fastcall TTimeZoneProperty(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TTimeZoneProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	void __fastcall BeginUpdate(void);
	void __fastcall EndUpdate(void);
	void __fastcall Update(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
__published:
	__property int Height = {read=FHeight, write=SetHeight, nodefault};
	__property int FrameStart = {read=FFrameStart, write=SetFrameStart, nodefault};
	__property int FrameCount = {read=FFrameCount, write=SetFrameCount, nodefault};
	__property double FrameRate = {read=FFrameRate, write=SetFrameRate};
	__property int FrameStep = {read=FFrameStep, write=SetFrameStep, nodefault};
	__property int FrameGap = {read=FFrameGap, write=SetFrameGap, nodefault};
	__property int FrameSkip = {read=FFrameSkip, write=SetFrameSkip, nodefault};
	__property bool FrameDayReset = {read=FFrameDayReset, write=SetFrameDayReset, nodefault};
	__property int BarGap = {read=FBarGap, write=SetBarGap, nodefault};
	__property int BarLarge = {read=FBarLarge, write=SetBarLarge, nodefault};
	__property int BarSmall = {read=FBarSmall, write=SetBarSmall, nodefault};
	__property System::Uitypes::TColor BarColor = {read=FBarColor, write=SetBarColor, nodefault};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, nodefault};
	__property System::Uitypes::TColor ColorTo = {read=FColorTo, write=SetColorTo, nodefault};
	__property System::Uitypes::TColor MarkColor = {read=FMarkColor, write=SetMarkColor, nodefault};
	__property System::Uitypes::TColor MarkLineColor = {read=FMarkLineColor, write=SetMarkLineColor, nodefault};
	__property Vcl::Graphics::TFont* Font = {read=FFont, write=SetFont};
	__property Vcl::Graphics::TPicture* RailImage = {read=FRailImage, write=SetRailImage};
	__property System::Uitypes::TColor RailBarColor = {read=FRailBarColor, write=SetRailBarColor, nodefault};
	__property bool RailBarVisible = {read=FRailBarVisible, write=SetRailBarVisible, nodefault};
	__property bool Snap = {read=FSnap, write=SetSnap, default=1};
	__property bool Visible = {read=FVisible, write=SetVisible, nodefault};
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TCompositionBarProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FCaptionHeight;
	int FMinWidth;
	int FMaxWidth;
	int FMinHeight;
	int FMaxHeight;
	int FWidth;
	int FSaveWidth;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FColorSelected;
	bool FVisible;
	Vcl::Graphics::TFont* FFont;
	Vcl::Graphics::TFont* FTimecodeBarFont;
	System::Uitypes::TColor FLineHorzColor;
	System::Uitypes::TColor FLineVertColor;
	void __fastcall SetMinWidth(int Value);
	void __fastcall SetMaxWidth(int Value);
	void __fastcall SetMinHeight(int Value);
	void __fastcall SetMaxHeight(int Value);
	void __fastcall SetWidth(int Value);
	void __fastcall SetCaptionHeight(int Value);
	void __fastcall SetColor(System::Uitypes::TColor Value);
	void __fastcall SetColorSelected(System::Uitypes::TColor Value);
	void __fastcall SetVisible(bool Value);
	void __fastcall SetFont(Vcl::Graphics::TFont* Value);
	void __fastcall SetTimecodeBarFont(Vcl::Graphics::TFont* Value);
	void __fastcall SetLineHorzColor(System::Uitypes::TColor Value);
	void __fastcall SetLineVertColor(System::Uitypes::TColor Value);
	void __fastcall FontChanged(System::TObject* Sender);
	void __fastcall TimecodeBarFontChanged(System::TObject* Sender);
	
public:
	__fastcall TCompositionBarProperty(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TCompositionBarProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
__published:
	__property int CaptionHeight = {read=FCaptionHeight, write=SetCaptionHeight, nodefault};
	__property int MinWidth = {read=FMinWidth, write=SetMinWidth, nodefault};
	__property int MaxWidth = {read=FMaxWidth, write=SetMaxWidth, nodefault};
	__property int MinHeight = {read=FMinHeight, write=SetMinHeight, nodefault};
	__property int MaxHeight = {read=FMaxHeight, write=SetMaxHeight, nodefault};
	__property int Width = {read=FWidth, write=SetWidth, nodefault};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, nodefault};
	__property System::Uitypes::TColor ColorSelected = {read=FColorSelected, write=SetColorSelected, nodefault};
	__property bool Visible = {read=FVisible, write=SetVisible, nodefault};
	__property Vcl::Graphics::TFont* Font = {read=FFont, write=SetFont};
	__property Vcl::Graphics::TFont* TimecodeBarFont = {read=FTimecodeBarFont, write=SetTimecodeBarFont};
	__property System::Uitypes::TColor LineHorzColor = {read=FLineHorzColor, write=SetLineHorzColor, nodefault};
	__property System::Uitypes::TColor LineVertColor = {read=FLineVertColor, write=SetLineVertColor, nodefault};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TZoomBarProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FMin;
	int FMax;
	int FPosition;
	void __fastcall SetMin(int Value);
	void __fastcall SetMax(int Value);
	void __fastcall SetPosition(int Value);
	
public:
	__fastcall TZoomBarProperty(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TZoomBarProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
__published:
	__property int Min = {read=FMin, write=SetMin, nodefault};
	__property int Max = {read=FMax, write=SetMax, nodefault};
	__property int Position = {read=FPosition, write=SetPosition, nodefault};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TGroupProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FCount;
	double FHeightRate;
	bool FVisible;
	
protected:
	virtual void __fastcall SetCount(int Value);
	virtual void __fastcall SetHeightRate(double Value);
	virtual void __fastcall SetVisible(bool Value);
	
public:
	__fastcall virtual TGroupProperty(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TGroupProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
__published:
	__property int Count = {read=FCount, write=SetCount, nodefault};
	__property double HeightRate = {read=FHeightRate, write=SetHeightRate};
	__property bool Visible = {read=FVisible, write=SetVisible, nodefault};
};


class PASCALIMPLEMENTATION TVideoGroupProperty : public TGroupProperty
{
	typedef TGroupProperty inherited;
	
protected:
	virtual void __fastcall SetCount(int Value);
	virtual void __fastcall SetHeightRate(double Value);
	virtual void __fastcall SetVisible(bool Value);
	
public:
	__fastcall virtual TVideoGroupProperty(TWMTimeLine* ATimeLine);
public:
	/* TGroupProperty.Destroy */ inline __fastcall virtual ~TVideoGroupProperty(void) { }
	
};


class PASCALIMPLEMENTATION TAudioGroupProperty : public TGroupProperty
{
	typedef TGroupProperty inherited;
	
private:
	bool FDefaultChannelStereo;
	void __fastcall SetDefaultChannelStereo(bool Value);
	
protected:
	virtual void __fastcall SetCount(int Value);
	virtual void __fastcall SetHeightRate(double Value);
	virtual void __fastcall SetVisible(bool Value);
	
public:
	__fastcall virtual TAudioGroupProperty(TWMTimeLine* ATimeLine);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	
__published:
	__property bool DefaultChannelStereo = {read=FDefaultChannelStereo, write=SetDefaultChannelStereo, nodefault};
public:
	/* TGroupProperty.Destroy */ inline __fastcall virtual ~TAudioGroupProperty(void) { }
	
};


class PASCALIMPLEMENTATION TDataGroupProperty : public TGroupProperty
{
	typedef TGroupProperty inherited;
	
protected:
	virtual void __fastcall SetCount(int Value);
	virtual void __fastcall SetHeightRate(double Value);
	virtual void __fastcall SetVisible(bool Value);
	
public:
	__fastcall virtual TDataGroupProperty(TWMTimeLine* ATimeLine);
public:
	/* TGroupProperty.Destroy */ inline __fastcall virtual ~TDataGroupProperty(void) { }
	
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TTrackProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMTimeLine* FTimeLine;
	Vcl::Graphics::TFont* FFont;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FColorCaption;
	System::Uitypes::TColor FColorFont;
	System::Uitypes::TColor FColorSelected;
	System::Uitypes::TColor FColorSelectedCaption;
	System::Uitypes::TColor FColorSelectedFont;
	void __fastcall SetFont(Vcl::Graphics::TFont* Value);
	
protected:
	virtual void __fastcall FontChanged(System::TObject* Sender);
	virtual void __fastcall SetColors(int Index, System::Uitypes::TColor Value);
	
public:
	__fastcall TTrackProperty(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TTrackProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
__published:
	__property Vcl::Graphics::TFont* Font = {read=FFont, write=SetFont};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColors, index=0, default=9409920};
	__property System::Uitypes::TColor ColorCaption = {read=FColorCaption, write=SetColors, index=1, default=6185293};
	__property System::Uitypes::TColor ColorFont = {read=FColorFont, write=SetColors, index=2, default=0};
	__property System::Uitypes::TColor ColorSelected = {read=FColorSelected, write=SetColors, index=3, default=13883325};
	__property System::Uitypes::TColor ColorSelectedCaption = {read=FColorSelectedCaption, write=SetColors, index=4, default=12304794};
	__property System::Uitypes::TColor ColorSelectedFont = {read=FColorSelectedFont, write=SetColors, index=5, default=0};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TVideoTrackProperty : public TTrackProperty
{
	typedef TTrackProperty inherited;
	
protected:
	virtual void __fastcall FontChanged(System::TObject* Sender);
	virtual void __fastcall SetColors(int Index, System::Uitypes::TColor Value);
public:
	/* TTrackProperty.Create */ inline __fastcall TVideoTrackProperty(TWMTimeLine* ATimeLine) : TTrackProperty(ATimeLine) { }
	/* TTrackProperty.Destroy */ inline __fastcall virtual ~TVideoTrackProperty(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TAudioTrackProperty : public TTrackProperty
{
	typedef TTrackProperty inherited;
	
protected:
	virtual void __fastcall FontChanged(System::TObject* Sender);
	virtual void __fastcall SetColors(int Index, System::Uitypes::TColor Value);
public:
	/* TTrackProperty.Create */ inline __fastcall TAudioTrackProperty(TWMTimeLine* ATimeLine) : TTrackProperty(ATimeLine) { }
	/* TTrackProperty.Destroy */ inline __fastcall virtual ~TAudioTrackProperty(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TDataTrackProperty : public TTrackProperty
{
	typedef TTrackProperty inherited;
	
protected:
	virtual void __fastcall FontChanged(System::TObject* Sender);
	virtual void __fastcall SetColors(int Index, System::Uitypes::TColor Value);
public:
	/* TTrackProperty.Create */ inline __fastcall TDataTrackProperty(TWMTimeLine* ATimeLine) : TTrackProperty(ATimeLine) { }
	/* TTrackProperty.Destroy */ inline __fastcall virtual ~TDataTrackProperty(void) { }
	
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TTimeZone : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	bool FLeftClicked;
	System::Types::TRect __fastcall GetDisplayRect(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMPaint(Winapi::Messages::TWMPaint &Message);
	
protected:
	void __fastcall DrawTime(void);
	void __fastcall DrawVideoTrackOutput(Vcl::Graphics::TCanvas* ACanvas);
	virtual void __fastcall Paint(void);
	
public:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	__fastcall TTimeZone(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TTimeZone(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall TTimeZone(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TRailControl : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FFrameNumber;
	int FSplitSaveFrameNumber;
	System::Types::TRect __fastcall GetDisplayRect(void);
	void __fastcall SetFrameNumber(int Value);
	void __fastcall SetPosition(void);
	void __fastcall ClearTransparentArea(void);
	void __fastcall MakeTransparentArea(int ALeft);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMWindowPosChanged(Winapi::Messages::TWMWindowPosMsg &Message);
	HIDESBASE MESSAGE void __fastcall WMWindowPosChanging(Winapi::Messages::TWMWindowPosMsg &Message);
	HIDESBASE MESSAGE void __fastcall WMMove(Winapi::Messages::TWMMove &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	DYNAMIC void __fastcall DragOver(System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);
	virtual void __fastcall Paint(void);
	virtual void __fastcall CreateWnd(void);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	__fastcall virtual TRailControl(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TRailControl(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
public:
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property int FrameNumber = {read=FFrameNumber, write=SetFrameNumber, nodefault};
public:
	/* TWinControl.CreateParented */ inline __fastcall TRailControl(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TDragControl : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	System::Types::TRect __fastcall GetDisplayRect(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	virtual void __fastcall Paint(void);
	DYNAMIC void __fastcall DragOver(System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);
	__fastcall virtual TDragControl(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TDragControl(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
public:
	virtual void __fastcall CreateWnd(void);
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall TDragControl(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TBottomLineControl : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	
protected:
	virtual void __fastcall Paint(void);
	__fastcall virtual TBottomLineControl(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TBottomLineControl(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
public:
	/* TWinControl.CreateParented */ inline __fastcall TBottomLineControl(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TGroup : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	TGroupBar* FGroupBar;
	int FVertScrollPosition;
	int FVertScrollRange;
	System::Types::TRect __fastcall GetDisplayRect(void);
	virtual int __fastcall GetMinInPoint(void);
	virtual int __fastcall GetMaxOutPoint(void);
	HIDESBASE MESSAGE void __fastcall WMVScroll(Winapi::Messages::TWMScroll &Message);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	TBottomLineControl* FBottomLineControl;
	virtual int __fastcall GetCompositionHeight(void);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	virtual void __fastcall SetBounds(int ALeft, int ATop, int AWidth, int AHeight);
	virtual void __fastcall AdjustComposition(void);
	virtual void __fastcall UpdateVertScrollPosition(int ADeltaPosition);
	DYNAMIC void __fastcall DragOver(System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);
	__fastcall virtual TGroup(TWMTimeLine* ATimeLine, TGroupBar* AGroupBar);
	__fastcall virtual ~TGroup(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	__property int VertScrollPosition = {read=FVertScrollPosition, nodefault};
	__property int VertScrollRange = {read=FVertScrollRange, nodefault};
	__property int MinInPoint = {read=GetMinInPoint, nodefault};
	__property int MaxOutPoint = {read=GetMaxOutPoint, nodefault};
	
public:
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall TGroup(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TVideoGroup : public TGroup
{
	typedef TGroup inherited;
	
private:
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMVScroll(Winapi::Messages::TWMScroll &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	void __fastcall DrawCompBitmap(void);
	virtual void __fastcall Paint(void);
	virtual int __fastcall GetCompositionHeight(void);
	virtual int __fastcall GetMinInPoint(void);
	virtual int __fastcall GetMaxOutPoint(void);
	
public:
	__fastcall virtual TVideoGroup(TWMTimeLine* ATimeLine, TGroupBar* AGroupBar);
	__fastcall virtual ~TVideoGroup(void);
	virtual void __fastcall Invalidate(void);
	virtual void __fastcall Repaint(void);
	virtual void __fastcall AdjustComposition(void);
	__property TimeLine;
	__property MinInPoint;
	__property MaxOutPoint;
	__property DisplayRect;
public:
	/* TWinControl.CreateParented */ inline __fastcall TVideoGroup(HWND ParentWindow) : TGroup(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TAudioGroup : public TGroup
{
	typedef TGroup inherited;
	
private:
	HIDESBASE MESSAGE void __fastcall WMHScroll(Winapi::Messages::TWMScroll &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMVScroll(Winapi::Messages::TWMScroll &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	void __fastcall DrawCompBitmap(void);
	virtual void __fastcall Paint(void);
	virtual int __fastcall GetCompositionHeight(void);
	virtual int __fastcall GetMinInPoint(void);
	virtual int __fastcall GetMaxOutPoint(void);
	
public:
	__fastcall virtual TAudioGroup(TWMTimeLine* ATimeLine, TGroupBar* AGroupBar);
	__fastcall virtual ~TAudioGroup(void);
	virtual void __fastcall Invalidate(void);
	virtual void __fastcall Repaint(void);
	virtual void __fastcall AdjustComposition(void);
	__property TimeLine;
	__property MinInPoint;
	__property MaxOutPoint;
	__property DisplayRect;
public:
	/* TWinControl.CreateParented */ inline __fastcall TAudioGroup(HWND ParentWindow) : TGroup(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TDataGroup : public TGroup
{
	typedef TGroup inherited;
	
private:
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMVScroll(Winapi::Messages::TWMScroll &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	void __fastcall DrawCompBitmap(void);
	virtual void __fastcall Paint(void);
	virtual int __fastcall GetCompositionHeight(void);
	virtual int __fastcall GetMinInPoint(void);
	virtual int __fastcall GetMaxOutPoint(void);
	
public:
	__fastcall virtual TDataGroup(TWMTimeLine* ATimeLine, TGroupBar* AGroupBar);
	__fastcall virtual ~TDataGroup(void);
	virtual void __fastcall Invalidate(void);
	virtual void __fastcall Repaint(void);
	virtual void __fastcall AdjustComposition(void);
	__property TimeLine;
	__property MinInPoint;
	__property MaxOutPoint;
	__property DisplayRect;
public:
	/* TWinControl.CreateParented */ inline __fastcall TDataGroup(HWND ParentWindow) : TGroup(ParentWindow) { }
	
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TThumbnail : public System::Classes::TCollectionItem
{
	typedef System::Classes::TCollectionItem inherited;
	
private:
	int FFrameNumber;
	Vcl::Graphics::TBitmap* FBitmap;
	void __fastcall SetFrameNumber(int Value);
	void __fastcall SetBitmap(Vcl::Graphics::TBitmap* Value);
	
protected:
	virtual void __fastcall SetIndex(int Value);
	
public:
	__fastcall virtual TThumbnail(System::Classes::TCollection* ACollection);
	__fastcall virtual ~TThumbnail(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property int FrameNumber = {read=FFrameNumber, write=SetFrameNumber, nodefault};
	__property Vcl::Graphics::TBitmap* Bitmap = {read=FBitmap, write=SetBitmap};
};

#pragma pack(pop)

typedef System::TMetaClass* TThumbnailClass;

#pragma pack(push,4)
class PASCALIMPLEMENTATION TThumbnails : public System::Classes::TCollection
{
	typedef System::Classes::TCollection inherited;
	
public:
	TThumbnail* operator[](int Index) { return this->Items[Index]; }
	
private:
	TMediaProperty* FMediaProperty;
	int FHeight;
	TThumbnail* __fastcall GetThumbnail(int Index);
	void __fastcall SetHeight(int Value);
	void __fastcall SetThumbnail(int Index, TThumbnail* Value);
	
protected:
	DYNAMIC System::Classes::TPersistent* __fastcall GetOwner(void);
	virtual void __fastcall Update(System::Classes::TCollectionItem* Item);
	
public:
	__fastcall TThumbnails(TMediaProperty* AMediaProperty, int AHeight, TThumbnailClass AThumbnailClass);
	HIDESBASE TThumbnail* __fastcall Add(void);
	HIDESBASE void __fastcall Delete(int Index);
	__property int Height = {read=FHeight, write=SetHeight, nodefault};
	__property TThumbnail* Items[int Index] = {read=GetThumbnail, write=SetThumbnail/*, default*/};
public:
	/* TCollection.Destroy */ inline __fastcall virtual ~TThumbnails(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,1)
struct DECLSPEC_DRECORD TRiffChunk
{
public:
	System::StaticArray<char, 4> Signature;
	unsigned ChunkSize;
	System::StaticArray<char, 4> Format;
};
#pragma pack(pop)


#pragma pack(push,1)
struct DECLSPEC_DRECORD TFmtSubChunk
{
public:
	System::StaticArray<char, 4> ID;
	unsigned Size;
	System::Word AudioFmt;
	System::Word Channels;
	unsigned SampleRate;
	unsigned ByteRate;
	System::Word BlockAlign;
	System::Word BitsperSample;
};
#pragma pack(pop)


#pragma pack(push,1)
struct DECLSPEC_DRECORD TDataSubChunk
{
public:
	System::StaticArray<char, 4> ID;
	unsigned Size;
};
#pragma pack(pop)


typedef System::DynamicArray<double> TDoubleArray;

typedef System::DynamicArray<TDoubleArray> TDoubleChannelArray;

typedef void __fastcall (__closure *TWaveformCreateStartEvent)(System::TObject* Sender);

typedef void __fastcall (__closure *TWaveformCreateProgressEvent)(System::TObject* Sender, System::Word APercent);

typedef void __fastcall (__closure *TWaveformCreateCompletedEvent)(System::TObject* Sender);

enum DECLSPEC_DENUM TMediaPropertyType : unsigned char { mtUnknown, mtSequence, mtVideoAndAudio, mtVideo, mtAudio, mtImage, mtData };

class PASCALIMPLEMENTATION TMediaProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	Wmtools::TWMFilterGraph* FFilterGraph;
	Wmtools::TWMSampleGrabber* FVideoSampleGrabber;
	_di_IMediaSeeking FMediaSeeking;
	_di_IMediaControl FMediaControl;
	_di_IMediaDet FMediaDet;
	TMediaPropertyType FMediaPropertyType;
	System::UnicodeString FFileName;
	System::Classes::TFileStream* FFileStream;
	__int64 FFileSize;
	System::UnicodeString FOrgFileName;
	System::UnicodeString FDisplayName;
	System::UnicodeString FWaveformPath;
	System::UnicodeString FWaveformFileName;
	unsigned FStreamCount;
	double FStreamLength;
	bool FCheckStart;
	__int64 FStartPos;
	int FStartFrame;
	__int64 FMediaDuration;
	double FFrameRate;
	int FFrameCount;
	unsigned FFrameAspectRatioX;
	unsigned FFrameAspectRatioY;
	float FFrameAspectRatio;
	unsigned FDisplayAspectRatioX;
	unsigned FDisplayAspectRatioY;
	float FDisplayAspectRatio;
	float FPixelAspectRatio;
	int FPosterFrame;
	Vcl::Graphics::TBitmap* FPosterImage;
	int FFirstAvailableFrame;
	Vcl::Graphics::TBitmap* FFirstAvailableImage;
	int FLastAvailableFrame;
	Vcl::Graphics::TBitmap* FLastAvailableImage;
	bool FHasVideo;
	bool FHasAudio;
	bool FIsWave;
	_AMMediaType FVideoMediaType;
	_AMMediaType FAudioMediaType;
	tagBITMAPINFOHEADER FBitmapInfoHeader;
	WAVEFORMATEXTENSIBLE FWaveFormatEx;
	double FWaveformFactor;
	bool FWaveformAutoCreate;
	WAVEFORMATEXTENSIBLE FWaveformFormat;
	int FWaveformBitsPerSample;
	int FWaveformValidBitsPerSample;
	System::Classes::TMemoryStream* FWaveformStream;
	__int64 FWaveformUnsignedRange;
	__int64 FWaveformMaxAvailableSignedValue;
	double FWaveformFullScaleDB;
	double FWaveformDuration;
	int FSamplesPerBlock;
	bool FImportWaveCompleted;
	bool FImportWaveFailed;
	TWaveformCreateStartEvent FOnWaveformCreateStartEvent;
	TWaveformCreateProgressEvent FOnWaveformCreateProgressEvent;
	TWaveformCreateCompletedEvent FOnWaveformCreateCompletedEvent;
	Vcl::Graphics::TBitmap* __fastcall GetThumbnails(int AHeight, int AFrameNumber);
	void __fastcall SetFileName(System::UnicodeString Value);
	void __fastcall SetDisplayName(System::UnicodeString Value);
	void __fastcall SetProperties(void);
	void __fastcall SetThumbnails(int AHeight, int AFrameNumber, Vcl::Graphics::TBitmap* Value);
	void __fastcall SetPixelAspectRatio(float Value);
	void __fastcall SetWaveFormatEx(const WAVEFORMATEXTENSIBLE &Value);
	void __fastcall SetWaveformPath(System::UnicodeString Value);
	void __fastcall SetWaveformFileName(System::UnicodeString Value);
	void __fastcall SetWaveformFactor(double Value);
	void __fastcall SetWaveformFormat(const WAVEFORMATEXTENSIBLE &Value);
	
public:
	TDoubleArray FWaveformMaxData;
	System::Classes::TList* FThumbnailList;
	TWaveCreateThread* FWaveCreateThread;
	__fastcall TMediaProperty(void)/* overload */;
	__fastcall TMediaProperty(System::UnicodeString AFileName, bool AWaveformAutoCreate, bool ACheckStart)/* overload */;
	__fastcall TMediaProperty(bool AWaveformAutoCreate)/* overload */;
	__fastcall virtual ~TMediaProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	void __fastcall ClearThumbnailList(void);
	void __fastcall GetBitmap(Vcl::Graphics::TBitmap* ABitmap, int AFrameNumber, int AWidth, int AHeight);
	void __fastcall WriteBitmap(System::UnicodeString AFileName, int AFrameNumber, int AWidth, int AHeight);
	void __fastcall SetPosterImage(int APosterFrame, int AWidth, int AHeight);
	void __fastcall ImportWaveformData(void);
	double __fastcall ReadWaveformStream(int AChannel, int ABlock);
	int __fastcall WriteWaveformStream(void * ADataBuf, int ADataSize);
	void __fastcall SetWaveformMaxData(void);
	void __fastcall SetWaveformData(void);
	void __fastcall SaveWaveformStream(void);
	__property System::Classes::TFileStream* FileStream = {read=FFileStream};
	__property Vcl::Graphics::TBitmap* Thumbnails[int AHeight][int AIndex] = {read=GetThumbnails, write=SetThumbnails};
	__property System::Classes::TMemoryStream* WaveformStream = {read=FWaveformStream};
	__property double WaveformDuration = {read=FWaveformDuration};
	__property int SamplesPerBlock = {read=FSamplesPerBlock, nodefault};
	
__published:
	__property _di_IMediaDet MediaDet = {read=FMediaDet};
	__property System::UnicodeString FileName = {read=FFileName, write=SetFileName};
	__property __int64 FileSize = {read=FFileSize};
	__property System::UnicodeString OrgFileName = {read=FOrgFileName};
	__property System::UnicodeString DisplayName = {read=FDisplayName, write=SetDisplayName};
	__property System::UnicodeString WaveformFileName = {read=FWaveformFileName, write=SetWaveformFileName};
	__property unsigned StreamCount = {read=FStreamCount, nodefault};
	__property double StreamLength = {read=FStreamLength};
	__property bool CheckStart = {read=FCheckStart, write=FCheckStart, nodefault};
	__property __int64 StartPos = {read=FStartPos};
	__property int StartFrame = {read=FStartFrame, nodefault};
	__property __int64 MediaDuration = {read=FMediaDuration};
	__property double FrameRate = {read=FFrameRate, write=FFrameRate};
	__property int FrameCount = {read=FFrameCount, write=FFrameCount, nodefault};
	__property int PosterFrame = {read=FPosterFrame, nodefault};
	__property Vcl::Graphics::TBitmap* PosterImage = {read=FPosterImage};
	__property int FirstAvailableFrame = {read=FFirstAvailableFrame, nodefault};
	__property Vcl::Graphics::TBitmap* FirstAvailableImage = {read=FFirstAvailableImage};
	__property int LastAvailableFrame = {read=FLastAvailableFrame, nodefault};
	__property Vcl::Graphics::TBitmap* LastAvailableImage = {read=FLastAvailableImage};
	
public:
	__property _AMMediaType VideoMediaType = {read=FVideoMediaType};
	__property _AMMediaType AudioMediaType = {read=FAudioMediaType};
	__property tagBITMAPINFOHEADER BitmapInfoHeader = {read=FBitmapInfoHeader};
	
__published:
	__property unsigned FrameAspectRatioX = {read=FFrameAspectRatioX, nodefault};
	__property unsigned FrameAspectRatioY = {read=FFrameAspectRatioY, nodefault};
	__property float FrameAspectRatio = {read=FFrameAspectRatio};
	__property unsigned DisplayAspectRatioX = {read=FDisplayAspectRatioX, nodefault};
	__property unsigned DisplayAspectRatioY = {read=FDisplayAspectRatioY, nodefault};
	__property float DisplayAspectRatio = {read=FDisplayAspectRatio};
	__property float PixelAspectRatio = {read=FPixelAspectRatio, write=SetPixelAspectRatio};
	__property System::UnicodeString WaveformPath = {read=FWaveformPath, write=SetWaveformPath};
	__property double WaveformFactor = {read=FWaveformFactor, write=SetWaveformFactor};
	
public:
	__property WAVEFORMATEXTENSIBLE WaveFormatEx = {read=FWaveFormatEx, write=SetWaveFormatEx};
	__property WAVEFORMATEXTENSIBLE WaveformFormat = {read=FWaveformFormat, write=SetWaveformFormat};
	
__published:
	__property TMediaPropertyType MediaPropertyType = {read=FMediaPropertyType, write=FMediaPropertyType, nodefault};
	__property bool HasVideo = {read=FHasVideo, write=FHasVideo, nodefault};
	__property bool HasAudio = {read=FHasAudio, write=FHasAudio, nodefault};
	__property bool IsWave = {read=FIsWave, nodefault};
	__property bool WaveformAutoCreate = {read=FWaveformAutoCreate, write=FWaveformAutoCreate, nodefault};
	__property TDoubleArray WaveformMaxData = {read=FWaveformMaxData};
	__property bool ImportWaveCompleted = {read=FImportWaveCompleted, nodefault};
	__property bool ImportWaveFailed = {read=FImportWaveFailed, nodefault};
	__property TWaveformCreateStartEvent OnWaveformCreateStartEvent = {read=FOnWaveformCreateStartEvent, write=FOnWaveformCreateStartEvent};
	__property TWaveformCreateProgressEvent OnWaveformCreateProgressEvent = {read=FOnWaveformCreateProgressEvent, write=FOnWaveformCreateProgressEvent};
	__property TWaveformCreateCompletedEvent OnWaveformCreateCompletedEvent = {read=FOnWaveformCreateCompletedEvent, write=FOnWaveformCreateCompletedEvent};
};


class PASCALIMPLEMENTATION TThumbnailThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TTrack* FTrack;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	NativeUInt FExecuteEvent;
	NativeUInt FCompleteEvent;
	int FWidth;
	int FHeight;
	int FFrameNumber;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall virtual TThumbnailThread(TTrack* ATrack);
	__fastcall virtual ~TThumbnailThread(void);
	void __fastcall CreateThumbnail(int AFrameNumber, int AWidth, int AHeight);
};


class PASCALIMPLEMENTATION TWaveCreateThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TMediaProperty* FMediaProperty;
	System::Word FPercent;
	Wmtools::TWMFilterGraph* FFilterGraph;
	_di_IMediaSeeking FMediaSeeking;
	_di_IMediaEvent FMediaEvent;
	Wmtools::TWMFilter* FFileSourceAsync;
	_di_IBaseFilter FACMWrapper;
	Wmtools::TWMFilter* FWavformDest;
	Wmtools::TWMFilter* FFileWriter;
	Wmtools::TWMFilter* FNullRenderer;
	void __fastcall DoStartEvent(void);
	void __fastcall DoProgressEvent(void);
	void __fastcall DoCompletedEvent(void);
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall virtual TWaveCreateThread(TMediaProperty* AMediaProperty);
	__fastcall virtual ~TWaveCreateThread(void);
	void __fastcall SetProgress(System::Word APercent);
};


enum DECLSPEC_DENUM TTransitionType : unsigned char { trHead, trTail };

#pragma pack(push,4)
class PASCALIMPLEMENTATION TTransition : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TTransitionType FTransitionType;
	TTrack* FTrack;
	System::UnicodeString FCaption;
	int FDuration;
	int FDragDuration;
	bool FSelected;
	System::Types::TRect __fastcall GetDisplayRect(void);
	System::Types::TRect __fastcall GetDragRect(void);
	System::Types::TRect __fastcall GetOrgDisplayRect(void);
	System::Types::TRect __fastcall GetOrgDragRect(void);
	void __fastcall SetCaption(System::UnicodeString Value);
	void __fastcall SetDuration(int Value);
	void __fastcall SetSelected(const bool Value);
	
public:
	__fastcall TTransition(TTransitionType ATransitionType, TTrack* ATrack, System::UnicodeString ACaption, int ADuration);
	__fastcall virtual ~TTransition(void);
	__property TTransitionType TransitionType = {read=FTransitionType, nodefault};
	__property TTrack* Track = {read=FTrack};
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property int Duration = {read=FDuration, write=SetDuration, nodefault};
	__property int DragDuration = {read=FDragDuration, nodefault};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property System::Types::TRect DragRect = {read=GetDragRect};
	__property System::Types::TRect OrgDisplayRect = {read=GetOrgDisplayRect};
	__property System::Types::TRect OrgDragRect = {read=GetOrgDragRect};
	__property bool Selected = {read=FSelected, write=SetSelected, nodefault};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TTrackShadowedCollection : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	System::Classes::TCollectionItemClass FItemClass;
	System::Generics::Collections::TList__1<System::Classes::TCollectionItem*>* FItems;
public:
	/* TPersistent.Destroy */ inline __fastcall virtual ~TTrackShadowedCollection(void) { }
	
public:
	/* TObject.Create */ inline __fastcall TTrackShadowedCollection(void) : System::Classes::TPersistent() { }
	
};

#pragma pack(pop)

enum DECLSPEC_DENUM TTrackType : unsigned char { ttNone, ttVideo, ttAudio, ttData };

#pragma pack(push,4)
class PASCALIMPLEMENTATION TTrack : public System::Classes::TCollectionItem
{
	typedef System::Classes::TCollectionItem inherited;
	
private:
	TTrackType FTrackType;
	GUID FTrackGUID;
	TMediaProperty* FMediaProperty;
	System::UnicodeString FCaption;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FColorCaption;
	System::Uitypes::TColor FColorFont;
	System::Uitypes::TColor FColorSelected;
	System::Uitypes::TColor FColorSelectedCaption;
	System::Uitypes::TColor FColorSelectedFont;
	Vcl::Graphics::TFont* FFont;
	bool FAudioChannelStereo;
	System::Word FAudioChannel1;
	System::Word FAudioChannel2;
	int FInPoint;
	int FOutPoint;
	int FDuration;
	int FOrgInPoint;
	int FOrgOutPoint;
	int FOrgDuration;
	bool FSelected;
	bool FSelectPossible;
	bool FDragSelect;
	TComposition* FDragSourceComp;
	TComposition* FDragTargetComp;
	int FDragTargetIndex;
	int FDragInPoint;
	int FDragOutPoint;
	TTransition* FTransitionHead;
	TTransition* FTransitionTail;
	GUID FLinkedTrackGUID;
	TTrack* FLinkedTrack;
	void *FData;
	TMediaProperty* __fastcall GetMediaProperty(void);
	System::Types::TRect __fastcall GetDisplayRect(void);
	System::Types::TRect __fastcall GetDragRect(void);
	System::Types::TRect __fastcall GetOrgDisplayRect(void);
	System::Types::TRect __fastcall GetOrgDragRect(void);
	void __fastcall SetTrackType(const TTrackType Value);
	void __fastcall SetCaption(const System::UnicodeString Value);
	void __fastcall SetColors(int Index, System::Uitypes::TColor Value);
	void __fastcall SetFont(Vcl::Graphics::TFont* Value);
	void __fastcall SetMediaProperty(TMediaProperty* Value);
	void __fastcall SetInPoint(const int Value);
	void __fastcall SetOutPoint(const int Value);
	void __fastcall SetDuration(const int Value);
	void __fastcall SetSelected(const bool Value);
	void __fastcall SetLinkedTrack(TTrack* const Value);
	void __fastcall FontChanged(System::TObject* Sender);
	
protected:
	TWMTimeLine* __fastcall GetTimeLine(void);
	TComposition* __fastcall GetComposition(void);
	virtual void __fastcall SetIndex(int Value);
	void __fastcall ImportMediaProperty(void);
	__property TComposition* DragSourceComp = {read=FDragSourceComp, write=FDragSourceComp};
	__property TComposition* DragTargetComp = {read=FDragTargetComp, write=FDragTargetComp};
	__property int DragTargetIndex = {read=FDragTargetIndex, write=FDragTargetIndex, nodefault};
	
public:
	__fastcall virtual TTrack(System::Classes::TCollection* ACollection);
	__fastcall virtual ~TTrack(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	void __fastcall AddTransition(TTransitionType ATransitionType, System::UnicodeString ACaption, int ADuration);
	void __fastcall DeleteTransition(TTransitionType ATransitionType);
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColors, index=0, nodefault};
	__property System::Uitypes::TColor ColorCaption = {read=FColorCaption, write=SetColors, index=1, nodefault};
	__property System::Uitypes::TColor ColorFont = {read=FColorFont, write=SetColors, index=2, nodefault};
	__property System::Uitypes::TColor ColorSelected = {read=FColorSelected, write=SetColors, index=3, nodefault};
	__property System::Uitypes::TColor ColorSelectedCaption = {read=FColorSelectedCaption, write=SetColors, index=4, nodefault};
	__property System::Uitypes::TColor ColorSelectedFont = {read=FColorSelectedFont, write=SetColors, index=5, nodefault};
	__property Vcl::Graphics::TFont* Font = {read=FFont, write=SetFont};
	__property TMediaProperty* MediaProperty = {read=GetMediaProperty, write=SetMediaProperty};
	__property TWMTimeLine* TimeLine = {read=GetTimeLine};
	__property TComposition* Composition = {read=GetComposition};
	__property TTrackType TrackType = {read=FTrackType, write=SetTrackType, nodefault};
	__property GUID TrackGUID = {read=FTrackGUID};
	__property bool AudioChannelStereo = {read=FAudioChannelStereo, nodefault};
	__property System::Word AudioChannel1 = {read=FAudioChannel1, nodefault};
	__property System::Word AudioChannel2 = {read=FAudioChannel2, nodefault};
	__property int InPoint = {read=FInPoint, write=SetInPoint, nodefault};
	__property int OutPoint = {read=FOutPoint, write=SetOutPoint, nodefault};
	__property int Duration = {read=FDuration, write=SetDuration, nodefault};
	__property int OrgInPoint = {read=FOrgInPoint, write=FOrgInPoint, nodefault};
	__property int OrgOutPoint = {read=FOrgOutPoint, write=FOrgOutPoint, nodefault};
	__property int OrgDuration = {read=FOrgDuration, write=FOrgDuration, nodefault};
	__property bool Selected = {read=FSelected, write=SetSelected, nodefault};
	__property int DragInPoint = {read=FDragInPoint, nodefault};
	__property int DragOutPoint = {read=FDragOutPoint, nodefault};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property System::Types::TRect DragRect = {read=GetDragRect};
	__property System::Types::TRect OrgDisplayRect = {read=GetOrgDisplayRect};
	__property System::Types::TRect OrgDragRect = {read=GetOrgDragRect};
	__property TTransition* TransitionHead = {read=FTransitionHead, write=FTransitionHead};
	__property TTransition* TransitionTail = {read=FTransitionTail, write=FTransitionTail};
	__property GUID LinkedTrackGUID = {read=FLinkedTrackGUID, write=FLinkedTrackGUID};
	__property TTrack* LinkedTrack = {read=FLinkedTrack, write=SetLinkedTrack};
	__property void * Data = {read=FData, write=FData};
};

#pragma pack(pop)

typedef System::TMetaClass* TTrackClass;

#pragma pack(push,4)
class PASCALIMPLEMENTATION TTracks : public System::Classes::TCollection
{
	typedef System::Classes::TCollection inherited;
	
public:
	TTrack* operator[](int Index) { return this->Items[Index]; }
	
private:
	TWMTimeLine* FTimeLine;
	TComposition* FComposition;
	HIDESBASE TTrack* __fastcall GetItem(int Index);
	HIDESBASE void __fastcall SetItem(int Index, TTrack* Value);
	
protected:
	DYNAMIC System::Classes::TPersistent* __fastcall GetOwner(void);
	virtual void __fastcall Update(System::Classes::TCollectionItem* Item);
	virtual int __fastcall Compare(TTrack* Item1, TTrack* Item2);
	void __fastcall QuickSort(int L, int R);
	
public:
	__fastcall TTracks(TWMTimeLine* ATimeLine, TComposition* AComposition, TTrackClass ATrackClass);
	virtual void __fastcall BeginUpdate(void);
	virtual void __fastcall EndUpdate(void);
	HIDESBASE TTrack* __fastcall Add(void)/* overload */;
	HIDESBASE TTrack* __fastcall Add(TMediaProperty* AMediaProperty)/* overload */;
	HIDESBASE TTrack* __fastcall Add(TMediaProperty* AMediaProperty, TTrackType ATrackType)/* overload */;
	HIDESBASE TTrack* __fastcall Add(TMediaProperty* AMediaProperty, System::Word AAudioChannel1, System::Word AAudioChannel2)/* overload */;
	TTrack* __fastcall GetTrackByData(void * AData);
	HIDESBASE void __fastcall Delete(int Index);
	void __fastcall Sort(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	__property TComposition* Composition = {read=FComposition};
	__property TTrack* Items[int Index] = {read=GetItem, write=SetItem/*, default*/};
public:
	/* TCollection.Destroy */ inline __fastcall virtual ~TTracks(void) { }
	
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TComposition : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	TGroup* FGroup;
	int FIndex;
	TCompositionBar* FCompositionBar;
	TTracks* FTracks;
	TTrack* FSelectedTrack;
	int FGapInPoint;
	int FGapOutPoint;
	Vcl::Graphics::TBitmap* FCanvasBitmap;
	bool FReInvalidated;
	System::Types::TRect __fastcall GetDisplayRect(void);
	System::Types::TRect __fastcall GetOrgDisplayRect(void);
	int __fastcall GetMinInPoint(void);
	int __fastcall GetMaxOutPoint(void);
	void __fastcall SetTracks(TTracks* Value);
	void __fastcall SetSelectedTrack(TTrack* Value);
	void __fastcall TrackSeletedAll(bool Value);
	void __fastcall TransitionSeletedAll(bool Value);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMSize(Winapi::Messages::TWMSize &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &params);
	virtual void __fastcall DrawMark(Vcl::Graphics::TCanvas* ACanvas);
	virtual void __fastcall DrawTrack(Vcl::Graphics::TCanvas* ACanvas, TTrack* ATrack, bool ACustomDraw = false);
	void __fastcall DrawCanvasBitmap(void);
	virtual void __fastcall Paint(void);
	DYNAMIC void __fastcall DragOver(System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);
	__fastcall virtual TComposition(TGroup* AGroup, int AIndex);
	__fastcall virtual ~TComposition(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	__property TGroup* Group = {read=FGroup};
	__property TCompositionBar* CompositionBar = {read=FCompositionBar};
	__property TTracks* Tracks = {read=FTracks, write=SetTracks};
	__property TTrack* SelectedTrack = {read=FSelectedTrack, write=SetSelectedTrack};
	__property Vcl::Graphics::TBitmap* CanvasBitmap = {read=FCanvasBitmap};
	
public:
	virtual void __fastcall Repaint(void);
	__property int Index = {read=FIndex, nodefault};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property System::Types::TRect OrgDisplayRect = {read=GetOrgDisplayRect};
	__property int MinInPoint = {read=GetMinInPoint, nodefault};
	__property int MaxOutPoint = {read=GetMaxOutPoint, nodefault};
	__property int GapInPoint = {read=FGapInPoint, write=FGapInPoint, nodefault};
	__property int GapOutPoint = {read=FGapOutPoint, write=FGapOutPoint, nodefault};
public:
	/* TWinControl.CreateParented */ inline __fastcall TComposition(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TSubHintWindow : public Vcl::Controls::THintWindow
{
	typedef Vcl::Controls::THintWindow inherited;
	
public:
	__fastcall virtual TSubHintWindow(System::Classes::TComponent* AOwner);
public:
	/* TCustomControl.Destroy */ inline __fastcall virtual ~TSubHintWindow(void) { }
	
public:
	/* TWinControl.CreateParented */ inline __fastcall TSubHintWindow(HWND ParentWindow) : Vcl::Controls::THintWindow(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TVideoComposition : public TComposition
{
	typedef TComposition inherited;
	
protected:
	virtual void __fastcall DrawMark(Vcl::Graphics::TCanvas* ACanvas);
	virtual void __fastcall DrawTrack(Vcl::Graphics::TCanvas* ACanvas, TTrack* ATrack, bool ACustomDraw = false);
	virtual void __fastcall Paint(void);
	__fastcall virtual TVideoComposition(TGroup* AGroup, int AIndex);
	__fastcall virtual ~TVideoComposition(void);
	
public:
	virtual void __fastcall WndProc(Winapi::Messages::TMessage &Message);
	__property TimeLine;
	__property Group;
	__property TCompositionBar* CompositionBar = {read=FCompositionBar};
	__property Tracks;
	__property SelectedTrack;
public:
	/* TWinControl.CreateParented */ inline __fastcall TVideoComposition(HWND ParentWindow) : TComposition(ParentWindow) { }
	
};


enum DECLSPEC_DENUM TWaveFormStyle : unsigned char { wfConnectedLine, wfVerticalLine, wfMirroredLine, wfConnectedFill, wfVerticalFill, wfMirroredFill };

class PASCALIMPLEMENTATION TAudioComposition : public TComposition
{
	typedef TComposition inherited;
	
private:
	TWaveFormStyle FWaveFormStyle;
	System::Uitypes::TColor FWaveFormPenColor;
	System::Uitypes::TColor FWaveFormBrushColor;
	void __fastcall SetWaveFormStyle(TWaveFormStyle Value);
	void __fastcall SetWaveFormPenColor(System::Uitypes::TColor Value);
	void __fastcall SetWaveFormBrushColor(System::Uitypes::TColor Value);
	
protected:
	virtual void __fastcall DrawMark(Vcl::Graphics::TCanvas* ACanvas);
	virtual void __fastcall DrawTrack(Vcl::Graphics::TCanvas* ACanvas, TTrack* ATrack, bool ACustomDraw = false);
	virtual void __fastcall Paint(void);
	__fastcall virtual TAudioComposition(TGroup* AGroup, int AIndex);
	__fastcall virtual ~TAudioComposition(void);
	
public:
	__property TimeLine;
	__property Group;
	__property Tracks;
	__property SelectedTrack;
	__property TWaveFormStyle WaveFormStyle = {read=FWaveFormStyle, write=SetWaveFormStyle, nodefault};
	__property System::Uitypes::TColor WaveFormPenColor = {read=FWaveFormPenColor, write=SetWaveFormPenColor, nodefault};
	__property System::Uitypes::TColor WaveFormBrushColor = {read=FWaveFormBrushColor, write=SetWaveFormBrushColor, nodefault};
public:
	/* TWinControl.CreateParented */ inline __fastcall TAudioComposition(HWND ParentWindow) : TComposition(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TDataComposition : public TComposition
{
	typedef TComposition inherited;
	
protected:
	virtual void __fastcall DrawMark(Vcl::Graphics::TCanvas* ACanvas);
	virtual void __fastcall DrawTrack(Vcl::Graphics::TCanvas* ACanvas, TTrack* ATrack, bool ACustomDraw = false);
	virtual void __fastcall Paint(void);
	__fastcall virtual TDataComposition(TGroup* AGroup, int AIndex);
	__fastcall virtual ~TDataComposition(void);
	
public:
	virtual void __fastcall WndProc(Winapi::Messages::TMessage &Message);
	__property TimeLine;
	__property Group;
	__property TCompositionBar* CompositionBar = {read=FCompositionBar};
	__property Tracks;
	__property SelectedTrack;
public:
	/* TWinControl.CreateParented */ inline __fastcall TDataComposition(HWND ParentWindow) : TComposition(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TTimecodeBar : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FFrameNumber;
	Wmcontrols::TWMPanel* FTimecodePanel;
	TInplaceEdit* FTimecodeEdit;
	Wmtools::TWMImageSpeedButton* FSnapButton;
	System::Types::TRect __fastcall GetDisplayRect(void);
	void __fastcall SetFrameNumber(const int Value);
	void __fastcall TimecodePanelMouseDown(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall TimecodePanelMouseMove(System::TObject* Sender, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall TimecodePanelMouseUp(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall TimecodeEditMouseMove(System::TObject* Sender, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall TimecodeEditExit(System::TObject* Sender);
	void __fastcall TimecodeEditKeyPress(System::TObject* Sender, System::WideChar &Key);
	void __fastcall SnapButtonClick(System::TObject* Sender);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall SetBounds(int ALeft, int ATop, int AWidth, int AHeight);
	virtual void __fastcall AdjustClientRect(System::Types::TRect &Rect);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	__fastcall virtual TTimecodeBar(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TTimecodeBar(void);
	__property int FrameNumber = {read=FFrameNumber, write=SetFrameNumber, nodefault};
	
public:
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property Wmcontrols::TWMPanel* TimecodePanel = {read=FTimecodePanel};
	__property TInplaceEdit* TimecodeEdit = {read=FTimecodeEdit};
public:
	/* TWinControl.CreateParented */ inline __fastcall TTimecodeBar(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TGroupBar : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	System::Types::TRect __fastcall GetDisplayRect(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	TBottomLineControl* FBottomLineControl;
	virtual int __fastcall GetCompositionBarHeight(void);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	virtual void __fastcall SetBounds(int ALeft, int ATop, int AWidth, int AHeight);
	virtual void __fastcall AdjustComposition(void);
	__fastcall virtual TGroupBar(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TGroupBar(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
public:
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall TGroupBar(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TVideoGroupBar : public TGroupBar
{
	typedef TGroupBar inherited;
	
private:
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	__fastcall virtual TVideoGroupBar(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TVideoGroupBar(void);
	
public:
	virtual int __fastcall GetCompositionBarHeight(void);
	virtual void __fastcall AdjustComposition(void);
	__property TimeLine;
	__property DisplayRect;
public:
	/* TWinControl.CreateParented */ inline __fastcall TVideoGroupBar(HWND ParentWindow) : TGroupBar(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TAudioGroupBar : public TGroupBar
{
	typedef TGroupBar inherited;
	
private:
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	__fastcall virtual TAudioGroupBar(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TAudioGroupBar(void);
	
public:
	virtual int __fastcall GetCompositionBarHeight(void);
	virtual void __fastcall AdjustComposition(void);
	__property TimeLine;
	__property DisplayRect;
public:
	/* TWinControl.CreateParented */ inline __fastcall TAudioGroupBar(HWND ParentWindow) : TGroupBar(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TDataGroupBar : public TGroupBar
{
	typedef TGroupBar inherited;
	
private:
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	__fastcall virtual TDataGroupBar(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TDataGroupBar(void);
	
public:
	virtual int __fastcall GetCompositionBarHeight(void);
	virtual void __fastcall AdjustComposition(void);
	__property TimeLine;
	__property DisplayRect;
public:
	/* TWinControl.CreateParented */ inline __fastcall TDataGroupBar(HWND ParentWindow) : TGroupBar(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TCompositionBar : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	TGroupBar* FGroupBar;
	int FIndex;
	TComposition* FComposition;
	System::UnicodeString FName;
	bool FTrackOutput;
	bool FTrackLock;
	bool FSelected;
	TCompositionStyle FCompositionStyle;
	int FHeight;
	int FSaveHeight;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FColorSelected;
	System::Uitypes::TColor FNameTextColor;
	Vcl::Extctrls::TImage* FExpandButton;
	Vcl::Extctrls::TImage* FTrackOutputButton;
	Vcl::Extctrls::TImage* FLockButton;
	Wmtools::TWMImageSpeedButton* FDisplayButton;
	System::Types::TRect __fastcall GetDisplayRect(void);
	System::Types::TRect __fastcall GetOrgDisplayRect(void);
	HIDESBASE void __fastcall SetName(System::UnicodeString Value);
	virtual void __fastcall SetTrackOutput(bool Value);
	void __fastcall SetTrackLock(bool Value);
	void __fastcall SetSelected(bool Value);
	void __fastcall SetCompositionStyle(TCompositionStyle Value);
	HIDESBASE void __fastcall SetHeight(int Value);
	HIDESBASE void __fastcall SetColor(System::Uitypes::TColor Value);
	void __fastcall SetColorSelected(System::Uitypes::TColor Value);
	void __fastcall SetNameTextColor(System::Uitypes::TColor Value);
	void __fastcall ExpandButtonMouseDown(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall ExpandButtonMouseMove(System::TObject* Sender, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall ExpandButtonMouseUp(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall TrackOutputButtonMouseDown(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall TrackOutputButtonMouseMove(System::TObject* Sender, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall TrackOutputButtonMouseUp(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall LockButtonMouseDown(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall LockButtonMouseMove(System::TObject* Sender, System::Classes::TShiftState Shift, int X, int Y);
	void __fastcall LockButtonMouseUp(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall DisplayButtonMouseDown(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall DisplayButtonMouseMove(System::TObject* Sender, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall DisplayButtonMouseUp(System::TObject* Sender, System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall DisplayButtonClick(System::TObject* Sender);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	virtual void __fastcall AdjustClientRect(System::Types::TRect &Rect);
	virtual void __fastcall Paint(void);
	__fastcall virtual TCompositionBar(TGroupBar* AGroupBar, int AIndex);
	__fastcall virtual ~TCompositionBar(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	__property TGroupBar* GroupBar = {read=FGroupBar};
	__property TComposition* Composition = {read=FComposition};
	
public:
	__property int Index = {read=FIndex, nodefault};
	__property System::UnicodeString Name = {read=FName, write=SetName};
	__property bool TrackOutput = {read=FTrackOutput, write=SetTrackOutput, nodefault};
	__property bool TrackLock = {read=FTrackLock, write=SetTrackLock, nodefault};
	__property bool Selected = {read=FSelected, write=SetSelected, nodefault};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property System::Types::TRect OrgDisplayRect = {read=GetOrgDisplayRect};
	__property TCompositionStyle CompositionStyle = {read=FCompositionStyle, write=SetCompositionStyle, nodefault};
	__property int Height = {read=FHeight, write=SetHeight, nodefault};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, nodefault};
	__property System::Uitypes::TColor ColorSelected = {read=FColorSelected, write=SetColorSelected, nodefault};
	__property System::Uitypes::TColor NameTextColor = {read=FNameTextColor, write=SetNameTextColor, nodefault};
public:
	/* TWinControl.CreateParented */ inline __fastcall TCompositionBar(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TVideoCompositionBar : public TCompositionBar
{
	typedef TCompositionBar inherited;
	
private:
	TVideoDisplayStyle FDisplayStyle;
	virtual void __fastcall SetTrackOutput(bool Value);
	void __fastcall SetDisplayStyle(TVideoDisplayStyle Value);
	virtual void __fastcall DisplayButtonClick(System::TObject* Sender);
	
protected:
	virtual void __fastcall Paint(void);
	__fastcall virtual TVideoCompositionBar(TGroupBar* AGroupBar, int AIndex);
	__fastcall virtual ~TVideoCompositionBar(void);
	
public:
	__property TimeLine;
	__property GroupBar;
	__property TComposition* Composition = {read=FComposition};
	__property System::UnicodeString Name = {read=FName, write=SetName};
	__property TVideoDisplayStyle DisplayStyle = {read=FDisplayStyle, write=SetDisplayStyle, nodefault};
	__property bool TrackOutput = {read=FTrackOutput, write=SetTrackOutput, nodefault};
	__property bool TrackLock = {read=FTrackLock, write=SetTrackLock, nodefault};
	__property CompositionStyle;
public:
	/* TWinControl.CreateParented */ inline __fastcall TVideoCompositionBar(HWND ParentWindow) : TCompositionBar(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TAudioCompositionBar : public TCompositionBar
{
	typedef TCompositionBar inherited;
	
private:
	TAudioDisplayStyle FDisplayStyle;
	int FAudioChannels;
	virtual void __fastcall SetTrackOutput(bool Value);
	void __fastcall SetDisplayStyle(TAudioDisplayStyle Value);
	virtual void __fastcall DisplayButtonClick(System::TObject* Sender);
	
protected:
	virtual void __fastcall AdjustClientRect(System::Types::TRect &Rect);
	virtual void __fastcall Paint(void);
	__fastcall virtual TAudioCompositionBar(TGroupBar* AGroupBar, int AIndex);
	__fastcall virtual ~TAudioCompositionBar(void);
	
public:
	__property TimeLine;
	__property GroupBar;
	__property System::UnicodeString Name = {read=FName, write=SetName};
	__property TAudioDisplayStyle DisplayStyle = {read=FDisplayStyle, write=SetDisplayStyle, nodefault};
	__property bool TrackOutput = {read=FTrackOutput, write=SetTrackOutput, nodefault};
	__property bool TrackLock = {read=FTrackLock, write=SetTrackLock, nodefault};
	__property CompositionStyle;
public:
	/* TWinControl.CreateParented */ inline __fastcall TAudioCompositionBar(HWND ParentWindow) : TCompositionBar(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TDataCompositionBar : public TCompositionBar
{
	typedef TCompositionBar inherited;
	
private:
	TDataDisplayStyle FDisplayStyle;
	virtual void __fastcall SetTrackOutput(bool Value);
	void __fastcall SetDisplayStyle(TDataDisplayStyle Value);
	virtual void __fastcall DisplayButtonClick(System::TObject* Sender);
	
protected:
	virtual void __fastcall Paint(void);
	__fastcall virtual TDataCompositionBar(TGroupBar* AGroupBar, int AIndex);
	__fastcall virtual ~TDataCompositionBar(void);
	
public:
	__property TimeLine;
	__property GroupBar;
	__property TComposition* Composition = {read=FComposition};
	__property System::UnicodeString Name = {read=FName, write=SetName};
	__property TDataDisplayStyle DisplayStyle = {read=FDisplayStyle, write=SetDisplayStyle, nodefault};
	__property bool TrackOutput = {read=FTrackOutput, write=SetTrackOutput, nodefault};
	__property bool TrackLock = {read=FTrackLock, write=SetTrackLock, nodefault};
	__property CompositionStyle;
public:
	/* TWinControl.CreateParented */ inline __fastcall TDataCompositionBar(HWND ParentWindow) : TCompositionBar(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TControlBar : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	Wmtools::TWMTrackBar* FZoomBar;
	Wmtools::TWMImageSpeedButton* FSliderPrevButton;
	Wmtools::TWMImageSpeedButton* FSliderNextButton;
	System::Types::TRect __fastcall GetDisplayRect(void);
	void __fastcall ZoomBarChange(System::TObject* Sender);
	void __fastcall SliderPrevButtonClick(System::TObject* Sender);
	void __fastcall SliderNextButtonClick(System::TObject* Sender);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall SetBounds(int ALeft, int ATop, int AWidth, int AHeight);
	virtual void __fastcall AdjustClientRect(System::Types::TRect &Rect);
	virtual void __fastcall Paint(void);
	__fastcall virtual TControlBar(TWMTimeLine* ATimeLine);
	__fastcall virtual ~TControlBar(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
public:
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property Wmtools::TWMTrackBar* ZoomBar = {read=FZoomBar};
public:
	/* TWinControl.CreateParented */ inline __fastcall TControlBar(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TScrollProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMTimeLine* FTimeLine;
	System::Uitypes::TColor FColor;
	bool FParentColor;
	System::Uitypes::TColor FThumbColor;
	int FSize;
	void __fastcall SetColor(System::Uitypes::TColor AValue);
	void __fastcall SetParentColor(bool AValue);
	void __fastcall SetThumbColor(const System::Uitypes::TColor AValue);
	void __fastcall SetSize(int AValue);
	
public:
	__fastcall TScrollProperty(TWMTimeLine* AOwner);
	__fastcall virtual ~TScrollProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
__published:
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, default=-16777201};
	__property bool ParentColor = {read=FParentColor, write=SetParentColor, default=1};
	__property System::Uitypes::TColor ThumbColor = {read=FThumbColor, write=SetThumbColor, default=12632256};
	__property int Size = {read=FSize, write=SetSize, default=8};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TScrollControl : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	Vcl::Forms::TScrollBarKind FKind;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FThumbColor;
	int FSize;
	int FDeltaSize;
	bool FDownOnScroller;
	int FDownPos;
	int FDownScrollPos;
	bool FDownOnClient;
	Vcl::Extctrls::TTimer* FRepeatTimer;
	int FCalcRange;
	int FScrollHeight;
	int FScrollRange;
	int FScrollExtra;
	int FScrollPosition;
	int FScrollPageSize;
	virtual TWMTimeLine* __fastcall GetTimeLine(void);
	System::Types::TRect __fastcall GetDisplayRect(void);
	HIDESBASE void __fastcall SetColor(const System::Uitypes::TColor AValue);
	void __fastcall SetThumbColor(const System::Uitypes::TColor AValue);
	void __fastcall SetScrollBarKind(const Vcl::Forms::TScrollBarKind AValue);
	void __fastcall SetSize(const int AValue);
	void __fastcall SetScrollRange(const int AValue);
	void __fastcall SetScrollPosition(int AValue);
	void __fastcall TimerExpired(System::TObject* Sender);
	MESSAGE void __fastcall WMRepeatScroll(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMPaint(Winapi::Messages::TWMPaint &Message);
	
protected:
	virtual void __fastcall CalcAutoRange(void);
	virtual void __fastcall UpdateScrollPosition(int ADeltaPostion);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall Paint(void);
	
public:
	__fastcall virtual TScrollControl(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TScrollControl(void);
	void __fastcall UpdateScrollRange(int ADeltaSize = 0x0);
	void __fastcall ScrollByEx(int DeltaX, int DeltaY, bool AInvalidate);
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property TWMTimeLine* TimeLine = {read=GetTimeLine};
	__property int ScrollPageSize = {read=FScrollPageSize, nodefault};
	__property int ScrollHeight = {read=FScrollHeight, nodefault};
	__property int ScrollExtra = {read=FScrollExtra, nodefault};
	
__published:
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, default=-16777201};
	__property System::Uitypes::TColor ThumbColor = {read=FThumbColor, write=SetThumbColor, default=12632256};
	__property Vcl::Forms::TScrollBarKind Kind = {read=FKind, write=SetScrollBarKind, default=1};
	__property int Size = {read=FSize, write=SetSize, default=4};
	__property int ScrollRange = {read=FScrollRange, write=SetScrollRange, nodefault};
	__property int ScrollPosition = {read=FScrollPosition, write=SetScrollPosition, nodefault};
public:
	/* TWinControl.CreateParented */ inline __fastcall TScrollControl(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TVertScrollControl : public TScrollControl
{
	typedef TScrollControl inherited;
	
private:
	virtual TWMTimeLine* __fastcall GetTimeLine(void);
	TGroup* __fastcall GetGroup(void);
	
protected:
	virtual void __fastcall CalcAutoRange(void);
	virtual void __fastcall UpdateScrollPosition(int ADeltaPostion);
	
public:
	__property TGroup* Group = {read=GetGroup};
	
__published:
	__property Color = {default=-16777201};
	__property ThumbColor = {default=12632256};
	__property Kind = {default=1};
	__property Size = {default=4};
	__property ScrollRange;
	__property ScrollPosition;
public:
	/* TScrollControl.Create */ inline __fastcall virtual TVertScrollControl(System::Classes::TComponent* AOwner) : TScrollControl(AOwner) { }
	/* TScrollControl.Destroy */ inline __fastcall virtual ~TVertScrollControl(void) { }
	
public:
	/* TWinControl.CreateParented */ inline __fastcall TVertScrollControl(HWND ParentWindow) : TScrollControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION THorzScrollControl : public TScrollControl
{
	typedef TScrollControl inherited;
	
private:
	virtual TWMTimeLine* __fastcall GetTimeLine(void);
	
protected:
	virtual void __fastcall CalcAutoRange(void);
	virtual void __fastcall UpdateScrollPosition(int ADeltaPosition);
	
__published:
	__property Color = {default=-16777201};
	__property ThumbColor = {default=12632256};
	__property Kind = {default=1};
	__property Size = {default=4};
	__property ScrollRange;
	__property ScrollPosition;
public:
	/* TScrollControl.Create */ inline __fastcall virtual THorzScrollControl(System::Classes::TComponent* AOwner) : TScrollControl(AOwner) { }
	/* TScrollControl.Destroy */ inline __fastcall virtual ~THorzScrollControl(void) { }
	
public:
	/* TWinControl.CreateParented */ inline __fastcall THorzScrollControl(HWND ParentWindow) : TScrollControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION THorzScrollBar : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FScrollPosition;
	int FScrollRange;
	System::Types::TRect __fastcall GetDisplayRect(void);
	HIDESBASE MESSAGE void __fastcall WMHScroll(Winapi::Messages::TWMScroll &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	__fastcall virtual THorzScrollBar(TWMTimeLine* ATimeLine);
	__fastcall virtual ~THorzScrollBar(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	
public:
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall THorzScrollBar(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION THorzScrollThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FScrollTerm;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall THorzScrollThread(TWMTimeLine* AOwner, int AScrollTerm);
	__fastcall virtual ~THorzScrollThread(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
};


class PASCALIMPLEMENTATION TVideoVertScrollThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FScrollTerm;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TVideoVertScrollThread(TWMTimeLine* AOwner, int AScrollTerm);
	__fastcall virtual ~TVideoVertScrollThread(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
};


class PASCALIMPLEMENTATION TAudioVertScrollThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FScrollTerm;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TAudioVertScrollThread(TWMTimeLine* AOwner, int AScrollTerm);
	__fastcall virtual ~TAudioVertScrollThread(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
};


class PASCALIMPLEMENTATION TDataVertScrollThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMTimeLine* FTimeLine;
	int FScrollTerm;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TDataVertScrollThread(TWMTimeLine* AOwner, int AScrollTerm);
	__fastcall virtual ~TDataVertScrollThread(void);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
};


class PASCALIMPLEMENTATION TTimeLineHint : public Vcl::Controls::TBalloonHint
{
	typedef Vcl::Controls::TBalloonHint inherited;
	
public:
	virtual void __fastcall PaintHint(Vcl::Controls::TCustomHintWindow* HintWindow);
	virtual void __fastcall SetHintSize(Vcl::Controls::TCustomHintWindow* HintWindow);
public:
	/* TCustomHint.Create */ inline __fastcall virtual TTimeLineHint(System::Classes::TComponent* AOwner) : Vcl::Controls::TBalloonHint(AOwner) { }
	/* TCustomHint.Destroy */ inline __fastcall virtual ~TTimeLineHint(void) { }
	
};


class PASCALIMPLEMENTATION TTrackHintThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMTimeLine* FTimeLine;
	TTimeLineHint* FHint;
	unsigned FCheckTime;
	bool FShowingHint;
	System::Types::TPoint FHintPoint;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TTrackHintThread(TWMTimeLine* AOwner, TTimeLineHint* AHint, unsigned ACheckTime);
	__fastcall virtual ~TTrackHintThread(void);
	void __fastcall ShowHint(const System::Types::TPoint &APoint, TTrack* ATrack);
	void __fastcall HideHint(void);
	void __fastcall SetHintPostion(const System::Types::TPoint &APoint);
	__property TWMTimeLine* TimeLine = {read=FTimeLine};
	__property bool ShowingHint = {read=FShowingHint, nodefault};
	__property System::Types::TPoint HintPoint = {read=FHintPoint};
};


enum DECLSPEC_DENUM TInplaceEditType : unsigned char { etString, etDate, etDateYM, etDateYear, etNumber };

class PASCALIMPLEMENTATION TInplaceEdit : public Vcl::Mask::TCustomMaskEdit
{
	typedef Vcl::Mask::TCustomMaskEdit inherited;
	
private:
	System::Classes::TAlignment FAlignment;
	Vcl::Controls::TControlCanvas* FCanvas;
	bool FFocused;
	bool FModified;
	System::Set<char, _DELPHI_SET_CHAR(0), _DELPHI_SET_CHAR(255)> FEditChar;
	System::UnicodeString FEditFormat;
	TInplaceEditType FEditType;
	bool FRequired;
	System::UnicodeString FTempFormat;
	Vcl::Graphics::TBitmap* FTextBitmap;
	System::UnicodeString FOldValue;
	int NumLength;
	System::UnicodeString FText;
	HIDESBASE bool __fastcall GetModified(void);
	System::Types::TPoint __fastcall GetTextMargins(void);
	bool __fastcall IsValidChar(const System::WideChar Key, const int SelPos);
	HIDESBASE System::UnicodeString __fastcall GetText(void);
	HIDESBASE void __fastcall SetAlignment(System::Classes::TAlignment Value);
	void __fastcall SetEditFormat(System::UnicodeString Value);
	void __fastcall SetEditType(TInplaceEditType Value);
	void __fastcall SetFocused(bool Value);
	void __fastcall SetRequired(bool Value);
	HIDESBASE void __fastcall SetText(System::UnicodeString Value);
	HIDESBASE void __fastcall SetModified(bool Value);
	HIDESBASE MESSAGE void __fastcall WMCut(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMPaste(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMEnter(Winapi::Messages::TWMNoParams &Message);
	HIDESBASE MESSAGE void __fastcall CMExit(Winapi::Messages::TWMNoParams &Message);
	HIDESBASE MESSAGE void __fastcall WMPaint(Winapi::Messages::TWMPaint &Message);
	void __fastcall KeyBack(System::WideChar &Key);
	void __fastcall KeyDelete(System::Word &Key);
	void __fastcall KeyDowns(System::Word &Key);
	void __fastcall KeyInsert(System::Word &Key);
	void __fastcall KeyLeftHome(System::Word &Key);
	void __fastcall KeyPressString(System::WideChar &Key);
	void __fastcall KeyRightEnd(System::Word &Key);
	void __fastcall KeyUps(System::Word &Key);
	void __fastcall SetDefaultFormat(void);
	void __fastcall SetFormatEditing(void);
	void __fastcall SetFormatText(void);
	void __fastcall UnFormatText(void);
	
protected:
	DYNAMIC void __fastcall Change(void);
	virtual bool __fastcall EditCanModify(void);
	DYNAMIC void __fastcall KeyDown(System::Word &Key, System::Classes::TShiftState Shift);
	DYNAMIC void __fastcall KeyPress(System::WideChar &Key);
	virtual void __fastcall Loaded(void);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	virtual void __fastcall Reset(void);
	
public:
	__fastcall virtual TInplaceEdit(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TInplaceEdit(void);
	__property bool Modified = {read=GetModified, write=SetModified, nodefault};
	bool __fastcall IsNullText(void);
	bool __fastcall IsValidText(void);
	System::Variant __fastcall NullToVariant(void);
	HIDESBASE void __fastcall Clear(void);
	
__published:
	__property Anchors = {default=3};
	__property System::Classes::TAlignment Alignment = {read=FAlignment, write=SetAlignment, nodefault};
	__property AutoSelect = {default=1};
	__property AutoSize = {default=1};
	__property BorderStyle = {default=1};
	__property CharCase = {default=0};
	__property Color = {default=-16777211};
	__property Ctl3D;
	__property DragCursor = {default=-12};
	__property DragMode = {default=0};
	__property System::UnicodeString EditFormat = {read=FEditFormat, write=SetEditFormat};
	__property TInplaceEditType EditType = {read=FEditType, write=SetEditType, nodefault};
	__property Enabled = {default=1};
	__property Font;
	__property ImeMode = {default=3};
	__property ImeName = {default=0};
	__property MaxLength = {default=0};
	__property ParentColor = {default=0};
	__property ParentCtl3D = {default=1};
	__property ParentFont = {default=1};
	__property ParentShowHint = {default=1};
	__property PasswordChar = {default=0};
	__property PopupMenu;
	__property ReadOnly = {default=0};
	__property bool Required = {read=FRequired, write=SetRequired, default=0};
	__property ShowHint;
	__property TabOrder = {default=-1};
	__property TabStop = {default=1};
	__property System::UnicodeString Text = {read=GetText, write=SetText};
	__property Visible = {default=1};
	__property OnChange;
	__property OnClick;
	__property OnDblClick;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDrag;
	__property OnEnter;
	__property OnExit;
	__property OnKeyDown;
	__property OnKeyPress;
	__property OnKeyUp;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
public:
	/* TWinControl.CreateParented */ inline __fastcall TInplaceEdit(HWND ParentWindow) : Vcl::Mask::TCustomMaskEdit(ParentWindow) { }
	
};


//-- var, const, procedure ---------------------------------------------------
extern DELPHI_PACKAGE System::ResourceString _SSnapHint;
#define Wmtimeline_SSnapHint System::LoadResourceString(&Wmtimeline::_SSnapHint)
extern DELPHI_PACKAGE System::ResourceString _SExpandHint;
#define Wmtimeline_SExpandHint System::LoadResourceString(&Wmtimeline::_SExpandHint)
extern DELPHI_PACKAGE System::ResourceString _STrackOutputHint;
#define Wmtimeline_STrackOutputHint System::LoadResourceString(&Wmtimeline::_STrackOutputHint)
extern DELPHI_PACKAGE System::ResourceString _STrackLockHint;
#define Wmtimeline_STrackLockHint System::LoadResourceString(&Wmtimeline::_STrackLockHint)
extern DELPHI_PACKAGE System::ResourceString _SDisplayStyleHint;
#define Wmtimeline_SDisplayStyleHint System::LoadResourceString(&Wmtimeline::_SDisplayStyleHint)
static const System::Int8 crTrackHead = System::Int8(0x65);
static const System::Int8 crTrackTail = System::Int8(0x66);
static const System::Word MAX_WRITE_BUFSIZE = System::Word(0x400);
static const System::Int8 DRAG_THRESHOLD = System::Int8(0x5);
static const System::Int8 GROUP_VERTSPLIT_SIZE = System::Int8(0x4);
static const System::Int8 HORZSCROLL_DETECT_SIZE = System::Int8(0x8);
static const System::Int8 HORZSCROLL_AUTO_FRAME_COUNT = System::Int8(0xa);
static const System::Int8 ControlBarHeight = System::Int8(0x12);
static const System::Int8 SnapSize = System::Int8(0x14);
static const System::Word ScrollInitRepeatPause = System::Word(0x190);
static const System::Int8 ScrollRepeatPause = System::Int8(0x64);
static const System::Word WM_REPEATSCROLL = System::Word(0xbd1);
extern DELPHI_PACKAGE __int64 __fastcall GetFileSize(System::WideString AFileName);
extern DELPHI_PACKAGE HRESULT __fastcall AddLavSplitterSource(const _di_IGraphBuilder AFilterGraph, const System::UnicodeString AFileName, _di_IBaseFilter &ASplitter, _di_IAMStreamSelect &AStreamSelect, int ANo);
}	/* namespace Wmtimeline */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMTIMELINE)
using namespace Wmtimeline;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmtimelineHPP
