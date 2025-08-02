// CodeGear C++Builder
// Copyright (c) 1995, 2017 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMControls.pas' rev: 32.00 (Windows)

#ifndef WmcontrolsHPP
#define WmcontrolsHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <Winapi.Windows.hpp>
#include <Winapi.Messages.hpp>
#include <System.SysUtils.hpp>
#include <System.Classes.hpp>
#include <Vcl.Graphics.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Forms.hpp>
#include <Vcl.Dialogs.hpp>
#include <Vcl.StdCtrls.hpp>
#include <Vcl.ComCtrls.hpp>
#include <Vcl.ExtCtrls.hpp>
#include <Winapi.CommCtrl.hpp>
#include <Vcl.ImgList.hpp>
#include <Winapi.ShellAPI.hpp>
#include <Vcl.Menus.hpp>
#include <Vcl.Themes.hpp>
#include <System.Math.hpp>
#include <WMUtils.hpp>
#include <System.UITypes.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmcontrols
{
//-- forward type declarations -----------------------------------------------
class DELPHICLASS TWMTitleBar;
class DELPHICLASS TWMPanel;
class DELPHICLASS TWMThumbnail;
class DELPHICLASS TWMThumbnailItem;
class DELPHICLASS TWMThumbnailItems;
class DELPHICLASS TWMThumbnailProperty;
class DELPHICLASS TWMThumbnailList;
class DELPHICLASS TWMTestList;
class DELPHICLASS TWMTrayIcon;
struct THistogram;
class DELPHICLASS TWMHistogramGraph;
class DELPHICLASS TWMScrollControl;
class DELPHICLASS TWMScrollProperty;
class DELPHICLASS TWMScrollBox;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TTitlebarType : unsigned char { tbText, tbImage };

typedef void __fastcall (__closure *TSystemMenuClick)(System::TObject* Sender, bool DoubleClicked);

class PASCALIMPLEMENTATION TWMTitleBar : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	Vcl::Forms::TCustomForm* FForm;
	void *FWndProcInstance;
	int FDefProc;
	bool FActive;
	bool FDown;
	bool FMoveEnabled;
	int FOldX;
	int FOldY;
	System::Uitypes::TColor FActiveTextColor;
	System::Uitypes::TColor FInactiveTextColor;
	System::Uitypes::TColor FInactiveBarColor;
	System::Uitypes::TColor FTitlebarColor;
	TTitlebarType FTitlebarType;
	Vcl::Graphics::TPicture* FActiveImage;
	Vcl::Graphics::TPicture* FInactiveImage;
	Vcl::Graphics::TPicture* FSysMenuImage;
	System::Classes::TAlignment FAlignment;
	bool FStyleChanged;
	System::Classes::TNotifyEvent FOnActivate;
	System::Classes::TNotifyEvent FOnDeactivate;
	TSystemMenuClick FOnSystemMenuClick;
	void __fastcall GetFormDecProc(void);
	void __fastcall FormWndProc(Winapi::Messages::TMessage &Message);
	void __fastcall DoNCHitTestMessage(Winapi::Messages::TWMNCHitTest &Message);
	void __fastcall DoActivateMessage(Winapi::Messages::TWMActivate &Message);
	void __fastcall DoMDIActivateMessage(Winapi::Messages::TWMMDIActivate &Message);
	void __fastcall DoActivateAppMessage(Winapi::Messages::TWMActivateApp &Message);
	void __fastcall DoActivation(void);
	void __fastcall DoDeactivation(void);
	void __fastcall SetActiveTextColor(System::Uitypes::TColor Value);
	void __fastcall SetInactiveTextColor(System::Uitypes::TColor Value);
	void __fastcall SetInactiveBarColor(System::Uitypes::TColor Value);
	void __fastcall SetTitlebarColor(System::Uitypes::TColor Value);
	void __fastcall SetTitlebarType(TTitlebarType Value);
	void __fastcall SetActiveImage(Vcl::Graphics::TPicture* Value);
	void __fastcall SetInactiveImage(Vcl::Graphics::TPicture* Value);
	void __fastcall SetSysMenuImage(Vcl::Graphics::TPicture* Value);
	void __fastcall SetAlignment(System::Classes::TAlignment Value);
	MESSAGE void __fastcall CMCustomStyleChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMFontChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMTextChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual void __fastcall Loaded(void);
	virtual void __fastcall Paint(void);
	virtual void __fastcall SetParent(Vcl::Controls::TWinControl* AParent);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	
public:
	__fastcall virtual TWMTitleBar(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMTitleBar(void);
	__property bool Active = {read=FActive, nodefault};
	
__published:
	__property System::Uitypes::TColor ActiveTextColor = {read=FActiveTextColor, write=SetActiveTextColor, nodefault};
	__property System::Uitypes::TColor InactiveTextColor = {read=FInactiveTextColor, write=SetInactiveTextColor, nodefault};
	__property System::Uitypes::TColor InactiveBarColor = {read=FInactiveBarColor, write=SetInactiveBarColor, nodefault};
	__property System::Uitypes::TColor TitlebarColor = {read=FTitlebarColor, write=SetTitlebarColor, nodefault};
	__property TTitlebarType TitlebarType = {read=FTitlebarType, write=SetTitlebarType, default=0};
	__property Vcl::Graphics::TPicture* ActiveImage = {read=FActiveImage, write=SetActiveImage};
	__property Vcl::Graphics::TPicture* InactiveImage = {read=FInactiveImage, write=SetInactiveImage};
	__property Vcl::Graphics::TPicture* SysMenuImage = {read=FSysMenuImage, write=SetSysMenuImage};
	__property Align = {default=0};
	__property System::Classes::TAlignment Alignment = {read=FAlignment, write=SetAlignment, nodefault};
	__property Font;
	__property Caption = {default=0};
	__property Enabled = {default=1};
	__property StyleElements = {default=7};
	__property Visible = {default=1};
	__property bool MoveEnabled = {read=FMoveEnabled, write=FMoveEnabled, default=1};
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property System::Classes::TNotifyEvent OnActivate = {read=FOnActivate, write=FOnActivate};
	__property System::Classes::TNotifyEvent OnDeactivate = {read=FOnDeactivate, write=FOnDeactivate};
	__property TSystemMenuClick OnSystemMenuClick = {read=FOnSystemMenuClick, write=FOnSystemMenuClick};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMTitleBar(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMPanel : public Vcl::Extctrls::TCustomPanel
{
	typedef Vcl::Extctrls::TCustomPanel inherited;
	
private:
	bool FTransparent;
	System::Uitypes::TColor FColorHighlight;
	System::Uitypes::TColor FColorShadow;
	int FBorderSize;
	int FBorderWidth;
	void __fastcall SetBorderSize(int Value);
	HIDESBASE void __fastcall SetBorderWidth(int Value);
	void __fastcall SetColors(int Index, System::Uitypes::TColor Value);
	HIDESBASE MESSAGE void __fastcall CMEnabledChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMTextChanged(Winapi::Messages::TWMNoParams &Message);
	void __fastcall SetTransparent(const bool Value);
	
protected:
	virtual void __fastcall Paint(void);
	
public:
	__fastcall virtual TWMPanel(System::Classes::TComponent* AOwner);
	
__published:
	__property int BorderSize = {read=FBorderSize, write=SetBorderSize, default=1};
	__property int BorderWidth = {read=FBorderWidth, write=SetBorderWidth, default=0};
	__property bool Transparent = {read=FTransparent, write=SetTransparent, default=0};
	__property System::Uitypes::TColor ColorHighLight = {read=FColorHighlight, write=SetColors, index=0, default=8623776};
	__property System::Uitypes::TColor ColorShadow = {read=FColorShadow, write=SetColors, index=1, default=8623776};
	__property Align = {default=0};
	__property Alignment = {default=2};
	__property Anchors = {default=3};
	__property AutoSize = {default=0};
	__property BiDiMode;
	__property Caption = {default=0};
	__property Color = {default=-16777201};
	__property Constraints;
	__property Ctl3D;
	__property UseDockManager = {default=1};
	__property DockSite = {default=0};
	__property DoubleBuffered;
	__property DragCursor = {default=-12};
	__property DragKind = {default=0};
	__property DragMode = {default=0};
	__property Enabled = {default=1};
	__property FullRepaint = {default=1};
	__property Font;
	__property Locked = {default=0};
	__property Padding;
	__property ParentBiDiMode = {default=1};
	__property ParentBackground = {default=1};
	__property ParentColor = {default=0};
	__property ParentCtl3D = {default=1};
	__property ParentDoubleBuffered = {default=1};
	__property ParentFont = {default=1};
	__property ParentShowHint = {default=1};
	__property PopupMenu;
	__property ShowCaption = {default=1};
	__property ShowHint;
	__property TabOrder = {default=-1};
	__property TabStop = {default=0};
	__property Touch;
	__property VerticalAlignment = {default=2};
	__property Visible = {default=1};
	__property StyleElements = {default=7};
	__property OnAlignInsertBefore;
	__property OnAlignPosition;
	__property OnCanResize;
	__property OnClick;
	__property OnConstrainedResize;
	__property OnContextPopup;
	__property OnDockDrop;
	__property OnDockOver;
	__property OnDblClick;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDock;
	__property OnEndDrag;
	__property OnEnter;
	__property OnExit;
	__property OnGesture;
	__property OnGetSiteInfo;
	__property OnMouseActivate;
	__property OnMouseDown;
	__property OnMouseEnter;
	__property OnMouseLeave;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnResize;
	__property OnStartDock;
	__property OnStartDrag;
	__property OnUnDock;
public:
	/* TCustomControl.Destroy */ inline __fastcall virtual ~TWMPanel(void) { }
	
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMPanel(HWND ParentWindow) : Vcl::Extctrls::TCustomPanel(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMThumbnail : public TWMPanel
{
	typedef TWMPanel inherited;
	
private:
	Vcl::Graphics::TPicture* FPicture;
	Vcl::Graphics::TProgressEvent FOnProgress;
	bool FStretch;
	bool FCenter;
	bool FIncrementalDisplay;
	bool FTransparent;
	bool FDrawing;
	bool FProportional;
	System::Classes::TAlignment FAlignment;
	System::UnicodeString FCaption;
	int FBarHeight;
	System::Uitypes::TColor FBarColor;
	System::Uitypes::TColor FBarColorHighLight;
	System::Uitypes::TColor FBarColorShadow;
	Vcl::Graphics::TCanvas* __fastcall GetCanvas(void);
	void __fastcall PictureChanged(System::TObject* Sender);
	void __fastcall SetCenter(bool Value);
	void __fastcall SetPicture(Vcl::Graphics::TPicture* Value);
	void __fastcall SetStretch(bool Value);
	HIDESBASE void __fastcall SetTransparent(bool Value);
	void __fastcall SetProportional(bool Value);
	HIDESBASE void __fastcall SetAlignment(System::Classes::TAlignment Value);
	void __fastcall SetCaption(System::UnicodeString Value);
	void __fastcall SetBarHeight(int Value);
	void __fastcall SetBarColor(System::Uitypes::TColor Value);
	void __fastcall SetBarColorHighLight(System::Uitypes::TColor Value);
	void __fastcall SetBarColorShadow(System::Uitypes::TColor Value);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	
protected:
	virtual bool __fastcall CanAutoSize(int &NewWidth, int &NewHeight);
	System::Types::TRect __fastcall DestRect(void);
	bool __fastcall DoPaletteChange(void);
	DYNAMIC HPALETTE __fastcall GetPalette(void);
	virtual void __fastcall Paint(void);
	DYNAMIC void __fastcall Progress(System::TObject* Sender, Vcl::Graphics::TProgressStage Stage, System::Byte PercentDone, bool RedrawNow, const System::Types::TRect &R, const System::UnicodeString Msg);
	
public:
	__fastcall virtual TWMThumbnail(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMThumbnail(void);
	void __fastcall Lock(void);
	void __fastcall UnLock(void);
	__property Vcl::Graphics::TCanvas* Canvas = {read=GetCanvas};
	
__published:
	__property bool Transparent = {read=FTransparent, write=SetTransparent, default=0};
	__property Font;
	__property Color = {default=-16777201};
	__property ParentColor = {default=0};
	__property Enabled = {default=1};
	__property Visible = {default=1};
	__property ColorHighLight = {index=0, default=8623776};
	__property ColorShadow = {index=1, default=8623776};
	__property Align = {default=0};
	__property Cursor = {default=0};
	__property Hint = {default=0};
	__property ParentShowHint = {default=1};
	__property ShowHint;
	__property PopupMenu;
	__property TabOrder = {default=-1};
	__property TabStop = {default=0};
	__property AutoSize = {default=0};
	__property UseDockManager = {default=1};
	__property Anchors = {default=3};
	__property BiDiMode;
	__property Constraints;
	__property DragKind = {default=0};
	__property DragMode = {default=0};
	__property DragCursor = {default=-12};
	__property ParentBiDiMode = {default=1};
	__property DockSite = {default=0};
	__property OnEndDock;
	__property OnStartDock;
	__property OnCanResize;
	__property OnConstrainedResize;
	__property OnDockDrop;
	__property OnDockOver;
	__property OnGetSiteInfo;
	__property OnUnDock;
	__property OnContextPopup;
	__property OnClick;
	__property OnDblClick;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnEndDrag;
	__property OnEnter;
	__property OnExit;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnResize;
	__property OnStartDrag;
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property int BarHeight = {read=FBarHeight, write=SetBarHeight, nodefault};
	__property System::Uitypes::TColor BarColor = {read=FBarColor, write=SetBarColor, nodefault};
	__property System::Uitypes::TColor BarColorHighLight = {read=FBarColorHighLight, write=SetBarColorHighLight, nodefault};
	__property System::Uitypes::TColor BarColorShadow = {read=FBarColorShadow, write=SetBarColorShadow, nodefault};
	__property ParentFont = {default=1};
	__property System::Classes::TAlignment Alignment = {read=FAlignment, write=SetAlignment, nodefault};
	__property bool Center = {read=FCenter, write=SetCenter, default=0};
	__property bool IncrementalDisplay = {read=FIncrementalDisplay, write=FIncrementalDisplay, default=0};
	__property Vcl::Graphics::TPicture* Picture = {read=FPicture, write=SetPicture};
	__property bool Proportional = {read=FProportional, write=SetProportional, default=0};
	__property bool Stretch = {read=FStretch, write=SetStretch, default=0};
	__property Vcl::Graphics::TProgressEvent OnProgress = {read=FOnProgress, write=FOnProgress};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMThumbnail(HWND ParentWindow) : TWMPanel(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMThumbnailItem : public System::Classes::TCollectionItem
{
	typedef System::Classes::TCollectionItem inherited;
	
private:
	double FSampleTime;
	Vcl::Graphics::TPicture* FPicture;
	int FTag;
	void __fastcall SetSampleTime(const double Value);
	void __fastcall SetPicture(Vcl::Graphics::TPicture* const Value);
	HIDESBASE void __fastcall Changed(void);
	void __fastcall PictureChanged(System::TObject* Sender);
	
public:
	__fastcall virtual TWMThumbnailItem(System::Classes::TCollection* Collection);
	__fastcall virtual ~TWMThumbnailItem(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	
__published:
	__property Vcl::Graphics::TPicture* Picture = {read=FPicture, write=SetPicture};
	__property double SampleTime = {read=FSampleTime, write=SetSampleTime};
	__property int Tag = {read=FTag, write=FTag, nodefault};
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TWMThumbnailItems : public System::Classes::TCollection
{
	typedef System::Classes::TCollection inherited;
	
public:
	TWMThumbnailItem* operator[](int Index) { return this->Items[Index]; }
	
private:
	TWMThumbnailList* FOwner;
	HIDESBASE TWMThumbnailItem* __fastcall GetItem(int Index);
	HIDESBASE void __fastcall SetItem(int Index, TWMThumbnailItem* const Value);
	HIDESBASE void __fastcall Changed(System::TObject* Sender);
	
protected:
	DYNAMIC System::Classes::TPersistent* __fastcall GetOwner(void);
	virtual void __fastcall Update(System::Classes::TCollectionItem* Item);
	void __fastcall AddThumbnail(void);
	void __fastcall RemoveThumbnail(void);
	
public:
	__fastcall TWMThumbnailItems(TWMThumbnailList* AOwner);
	HIDESBASE TWMThumbnailItem* __fastcall Add(void);
	HIDESBASE TWMThumbnailList* __fastcall Owner(void);
	HIDESBASE TWMThumbnailItem* __fastcall Insert(int Index);
	HIDESBASE void __fastcall Delete(int Index);
	__property TWMThumbnailItem* Items[int Index] = {read=GetItem, write=SetItem/*, default*/};
public:
	/* TCollection.Destroy */ inline __fastcall virtual ~TWMThumbnailItems(void) { }
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TWMThumbnailProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMThumbnailList* FControl;
	System::Uitypes::TColor FBarColor;
	System::Uitypes::TColor FBarColorHighLight;
	System::Uitypes::TColor FBarColorShadow;
	System::Uitypes::TColor FColor;
	System::Uitypes::TColor FColorHighLight;
	System::Uitypes::TColor FColorShadow;
	int FLargeWidth;
	int FLargeHeight;
	int FSmallWidth;
	int FSmallHeight;
	void __fastcall SetBarColor(System::Uitypes::TColor Value);
	void __fastcall SetBarColorHighLight(System::Uitypes::TColor Value);
	void __fastcall SetBarColorShadow(System::Uitypes::TColor Value);
	void __fastcall SetColor(System::Uitypes::TColor Value);
	void __fastcall SetColorHighLight(System::Uitypes::TColor Value);
	void __fastcall SetColorShadow(System::Uitypes::TColor Value);
	void __fastcall SetLargeWidth(int Value);
	void __fastcall SetLargeHeight(int Value);
	void __fastcall SetSmallWidth(int Value);
	void __fastcall SetSmallHeight(int Value);
	
protected:
	__fastcall TWMThumbnailProperty(TWMThumbnailList* AControl);
	
private:
	__fastcall virtual ~TWMThumbnailProperty(void);
	
public:
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	
__published:
	__property System::Uitypes::TColor BarColor = {read=FBarColor, write=SetBarColor, nodefault};
	__property System::Uitypes::TColor BarColorHighLight = {read=FBarColorHighLight, write=SetBarColorHighLight, nodefault};
	__property System::Uitypes::TColor BarColorShadow = {read=FBarColorShadow, write=SetBarColorShadow, nodefault};
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, nodefault};
	__property System::Uitypes::TColor ColorHighLight = {read=FColorHighLight, write=SetColorHighLight, nodefault};
	__property System::Uitypes::TColor ColorShadow = {read=FColorShadow, write=SetColorShadow, nodefault};
	__property int LargeWidth = {read=FLargeWidth, write=SetLargeWidth, nodefault};
	__property int LargeHeight = {read=FLargeHeight, write=SetLargeHeight, nodefault};
	__property int SmallWidth = {read=FSmallWidth, write=SetSmallWidth, nodefault};
	__property int SmallHeight = {read=FSmallHeight, write=SetSmallHeight, nodefault};
};

#pragma pack(pop)

enum DECLSPEC_DENUM TWMThumbnailOrientation : unsigned char { toVertical, toHorizontal };

enum DECLSPEC_DENUM TWMThumbnailViewMode : unsigned char { vmThumbLargeIcon, vmThumbSmallIcon, vmThumbList, vmThumbDetail };

class PASCALIMPLEMENTATION TWMThumbnailList : public Vcl::Comctrls::TCustomListView
{
	typedef Vcl::Comctrls::TCustomListView inherited;
	
private:
	TWMThumbnailItems* FThumbnails;
	TWMThumbnailProperty* FThumbnailProperty;
	TWMThumbnailOrientation FOrientation;
	Vcl::Imglist::TCustomImageList* FLargeImages;
	Vcl::Imglist::TCustomImageList* FSmallImages;
	TWMThumbnailViewMode FViewMode;
	int FUpdateCount;
	bool FEraseBkgndFlag;
	double FFrameRate;
	bool FOwnerDraw;
	bool FOwnerData;
	Vcl::Comctrls::TLVCustomDrawItemEvent FOnCustomDrawItem;
	Vcl::Comctrls::TLVOwnerDataEvent FOnData;
	TWMThumbnailProperty* __fastcall GetThumbnailProperty(void);
	void __fastcall SetThumbnailItems(TWMThumbnailItems* const Value);
	void __fastcall SetOrientation(const TWMThumbnailOrientation Value);
	void __fastcall SetThumbnailProperty(TWMThumbnailProperty* const Value);
	void __fastcall SetViewMode(const TWMThumbnailViewMode Value);
	void __fastcall BuildItems(void);
	HIDESBASE MESSAGE void __fastcall WMLButtonDown(Winapi::Messages::TWMMouse &Message);
	HIDESBASE MESSAGE void __fastcall WMLButtonUp(Winapi::Messages::TWMMouse &Message);
	HIDESBASE MESSAGE void __fastcall WMNotify(Winapi::Messages::TWMNotify &Message);
	HIDESBASE MESSAGE void __fastcall WMSize(Winapi::Messages::TWMSize &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMHScroll(Winapi::Messages::TWMScroll &Message);
	HIDESBASE MESSAGE void __fastcall WMVScroll(Winapi::Messages::TWMScroll &Message);
	HIDESBASE MESSAGE void __fastcall WMMouseWheel(Winapi::Messages::TWMMouseWheel &Message);
	
protected:
	HIDESBASE void __fastcall CustomDrawItem(Vcl::Comctrls::TCustomListView* Sender, Vcl::Comctrls::TListItem* Item, Vcl::Comctrls::TCustomDrawState State, bool &DefaultDraw);
	void __fastcall Data(System::TObject* Sender, Vcl::Comctrls::TListItem* Item);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	__property Items;
	
public:
	__fastcall virtual TWMThumbnailList(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMThumbnailList(void);
	virtual void __fastcall Loaded(void);
	void __fastcall BeginUpdate(void);
	void __fastcall EndUpdate(void);
	
__published:
	__property Action;
	__property Align = {default=0};
	__property AllocBy = {default=0};
	__property Anchors = {default=3};
	__property BevelEdges = {default=15};
	__property BevelInner = {index=0, default=2};
	__property BevelOuter = {index=1, default=1};
	__property BevelKind = {default=0};
	__property BevelWidth = {default=1};
	__property BiDiMode;
	__property BorderStyle = {default=1};
	__property BorderWidth = {default=0};
	__property Checkboxes = {default=0};
	__property Color = {default=-16777211};
	__property Columns;
	__property ColumnClick = {default=1};
	__property Constraints;
	__property Ctl3D;
	__property DragCursor = {default=-12};
	__property DragKind = {default=0};
	__property DragMode = {default=0};
	__property double FrameRate = {read=FFrameRate, write=FFrameRate};
	__property Enabled = {default=1};
	__property Font;
	__property FlatScrollBars = {default=0};
	__property FullDrag = {default=0};
	__property GridLines = {default=0};
	__property HotTrack = {default=0};
	__property HotTrackStyles = {default=0};
	__property HoverTime = {default=-1};
	__property MultiSelect = {default=0};
	__property TWMThumbnailOrientation Orientation = {read=FOrientation, write=SetOrientation, nodefault};
	__property RowSelect = {default=0};
	__property ParentBiDiMode = {default=1};
	__property ParentColor = {default=0};
	__property ParentFont = {default=1};
	__property ParentShowHint = {default=1};
	__property PopupMenu;
	__property ShowColumnHeaders = {default=1};
	__property ShowWorkAreas = {default=0};
	__property ShowHint;
	__property SortType = {default=0};
	__property TabOrder = {default=-1};
	__property TabStop = {default=1};
	__property TWMThumbnailProperty* ThumbnailProperty = {read=GetThumbnailProperty, write=SetThumbnailProperty};
	__property TWMThumbnailItems* Thumbnails = {read=FThumbnails, write=SetThumbnailItems};
	__property TWMThumbnailViewMode ViewMode = {read=FViewMode, write=SetViewMode, nodefault};
	__property Visible = {default=1};
	__property OnAdvancedCustomDraw;
	__property OnAdvancedCustomDrawItem;
	__property OnAdvancedCustomDrawSubItem;
	__property OnChange;
	__property OnChanging;
	__property OnClick;
	__property OnColumnClick;
	__property OnColumnDragged;
	__property OnColumnRightClick;
	__property OnCompare;
	__property OnContextPopup;
	__property OnCustomDraw;
	__property Vcl::Comctrls::TLVCustomDrawItemEvent OnCustomDrawItem = {read=FOnCustomDrawItem, write=FOnCustomDrawItem};
	__property OnCustomDrawSubItem;
	__property Vcl::Comctrls::TLVOwnerDataEvent OnData = {read=FOnData, write=FOnData};
	__property OnDataFind;
	__property OnDataHint;
	__property OnDataStateChange;
	__property OnDblClick;
	__property OnDeletion;
	__property OnDrawItem;
	__property OnEdited;
	__property OnEditing;
	__property OnEndDock;
	__property OnEndDrag;
	__property OnEnter;
	__property OnExit;
	__property OnGetImageIndex;
	__property OnGetSubItemImage;
	__property OnDragDrop;
	__property OnDragOver;
	__property OnInfoTip;
	__property OnInsert;
	__property OnKeyDown;
	__property OnKeyPress;
	__property OnKeyUp;
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property OnResize;
	__property OnSelectItem;
	__property OnStartDock;
	__property OnStartDrag;
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMThumbnailList(HWND ParentWindow) : Vcl::Comctrls::TCustomListView(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMTestList : public Vcl::Comctrls::TCustomListView
{
	typedef Vcl::Comctrls::TCustomListView inherited;
	
private:
	HIDESBASE void __fastcall CustomDrawItem(Vcl::Comctrls::TCustomListView* Sender, Vcl::Comctrls::TListItem* Item, Vcl::Comctrls::TCustomDrawState State, bool &DefaultDraw);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	
public:
	__fastcall virtual TWMTestList(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMTestList(void);
	
__published:
	__property Columns;
	__property Items;
	__property LargeImages;
	__property ViewStyle = {default=0};
	__property OnCustomDrawItem;
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMTestList(HWND ParentWindow) : Vcl::Comctrls::TCustomListView(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMTrayIcon : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	_NOTIFYICONDATAW FData;
	Vcl::Graphics::TIcon* FIcon;
	System::UnicodeString FHint;
	Vcl::Menus::TPopupMenu* FPopupMenu;
	bool FClicked;
	System::Classes::TNotifyEvent FOnClick;
	System::Classes::TNotifyEvent FOnDblClick;
	System::Classes::TNotifyEvent FOnMinimize;
	Vcl::Controls::TMouseMoveEvent FOnMouseMove;
	Vcl::Controls::TMouseEvent FOnMouseDown;
	Vcl::Controls::TMouseEvent FOnMouseUp;
	System::Classes::TNotifyEvent FOnRestore;
	void __fastcall IConChanged(System::TObject* Sender);
	
protected:
	virtual void __fastcall SetHint(const System::UnicodeString Value);
	virtual void __fastcall SetIcon(Vcl::Graphics::TIcon* Value);
	void __fastcall AppMinimize(System::TObject* Sender);
	void __fastcall AppRestore(System::TObject* Sender);
	virtual void __fastcall DoMenu(void);
	virtual void __fastcall Click(void);
	virtual void __fastcall DblClick(void);
	virtual void __fastcall EndSession(void);
	virtual void __fastcall DoMouseMove(System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall DoMouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall DoMouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall OnMessage(Winapi::Messages::TMessage &Msg);
	virtual void __fastcall Changed(void);
	__property _NOTIFYICONDATAW Data = {read=FData};
	
public:
	__fastcall virtual TWMTrayIcon(System::Classes::TComponent* Owner);
	__fastcall virtual ~TWMTrayIcon(void);
	virtual void __fastcall Minimize(void);
	virtual void __fastcall Restore(void);
	
__published:
	__property System::UnicodeString Hint = {read=FHint, write=SetHint};
	__property Vcl::Graphics::TIcon* Icon = {read=FIcon, write=SetIcon};
	__property Vcl::Menus::TPopupMenu* PopupMenu = {read=FPopupMenu, write=FPopupMenu};
	__property System::Classes::TNotifyEvent OnClick = {read=FOnClick, write=FOnClick};
	__property System::Classes::TNotifyEvent OnDblClick = {read=FOnDblClick, write=FOnDblClick};
	__property System::Classes::TNotifyEvent OnMinimize = {read=FOnMinimize, write=FOnMinimize};
	__property Vcl::Controls::TMouseMoveEvent OnMouseMove = {read=FOnMouseMove, write=FOnMouseMove};
	__property Vcl::Controls::TMouseEvent OnMouseDown = {read=FOnMouseDown, write=FOnMouseDown};
	__property Vcl::Controls::TMouseEvent OnMouseUp = {read=FOnMouseUp, write=FOnMouseUp};
	__property System::Classes::TNotifyEvent OnRestore = {read=FOnRestore, write=FOnRestore};
};


enum DECLSPEC_DENUM THistogramDrawType : unsigned char { dtLine, dtArea };

enum DECLSPEC_DENUM THistogramDrawKind : unsigned char { hkAll, hkBlue, hkGreen, hkRed, hkLight };

typedef System::Set<THistogramDrawKind, THistogramDrawKind::hkAll, THistogramDrawKind::hkLight> THistogramDrawKinds;

struct DECLSPEC_DRECORD THistogram
{
public:
	System::StaticArray<int, 256> B;
	System::StaticArray<int, 256> G;
	System::StaticArray<int, 256> R;
	System::StaticArray<int, 256> L;
};


typedef THistogram *PHistogram;

class PASCALIMPLEMENTATION TWMHistogramGraph : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	THistogramDrawType FHistogramDrawType;
	THistogramDrawKinds FHistogramDrawKinds;
	THistogram FHistogram;
	int FMaxData;
	void __fastcall SetHistogramDrawType(THistogramDrawType AValue);
	void __fastcall SetHistogramDrawKinds(THistogramDrawKinds AValue);
	void __fastcall SetHistogram(const THistogram &AValue);
	
protected:
	void __fastcall SetMaxData(void);
	virtual void __fastcall Paint(void);
	
public:
	__fastcall virtual TWMHistogramGraph(System::Classes::TComponent* Owner);
	__fastcall virtual ~TWMHistogramGraph(void);
	void __fastcall InitHistogram(void);
	__property THistogramDrawKinds HistogramDrawKinds = {read=FHistogramDrawKinds, write=SetHistogramDrawKinds, nodefault};
	__property THistogramDrawType HistogramDrawType = {read=FHistogramDrawType, write=SetHistogramDrawType, nodefault};
	__property THistogram Histogram = {read=FHistogram, write=SetHistogram};
	__property int MaxData = {read=FMaxData, nodefault};
	
__published:
	__property Color = {default=-16777211};
	__property Anchors = {default=3};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMHistogramGraph(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TWMScrollControl : public Vcl::Controls::TCustomControl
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
	TWMScrollBox* __fastcall GetScrollBox(void);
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
	DYNAMIC void __fastcall MouseMove(System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall MouseUp(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall Paint(void);
	
public:
	__fastcall virtual TWMScrollControl(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMScrollControl(void);
	void __fastcall CalcAutoRange(void);
	void __fastcall UpdateScrollRange(int ADeltaSize = 0x0);
	void __fastcall ScrollByEx(int DeltaX, int DeltaY, bool AInvalidate);
	__property TWMScrollBox* ScrollBox = {read=GetScrollBox};
	__property int ScrollPageSize = {read=FScrollPageSize, nodefault};
	__property int ScrollHeight = {read=FScrollHeight, nodefault};
	__property int ScrollExtra = {read=FScrollExtra, nodefault};
	
__published:
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, default=-16777201};
	__property System::Uitypes::TColor ThumbColor = {read=FThumbColor, write=SetThumbColor, default=12632256};
	__property Vcl::Forms::TScrollBarKind Kind = {read=FKind, write=SetScrollBarKind, default=1};
	__property int Size = {read=FSize, write=SetSize, default=8};
	__property int ScrollRange = {read=FScrollRange, write=SetScrollRange, nodefault};
	__property int ScrollPosition = {read=FScrollPosition, write=SetScrollPosition, nodefault};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMScrollControl(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TWMScrollProperty : public System::Classes::TPersistent
{
	typedef System::Classes::TPersistent inherited;
	
private:
	TWMScrollBox* FScrollBox;
	System::Uitypes::TColor FColor;
	bool FParentColor;
	System::Uitypes::TColor FThumbColor;
	int FSize;
	bool FVertVisible;
	int FVertRange;
	int FVertPosition;
	bool FHorzVisible;
	int FHorzRange;
	int FHorzPosition;
	bool __fastcall IsRangeStored(void);
	void __fastcall SetColor(System::Uitypes::TColor AValue);
	void __fastcall SetParentColor(bool AValue);
	void __fastcall SetThumbColor(const System::Uitypes::TColor AValue);
	void __fastcall SetSize(int AValue);
	void __fastcall SetVertVisible(bool AValue);
	void __fastcall SetVertRange(int AValue);
	void __fastcall SetVertPosition(int AValue);
	void __fastcall SetHorzVisible(bool AValue);
	void __fastcall SetHorzRange(int AValue);
	void __fastcall SetHorzPosition(int AValue);
	
public:
	__fastcall TWMScrollProperty(TWMScrollBox* AOwner);
	__fastcall virtual ~TWMScrollProperty(void);
	virtual void __fastcall Assign(System::Classes::TPersistent* Source);
	__property TWMScrollBox* ScrollBox = {read=FScrollBox};
	
__published:
	__property System::Uitypes::TColor Color = {read=FColor, write=SetColor, default=-16777201};
	__property bool ParentColor = {read=FParentColor, write=SetParentColor, default=1};
	__property System::Uitypes::TColor ThumbColor = {read=FThumbColor, write=SetThumbColor, default=12632256};
	__property int Size = {read=FSize, write=SetSize, default=8};
	__property bool VertVisible = {read=FVertVisible, write=SetVertVisible, default=1};
	__property int VertRange = {read=FVertRange, write=SetVertRange, stored=IsRangeStored, default=0};
	__property int VertPosition = {read=FVertPosition, write=SetVertPosition, default=0};
	__property bool HorzVisible = {read=FHorzVisible, write=SetHorzVisible, default=1};
	__property int HorzRange = {read=FHorzRange, write=SetHorzRange, stored=IsRangeStored, default=0};
	__property int HorzPosition = {read=FHorzPosition, write=SetHorzPosition, default=0};
};

#pragma pack(pop)

class PASCALIMPLEMENTATION TWMScrollBox : public Vcl::Forms::TScrollBox
{
	typedef Vcl::Forms::TScrollBox inherited;
	
private:
	bool FAutoScroll;
	TWMScrollProperty* FScrollProperty;
	TWMScrollControl* FVertScrollControl;
	TWMScrollControl* FHorzScrollControl;
	TWMScrollProperty* __fastcall GetScrollProperty(void);
	HIDESBASE void __fastcall SetAutoScroll(const bool AValue);
	void __fastcall SetScrollProperty(TWMScrollProperty* const AValue);
	void __fastcall CreateMetroScrollers(void);
	void __fastcall DestroyMetroScrollers(void);
	HIDESBASE void __fastcall CalcAutoRange(void);
	void __fastcall UpdateScrollRange(void);
	void __fastcall UpdateScrollControl(void);
	HIDESBASE MESSAGE void __fastcall WMSize(Winapi::Messages::TWMSize &Msg);
	HIDESBASE MESSAGE void __fastcall WMVScroll(Winapi::Messages::TWMScroll &msg);
	HIDESBASE MESSAGE void __fastcall WMHScroll(Winapi::Messages::TWMScroll &msg);
	MESSAGE void __fastcall WMGetDlgCode(Winapi::Messages::TWMNoParams &msg);
	void __fastcall HandleScrollbar(Winapi::Messages::TWMScroll &msg, int bar);
	
protected:
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &params);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	virtual void __fastcall AlignControls(Vcl::Controls::TControl* AControl, System::Types::TRect &ARect);
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	DYNAMIC void __fastcall KeyDown(System::Word &Key, System::Classes::TShiftState Shift);
	
public:
	__fastcall virtual TWMScrollBox(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMScrollBox(void);
	virtual void __fastcall CreateWnd(void);
	virtual void __fastcall DestroyWnd(void);
	DYNAMIC void __fastcall Resize(void);
	__property TWMScrollControl* VertScrollControl = {read=FVertScrollControl};
	__property TWMScrollControl* HorzScrollControl = {read=FHorzScrollControl};
	
__published:
	__property bool AutoScroll = {read=FAutoScroll, write=SetAutoScroll, default=1};
	__property TWMScrollProperty* ScrollProperty = {read=GetScrollProperty, write=SetScrollProperty};
public:
	/* TWinControl.CreateParented */ inline __fastcall TWMScrollBox(HWND ParentWindow) : Vcl::Forms::TScrollBox(ParentWindow) { }
	
};


//-- var, const, procedure ---------------------------------------------------
#define SParentForm L"TWMTitleBar can only be placed on a descndant of a TCustom"\
	L"Form"
#define SNotBarHeight L"BarHeight greater or equal then 0 or smaller then Height"
#define SNotLargeWidth L"ThumbnailProperty LargeWidth greater then 0"
#define SNotLargeHeight L"ThumbnailProperty LargeHeight greater then 0"
#define SNotSmallWidth L"ThumbnailProperty SmallWidth greater then 0"
#define SNotSmallHeight L"ThumbnailProperty SmallHeight greater then 0"
static const System::Word WM_TRAYICON_MESSAGE = System::Word(0x401);
static const System::Word ScrollInitRepeatPause = System::Word(0x190);
static const System::Int8 ScrollRepeatPause = System::Int8(0x64);
static const System::Int8 ScrollDelta = System::Int8(0x8);
static const System::Word WM_REPEATSCROLL = System::Word(0x402);
}	/* namespace Wmcontrols */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMCONTROLS)
using namespace Wmcontrols;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmcontrolsHPP
