// CodeGear C++Builder
// Copyright (c) 1995, 2016 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMPlanner.pas' rev: 31.00 (Windows)

#ifndef WmplannerHPP
#define WmplannerHPP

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
#include <Winapi.ActiveX.hpp>
#include <WMUtils.hpp>
#include <System.UITypes.hpp>
#include <System.Types.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmplanner
{
//-- forward type declarations -----------------------------------------------
class DELPHICLASS TWMPlanner;
class DELPHICLASS TDragControl;
class DELPHICLASS TTimeZoneProperty;
class DELPHICLASS TGroupProperty;
class DELPHICLASS TBandProperty;
class DELPHICLASS TBandAttribute;
class DELPHICLASS TTimeZone;
class DELPHICLASS TGroupPanel;
class DELPHICLASS TGroup;
class DELPHICLASS TBand;
class DELPHICLASS TBands;
class DELPHICLASS TBandDisplay;
class DELPHICLASS TBandDisplays;
class DELPHICLASS THorzScrollThread;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TGradientOrientation : unsigned char { grHorizontal, grVertical };

enum DECLSPEC_DENUM TDisplayType : unsigned char { dtYear, dtMonth, dtDay, dtHour, dtMinute };

enum DECLSPEC_DENUM TTrimBandType : unsigned char { tbHead, tbTail };

enum DECLSPEC_DENUM THitTest : unsigned char { htBlank, htGroup, htBandHead, htBandTail, htTimeZone, htToLeft, htToRight, htToTop, htToBottom, htNowhere };

typedef System::Set<THitTest, THitTest::htBlank, THitTest::htNowhere> THitTests;

enum DECLSPEC_DENUM TCycleType : unsigned char { ctYear, ctMonth, ctWeek, ctDay };

enum DECLSPEC_DENUM TCycleWeek : unsigned char { cwMon = 1, cwTue, cwWed, cwThu, ceFri, cwSat, cwSun };

typedef System::Set<TCycleWeek, TCycleWeek::cwMon, TCycleWeek::cwSun> TCycleWeeks;

typedef void __fastcall (__closure *TBandDragOverEvent)(System::TObject* Sender, System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);

typedef void __fastcall (__closure *TBandDragDropEvent)(System::TObject* Sender, System::TObject* Source, int X, int Y);

typedef void __fastcall (__closure *TBandTrimOverEvent)(System::TObject* Sender, int X, int Y);

typedef void __fastcall (__closure *TBandTrimDropEvent)(System::TObject* Sender, int X, int Y);

class PASCALIMPLEMENTATION TWMPlanner : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
public:
	TGroup* operator[](int Index) { return this->Groups[Index]; }
	
private:
	TDragControl* FDragControl;
	THorzScrollThread* FHorzScrollThread;
	TTimeZone* FTimeZone;
	TTimeZoneProperty* FTimeZoneProperty;
	bool FTimeZonePainted;
	int FUnitNumber;
	TGroupProperty* FGroupProperty;
	TGroupPanel* FGroupPanel;
	int FGroupCount;
	System::Classes::TList* FGroupList;
	TBandProperty* FBandProperty;
	bool FActivated;
	bool FInActivated;
	bool FClickActivated;
	bool FClicked;
	void *FNewAppProc;
	void *FOldAppProc;
	System::Types::TPoint FMousePoint;
	int FHorzScrollWidth;
	int FHorzScrollHeight;
	int FVertScrollWidth;
	int FVertScrollHeight;
	int FHorzScrollPos;
	int FHorzScrollMin;
	int FHorzScrollMax;
	int FVertScrollPos;
	int FVertScrollMin;
	int FVertScrollMax;
	TGroup* FSelectedGroup;
	System::Classes::TList* FSelectedBandList;
	TBands* FSelectedBands;
	bool FSelectShifting;
	TGroup* FSelectShiftingGrpoup;
	System::TDateTime FSelectShiftingDisplayStart;
	System::TDateTime FSelectShiftingDisplayEnd;
	TBand* FTrimBand;
	bool FTrimBandPassible;
	TTrimBandType FTrimBandType;
	bool FTrimBanding;
	bool FTrimScrolled;
	bool FDragBandPassible;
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
	TBands* FDragBands;
	System::Types::TRect FDragOrgRect;
	TGroup* FDragSourceGroup;
	TGroup* FDragTargetGroup;
	System::Types::TPoint FDragSourcePoint;
	System::Types::TPoint FDragTargetPoint;
	int FDragHotSpotX;
	int FDragSaveHotSpotX;
	int FDragMoveUnits;
	int FDragXPos;
	Vcl::Controls::TDragImageList* FDragImage;
	int FDragLeftOffet;
	int FDragRightOffset;
	bool FDragScrolled;
	int FDragX;
	bool FDragBanding;
	HDC FTrimDC;
	Vcl::Graphics::TBrush* FTrimBrush;
	HBRUSH FTrimPrevBrush;
	Vcl::Graphics::TBitmap* FTrimBitmap;
	bool FTrimDrawed;
	System::Types::TRect FNowhereRect;
	TBandDragOverEvent FOnBandDragOverEvent;
	TBandDragDropEvent FOnBandDragDropEvent;
	TBandTrimOverEvent FOnBandTrimOverEvent;
	TBandTrimDropEvent FOnBandTrimDropEvent;
	TTimeZoneProperty* __fastcall GetTimeZoneProperty(void);
	TGroupProperty* __fastcall GetGroupProperty(void);
	TBandProperty* __fastcall GetBandProperty(void);
	TGroup* __fastcall GetGroup(int Index);
	int __fastcall GetViewMinUnitNumber(void);
	int __fastcall GetViewMaxUnitNumber(void);
	int __fastcall GetMaxUnitNumber(void);
	System::TDateTime __fastcall GetViewMinDateTime(void);
	System::TDateTime __fastcall GetViewMaxDateTime(void);
	TBands* __fastcall GetSelectedBands(void);
	void __fastcall SetTimeZoneProperty(TTimeZoneProperty* const Value);
	void __fastcall SetGroupProperty(TGroupProperty* const Value);
	void __fastcall SetBandProperty(TBandProperty* const Value);
	void __fastcall SetGroup(int Index, TGroup* Value);
	void __fastcall SetUnitNumber(const int Value);
	void __fastcall SetGroupCount(const int Value);
	void __fastcall SetSelectedBands(TBands* Value);
	void __fastcall SetDragSelectRect(const System::Types::TRect &Value);
	void __fastcall UpdateScrollRange(void);
	void __fastcall AllocateLineDC(void);
	void __fastcall ReleaseLineDC(void);
	MESSAGE void __fastcall WMCreate(Winapi::Messages::TWMCreate &Message);
	HIDESBASE MESSAGE void __fastcall WMDestroy(Winapi::Messages::TWMNoParams &Message);
	HIDESBASE MESSAGE void __fastcall WMSize(Winapi::Messages::TWMSize &Msg);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	HIDESBASE MESSAGE void __fastcall CMExit(Winapi::Messages::TWMNoParams &Message);
	
protected:
	virtual void __fastcall Paint(void);
	virtual void __fastcall AdjustClientRect(System::Types::TRect &Rect);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall CreateWnd(void);
	virtual void __fastcall DestroyWindowHandle(void);
	void __fastcall NewAppWndProc(Winapi::Messages::TMessage &Message);
	void __fastcall ShiftBandSelect(TBand* ABand, System::TDateTime AStart, System::TDateTime AEnd);
	void __fastcall ControlBandSelect(TBand* ABand, System::TDateTime AStart, System::TDateTime AEnd, bool ASelected);
	void __fastcall DragSelectePossibleAll(bool Value);
	void __fastcall DragBandSelect(bool ANewSelect);
	void __fastcall DrawDragSelectRect(void);
	void __fastcall DrawDragLinePrev(void);
	void __fastcall DrawDragLineNext(void);
	void __fastcall DrawTrimBandRect(void);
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
	void __fastcall DoStartTrimBand(int X, int Y);
	void __fastcall DoTrimBandOver(int X, int Y);
	void __fastcall DoTrimBandDrop(int X, int Y);
	void __fastcall DoEndTrimBand(int X, int Y);
	HIDESBASE MESSAGE void __fastcall CMEnabledChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMMouseEnter(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMMouseLeave(Winapi::Messages::TMessage &Message);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	__property System::Classes::TList* GroupList = {read=FGroupList};
	__property System::Classes::TList* SelectedBandList = {read=FSelectedBandList};
	
public:
	__fastcall virtual TWMPlanner(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMPlanner(void);
	int __fastcall GetUnitNumberFromXPos(int X);
	int __fastcall GetXPosFromUnitNumber(int U);
	int __fastcall GetUnitNumberFromDateTime(System::TDateTime ADateTime);
	int __fastcall GetXPosFromDateTime(System::TDateTime ADateTime);
	System::TDateTime __fastcall GetDateTimeFromUnitNumber(int U);
	System::TDateTime __fastcall GetDateTimeAddUnitNumber(System::TDateTime ADateTime, int U);
	int __fastcall GetUnitCountStartToEnd(System::TDateTime AStart, System::TDateTime AEnd);
	THitTests __fastcall GetHitTestInfoAt(int X, int Y);
	TGroup* __fastcall GetGroupAt(int X, int Y);
	int __fastcall GetGroupHeight(void);
	TGroup* __fastcall AddGroup(void);
	void __fastcall DeleteGroup(int AIndex);
	void __fastcall IndexingGroup(void);
	void __fastcall CreateGroup(int ACount);
	TBand* __fastcall GetBandAt(int X, int Y)/* overload */;
	TBand* __fastcall GetBandAt(int X, int Y, TBandDisplay* ABandDisplay)/* overload */;
	bool __fastcall BandInRect(TBand* ABand, const System::Types::TRect &ARect)/* overload */;
	bool __fastcall BandInRect(const System::Types::TRect &ARect, TBandDisplay* ABandDisplay)/* overload */;
	void __fastcall BandSeletedAll(bool Value);
	bool __fastcall MoveDragGroup(TBand* ABand, int ACount);
	TGroup* __fastcall GetDragMinGroup(void);
	TGroup* __fastcall GetDragMaxGroup(void);
	int __fastcall GetDragGapGroup(TGroup* ASrcGroup, TGroup* ADestGroup);
	TBand* __fastcall FindBandByGUID(const GUID &ABandGUID);
	__property TTimeZone* TimeZone = {read=FTimeZone};
	__property int UnitNumber = {read=FUnitNumber, write=SetUnitNumber, nodefault};
	__property TGroupPanel* GroupPanel = {read=FGroupPanel};
	__property TGroup* Groups[int Index] = {read=GetGroup, write=SetGroup/*, default*/};
	__property int HorzScrollPos = {read=FHorzScrollPos, nodefault};
	__property int HorzScrollMin = {read=FHorzScrollMin, nodefault};
	__property int HorzScrollMax = {read=FHorzScrollMax, nodefault};
	__property int VertScrollPos = {read=FVertScrollPos, nodefault};
	__property int VertScrollMin = {read=FVertScrollMin, nodefault};
	__property int VertScrollMax = {read=FVertScrollMax, nodefault};
	__property int ViewMinUnitNumber = {read=GetViewMinUnitNumber, nodefault};
	__property int ViewMaxUnitNumber = {read=GetViewMaxUnitNumber, nodefault};
	__property int MaxUnitNumber = {read=GetMaxUnitNumber, nodefault};
	__property System::TDateTime ViewMinDateTime = {read=GetViewMinDateTime};
	__property System::TDateTime ViewMaxDateTime = {read=GetViewMaxDateTime};
	__property TGroup* SelectedGroup = {read=FSelectedGroup};
	__property TBands* SelectedBands = {read=GetSelectedBands};
	__property TBands* DragBands = {read=FDragBands};
	__property bool DragSelecting = {read=FDragSelecting, nodefault};
	__property System::Types::TRect DragSelectRect = {read=FDragSelectRect, write=SetDragSelectRect};
	__property bool DragBanding = {read=FDragBanding, nodefault};
	__property bool TrimBanding = {read=FTrimBanding, nodefault};
	__property System::Types::TRect NowhereRect = {read=FNowhereRect};
	
__published:
	__property Align = {default=0};
	__property Anchors = {default=3};
	__property Color = {default=-16777211};
	__property Font;
	__property ParentFont = {default=1};
	__property ShowHint = {default=0};
	__property TabStop = {default=0};
	__property Visible = {default=1};
	__property OnDragOver;
	__property OnDragDrop;
	__property TTimeZoneProperty* TimeZoneProperty = {read=GetTimeZoneProperty, write=SetTimeZoneProperty};
	__property TGroupProperty* GroupProperty = {read=GetGroupProperty, write=SetGroupProperty};
	__property int GroupCount = {read=FGroupCount, write=SetGroupCount, nodefault};
	__property TBandProperty* BandProperty = {read=GetBandProperty, write=SetBandProperty};
	__property TBandDragOverEvent OnBandDragOverEvent = {read=FOnBandDragOverEvent, write=FOnBandDragOverEvent};
	__property TBandDragDropEvent OnBandDragDropEvent = {read=FOnBandDragDropEvent, write=FOnBandDragDropEvent};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMPlanner(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TDragControl : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMPlanner* FPlanner;
	System::Types::TRect __fastcall GetDisplayRect(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	virtual void __fastcall Paint(void);
	DYNAMIC void __fastcall DragOver(System::TObject* Source, int X, int Y, System::Uitypes::TDragState State, bool &Accept);
	__fastcall virtual TDragControl(TWMPlanner* APlanner);
	__fastcall virtual ~TDragControl(void);
	__property TWMPlanner* Planner = {read=FPlanner};
	
public:
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall TDragControl(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TTimeZoneProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMPlanner* FPlanner;
	int FHeight;
	int FSaveHeight;
	int FUnitCount;
	System::TDateTime FDisplayStart;
	System::TDateTime FDisplayEnd;
	TDisplayType FDisplayType;
	int FDisplayLargeUnit;
	int FDisplaySmallUnit;
	int FDelimiterIntervalWidth;
	int FDelimiterDisplayTop;
	int FDelimiterLargeHeight;
	int FDelimiterSmallHeight;
	System::Uitypes::TColor FDelimiterLineColor;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FColorTo;
	bool FSnap;
	Vcl::Graphics::TFont* FFont;
	void __fastcall SetHeight(int Value);
	void __fastcall SetDisplayStart(System::TDateTime Value);
	void __fastcall SetDisplayEnd(System::TDateTime Value);
	void __fastcall SetDisplayType(TDisplayType Value);
	void __fastcall SetDisplayLargeUnit(int Value);
	void __fastcall SetDisplaySmallUnit(int Value);
	void __fastcall SetDelimiterIntervalWidth(int Value);
	void __fastcall SetDelimiterDisplayTop(int Value);
	void __fastcall SetDelimiterLargeHeight(int Value);
	void __fastcall SetDelimiterSmallHeight(int Value);
	void __fastcall SetDelimiterLineColor(System::Uitypes::TColor Value);
	void __fastcall SetColor(System::Uitypes::TColor Value);
	void __fastcall SetColorTo(System::Uitypes::TColor Value);
	void __fastcall SetSnap(bool Value);
	void __fastcall SetFont(Vcl::Graphics::TFont* Value);
	void __fastcall FontChanged(System::TObject* Sender);
	
public:
	__fastcall TTimeZoneProperty(TWMPlanner* APlanner);
	__fastcall virtual ~TTimeZoneProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	void __fastcall CalcUnitCount(void);
	__property TWMPlanner* Planner = {read=FPlanner};
	__property int UnitCount = {read=FUnitCount, nodefault};
	
__published:
	__property int Height = {read=FHeight, write=SetHeight, nodefault};
	__property System::TDateTime DisplayStart = {read=FDisplayStart, write=SetDisplayStart};
	__property System::TDateTime DisplayEnd = {read=FDisplayEnd, write=SetDisplayEnd};
	__property TDisplayType DisplayType = {read=FDisplayType, write=SetDisplayType, nodefault};
	__property int DisplayLargeUnit = {read=FDisplayLargeUnit, write=SetDisplayLargeUnit, nodefault};
	__property int DisplaySmallUnit = {read=FDisplaySmallUnit, write=SetDisplaySmallUnit, nodefault};
	__property int DelimiterIntervalWidth = {read=FDelimiterIntervalWidth, write=SetDelimiterIntervalWidth, nodefault};
	__property int DelimiterDisplayTop = {read=FDelimiterDisplayTop, write=SetDelimiterDisplayTop, nodefault};
	__property int DelimiterLargeHeight = {read=FDelimiterLargeHeight, write=SetDelimiterLargeHeight, nodefault};
	__property int DelimiterSmallHeight = {read=FDelimiterSmallHeight, write=SetDelimiterSmallHeight, nodefault};
	__property System::Uitypes::TColor DelimiterLineColor = {read=FDelimiterLineColor, write=SetDelimiterLineColor, nodefault};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, nodefault};
	__property System::Uitypes::TColor ColorTo = {read=FColorTo, write=SetColorTo, nodefault};
	__property Vcl::Graphics::TFont* Font = {read=FFont, write=SetFont};
	__property bool Snap = {read=FSnap, write=SetSnap, default=1};
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TGroupProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMPlanner* FPlanner;
	int FMinHeight;
	int FMaxHeight;
	int FDefaultHeight;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FSelectedColor;
	Vcl::Graphics::TFont* FFont;
	System::Uitypes::TColor FLineHorzColor;
	System::Uitypes::TColor FLineVertColor;
	void __fastcall SetMinHeight(int Value);
	void __fastcall SetMaxHeight(int Value);
	void __fastcall SetDefaultHeight(int Value);
	void __fastcall SetColor(System::Uitypes::TColor Value);
	void __fastcall SetSelectedColor(System::Uitypes::TColor Value);
	void __fastcall SetFont(Vcl::Graphics::TFont* Value);
	void __fastcall SetLineHorzColor(System::Uitypes::TColor Value);
	void __fastcall SetLineVertColor(System::Uitypes::TColor Value);
	void __fastcall FontChanged(System::TObject* Sender);
	
public:
	__fastcall TGroupProperty(TWMPlanner* APlanner);
	__fastcall virtual ~TGroupProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMPlanner* Planner = {read=FPlanner};
	
__published:
	__property int MinHeight = {read=FMinHeight, write=SetMinHeight, nodefault};
	__property int MaxHeight = {read=FMaxHeight, write=SetMaxHeight, nodefault};
	__property int DefaultHeight = {read=FDefaultHeight, write=SetDefaultHeight, nodefault};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, nodefault};
	__property System::Uitypes::TColor SelectedColor = {read=FSelectedColor, write=SetSelectedColor, nodefault};
	__property Vcl::Graphics::TFont* Font = {read=FFont, write=SetFont};
	__property System::Uitypes::TColor LineHorzColor = {read=FLineHorzColor, write=SetLineHorzColor, nodefault};
	__property System::Uitypes::TColor LineVertColor = {read=FLineVertColor, write=SetLineVertColor, nodefault};
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TBandProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMPlanner* FPlanner;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FSelectedColor;
	Vcl::Graphics::TFont* FFont;
	int FCaptionHeight;
	System::Uitypes::TColor FCaptionColor;
	System::Uitypes::TColor FCaptionSelectedColor;
	Vcl::Graphics::TFont* FCaptionFont;
	void __fastcall SetColor(System::Uitypes::TColor Value);
	void __fastcall SetSelectedColor(System::Uitypes::TColor Value);
	void __fastcall SetFont(Vcl::Graphics::TFont* Value);
	void __fastcall FontChanged(System::TObject* Sender);
	void __fastcall SetCaptionHeight(int Value);
	void __fastcall SetCaptionColor(System::Uitypes::TColor Value);
	void __fastcall SetCaptionSelectedColor(System::Uitypes::TColor Value);
	void __fastcall SetCaptionFont(Vcl::Graphics::TFont* Value);
	void __fastcall CaptionFontChanged(System::TObject* Sender);
	
public:
	__fastcall TBandProperty(TWMPlanner* APlanner);
	__fastcall virtual ~TBandProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMPlanner* Planner = {read=FPlanner};
	
__published:
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, nodefault};
	__property System::Uitypes::TColor SelectedColor = {read=FSelectedColor, write=SetSelectedColor, nodefault};
	__property Vcl::Graphics::TFont* Font = {read=FFont, write=SetFont};
	__property int CaptionHeight = {read=FCaptionHeight, write=SetCaptionHeight, nodefault};
	__property System::Uitypes::TColor CaptionColor = {read=FCaptionColor, write=SetCaptionColor, nodefault};
	__property System::Uitypes::TColor CaptionSelectedColor = {read=FCaptionSelectedColor, write=SetCaptionSelectedColor, nodefault};
	__property Vcl::Graphics::TFont* CaptionFont = {read=FCaptionFont, write=SetCaptionFont};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TBandAttribute : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TBand* FBand;
	System::TDateTime FStartTime;
	System::TDateTime FEndTime;
	System::UnicodeString FCaption;
	System::UnicodeString FTitle;
	bool FCycle;
	TCycleType FCycleType;
	TCycleWeeks FCycleWeeks;
	System::TDateTime FCycleExpireDate;
	void __fastcall SetStartTime(System::TDateTime Value);
	void __fastcall SetEndTime(System::TDateTime Value);
	void __fastcall SetCaption(System::UnicodeString Value);
	void __fastcall SetTitle(System::UnicodeString Value);
	void __fastcall SetCycle(bool Value);
	void __fastcall SetCycleType(TCycleType Value);
	void __fastcall SetCycleWeeks(TCycleWeeks Value);
	void __fastcall SetCycleExpireDate(System::TDateTime Value);
	
public:
	__fastcall TBandAttribute(TBand* ABand);
	__fastcall virtual ~TBandAttribute(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TBand* Band = {read=FBand};
	
__published:
	__property System::TDateTime StartTime = {read=FStartTime, write=SetStartTime};
	__property System::TDateTime EndTime = {read=FEndTime, write=SetEndTime};
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::UnicodeString Title = {read=FTitle, write=SetTitle};
	__property bool Cycle = {read=FCycle, write=SetCycle, nodefault};
	__property TCycleType CycleType = {read=FCycleType, write=SetCycleType, nodefault};
	__property TCycleWeeks CycleWeeks = {read=FCycleWeeks, write=SetCycleWeeks, nodefault};
	__property System::TDateTime CycleExpireDate = {read=FCycleExpireDate, write=SetCycleExpireDate};
};


class PASCALIMPLEMENTATION TTimeZone : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMPlanner* FPlanner;
	TTimeZoneProperty* FTimeZoneProperty;
	bool FClicked;
	System::Types::TRect __fastcall GetDisplayRect(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	void __fastcall DrawTime(void);
	virtual void __fastcall Paint(void);
	
public:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	__fastcall TTimeZone(TWMPlanner* APlanner);
	__fastcall virtual ~TTimeZone(void);
	__property TWMPlanner* Planner = {read=FPlanner};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall TTimeZone(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TGroupPanel : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMPlanner* FPlanner;
	Vcl::Graphics::TBitmap* FCanvasBitmap;
	System::Types::TRect __fastcall GetDisplayRect(void);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMHScroll(Winapi::Messages::TWMScroll &Message);
	HIDESBASE MESSAGE void __fastcall WMVScroll(Winapi::Messages::TWMScroll &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall Paint(void);
	virtual void __fastcall SetBounds(int ALeft, int ATop, int AWidth, int AHeight);
	virtual void __fastcall AdjustGroup(void);
	__fastcall virtual TGroupPanel(TWMPlanner* APlanner);
	__fastcall virtual ~TGroupPanel(void);
	__property TWMPlanner* Planner = {read=FPlanner};
	
public:
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
public:
	/* TWinControl.CreateParented */ inline __fastcall TGroupPanel(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TGroup : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TWMPlanner* FPlanner;
	TGroupPanel* FGroupPanel;
	TGroupProperty* FGroupProperty;
	int FIndex;
	bool FSelected;
	TBands* FBands;
	TBand* FSelectedBand;
	Vcl::Graphics::TBitmap* FCanvasBitmap;
	System::Types::TRect __fastcall GetDisplayRect(void);
	void __fastcall SetSelected(bool Value);
	void __fastcall SetBands(TBands* Value);
	void __fastcall SetSelectedBand(TBand* Value);
	void __fastcall BandSelectedAll(bool Value);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall CMDrag(Vcl::Controls::TCMDrag &Message);
	
protected:
	void __fastcall DrawBand(Vcl::Graphics::TCanvas* ACanvas, TBand* ABand, System::TDateTime AStart, System::TDateTime AEnd)/* overload */;
	void __fastcall DrawBand(Vcl::Graphics::TCanvas* ACanvas, TBand* ABand, int AInUnit, int AOutUnit)/* overload */;
	virtual void __fastcall Paint(void);
	__fastcall virtual TGroup(TGroupPanel* AGroupPanel, int AIndex);
	__fastcall virtual ~TGroup(void);
	__property TWMPlanner* Planner = {read=FPlanner};
	__property TGroupPanel* GroupPanel = {read=FGroupPanel};
	__property TBand* SelectedBand = {read=FSelectedBand, write=SetSelectedBand};
	__property Vcl::Graphics::TBitmap* CanvasBitmap = {read=FCanvasBitmap};
	
public:
	__property int Index = {read=FIndex, nodefault};
	__property bool Selected = {read=FSelected, write=SetSelected, nodefault};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property TBands* Bands = {read=FBands, write=SetBands};
public:
	/* TWinControl.CreateParented */ inline __fastcall TGroup(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TBand : public System::Classes::TCollectionItem
{
	typedef System::Classes::TCollectionItem inherited;
	
private:
	GUID FBandGUID;
	TBandAttribute* FAttribute;
	bool FSelected;
	bool FSelectPossible;
	bool FDragSelect;
	TGroup* FDragSourceGroup;
	TGroup* FDragTargetGroup;
	int FDragTargetIndex;
	TBandDisplays* FDisplays;
	TBandDisplays* FSelectedDisplays;
	TBandDisplays* FDragDisplays;
	TBandAttribute* __fastcall GetAttribute(void);
	System::Types::TRect __fastcall GetDisplayRect(void);
	System::Types::TRect __fastcall GetOrgDisplayRect(void);
	System::Types::TRect __fastcall GetDisplayRectFromTime(System::TDateTime AStart, System::TDateTime AEnd);
	System::Types::TRect __fastcall GetOrgDisplayRectFromTime(System::TDateTime AStart, System::TDateTime AEnd);
	TBandDisplay* __fastcall GetDisplayAt(int X, int Y);
	TBandDisplay* __fastcall GetSelectedDisplayByTime(System::TDateTime AStart, System::TDateTime AEnd);
	void __fastcall SetAttribute(TBandAttribute* Value);
	void __fastcall SetDisplays(TBandDisplays* Value);
	void __fastcall SetSelectedDisplays(TBandDisplays* Value);
	void __fastcall SetDragDisplays(TBandDisplays* Value);
	void __fastcall SetSelected(const bool Value);
	
protected:
	TWMPlanner* __fastcall GetPlanner(void);
	TGroup* __fastcall GetGroup(void);
	virtual void __fastcall SetIndex(int Value);
	
public:
	__fastcall virtual TBand(System::Classes::TCollection* ACollection);
	__fastcall virtual ~TBand(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	void __fastcall DisplayUpdates(void);
	void __fastcall SelectedDisplayUpdates(void);
	void __fastcall DragDisplayUpdates(void);
	int __fastcall GetFirstCycleTime(System::TDateTime &ACycleStart, System::TDateTime &ACycleEnd, System::TDateTime AStart, System::TDateTime AEnd);
	int __fastcall GetNextCycleTime(System::TDateTime &ACycleStart, System::TDateTime &ACycleEnd, System::TDateTime AStart, System::TDateTime AEnd, int ACount = 0x1);
	__property TGroup* DragSourceGroup = {read=FDragSourceGroup, write=FDragSourceGroup};
	__property TGroup* DragTargetGroup = {read=FDragTargetGroup, write=FDragTargetGroup};
	__property int DragTargetIndex = {read=FDragTargetIndex, write=FDragTargetIndex, nodefault};
	__property TWMPlanner* Planner = {read=GetPlanner};
	__property TGroup* Group = {read=GetGroup};
	__property GUID BandGUID = {read=FBandGUID};
	__property TBandAttribute* Attribute = {read=GetAttribute, write=SetAttribute};
	__property bool Selected = {read=FSelected, write=SetSelected, nodefault};
	__property TBandDisplays* Displays = {read=FDisplays, write=SetDisplays};
	__property TBandDisplays* SelectedDisplays = {read=FSelectedDisplays, write=SetSelectedDisplays};
	__property TBandDisplays* DragDisplays = {read=FDragDisplays, write=SetDragDisplays};
	__property System::Types::TRect DisplayRect = {read=GetDisplayRect};
	__property System::Types::TRect OrgDisplayRect = {read=GetOrgDisplayRect};
};

#pragma pack(pop)

typedef System::TMetaClass* TBandClass;

#pragma pack(push,4)
class PASCALIMPLEMENTATION TBands : public System::Classes::TCollection
{
	typedef System::Classes::TCollection inherited;
	
public:
	TBand* operator[](int Index) { return this->Items[Index]; }
	
private:
	TWMPlanner* FPlanner;
	TGroup* FGroup;
	TBand* __fastcall GetBand(int Index);
	void __fastcall SetBand(int Index, TBand* Value);
	
protected:
	DYNAMIC System::Classes::TPersistent* __fastcall GetOwner(void);
	virtual void __fastcall Update(System::Classes::TCollectionItem* Item);
	
public:
	__fastcall TBands(TWMPlanner* APlanner, TGroup* AGroup, TBandClass ABandClass);
	__fastcall virtual ~TBands(void);
	HIDESBASE TBand* __fastcall Add(void)/* overload */;
	HIDESBASE TBand* __fastcall Add(TBandAttribute* AAttribute)/* overload */;
	HIDESBASE void __fastcall Delete(int Index);
	__property TWMPlanner* Planner = {read=FPlanner};
	__property TGroup* Group = {read=FGroup};
	__property TBand* Items[int Index] = {read=GetBand, write=SetBand/*, default*/};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TBandDisplay : public System::Classes::TCollectionItem
{
	typedef System::Classes::TCollectionItem inherited;
	
private:
	TBand* FBand;
	System::TDateTime FDisplayStart;
	System::TDateTime FDisplayEnd;
	System::Types::TRect FDisplayRect;
	void __fastcall SetDisplayStart(const System::TDateTime Value);
	void __fastcall SetDisplayEnd(const System::TDateTime Value);
	void __fastcall SetDisplayRect(const System::Types::TRect &Value);
	
protected:
	TBand* __fastcall GetBand(void);
	virtual void __fastcall SetIndex(int Value);
	
public:
	__fastcall virtual TBandDisplay(System::Classes::TCollection* ACollection);
	__fastcall virtual ~TBandDisplay(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	void __fastcall Update(void);
	__property TBand* Band = {read=GetBand};
	__property System::TDateTime DisplayStart = {read=FDisplayStart, write=SetDisplayStart};
	__property System::TDateTime DisplayEnd = {read=FDisplayEnd, write=SetDisplayEnd};
	__property System::Types::TRect DisplayRect = {read=FDisplayRect, write=SetDisplayRect};
};


typedef System::TMetaClass* TBandDisplayClass;

#pragma pack(push,4)
class PASCALIMPLEMENTATION TBandDisplays : public System::Classes::TCollection
{
	typedef System::Classes::TCollection inherited;
	
public:
	TBandDisplay* operator[](int Index) { return this->Items[Index]; }
	
private:
	TBand* FBand;
	TBandDisplay* __fastcall GetBandDisplay(int Index);
	void __fastcall SetBandDisplay(int Index, TBandDisplay* Value);
	
protected:
	DYNAMIC System::Classes::TPersistent* __fastcall GetOwner(void);
	virtual void __fastcall Update(System::Classes::TCollectionItem* Item);
	
public:
	__fastcall TBandDisplays(TBand* ABand, TBandDisplayClass ABandDisplayClass);
	__fastcall virtual ~TBandDisplays(void);
	HIDESBASE TBandDisplay* __fastcall Add(void)/* overload */;
	HIDESBASE TBandDisplay* __fastcall Add(System::TDateTime AStart, System::TDateTime AEnd)/* overload */;
	HIDESBASE void __fastcall Delete(int Index);
	__property TBand* Band = {read=FBand};
	__property TBandDisplay* Items[int Index] = {read=GetBandDisplay, write=SetBandDisplay/*, default*/};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION THorzScrollThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMPlanner* FPlanner;
	int FScrollTerm;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall THorzScrollThread(TWMPlanner* AOwner, int AScrollTerm);
	__fastcall virtual ~THorzScrollThread(void);
	__property TWMPlanner* Planner = {read=FPlanner};
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 crBandHead = System::Int8(0x65);
static const System::Int8 crBandTail = System::Int8(0x66);
}	/* namespace Wmplanner */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMPLANNER)
using namespace Wmplanner;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmplannerHPP
