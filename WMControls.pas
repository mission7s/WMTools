{$I WMTools.inc}
unit WMControls;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls,
  Winapi.CommCtrl, Vcl.ImgList, Winapi.ShellApi, Vcl.Menus, Vcl.Themes,
  System.Math, WMUtils;

const
 SParentForm = 'TWMTitleBar can only be placed on a descndant of a TCustomForm';
 SNotBarHeight = 'BarHeight greater or equal then 0 or smaller then Height';
 SNotLargeWidth = 'ThumbnailProperty LargeWidth greater then 0';
 SNotLargeHeight = 'ThumbnailProperty LargeHeight greater then 0';
 SNotSmallWidth = 'ThumbnailProperty SmallWidth greater then 0';
 SNotSmallHeight = 'ThumbnailProperty SmallHeight greater then 0';

type
  TTitlebarType = (tbText, tbImage);
  TSystemMenuClick = procedure(Sender: TObject; DoubleClicked: Boolean) of object;
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMTitleBar = class(TCustomControl)
  private
    FForm: TCustomForm;
    FWndProcInstance: Pointer;
    FDefProc: Pointer;
    FActive: Boolean;
    FDown: Boolean;
    FMoveEnabled: Boolean;
    FOldX, FOldY: Integer;
    FActiveTextColor: TColor;
    FInactiveTextColor: TColor;
    FInactiveBarColor: TColor;
    FTitlebarColor: TColor;
    FTitlebarType: TTitlebarType;
    FActiveImage: TPicture;
    FInactiveImage: TPicture;
    FSysMenuImage: TPicture;
    FAlignment: TAlignment;
    FStyleChanged: Boolean;
    FOnActivate: TNotifyEvent;
    FOnDeactivate: TNotifyEvent;
    FOnSystemMenuClick: TSystemMenuClick;
    procedure GetFormDecProc;
    procedure FormWndProc(var Message: TMessage);
    procedure DoNCHitTestMessage(var Message: TWMNCHitTest);
    procedure DoActivateMessage(var Message: TWMActivate);
    procedure DoMDIActivateMessage(var Message: TWMMDIActivate);
    procedure DoActivateAppMessage(var Message: TWMActivateApp);
    procedure DoActivation;
    procedure DoDeactivation;
    procedure SetActiveTextColor(Value: TColor);
    procedure SetInactiveTextColor(Value: TColor);
    procedure SetInactiveBarColor(Value: TColor);
    procedure SetTitlebarColor(Value: TColor);
    procedure SetTitlebarType(Value: TTitlebarType);
    procedure SetActiveImage(Value: TPicture);
    procedure SetInactiveImage(Value: TPicture);
    procedure SetSysMenuImage(Value: TPicture);
    procedure SetAlignment(Value: TAlignment);
    procedure CMCustomStyleChanged(var Message: TMessage); message CM_CUSTOMSTYLECHANGED;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Loaded; override;
    procedure Paint; override;
    procedure SetParent(AParent: TWinControl); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property Active: Boolean read FActive;
  published
    property ActiveTextColor: TColor read FActiveTextColor write SetActiveTextColor;
    property InactiveTextColor: TColor read FInactiveTextColor write SetInactiveTextColor;
    property InactiveBarColor: TColor read FInactiveBarColor write SetInactiveBarColor;
    property TitlebarColor: TColor read FTitlebarColor write SetTitlebarColor;
    property TitlebarType: TTitlebarType read FTitlebarType write SetTitlebarType default tbText;
    property ActiveImage: TPicture read FActiveImage write SetActiveImage;
    property InactiveImage: TPicture read FInactiveImage write SetInactiveImage;
    property SysMenuImage: TPicture read FSysMenuImage write SetSysMenuImage;
    property Align;
    property Alignment: TAlignment read FAlignment write SetAlignment;
    property Font;
    property Caption;
    property Enabled;
    property StyleElements;
    property Visible;
    property MoveEnabled: Boolean read FMoveEnabled write FMoveEnabled default True;

    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnActivate: TNotifyEvent read FOnActivate write FOnActivate;
    property OnDeactivate: TNotifyEvent read FOnDeactivate write FOnDeactivate;
    property OnSystemMenuClick: TSystemMenuClick read FOnSystemMenuClick write FOnSystemMenuClick;
  end;

type
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMPanel = class(TCustomPanel)
  private
    FTransparent: Boolean;
    FColorHighlight: TColor;
    FColorShadow: TColor;
    FBorderSize: Integer;
    FBorderWidth: Integer;

    procedure SetBorderSize(Value: Integer);
    procedure SetBorderWidth(Value: Integer);
    procedure SetColors(Index: Integer; Value: TColor);
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMTextChanged(var Message: TWmNoParams); message CM_TEXTCHANGED;
    procedure SetTransparent(const Value: Boolean);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property BorderSize: Integer read FBorderSize write SetBorderSize default 1;
    property BorderWidth: Integer read FBorderWidth write SetBorderWidth default 0;
    property Transparent: Boolean read FTransparent write SetTransparent default false;
    property ColorHighLight: TColor index 0 read FColorHighlight write SetColors default $008396A0;
    property ColorShadow: TColor index 1 read FColorShadow write SetColors default $008396A0;

    property Align;
    property Alignment;
    property Anchors;
    property AutoSize;
{    property BevelEdges;
    property BevelInner;
    property BevelKind;
    property BevelOuter;
    property BevelWidth; }
    property BiDiMode;
//    property BorderWidth;
//    property BorderStyle;
    property Caption;
    property Color;
    property Constraints;
    property Ctl3D;
    property UseDockManager default True;
    property DockSite;
    property DoubleBuffered;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property FullRepaint;
    property Font;
    property Locked;
    property Padding;
    property ParentBiDiMode;
    property ParentBackground;
    property ParentColor;
    property ParentCtl3D;
    property ParentDoubleBuffered;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowCaption;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Touch;
    property VerticalAlignment;
    property Visible;
    property StyleElements;
    property OnAlignInsertBefore;
    property OnAlignPosition;
    property OnCanResize;
    property OnClick;
    property OnConstrainedResize;
    property OnContextPopup;
    property OnDockDrop;
    property OnDockOver;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnGesture;
    property OnGetSiteInfo;
    property OnMouseActivate;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnStartDock;
    property OnStartDrag;
    property OnUnDock;
  end;

type
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMThumbnail = class(TWMPanel)
  private
    FPicture: TPicture;
    FOnProgress: TProgressEvent;
    FStretch: Boolean;
    FCenter: Boolean;
    FIncrementalDisplay: Boolean;
    FTransparent: Boolean;
    FDrawing: Boolean;
    FProportional: Boolean;

    FAlignment: TAlignment;
//    FBorderStyle: TBorderStyle;
//    FColorHighLight: TColor;
//    FColorShadow: TColor;
    FCaption: String;
    FBarHeight: Integer;
    FBarColor: TColor;
    FBarColorHighLight: TColor;
    FBarColorShadow: TColor;

    function GetCanvas: TCanvas;
    procedure PictureChanged(Sender: TObject);
    procedure SetCenter(Value: Boolean);
    procedure SetPicture(Value: TPicture);
    procedure SetStretch(Value: Boolean);
    procedure SetTransparent(Value: Boolean);
    procedure SetProportional(Value: Boolean);

    procedure SetAlignment(Value: TAlignment);
//    procedure SetBorderStyle(Value: TBorderStyle);
//    procedure SetColorHighLight(Value: TColor);
//    procedure SetColorShadow(Value: TColor);
    procedure SetCaption(Value: String);
    procedure SetBarHeight(Value: Integer);
    procedure SetBarColor(Value: TColor);
    procedure SetBarColorHighLight(Value: TColor);
    procedure SetBarColorShadow(Value: TColor);
//    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    function CanAutoSize(var NewWidth, NewHeight: Integer): Boolean; override;
    function DestRect: TRect;
    function DoPaletteChange: Boolean;
    function GetPalette: HPALETTE; override;
    procedure Paint; override;
    procedure Progress(Sender: TObject; Stage: TProgressStage;
      PercentDone: Byte; RedrawNow: Boolean; const R: TRect; const Msg: string); dynamic;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure Lock;
    procedure UnLock;

    property Canvas: TCanvas read GetCanvas;
  published
    property Transparent: Boolean read FTransparent write SetTransparent default false;
//    property Caption;
    property Font;
    property Color;
    property ParentColor;
    property Enabled;
    property Visible;
    property ColorHighLight;//: TColor index 0 read FColorHighlight write SetColors default $008396A0;
    property ColorShadow;//: TColor index 1 read FColorShadow write SetColors default $008396A0;
    property Align;
//    property Alignment;
    property Cursor;
    property Hint;
    property ParentShowHint;
    property ShowHint;
    property PopupMenu;
    property TabOrder;
    property TabStop;
//   {$IFDEF DFS_DELPHI_4_UP}
    property AutoSize;
    property UseDockManager;
    property Anchors;
    property BiDiMode;
    property Constraints;
    property DragKind;
    property DragMode;
    property DragCursor;
    property ParentBiDiMode;
    property DockSite;
    property OnEndDock;
    property OnStartDock;
    property OnCanResize;
    property OnConstrainedResize;
    property OnDockDrop;
    property OnDockOver;
    property OnGetSiteInfo;
    property OnUnDock;
//   {$ENDIF}
//   {$IFDEF DFS_DELPHI_5_UP}
    property OnContextPopup;
//   {$ENDIF}
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnStartDrag;

//    property Anchors;
//    property AutoSize;

//    property BorderStyle;
//    property BorderStyle: TBorderStyle read FBorderStyle write SetBorderStyle default bsSingle;
//    property ColorHighLight: TColor read FColorHighLight write SetColorHighLight;
//    property ColorShadow: TColor read FColorShadow write SetColorShadow;
    property Caption: String read FCaption write SetCaption;
    property BarHeight: Integer read FBarHeight write SetBarHeight;
    property BarColor: TColor read FBarColor write SetBarColor;
    property BarColorHighLight: TColor read FBarColorHighLight write SetBarColorHighLight;
    property BarColorShadow: TColor read FBarColorShadow write SetBarColorShadow;
//    property Font;
    property ParentFont;
//    property Color;
//    property ParentColor;
    property Alignment: TAlignment read FAlignment write SetAlignment;

    property Center: Boolean read FCenter write SetCenter default False;
//    property Constraints;
//    property DragCursor;
//    property DragKind;
//    property DragMode;
//    property Enabled;
    property IncrementalDisplay: Boolean read FIncrementalDisplay write FIncrementalDisplay default False;
//    property ParentShowHint;
    property Picture: TPicture read FPicture write SetPicture;
//    property PopupMenu;
    property Proportional: Boolean read FProportional write SetProportional default false;
//    property ShowHint;
    property Stretch: Boolean read FStretch write SetStretch default False;
//    property Transparent: Boolean read FTransparent write SetTransparent default False;
//    property Visible;
//    property OnClick;
//    property OnContextPopup;
//    property OnDblClick;
//    property OnDragDrop;
//    property OnDragOver;
//    property OnEndDock;
//    property OnEndDrag;
//    property OnMouseDown;
//    property OnMouseMove;
//    property OnMouseUp;
    property OnProgress: TProgressEvent read FOnProgress write FOnProgress;
//    property OnStartDock;
//    property OnStartDrag;
  end;

type
  TWMThumbnailList = class;

  TWMThumbnailItem = class(TCollectionItem)
  private
    FSampleTime: Double;
    FPicture: TPicture;
    FTag: Integer;
    procedure SetSampleTime(const Value: Double);
    procedure SetPicture(const Value: TPicture);
    procedure Changed;
    procedure PictureChanged(Sender: TObject);
  protected
  public
    constructor Create(Collection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Picture: TPicture read FPicture write SetPicture;
    property SampleTime: Double read FSampleTime write SetSampleTime;
    property Tag: Integer read FTag write FTag;
  end;

  TWMThumbnailItems = class(TCollection)
  private
    FOwner: TWMThumbnailList;
    function GetItem(Index: Integer): TWMThumbnailItem;
    procedure SetItem(Index: Integer; const Value: TWMThumbnailItem);
    procedure Changed(Sender: TObject);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
    procedure AddThumbnail;//(Bitmap: TBitmap;
    procedure RemoveThumbnail;
  public
    constructor Create(AOwner: TWMThumbnailList);
    function Add: TWMThumbnailItem;
    function Owner: TWMThumbnailList;
    function Insert(Index: Integer): TWMThumbnailItem;
    procedure Delete(Index: Integer);
    property Items[Index: Integer]: TWMThumbnailItem read GetItem write SetItem; default;
  end;

  TWMThumbnailProperty = class(TPersistent)
  private
    FControl: TWMThumbnailList;

    FBarColor: TColor;
    FBarColorHighLight: TColor;
    FBarColorShadow: TColor;
    FColor: TColor;
    FColorHighLight: TColor;
    FColorShadow: TColor;
    FLargeWidth: Integer;
    FLargeHeight: Integer;
    FSmallWidth: Integer;
    FSmallHeight: Integer;

    procedure SetBarColor(Value: TColor);
    procedure SetBarColorHighLight(Value: TColor);
    procedure SetBarColorShadow(Value: TColor);
    procedure SetColor(Value: TColor);
    procedure SetColorHighLight(Value: TColor);
    procedure SetColorShadow(Value: TColor);
    procedure SetLargeWidth(Value: Integer);
    procedure SetLargeHeight(Value: Integer);
    procedure SetSmallWidth(Value: Integer);
    procedure SetSmallHeight(Value: Integer);
    constructor Create(AControl: TWMThumbnailList);
    destructor Destroy; override;
  public
    procedure Assign(Source: TPersistent); override;
  published
    property BarColor: TColor read FBarColor write SetBarColor;
    property BarColorHighLight: TColor read FBarColorHighLight write SetBarColorHighLight;
    property BarColorShadow: TColor read FBarColorShadow write SetBarColorShadow;
    property Color: TColor read FColor write SetColor;
    property ColorHighLight: TColor read FColorHighLight write SetColorHighLight;
    property ColorShadow: TColor read FColorShadow write SetColorShadow;
    property LargeWidth: Integer read FLargeWidth write SetLargeWidth;
    property LargeHeight: Integer read FLargeHeight write SetLargeHeight;
    property SmallWidth: Integer read FSmallWidth write SetSmallWidth;
    property SmallHeight: Integer read FSmallHeight write SetSmallHeight;
  end;

  TWMThumbnailOrientation = (toVertical, toHorizontal);
  TWMThumbnailViewMode = (vmThumbLargeIcon, vmThumbSmallIcon, vmThumbList, vmThumbDetail);

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMThumbnailList = class(TCustomListView)
  private
    FThumbnails: TWMThumbnailItems;
    FThumbnailProperty: TWMThumbnailProperty;
    FOrientation: TWMThumbnailOrientation;

    FLargeImages: TCustomImageList;
    FSmallImages: TCustomImageList;

    FViewMode: TWMThumbnailViewMode;
    FUpdateCount: Integer;

    FEraseBkgndFlag: Boolean;
    FFrameRate: Double;

    FOwnerDraw: Boolean;
    FOwnerData: Boolean;
    FOnCustomDrawItem: TLVCustomDrawItemEvent;
    FOnData: TLVOwnerDataEvent;


//    FCtrlSelected: Boolean;


    function GetThumbnailProperty: TWMThumbnailProperty;
    procedure SetThumbnailItems(const Value: TWMThumbnailItems);
    procedure SetOrientation(const Value: TWMThumbnailOrientation);
    procedure SetThumbnailProperty(const Value: TWMThumbnailProperty);
    procedure SetViewMode(const Value: TWMThumbnailViewMode);

    procedure BuildItems;

//    procedure WMNCHitTest(var Message: TMessage); message WM_NCHITTEST;
//    procedure CMCtl3DChanged(var Message: TMessage); message CM_CTL3DCHANGED;

//    procedure CNDrawItem(var Message: TWMDrawItem); message CN_DRAWITEM;
    procedure WMLButtonDown(var Message: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMLButtonUp(var Message: TWMLButtonUp); message WM_LBUTTONUP;
    procedure WMNotify(var Message: TWMNotify); message WM_NOTIFY;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
  protected
//    function CustomDraw(const ARect: TRect; Stage: TCustomDrawStage): Boolean; override;
    procedure CustomDrawItem(Sender: TCustomListView;
                             Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);

    procedure Data(Sender: TObject; Item: TListItem);

//    procedure DrawItem(Item: TListItem; Rect: TRect; State: TOwnerDrawState); override;
    procedure CreateParams(var Params: TCreateParams); override;

    property Items;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Loaded; override;
    procedure BeginUpdate;
    procedure EndUpdate;
  published
    property Action;
    property Align;
    property AllocBy;
    property Anchors;
    property BevelEdges;
    property BevelInner;
    property BevelOuter;
    property BevelKind default bkNone;
    property BevelWidth;
    property BiDiMode;
    property BorderStyle;
    property BorderWidth;
    property Checkboxes;
    property Color;
    property Columns;
    property ColumnClick;
    property Constraints;
    property Ctl3D;
    property DragCursor;
    property DragKind;
    property DragMode;
    property FrameRate: Double read FFrameRate write FFrameRate;
    property Enabled;
    property Font;
    property FlatScrollBars;
    property FullDrag;
    property GridLines;
//    property HideSelection;
    property HotTrack;
    property HotTrackStyles;
    property HoverTime;
//    property IconOptions;
//    property Items;
//    property LargeImages;
    property MultiSelect;
    property Orientation: TWMThumbnailOrientation read FOrientation write SetOrientation;
//    property OwnerData;
//    property OwnerDraw;
//    property ReadOnly default False;
    property RowSelect;
    property ParentBiDiMode;
    property ParentColor default False;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowColumnHeaders;
    property ShowWorkAreas;
    property ShowHint;
//    property SmallImages;
    property SortType;
//    property StateImages;
    property TabOrder;
    property TabStop default True;
    property ThumbnailProperty: TWMThumbnailProperty read GetThumbnailProperty write SetThumbnailProperty;
    property Thumbnails: TWMThumbnailItems read FThumbnails write SetThumbnailItems;
//    property ViewStyle;
    property ViewMode: TWMThumbnailViewMode read FViewMode write SetViewMode;
    property Visible;
    property OnAdvancedCustomDraw;
    property OnAdvancedCustomDrawItem;
    property OnAdvancedCustomDrawSubItem;
    property OnChange;
    property OnChanging;
    property OnClick;
    property OnColumnClick;
    property OnColumnDragged;
    property OnColumnRightClick;
    property OnCompare;
    property OnContextPopup;
    property OnCustomDraw;
//    property OnCustomDrawItem;
    property OnCustomDrawItem: TLVCustomDrawItemEvent read FOnCustomDrawItem write FOnCustomDrawItem;
    property OnCustomDrawSubItem;
//    property OnData;
    property OnData: TLVOwnerDataEvent read FOnData write FOnData;
    property OnDataFind;
    property OnDataHint;
    property OnDataStateChange;
    property OnDblClick;
    property OnDeletion;
    property OnDrawItem;
    property OnEdited;
    property OnEditing;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnGetImageIndex;
    property OnGetSubItemImage;
    property OnDragDrop;
    property OnDragOver;
    property OnInfoTip;
    property OnInsert;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnSelectItem;
    property OnStartDock;
    property OnStartDrag;
  end;

type
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMTestList = class(TCustomListView)
  private
    procedure CustomDrawItem(Sender: TCustomListView;
                             Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Columns;
    property Items;
    property LargeImages;
    property ViewStyle;
    property OnCustomDrawItem;
  end;

{ This message is sent to the special, hidden window for shell
  notification messages. Only derived classes might need to
  know about it. }
const
  WM_TRAYICON_MESSAGE = WM_USER + 1;

type
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMTrayIcon = class(TComponent)
  private
    FData: TNotifyIconData;
    FIcon: TIcon;
    FHint: String;
    FPopupMenu: TPopupMenu;
    FClicked: Boolean;
    FOnClick: TNotifyEvent;
    FOnDblClick: TNotifyEvent;
    FOnMinimize: TNotifyEvent;
    FOnMouseMove: TMouseMoveEvent;
    FOnMouseDown: TMouseEvent;
    FOnMouseUp: TMouseEvent;
    FOnRestore: TNotifyEvent;

    procedure IConChanged(Sender: TObject);
  protected
    procedure SetHint(const Value: String); virtual;
    procedure SetIcon(Value: TIcon); virtual;
    procedure AppMinimize(Sender: TObject);
    procedure AppRestore(Sender: TObject);
    procedure DoMenu; virtual;
    procedure Click; virtual;
    procedure DblClick; virtual;
    procedure EndSession; virtual;
    procedure DoMouseMove(Shift: TShiftState; X, Y: Integer); virtual;
    procedure DoMouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); virtual;
    procedure DoMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); virtual;
    procedure OnMessage(var Msg: TMessage); virtual;
    procedure Changed; virtual;
    property Data: TNotifyIconData read FData;
  public
    constructor Create(Owner: TComponent); override;
    destructor Destroy; override;
    procedure Minimize; virtual;
    procedure Restore; virtual;
  published
    property Hint: String read FHint write SetHint;
    property Icon: TIcon read FIcon write SetIcon;
    property PopupMenu: TPopupMenu read FPopupMenu write FPopupMenu;
    property OnClick: TNotifyEvent read FOnClick write FOnClick;
    property OnDblClick: TNotifyEvent read fOnDblClick write fOnDblClick;
    property OnMinimize: TNotifyEvent read fOnMinimize write fOnMinimize;
    property OnMouseMove: TMouseMoveEvent read FOnMouseMove write FOnMouseMove;
    property OnMouseDown: TMouseEvent read FOnMouseDown write FOnMouseDown;
    property OnMouseUp: TMouseEvent read FOnMouseUp write FOnMouseUp;
    property OnRestore: TNotifyEvent read FOnRestore write FOnRestore;
  end;

type
  THistogramDrawType = (dtLine, dtArea);

  THistogramDrawKind = (hkAll, hkBlue, hkGreen, hkRed, hkLight);
  THistogramDrawKinds = set of THistogramDrawKind;

  THistogram = record
    B: array[0..255] of Integer;
    G: array[0..255] of Integer;
    R: array[0..255] of Integer;
    L: array[0..255] of Integer;
  end;
  PHistogram = ^THistogram;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMHistogramGraph = class(TCustomControl)
  private
    FHistogramDrawType: THistogramDrawType;
    FHistogramDrawKinds: THistogramDrawKinds;
    FHistogram: THistogram;
    FMaxData: Integer;

    procedure SetHistogramDrawType(AValue: THistogramDrawType);
    procedure SetHistogramDrawKinds(AValue: THistogramDrawKinds);
    procedure SetHistogram(AValue: THistogram);
  protected
    procedure SetMaxData;
    procedure Paint; override;
  public
    constructor Create(Owner: TComponent); override;
    destructor Destroy; override;

    procedure InitHistogram;

    property HistogramDrawKinds: THistogramDrawKinds read FHistogramDrawKinds write SetHistogramDrawKinds;
    property HistogramDrawType: THistogramDrawType read FHistogramDrawType write SetHistogramDrawType;
    property Histogram: THistogram read FHistogram write SetHistogram;
    property MaxData: Integer read FMaxData;
  published
    property Color;
    property Anchors;
  end;

const
  ScrollInitRepeatPause = 400;  { pause before repeat timer (ms) }
  ScrollRepeatPause     = 100;  { pause before hint window displays (ms)}
  ScrollDelta           = 6;

  WM_REPEATSCROLL = WM_USER + 2;

type
  TWMScrollBox = class;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMScrollControl = class(TCustomControl)
  private
    FKind: TScrollBarKind;

    FColor: TColor;
    FThumbColor: TColor;
    FSize: Integer;
    FDeltaSize: Integer;

    FDownOnScroller: Boolean;
    FDownPos: integer;
    FDownScrollPos: Integer;

    FDownOnClient: Boolean;
    FRepeatTimer: TTimer;

    FCalcRange: Integer;
    FScrollHeight: Integer;
    FScrollRange: Integer;
    FScrollExtra: Integer;
    FScrollPosition: Integer;
    FScrollPageSize: Integer;

    function GetScrollBox: TWMScrollBox;

    procedure SetColor(const AValue: TColor);
    procedure SetThumbColor(const AValue: TColor);
    procedure SetScrollBarKind(const AValue: TScrollBarKind);
    procedure SetSize(const AValue: Integer);
    procedure SetScrollRange(const AValue: Integer);
    procedure SetScrollPosition(AValue: Integer);

    procedure TimerExpired(Sender: TObject);
    procedure WMRepeatScroll(var Message: TMessage); message WM_REPEATSCROLL;

    procedure WMEraseBkgnd(var Message: TWmEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  protected
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer); override;
    procedure MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure CalcAutoRange;
    procedure UpdateScrollRange(ADeltaSize: Integer = 0);
    procedure ScrollByEx(DeltaX, DeltaY: Integer; AInvalidate: boolean);

    property ScrollBox: TWMScrollBox read GetScrollBox;
    property ScrollPageSize: Integer read FScrollPageSize;
    property ScrollHeight: Integer read FScrollHeight;
    property ScrollExtra: Integer read FScrollExtra;
  published
    property Color: TColor read FColor write SetColor default clBtnFace;
    property ThumbColor: TColor read FThumbColor write SetThumbColor default clSilver;
    property Kind: TScrollBarKind read FKind write SetScrollBarKind default sbVertical;
    property Size: Integer read FSize write SetSize default ScrollDelta;
    property ScrollRange: Integer read FScrollRange write SetScrollRange;
    property ScrollPosition: Integer read FScrollPosition write SetScrollPosition;
  end;

  TWMScrollProperty = class(TPersistent)
  private
    FScrollBox: TWMScrollBox;

    FColor: TColor;
    FParentColor: Boolean;
    FThumbColor: TColor;
    FSize: Integer;

    FVertVisible: Boolean;
    FVertRange: Integer;
    FVertPosition: Integer;

    FHorzVisible: Boolean;
    FHorzRange: Integer;
    FHorzPosition: Integer;

    function IsRangeStored: Boolean;

    procedure SetColor(AValue: TColor);
    procedure SetParentColor(AValue: Boolean);
    procedure SetThumbColor(const AValue: TColor);
    procedure SetSize(AValue: Integer);

    procedure SetVertVisible(AValue: Boolean);
    procedure SetVertRange(AValue: Integer);
    procedure SetVertPosition(AValue: Integer);

    procedure SetHorzVisible(AValue: Boolean);
    procedure SetHorzRange(AValue: Integer);
    procedure SetHorzPosition(AValue: Integer);
  public
    constructor Create(AOwner: TWMScrollBox);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property ScrollBox: TWMScrollBox read FScrollBox;
  published
    property Color: TColor read FColor write SetColor default clBtnface;
    property ParentColor: Boolean read FParentColor write SetParentColor default True;
    property ThumbColor: TColor read FThumbColor write SetThumbColor default clSilver;
    property Size: Integer read FSize write SetSize default ScrollDelta;

    property VertVisible: Boolean read FVertVisible write SetVertVisible default True;
    property VertRange: Integer read FVertRange write SetVertRange stored IsRangeStored default 0;
    property VertPosition: Integer read FVertPosition write SetVertPosition default 0;

    property HorzVisible: Boolean read FHorzVisible write SetHorzVisible default True;
    property HorzRange: Integer read FHorzRange write SetHorzRange stored IsRangeStored default 0;
    property HorzPosition: Integer read FHorzPosition write SetHorzPosition default 0;
  end;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMScrollBox = class(TScrollBox)
  private
    FAutoScroll: Boolean;
    FScrollProperty: TWMScrollProperty;

    FVertScrollControl: TWMScrollControl;
    FHorzScrollControl: TWMScrollControl;

    function GetScrollProperty: TWMScrollProperty;

    procedure SetAutoScroll(const AValue: Boolean);
    procedure SetScrollProperty(const AValue: TWMScrollProperty);

    procedure CreateMetroScrollers;
    procedure DestroyMetroScrollers;

    procedure CalcAutoRange;
    procedure UpdateScrollRange;
    procedure UpdateScrollControl;
//    procedure ScrollByEx(DeltaX, DeltaY: Integer; Invalidate: boolean);

    procedure WMSize(var Msg: TWMSize); message WM_SIZE;

    procedure WMVScroll(var msg: TWMSCROLL); message WM_VSCROLL;
    procedure WMHScroll(var msg: TWMSCROLL); message WM_HSCROLL;
    procedure WMGetDlgCode(var msg: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure HandleScrollbar(var msg: TWMSCROLL; bar: Integer);
  protected
    procedure CreateParams(var params: TCreateParams); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure AlignControls(AControl: TControl; var ARect: TRect); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure CreateWnd; override;
    procedure DestroyWnd; override;

    procedure Resize; override;

    property VertScrollControl: TWMScrollControl read FVertScrollControl;
    property HorzScrollControl: TWMScrollControl read FHorzScrollControl;
  published
    property AutoScroll: Boolean read FAutoScroll write SetAutoScroll default True;
    property ScrollProperty: TWMScrollProperty read GetScrollProperty write SetScrollProperty;
  end;

implementation

uses Consts, StrUtils;

constructor TWMTestList.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if not Assigned(OnCustomDrawItem) then OnCustomDrawItem := CustomDrawItem;
end;

destructor TWMTestList.Destroy;
begin
  OnCustomDrawItem := nil;
  inherited;
end;

procedure TWMTestList.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  Params.Style := Params.Style or LVS_OWNERDRAWFIXED;
end;

procedure TWMTestList.CustomDrawItem(Sender: TCustomListView;
                      Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
var
  R: TRect;
begin
//  DefaultDraw := False;
{  TCustomDrawState = set of (cdsSelected, cdsGrayed, cdsDisabled, cdsChecked,
    cdsFocused, cdsDefault, cdsHot, cdsMarked, cdsIndeterminate); }
  R := Item.DisplayRect(drIcon);
  Canvas.Pen.Color := clBlack;
  Canvas.Rectangle(R);
  Item.Caption := IntToStr(R.Right - R.Left) + ' : ' + IntToStr(R.Bottom - R.Top);
  R := Item.DisplayRect(drLabel);
  Canvas.Pen.Color := clRed;
  Canvas.Rectangle(R);
  Canvas.Font.Color := clBlack;
//  Canvas.TextOut(R.Left, R.Top, IntToStr(R.Bottom - R.Top));
end;

{ TWMTitleBar }

constructor TWMTitleBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FActiveImage := TPicture.Create;
  FInactiveImage := TPicture.Create;
  FSysMenuImage := TPicture.Create;
  FMoveEnabled := True;
  FStyleChanged := False;

  Width := 100;
  Height := 19;
  ControlStyle := ControlStyle + [csAcceptsControls];
//  TitlebarColor := ecCaptionBackground;
  TitlebarColor := clBlack;
//  ActiveTextColor := ecActiveCaption;
  ActiveTextColor := clWhite;
//  InactiveTextColor := ecInactiveCaption;
  InactiveTextColor := TColor($00829AA2);
  InactiveBarColor := clSilver;
  if csDesigning in ComponentState then
  begin
    FActive := True;
  end;
end;

destructor TWMTitleBar.Destroy;
begin
  FActiveImage.Free;
  FInactiveImage.Free;
  FSysMenuImage.Free;
  inherited Destroy;
end;

procedure TWMTitleBar.Loaded;
var
  Wnd: HWND;
begin
  inherited Loaded;
  GetFormDecProc;
end;

procedure TWMTitleBar.GetFormDecProc;
var
  Wnd: HWND;
begin
  if not (csDesigning in ComponentState) and (FForm <> nil) then
  begin
    if FForm <> nil then
    begin
      Wnd := FForm.Handle;
      FWndProcInstance := MakeObjectInstance(FormWndProc);
      FDefProc := Pointer(GetWindowLong(Wnd, GWL_WNDPROC));
      SetWindowLong(Wnd, GWL_WNDPROC, LONG_PTR(FWndProcInstance));
    end;
  end;
end;

procedure TWMTitleBar.FormWndProc(var Message: TMessage);
begin
  case Message.Msg of
{    WM_NCHITTEST: begin
      DoNCHitTestMessage(TWMNCHitTest(Message));
//      exit;
      end; }
    WM_SYSCOMMAND : if Message.WParam = $F012 then FDown := False;
{    WM_MOVE:
      begin
        // XP에서 윈도우에 스크롤이 포함된 콘틀롤이 있을 경우 스크롤이 반응하지 못하는 버그 임
        ShowWindow(FForm.Handle, SW_HIDE);
        ShowWindow(FForm.Handle, SW_SHOW);
      end; }
    WM_ACTIVATE: DoActivateMessage(TWMActivate(Message));
    WM_MDIACTIVATE: DoMDIActivateMessage(TWMMDIActivate(Message));
    WM_ACTIVATEAPP: DoActivateAppMessage(TWMActivateApp(Message));
    CM_CUSTOMSTYLECHANGED:
    begin
      FStyleChanged := True;

      Message.Result := CallWindowProc(FDefProc, FForm.Handle, Message.Msg, Message.WParam, Message.LParam);
      GetFormDecProc;
      exit;
    end;
  end;
  Message.Result := CallWindowProc(FDefProc, FForm.Handle, Message.Msg, Message.WParam, Message.LParam);
end;

procedure TWMTitleBar.DoNCHitTestMessage(var Message: TWMNCHitTest);
const
  BorderSize = 4;
var
  P: TPoint;
begin
  P := Point(Message.XPos, Message.YPos);
  P := ScreenToClient(P);

  if (P.X < BorderSize) and (P.Y < BorderSize) then
    Message.Result := htTopLeft
  else if (P.X > FForm.Width - BorderSize) and (P.Y < BorderSize) then
    Message.Result := htTopRight
  else if (P.X > FForm.Width - BorderSize) and (P.Y > FForm.Height - BorderSize) then
    Message.Result := htBottomRight
  else if (P.X < BorderSize) and (P.Y > FForm.Height - BorderSize) then
    Message.Result := htBottomLeft
  else if (P.X < BorderSize) then
    Message.Result := htLeft
  else if (P.Y < BorderSize) then
    Message.Result := htTop
  else if (P.X > FForm.Width - BorderSize) then
    Message.Result := htRight
  else if (P.Y > FForm.Height - BorderSize) then
    Message.Result := htBottom;
end;

procedure TWMTitleBar.DoActivateMessage(var Message: TWMActivate);
begin
  case Message.Active of
    WA_ACTIVE: DoActivation;
    WA_CLICKACTIVE: DoActivation;
    WA_INACTIVE: DoDeactivation;
  end;
end;

procedure TWMTitleBar.DoMDIActivateMessage(var Message: TWMMDIActivate);
begin
  if Message.ActiveWnd = FForm.Handle then DoActivation
  else if Message.DeactiveWnd = FForm.Handle then DoDeactivation
  else DoDeactivation;
end;

procedure TWMTitleBar.DoActivateAppMessage(var Message: TWMActivateApp);
var
  ChildHandle: THandle;
begin
  if TForm(FForm).ActiveMDIChild <> nil then
  begin
    ChildHandle := TForm(FForm).ActiveMDIChild.Handle;
    if Message.Active then
      SendMessage(ChildHandle, WM_MDIACTIVATE, 0, ChildHandle)
    else SendMessage(ChildHandle, WM_MDIACTIVATE, ChildHandle, 0);
  end;
end;

procedure TWMTitleBar.DoActivation;
begin
  FActive := True;
//  Invalidate;
  Repaint;
  if Assigned(FOnActivate) then FOnActivate(Self);
end;

procedure TWMTitleBar.DoDeactivation;
begin
  if (FStyleChanged) then
  begin
    FStyleChanged := False;
  end
  else
  begin
    FActive := False;
  //  Invalidate;
    Repaint;
  end;
  if Assigned(FOnDeactivate) then FOnDeactivate(Self);
end;

procedure TWMTitleBar.Paint;
var
  CaptionRect, TextRect: TRect;
  LColor: TColor;
  LStyle: TCustomStyleServices;
  LDetails: TThemedElementDetails;
  BaseActiveBarColor, BaseInActiveBarColor: TColor;
  BaseActiveTextColor, BaseInActiveTextColor: TColor;


  BaseBarColor, BaseTextColor: TColor;

  iCaptionWidth, iCaptionHeight, iX, iY: Integer;
  TextBounds: TRect;
  Format: UINT;
begin
  LStyle := StyleServices;

{  CaptionRect := ClientRect;
  LDetails := LStyle.GetElementDetails(twCaptionActive);
  LStyle.DrawElement(Canvas.Handle, LDetails, CaptionRect);
  TextRect := CaptionRect;

            InflateRect(TextRect, -2, -2);
  LStyle.DrawText(Canvas.Handle, LDetails, Caption, TextRect, [tfLeft, tfSingleLine, tfVerticalCenter]);
  exit; }


  case FActive of
    True:
    begin
      BaseBarColor := FTitlebarColor;
      if (LStyle.Enabled) and (not LStyle.IsSystemStyle) and (seClient in StyleElements) then
        BaseBarColor := LStyle.GetSystemColor(clActiveCaption);

      BaseTextColor := FActiveTextColor;
      if (LStyle.Enabled) and (not LStyle.IsSystemStyle) and (seFont in StyleElements) then
      begin
        LDetails := LStyle.GetElementDetails(twCaptionActive);
        if LStyle.GetElementColor(LDetails, ecTextColor, LColor) and (LColor <> clNone) then
          BaseTextColor := LColor;
      end;
    end;
    False:
    begin
      BaseBarColor := FInactiveBarColor;
      if (LStyle.Enabled) and (not LStyle.IsSystemStyle) and (seClient in StyleElements) then
        BaseBarColor := LStyle.GetSystemColor(clInactiveCaption);

      BaseTextColor := FInactiveTextColor;
      if (LStyle.Enabled) and (not LStyle.IsSystemStyle) and (seFont in StyleElements) then
      begin
        LDetails := LStyle.GetElementDetails(twCaptionInactive);
        if LStyle.GetElementColor(LDetails, ecTextColor, LColor) and (LColor <> clNone) then
          BaseTextColor := LColor;
      end;
    end;
  end;



{  BaseActiveBarColor   := FTitlebarColor;
  BaseInActiveBarColor := FInactiveBarColor;
  if LStyle.Enabled and (seClient in StyleElements) then
  begin
    BaseActiveBarColor   := LStyle.GetSystemColor(clActiveCaption);
    BaseInActiveBarColor := LStyle.GetSystemColor(clInactiveCaption);
  end;

  BaseActiveTextColor   := FActiveTextColor;
  BaseInActiveTextColor := FInactiveTextColor;
  if LStyle.Enabled and (seFont in StyleElements) then
  begin
    LDetails := LStyle.GetElementDetails(twCaptionActive);
    if LStyle.GetElementColor(LDetails, ecTextColor, LColor) and (LColor <> clNone) then
      BaseActiveTextColor   := LColor;

    LDetails := LStyle.GetElementDetails(twCaptionInactive);
    if LStyle.GetElementColor(LDetails, ecTextColor, LColor) and (LColor <> clNone) then
      BaseInActiveTextColor := LColor;
  end; }

  with Canvas do
  begin
    with ClientRect do
    begin
      case FTitlebarType of
        tbText:
          begin
            Canvas.Font.Assign(Self.Font);
            SetBkMode(Handle, TransParent);
{            case FActive of
              True:
                begin
//                  Canvas.Font.Color := BaseActiveTextColor;
                  Brush.Color := BaseActiveBarColor;
                end;
              False:
                begin
//                  Canvas.Font.Color := BaseInActiveTextColor;
                  Brush.Color := BaseInActiveBarColor;
                end;
            end;
//            Brush.Color := TitlebarColor;  }

            Brush.Color := BaseBarColor;
            FillRect(ClientRect);

            SetTextColor(Canvas.Handle, BaseTextColor);
            TextBounds := ClientRect;
            TextBounds.Left := TextBounds.Left + Margins.Left;
            TextBounds.Top:= TextBounds.Top + Margins.Top;
            TextBounds.Right:= TextBounds.Right - Margins.Right;
            TextBounds.Bottom:= TextBounds.Bottom - Margins.Bottom;

            if Assigned(FSysMenuImage) and (FSysMenuImage.Graphic <> nil) then
              TextBounds.Left := TextBounds.Left + FSysMenuImage.Graphic.Width + 4;

            InflateRect(TextBounds, -2, -2);
            Format := DT_SINGLELINE or DT_VCENTER;
            case Alignment of
              taLeftJustify:
                Format := Format or DT_LEFT;
              taCenter:
                Format := Format or DT_CENTER;
              taRightJustify:
                Format := Format or DT_RIGHT;
            end;

            DrawText(Handle, PChar(Caption), Length(Caption), textBounds, Format);

{            iCaptionWidth := TextWidth(Caption);
            iCaptionHeight := TextHeight(Caption);
            iX := Width div 2 - iCaptionWidth div 2;
            iY := Height div 2 - iCaptionHeight div 2;
            TextOut(iX, iY, Caption); }
          end;
        tbImage:
          begin
            case FActive of
              True: if Assigned(FActiveImage) and (FActiveImage.Graphic <> nil) then StretchDraw(ClientRect, FActiveImage.Graphic);
              False: if Assigned(FInactiveImage) and (FInactiveImage.Graphic <> nil) then StretchDraw(ClientRect, FInactiveImage.Graphic);
            end;
          end;
      end;
      if Assigned(FSysMenuImage) and (FSysMenuImage.Graphic <> nil) then
      begin
        FSysMenuImage.Graphic.Transparent := True;
        iY := (Height - FSysMenuImage.Graphic.Height) div 2;
        if iY < 0 then iY := 0;
        Draw(2, iY, FSysMenuImage.Graphic);
      end;

    end;
  end;
end;

procedure TWMTitleBar.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  if FDown and MoveEnabled then
  begin
    ReleaseCapture;
    SendMessage(FForm.Handle, WM_SYSCOMMAND, $F012, 0);


//    FForm.Left := FForm.Left + X - FOldX;
//    FForm.Top := FForm.Top + Y - FOldY;
  end;
end;

procedure TWMTitleBar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FDown := False;
end;

procedure TWMTitleBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  R: TRect;
begin
  if (Button = mbLeft) and Assigned(SysMenuImage) and (SysMenuImage.Graphic <> nil) then
  begin
    R.Top := (Height - SysMenuImage.Graphic.Height) div 2;
    if R.Top < 0 then R.Top := 0;
    R.Left := 2;
    R.Bottom := R.Top + SysMenuImage.Graphic.Height;
    R.Right := R.Left + SysMenuImage.Graphic.Width;

    if PtInRect(R, Point(X, Y)) then
    begin
      if Assigned(FOnSystemMenuClick) then FOnSystemMenuClick(Self, (ssDouble in Shift));
      exit;
    end;
  end;

  inherited MouseDown(Button, Shift, X, Y);

  if (Button = mbleft) and not FDown then FDown := True;
  FOldX := X;
  FOldy := Y;
end;

procedure TWMTitleBar.SetActiveTextColor(Value: TColor);
begin
  if Value <> FActiveTextColor then
  begin
   FActiveTextColor := Value;
   Invalidate;
  end;
end;

procedure TWMTitleBar.SetInactiveTextColor(Value: TColor);
begin
  if Value <> FInactiveTextColor then
  begin
   FInactiveTextColor := Value;
   Invalidate;
  end;
end;

procedure TWMTitleBar.SetInactiveBarColor(Value: TColor);
begin
  if Value <> FInactiveTextColor then
  begin
   FInactiveBarColor := Value;
   Invalidate;
  end;
end;

procedure TWMTitleBar.SetTitlebarColor(Value: TColor);
begin
  if Value <> FTitlebarColor then
  begin
   FTitlebarColor := Value;
   Invalidate;
  end;
end;

procedure TWMTitleBar.SetTitlebarType(Value: TTitlebarType);
begin
  if Value <> FTitlebarType then
  begin
   FTitlebarType := Value;
   Invalidate;
  end;
end;

procedure TWMTitleBar.SetActiveImage(Value: TPicture);
begin
  if Value <> FActiveImage then
  begin
    FActiveImage.Assign(Value);
    if FTitlebarType = tbImage then Repaint;
  end;
end;

procedure TWMTitleBar.SetInactiveImage(Value: TPicture);
begin
  if Value <> FInactiveImage then
  begin
    FInactiveImage.Assign(Value);
    if FTitlebarType = tbImage then Repaint;
  end;
end;

procedure TWMTitleBar.SetSysMenuImage(Value: TPicture);
begin
  if Value <> FSysMenuImage then
  begin
    FSysMenuImage.Assign(Value);
{    if FTitlebarType = tbImage then }Repaint;
  end;
end;

procedure TWMTitleBar.SetAlignment(Value: TAlignment);
begin
  if Value <> FAlignment then
  begin
    FAlignment := Value;
    Invalidate;
  end;
end;

procedure TWMTitleBar.SetParent(AParent: TWinControl);
begin
//--- 2010.05.18
{  if (AParent <> nil) and not(AParent is TCustomForm) then
    raise EInvalidOperation.Create(SParentForm);
  FForm := TCustomForm(AParent); }
//--- 2010.05.18
  FForm := GetParentForm(Self);
  inherited;
end;

procedure TWMTitleBar.CMCustomStyleChanged(var Message: TMessage);
var
  Wnd: HWND;
begin
  if not (csDesigning in ComponentState) and (FForm <> nil) then
  begin
    if FForm <> nil then
    begin
      Wnd := FForm.Handle;
      FWndProcInstance := MakeObjectInstance(FormWndProc);
      FDefProc := Pointer(GetWindowLong(Wnd, GWL_WNDPROC));
      SetWindowLong(Wnd, GWL_WNDPROC, LONG_PTR(FWndProcInstance));
    end;
  end;
end;

procedure TWMTitleBar.CMFontChanged(var Message: TMessage);
begin
  Invalidate;
end;

procedure TWMTitleBar.CMTextChanged(var Message: TMessage);
begin
  Invalidate;
end;

procedure TWMTitleBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
//    inherited;
end;

{ TWMPanel }

constructor TWMPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ParentFont := True;
  FBorderSize := 1;
  FBorderWidth := 0;
  FColorHighLight := $008396A0;
  FColorShadow := $008396A0;
  ParentColor := True;
  ControlStyle := ControlStyle + [csAcceptsControls, csOpaque];
  SetBounds(0, 0, 185, 41);
end;

procedure TWMPanel.SetBorderSize(Value: Integer);
begin
  FBorderSize := Value;
  if FBorderSize < 1 then FBorderSize := 1;

  inherited BorderWidth := FBorderWidth + FBorderSize - 1;

  Invalidate;
end;

procedure TWMPanel.SetBorderWidth(Value: Integer);
begin
  FBorderWidth := Value;
  inherited BorderWidth := FBorderWidth + FBorderSize - 1;
end;

procedure TWMPanel.SetColors(Index: Integer; Value: TColor);
begin
  case Index of
    0: FColorHighLight := Value;
    1: FColorShadow := Value;
  end;
  Invalidate;
end;

procedure TWMPanel.Paint;
const
  Alignments: array[TAlignment] of Longint = (DT_LEFT, DT_RIGHT, DT_CENTER);
  VerticalAlignments: array[TVerticalAlignment] of Longint = (DT_TOP, DT_BOTTOM, DT_VCENTER);
{var
  Rect: TRect;
  LColor: TColor;
  LStyle: TCustomStyleServices;
  LDetails: TThemedElementDetails;
  BaseColor, BaseTopColor, BaseBottomColor: TColor;
  Flags: Longint;

begin
  Rect := GetClientRect;

  BaseColor := Color;
  BaseTopColor := FColorHighlight;
  BaseBottomColor := FColorShadow;
  LStyle := StyleServices;
  if LStyle.Enabled and (seClient in StyleElements) then
  begin
    LDetails := LStyle.GetElementDetails(tpPanelBackground);
    if LStyle.GetElementColor(LDetails, ecFillColor, LColor) and (LColor <> clNone) then
      BaseColor := LColor;
  end;

  if LStyle.Enabled and (seBorder in StyleElements) then
  begin
    LDetails := LStyle.GetElementDetails(tpPanelBevel);
    if LStyle.GetElementColor(LDetails, ecEdgeHighLightColor, LColor) and (LColor <> clNone) then
      BaseTopColor := LColor;
    if LStyle.GetElementColor(LDetails, ecEdgeShadowColor, LColor) and (LColor <> clNone) then
      BaseBottomColor := LColor;
  end;

  Frame3DBorder(Canvas, Rect, BaseTopColor, BaseBottomColor, FBorderSize);
  InflateRect(Rect, -Integer(FBorderSize), -Integer(FBorderSize));

  with Canvas do
  begin
    if not LStyle.Enabled or not ParentBackground or not (seClient in StyleElements) then
    begin
      Brush.Color := BaseColor;
      FillRect(Rect);
    end;

    if ShowCaption and (Caption <> '') then
    begin
      Brush.Style := bsClear;
      Font := Self.Font;
      Flags := DT_EXPANDTABS or DT_SINGLELINE or
        VerticalAlignments[VerticalAlignment] or Alignments[Alignment];
      Flags := DrawTextBiDiModeFlags(Flags);
      if LStyle.Enabled and (seFont in StyleElements) then
      begin
        LDetails := LStyle.GetElementDetails(tpPanelBackground);
        if not LStyle.GetElementColor(LDetails, ecTextColor, LColor) or (LColor = clNone) then
          LColor := Font.Color;
        LStyle.DrawText(Handle, LDetails, Caption, Rect, TTextFormatFlags(Flags), LColor)
      end
      else
        DrawText(Handle, Caption, -1, Rect, Flags);
    end;
  end; }
var
  memoryBitmap: TBitmap;
  textBounds: TRect;
  Format: UINT;

  LColor: TColor;
  LStyle: TCustomStyleServices;
  LDetails: TThemedElementDetails;
  BaseColor, BaseTopColor, BaseBottomColor: TColor;
begin
  BaseColor := Color;
  BaseTopColor := FColorHighlight;
  BaseBottomColor := FColorShadow;
  LStyle := StyleServices;
  if LStyle.Enabled and (seClient in StyleElements) then
  begin
    LDetails := LStyle.GetElementDetails(tpPanelBackground);
    if LStyle.GetElementColor(LDetails, ecFillColor, LColor) and (LColor <> clNone) then
      BaseColor := LColor;
//  end;

//  if LStyle.Enabled and (seBorder in StyleElements) then
//  begin
    LDetails := LStyle.GetElementDetails(tpPanelBevel);
    if LStyle.GetElementColor(LDetails, ecEdgeHighLightColor, LColor) and (LColor <> clNone) then
      BaseTopColor := LColor;
    if LStyle.GetElementColor(LDetails, ecEdgeShadowColor, LColor) and (LColor <> clNone) then
      BaseBottomColor := LColor;
  end;

  textBounds := ClientRect;
  InflateRect(textBounds, -3, -3);
  Format := DT_SINGLELINE or DT_VCENTER;
  case Alignment of
    taLeftJustify:
      Format := Format or DT_LEFT;
    taCenter:
      Format := Format or DT_CENTER;
    taRightJustify:
      Format := Format or DT_RIGHT;
  end;

  memoryBitmap := TBitmap.Create; // create memory-bitmap to draw flicker-free
  try
    memoryBitmap.Height := ClientRect.Bottom;
    memoryBitmap.Width := ClientRect.Right;

    // Draw Background
    if FTransparent then
      DrawParentImage(Self, memoryBitmap.Canvas)
    else
    begin
      memoryBitmap.Canvas.Brush.Color := BaseColor;
      memoryBitmap.Canvas.FillRect(ClientRect);
    end;

    // Draw Border
    Frame3DBorder(memoryBitmap.Canvas, ClientRect, BaseTopColor, BaseBottomColor, FBorderSize);

    // Draw Text
    memoryBitmap.Canvas.Font := Self.Font;
    memoryBitmap.Canvas.Brush.Style := bsClear;
    if not Enabled then
    begin
      OffsetRect(textBounds, 1, 1);
      memoryBitmap.Canvas.Font.Color := clBtnHighlight;
      DrawText(memoryBitmap.Canvas.Handle, PChar(Caption), Length(Caption), textBounds, Format);
      OffsetRect(textBounds, -1, -1);
      memoryBitmap.Canvas.Font.Color := clBtnShadow;
      DrawText(memoryBitmap.Canvas.Handle, PChar(Caption), Length(Caption), textBounds, Format);
    end
    else
      DrawText(memoryBitmap.Canvas.Handle, PChar(Caption), Length(Caption), textBounds, Format);

    // Copy memoryBitmap to screen
    canvas.CopyRect(ClientRect, memoryBitmap.canvas, ClientRect);
  finally
    memoryBitmap.free; // delete the bitmap
  end;
{var
  memoryBitmap: TBitmap;
  textBounds: TRect;
  Format: UINT;
begin
  textBounds := ClientRect;
  InflateRect(textBounds, -3, -3);
  Format := DT_SINGLELINE or DT_VCENTER;
  case Alignment of
    taLeftJustify:
      Format := Format or DT_LEFT;
    taCenter:
      Format := Format or DT_CENTER;
    taRightJustify:
      Format := Format or DT_RIGHT;
  end;

  memoryBitmap := TBitmap.Create; // create memory-bitmap to draw flicker-free
  try
    memoryBitmap.Height := ClientRect.Bottom;
    memoryBitmap.Width := ClientRect.Right;

    // Draw Background
    if FTransparent then
      DrawParentImage(Self, memoryBitmap.Canvas)
    else
    begin
      memoryBitmap.Canvas.Brush.Color := Self.Color;
      memoryBitmap.Canvas.FillRect(ClientRect);
    end;

    // Draw Border
    Frame3DBorder(memoryBitmap.Canvas, ClientRect, FColorHighlight, FColorShadow, FBorderSize);

    // Draw Text
    memoryBitmap.Canvas.Font := Self.Font;
    memoryBitmap.Canvas.Brush.Style := bsClear;
    if not Enabled then
    begin
      OffsetRect(textBounds, 1, 1);
      memoryBitmap.Canvas.Font.Color := clBtnHighlight;
      DrawText(memoryBitmap.Canvas.Handle, PChar(Caption), Length(Caption), textBounds, Format);
      OffsetRect(textBounds, -1, -1);
      memoryBitmap.Canvas.Font.Color := clBtnShadow;
      DrawText(memoryBitmap.Canvas.Handle, PChar(Caption), Length(Caption), textBounds, Format);
    end
    else
      DrawText(memoryBitmap.Canvas.Handle, PChar(Caption), Length(Caption), textBounds, Format);

    // Copy memoryBitmap to screen
    canvas.CopyRect(ClientRect, memoryBitmap.canvas, ClientRect);
  finally
    memoryBitmap.free; // delete the bitmap
  end; }
end;

procedure TWMPanel.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TWMPanel.CMTextChanged(var Message: TWmNoParams);
begin
  inherited;
  Invalidate;
end;

procedure TWMPanel.SetTransparent(const Value: Boolean);
begin
  FTransparent := Value;
  Invalidate;
end;

{ TWMThumbnail }

constructor TWMThumbnail.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csReplicatable];

  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;
  FPicture.OnProgress := Progress;

  FAlignment := taCenter;
//  FBorderStyle := bsSingle;
//  FColorHighLight := clBlack;
//  FColorShadow := clBlack;

  FBarHeight := 16;
  FBarColor := clBlack;
  FBarColorHighLight := clBlack;
  FBarColorShadow := clBlack;

  FStretch := True;
  FCenter := True;

//  FStretch := True;

  Color := clWhite;
  ColorHighLight := clBlack;
  ColorShadow := clBlack;
  Font.Color := clWhite;

  Height := 92;
  Width := 102;
end;

destructor TWMThumbnail.Destroy;
begin
  FPicture.Free;
  inherited Destroy;
end;

procedure TWMThumbnail.Lock;
begin
  inherited Canvas.Lock;
end;

procedure TWMThumbnail.UnLock;
begin
  inherited Canvas.Unlock;
end;

function TWMThumbnail.GetPalette: HPALETTE;
begin
  Result := 0;
  if FPicture.Graphic <> nil then
	Result := FPicture.Graphic.Palette;
end;

function TWMThumbnail.DestRect: TRect;
var
  W, H, CW, CH: Integer;
  XYAspect: Double;
begin
  W := Picture.Width;
  H := Picture.Height;

  CW := ClientWidth - 2;
  CH := ClientHeight - BarHeight - 2;

  if Stretch or (Proportional and ((W > CW) or (H > CH))) then
  begin
    if Proportional and (W > 0) and (H > 0) then
    begin
      XYAspect := W / H;
      if W > H then
      begin
        W := CW;
        H := Trunc(CW / XYAspect);
        if H > CH then  // woops, too big
        begin
          H := CH;
          W := Trunc(CH * XYAspect);
        end;
      end
      else
      begin
        H := CH;
        W := Trunc(CH * XYAspect);
        if W > CW then  // woops, too big
        begin
          W := CW;
          H := Trunc(CW / XYAspect);
        end;
      end;
    end
    else
    begin
      W := CW;
      H := CH;
    end;
  end;

  with Result do
  begin
    Left := 0;
    Top := 0;
    Right := W;
    Bottom := H;
  end;

  if Center then
    OffsetRect(Result, (CW - W) div 2, (CH - H) div 2);

{  w := Picture.Width;
  h := Picture.Height;

  cw := ClientWidth - 2;
  ch := ClientHeight - 2;
  if CaptionBarHeight > 0 then Dec(ch, CaptionBarHeight + 1);

  if Stretch or (Proportional and ((w > cw) or (h > ch))) then
  begin
    if Proportional and (w > 0) and (h > 0) then
    begin
      xyaspect := w / h;
      if w > h then
      begin
        w := cw;
        h := Trunc(cw / xyaspect);
        if h > ch then  // woops, too big
        begin
          h := ch;
          w := Trunc(ch * xyaspect);
        end;
      end
      else
      begin
        h := ch;
        w := Trunc(ch * xyaspect);
        if w > cw then  // woops, too big
        begin
          w := cw;
          h := Trunc(cw / xyaspect);
        end;
      end;
    end
    else
    begin
      w := cw;
      h := ch;
    end;
  end
  else
  begin
    w := cw;
    h := ch;
  end;

  with Result do
  begin
    Left := 0;
    Top := 0;
    Right := w;
    Bottom := h;
  end;

  if Center then
    OffsetRect(Result, (cw - w) div 2, (ch - h) div 2); }
end;

procedure TWMThumbnail.Paint;
var
  Save: Boolean;
  R, C, S: TRect;
  BR: TRect;
  SaveDoubleBuffered: Boolean;

  Format: UINT;
  TopRight, BottomLeft: TPoint;
  FontHeight: Integer;
  Bitmap: TBitmap;

  W, H: Integer;

begin
  Save := FDrawing;
  FDrawing := True;

  Bitmap := TBitmap.Create;
  try
    Bitmap.Canvas.Brush.Color := Color;
    Bitmap.Width := ClientWidth - 2;
    Bitmap.Height := ClientHeight - BarHeight - 2;
    R := DestRect;
    if Assigned(Picture) and (Picture.Width > 0) and (Picture.Height > 0) then
    begin
      if Stretch or
         (Proportional and ((Picture.Width > Bitmap.Width) or (Picture.Height > Bitmap.Height))) then
        Bitmap.Canvas.StretchDraw(R, Picture.Graphic)
      else Bitmap.Canvas.Draw(R.Left, R.Top, Picture.Graphic)
    end
    else Bitmap.Canvas.FillRect(R);// Rect(0, 0, Bitmap.Width, Bitmap.Height));

    with inherited Canvas do
    begin
      BR := Rect(1, 1, ClientWidth - 1, ClientHeight - BarHeight - 1);
      inherited Canvas.CopyRect(BR, Bitmap.Canvas, Rect(0, 0, Bitmap.Width, Bitmap.Height));
      InflateRect(BR, 1, 1);
      Frame3DBorder(inherited Canvas, BR, ColorHighLight, ColorShadow, 1);
      if BarHeight > 0 then
      begin
        S := GetClientRect;
  //      InflateRect(S, -1, -1); // Border
        S.Top := S.Bottom - BarHeight;
        Frame3DBorder(inherited Canvas, S, BarColorHighLight, BarColorShadow, 1);

        InflateRect(S, -1, -1);
        Brush.Color := BarColor;
        FillRect(S);
  //      Pen.Color := CaptionBarDivColor;
  //        MoveTo(S.Left, S.Top);
  //        LineTo(S.Right, S.Top);

        Format := DT_SINGLELINE or DT_VCENTER;
        case Alignment of
          taLeftJustify:
            Format := Format or DT_LEFT;
          taCenter:
            Format := Format or DT_CENTER;
          taRightJustify:
            Format := Format or DT_RIGHT;
        end;
//        Brush.Style := bsClear;
        Font := Self.Font;
{        FontHeight := TextHeight('W');
          with S do
          begin
            Inc(Left, 2);
  //          Inc(S.Top, 3);
            Top := ((Bottom + Top) - FontHeight) div 2;
            Bottom := Top + FontHeight;
            Dec(Right, 2);
          end;
  //        InflateRect(S, -2, -2); }
        SetBkColor(Handle, Brush.Color);
        DrawText(Handle, PChar(Caption), Length(Caption), S, Format);
      end;
    end;  
{      C := ClientRect;
      Frame3DBorder(inherited Canvas, C, ColorHighLight, ColorShadow, 1);
    end; }





{    with inherited Canvas do
    begin
      C := GetClientRect;
      InflateRect(C, -1, -1);
      if CaptionBarHeight > 0 then
      begin
        Dec(C.Bottom, CaptionBarHeight + 1);
Dec(C.Bottom, 1);
      end;

      Bitmap.Width := DestRect.Right - DestRect.Left;
      Bitmap.Height := DestRect.Bottom - DestRect.Top;
      if (Picture.Width <= 0) or (Picture.Height <= 0) then
      begin
        Bitmap.Canvas.Brush.Color := Self.Color;
        Bitmap.Canvas.FillRect(Bitmap.Canvas.ClipRect);
      end;

      if not Stretch then Bitmap.Canvas.Draw(DestRect.Left, DestRect.Top, Picture.Graphic)
      else Bitmap.Canvas.StretchDraw(DestRect, Picture.Graphic);
      Draw(1, 1, Bitmap);

      Bitmap.Free;

//      StretchDraw(DestRect, Picture.Graphic);
{      StretchBlt(Handle, DestRect.Left, DestRect.Top, DestRect.Right - DestRect.Left, DestRect.Bottom - DestRect.Top,
      Picture.Bitmap.Canvas.Handle, DestRect.Left, DestRect.Top, DestRect.Right - DestRect.Left, DestRect.Bottom - DestRect.Top, SRCCOPY);

      if CaptionBarHeight > 0 then
      begin
        S := GetClientRect;
        InflateRect(S, -1, -1);
        S.Top := C.Bottom;

        Brush.Color := CaptionBarColor;
        FillRect(S);
        Pen.Color := CaptionBarDivColor;
        MoveTo(S.Left, S.Top);
        LineTo(S.Right, S.Top);

        Format := DT_SINGLELINE or DT_VCENTER;
        case Alignment of
          taLeftJustify:
            Format := Format or DT_LEFT;
          taCenter:
            Format := Format or DT_CENTER;
          taRightJustify:
            Format := Format or DT_RIGHT;
        end;
        Brush.Style := bsClear;
        Font := Self.Font;
        FontHeight := TextHeight('W');
        Inc(S.Top, -1);
        with S do
        begin
          Inc(Left, 2);
//          Inc(S.Top, 3);
          Top := ((Bottom + Top) - FontHeight) div 2;
          Bottom := Top + FontHeight;
          Dec(Right, 2);
        end;
//        InflateRect(S, -2, -2);
        DrawText(Handle, PChar(Caption), -1, S, Format);
      end;

//      if BorderStyle = bsSingle then
      begin
//        Brush.Color := Color;
//        Brush.Style := bsClear;
//        Rectangle(ClientRect);

//      R := GetClientRect;
//Frame3DBorder(Canvas, R, ColorHighLight, ColorShadow, 1);
      R := ClientRect;
      Dec(R.Bottom);
      Dec(R.Right);
      TopRight.X := R.Right;
      TopRight.Y := R.Top;
      BottomLeft.X := R.Left;
      BottomLeft.Y := R.Bottom;
      Pen.Color := ColorHighLight;
      PolyLine([BottomLeft, R.TopLeft, TopRight]);
      Pen.Color := ColorShadow;
      Dec(BottomLeft.X);
      PolyLine([TopRight, R.BottomRight, BottomLeft]);
      end;
{

      Pen.Color := clblack;
      Pen.Style := psSolid;

      R := DestRect;
      C := R;
      S := R;

      if CaptionBarHeight > 0 then
      begin
        Dec(C.Bottom, CaptionBarHeight - 1);
        S.Top := C.Bottom;
        MoveTo(S.Left, S.Top);
        MoveTo(S.Right, S.Top);
      end;

      if BorderStyle = bsSingle then
      begin
        InflateRect(C, -1, -1);
        InflateRect(S, -1, -1);
      end;

      Brush.Color := Color;
      Brush.Style := bsSolid;
      FillRect(C);
      StretchDraw(R, Picture.Graphic);

      if CaptionBarHeight > 0 then
      begin
        Brush.Style := bsSolid;
        Brush.Color := CaptionBarColor;
        FillRect(S);
      end;
    end; }
//    with inherited Canvas do
//      StretchDraw(DestRect, Picture.Graphic);
  finally
    Bitmap.Free;
    FDrawing := Save;
  end;
end;

function TWMThumbnail.DoPaletteChange: Boolean;
var
  ParentForm: TCustomForm;
  Tmp: TGraphic;
begin
  Result := False;
  Tmp := Picture.Graphic;
  if Visible and (not (csLoading in ComponentState)) and (Tmp <> nil) and
	(Tmp.PaletteModified) then
  begin
	if (Tmp.Palette = 0) then
	  Tmp.PaletteModified := False
	else
	begin
	  ParentForm := GetParentForm(Self);
	  if Assigned(ParentForm) and ParentForm.Active and Parentform.HandleAllocated then
	  begin
		if FDrawing then
		  ParentForm.Perform(wm_QueryNewPalette, 0, 0)
		else
		  PostMessage(ParentForm.Handle, wm_QueryNewPalette, 0, 0);
		Result := True;
		Tmp.PaletteModified := False;
	  end;
	end;
  end;
end;

procedure TWMThumbnail.Progress(Sender: TObject; Stage: TProgressStage;
  PercentDone: Byte; RedrawNow: Boolean; const R: TRect; const Msg: String);
begin
  if FIncrementalDisplay and RedrawNow then
  begin
	if DoPaletteChange then Update
	else Paint;
  end;
  if Assigned(FOnProgress) then FOnProgress(Sender, Stage, PercentDone, RedrawNow, R, Msg);
end;

function TWMThumbnail.GetCanvas: TCanvas;
var
  Bitmap: TBitmap;
begin
  if Picture.Graphic = nil then
  begin
	Bitmap := TBitmap.Create;
	try
	  Bitmap.Width := Width;
	  Bitmap.Height := Height;
	  Picture.Graphic := Bitmap;
	finally
	  Bitmap.Free;
	end;
  end;
  if Picture.Graphic is TBitmap then
	Result := TBitmap(Picture.Graphic).Canvas
  else
	raise EInvalidOperation.Create(SImageCanvasNeedsBitmap);
end;

procedure TWMThumbnail.SetCenter(Value: Boolean);
begin
  if FCenter <> Value then
  begin
	FCenter := Value;
	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetPicture(Value: TPicture);
begin
  FPicture.Assign(Value);
end;

procedure TWMThumbnail.SetStretch(Value: Boolean);
begin
  if Value <> FStretch then
  begin
	FStretch := Value;
	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetTransparent(Value: Boolean);
begin
  if Value <> FTransparent then
  begin
	FTransparent := Value;
	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetProportional(Value: Boolean);
begin
  if FProportional <> Value then
  begin
	FProportional := Value;
	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetCaption(Value: String);
begin
  if FCaption <> Value then
  begin
    FCaption := Value;
  	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetAlignment(Value: TAlignment);
begin
  if FAlignment <> Value then
  begin
    FAlignment := Value;
  	PictureChanged(Self);
  end;
end;

{procedure TWMThumbnail.SetBorderStyle(Value: TBorderStyle);
begin
  if FBorderStyle <> Value then
  begin
    FBorderStyle := Value;
  	PictureChanged(Self);
  end;
end; }

{procedure TWMThumbnail.SetColorHighLight(Value: TColor);
begin
  if FColorHighLight <> Value then
  begin
    FColorHighLight := Value;
  	PictureChanged(Self);
  end;
end; }

{procedure TWMThumbnail.SetColorShadow(Value: TColor);
begin
  if FColorShadow <> Value then
  begin
    FColorShadow := Value;
  	PictureChanged(Self);
  end;
end; }

procedure TWMThumbnail.SetBarHeight(Value: Integer);
begin
  if FBarHeight <> Value then
  begin
    if (Value < 0) or (ClientWidth <= Value) then
    begin
      MessageBeep(MB_ICONERROR);
      Application.MessageBox(SNotBarHeight, PChar(Name), MB_OK or MB_ICONERROR);
      exit;
    end;

    FBarHeight := Value;
  	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetBarColor(Value: TColor);
begin
  if FBarColor <> Value then
  begin
    FBarColor := Value;
  	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetBarColorHighLight(Value: TColor);
begin
  if FBarColorHighLight <> Value then
  begin
    FBarColorHighLight := Value;
  	PictureChanged(Self);
  end;
end;

procedure TWMThumbnail.SetBarColorShadow(Value: TColor);
begin
  if FBarColorShadow <> Value then
  begin
    FBarColorShadow := Value;
  	PictureChanged(Self);
  end;
end;

{procedure TWMThumbnail.CMFontChanged(var Message: TMessage);
begin
  inherited;
	with inherited Canvas do
  begin
    FBottomHiehgt := TextHeight(Name) + 4;
  end;
  ShowMessage(IntToStr(FBottomHiehgt));
end; }

procedure TWMThumbnail.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  if csDesigning in ComponentState then
  begin
    inherited;
    Message.Result := 1;
    exit;
  end;

  if (Picture.Width > 0) and (Picture.Height > 0) then Message.Result := 0
  else
  begin
    Message.Result := 1;
    inherited;
  end;
end;

procedure TWMThumbnail.PictureChanged(Sender: TObject);
var
  G: TGraphic;
  D: TRect;
  W, H: Integer;
begin
//  if AutoSize and (Picture.Width > 0) and (Picture.Height > 0) then
//	  SetBounds(Left, Top, Picture.Width, Picture.Height);
  if AutoSize and (Picture.Width > 0) and (Picture.Height > 0) then
  begin
    W := Picture.Width;
    H := Picture.Height;
    if BarHeight > 0 then Inc(H, BarHeight + 1);
//    if BorderStyle = bsSingle then
    begin
      Inc(W, 2);
      Inc(H, 2);
    end;
	  SetBounds(Left, Top, W, H);
  end;

  G := Picture.Graphic;
  if G <> nil then
  begin
    if not ((G is TMetaFile) or (G is TIcon)) then
      G.Transparent := FTransparent;
    D := DestRect;
    if (not G.Transparent) and (D.Left <= 0) and (D.Top <= 0) and
       (D.Right >= Width) and (D.Bottom >= Height) then
      ControlStyle := ControlStyle + [csOpaque]
    else  // picture might not cover entire clientrect
      ControlStyle := ControlStyle - [csOpaque];
    if DoPaletteChange and FDrawing then Update;
  end
  else ControlStyle := ControlStyle - [csOpaque];
  if not FDrawing then Invalidate;
end;

function TWMThumbnail.CanAutoSize(var NewWidth, NewHeight: Integer): Boolean;
begin
  Result := True;
  if not (csDesigning in ComponentState) or (Picture.Width > 0) and
    (Picture.Height > 0) then
  begin
    if Align in [alNone, alLeft, alRight] then
    begin
      NewWidth := Picture.Width;
      Inc(NewWidth, 2);
    end;
    if Align in [alNone, alTop, alBottom] then
    begin
      if BarHeight > 0 then NewHeight := Picture.Height + BarHeight + 1
      else NewHeight := Picture.Height;
      Inc(NewHeight, 2);
    end;

//    if BorderStyle = bsSingle then
    begin
    end;
  end;
end;

{ TWMThumbnailItem }

constructor TWMThumbnailItem.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;

  (Collection as TWMThumbnailItems).AddThumbnail;
end;

destructor TWMThumbnailItem.Destroy;
begin
  (Collection as TWMThumbnailItems).RemoveThumbnail;
  FPicture.Free;
  inherited;
end;

procedure TWMThumbnailItem.Assign(Source: TPersistent);
var
  WMThumbnailItem: TWMThumbnailItem;
begin
  if Source is TWMThumbnailItem then
  begin
    WMThumbnailItem := TWMThumbnailItem(Source);
    Picture.Assign(WMThumbnailItem.Picture);
    SampleTime := WMThumbnailItem.SampleTime;
    Tag := WMThumbnailItem.Tag;
  end
  else inherited Assign(Source);
end;

procedure TWMThumbnailItem.Changed;
begin
  (Collection as TWMThumbnailItems).Changed(Self);
end;

procedure TWMThumbnailItem.PictureChanged(Sender: TObject);
begin
  Changed;
end;

procedure TWMThumbnailItem.SetPicture(const Value: TPicture);
begin
  FPicture.Assign(Value);
  Changed;
end;

procedure TWMThumbnailItem.SetSampleTime(const Value: Double);
begin
  if FSampleTime <> Value then
  begin
    FSampleTime := Value;
    Changed;
  end;
end;

{ TWMThumbnailItems }

constructor TWMThumbnailItems.Create(AOwner: TWMThumbnailList);
begin
  inherited Create(TWMThumbnailItem);
  FOwner := AOwner;
end;

function TWMThumbnailItems.Add: TWMThumbnailItem;
begin
  Result := TWMThumbnailItem(inherited Add);
end;

procedure TWMThumbnailItems.AddThumbnail;
begin
  Owner.BuildItems;
end;

procedure TWMThumbnailItems.Changed(Sender: TObject);
begin
  Owner.BuildItems;
end;

function TWMThumbnailItems.GetItem(Index: Integer): TWMThumbnailItem;
begin
  Result := TWMThumbnailItem(inherited GetItem(Index));
end;

function TWMThumbnailItems.Owner: TWMThumbnailList;
begin
  Result := FOwner;
end;

function TWMThumbnailItems.GetOwner: TPersistent;
begin
  Result := FOwner;
end;

procedure TWMThumbnailItems.Update(Item: TCollectionItem);
begin
  inherited;
  FOwner.Repaint;

//  if Item <> nil then ShowMessage(IntToStr(Item.Index));
//  if Item <> nil then ShowMessage(IntToStr(Item.Index));//.BuildItems;//Owner.Items. Owner.Invalidate;
end;

function TWMThumbnailItems.Insert(Index: Integer): TWMThumbnailItem;
begin
  Result := TWMThumbnailItem(inherited Insert(Index));
end;

procedure TWMThumbnailItems.Delete(Index: Integer);
begin
  inherited Delete(Index);
end;

procedure TWMThumbnailItems.RemoveThumbnail;
begin
  Owner.BuildItems;
end;

procedure TWMThumbnailItems.SetItem(Index: Integer; const Value: TWMThumbnailItem);
begin
  inherited SetItem(Index, Value);
end;

{ TWMThumbnailProperty }

constructor TWMThumbnailProperty.Create(AControl: TWMThumbnailList);
begin
  FControl := AControl;

  FBarColor := clBlack;
  FBarColorHighLight := clBlack;
  FBarColorShadow := clBlack;
  FColor := clWhite;
  FColorHighLight := clBlack;
  FColorShadow := clBlack;
  FLargeWidth := 100;
  FLargeHeight := 74;
  FSmallWidth := 100;
  FSmallHeight := 74;
end;

destructor TWMThumbnailProperty.Destroy;
begin
  inherited;
end;

procedure TWMThumbnailProperty.Assign(Source: TPersistent);
var
  WMThumbnailProperty: TWMThumbnailProperty;
begin
  if Source is TWMThumbnailProperty then
  begin
    WMThumbnailProperty := TWMThumbnailProperty(Source);
    BarColor := WMThumbnailProperty.BarColor;
    BarColorHighLight := WMThumbnailProperty.BarColorHighLight;
    BarColorShadow := WMThumbnailProperty.BarColorShadow;
    Color := WMThumbnailProperty.Color;
    ColorHighLight := WMThumbnailProperty.ColorHighLight;
    ColorShadow := WMThumbnailProperty.ColorShadow;
    LargeWidth := WMThumbnailProperty.LargeWidth;
    LargeHeight := WMThumbnailProperty.LargeHeight;
    SmallWidth := WMThumbnailProperty.SmallWidth;
    SmallHeight := WMThumbnailProperty.SmallHeight;
  end
  else inherited Assign(Source);
end;

procedure TWMThumbnailProperty.SetBarColor(Value: TColor);
begin
  if FBarColor <> Value then
  begin
    FBarColor := Value;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetBarColorHighLight(Value: TColor);
begin
  if FBarColorHighLight <> Value then
  begin
    FBarColorHighLight := Value;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetBarColorShadow(Value: TColor);
begin
  if FBarColorShadow <> Value then
  begin
    FBarColorShadow := Value;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetColorHighLight(Value: TColor);
begin
  if FColorHighLight <> Value then
  begin
    FColorHighLight := Value;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetColorShadow(Value: TColor);
begin
  if FColorShadow <> Value then
  begin
    FColorShadow := Value;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetLargeWidth(Value: Integer);
begin
  if FLargeWidth <> Value then
  begin
    if Value < 0 then
    begin
      MessageBeep(MB_ICONERROR);
      Application.MessageBox(SNotLargeWidth, PChar(FControl.Name), MB_OK or MB_ICONERROR);
      exit;
    end;

    FLargeWidth := Value;
    FControl.FLargeImages.Width := Value + 2;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetLargeHeight(Value: Integer);
begin
  if FLargeHeight <> Value then
  begin
    if Value < 0 then
    begin
      MessageBeep(MB_ICONERROR);
      Application.MessageBox(SNotLargeHeight, PChar(FControl.Name), MB_OK or MB_ICONERROR);
      exit;
    end;

    FLargeHeight := Value;
    FControl.FLargeImages.Height := Value + 2;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetSmallWidth(Value: Integer);
begin
  if FSmallWidth <> Value then
  begin
    if Value < 0 then
    begin
      MessageBeep(MB_ICONERROR);
      Application.MessageBox(SNotSmallWidth, PChar(FControl.Name), MB_OK or MB_ICONERROR);
      exit;
    end;

    FSmallWidth := Value;
    FControl.FSmallImages.Width := Value + 2;
    FControl.Invalidate;
  end;
end;

procedure TWMThumbnailProperty.SetSmallHeight(Value: Integer);
begin
  if FSmallHeight <> Value then
  begin
    if Value < 0 then
    begin
      MessageBeep(MB_ICONERROR);
      Application.MessageBox(SNotSmallHeight, PChar(FControl.Name), MB_OK or MB_ICONERROR);
      exit;
    end;

    FSmallHeight := Value;
    FControl.FSmallImages.Height := Value + 2;
    FControl.Invalidate;
  end;
end;

{ TWMThumbnailList }

constructor TWMThumbnailList.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
//  ControlStyle := ControlStyle + [csOpaque];
{  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
    csSetCaption, csDoubleClicks]; }

  FThumbnails := TWMThumbnailItems.Create(Self);
  FThumbnailProperty := TWMThumbnailProperty.Create(Self);

  FLargeImages := TImageList.CreateSize(FThumbnailProperty.LargeWidth, FThumbnailProperty.LargeHeight);
  FSmallImages := TImageList.CreateSize(FThumbnailProperty.SmallWidth, FThumbnailProperty.SmallHeight);
  FOrientation := toVertical;
  FViewMode := vmThumbLargeIcon;
  FFrameRate := 29.97;
 //  FCtrlSelected := False;

  FEraseBkgndFlag := False;

  inherited HideSelection := True;
  inherited IconOptions.Arrangement := iaLeft;
  inherited LargeImages := FLargeImages;
  inherited OwnerData := True;
  inherited ReadOnly := True;
  inherited SmallImages := FSmallImages;
  inherited ViewStyle := vsIcon;

  inherited OnCustomDrawItem := CustomDrawItem;
  inherited OnData := Data;
end;

destructor TWMThumbnailList.Destroy;
begin
  FLargeImages.Free;
  FSmallImages.Free;
  FThumbnailProperty.Free;
  FThumbnails.Free;
  inherited;
end;

procedure TWMThumbnailList.Loaded;
begin
  inherited;
  BuildItems;
end;

{procedure TWMThumbnailList.CNDrawItem(var Message: TWMDrawItem);
var
  State: TOwnerDrawState;
  SaveIndex: Integer;
begin
//  ShowMessage('1');
  inherited;
  with Message.DrawItemStruct^ do
  begin
    State := TOwnerDrawState(LongRec(itemState).Lo);
    SaveIndex := SaveDC(hDC);
    Canvas.Lock;
    try
      Canvas.Handle := hDC;
      Canvas.Font := Font;
      Canvas.Brush := Brush;
      if itemID = DWORD(-1) then Canvas.FillRect(rcItem)
      else DrawItem(Items[itemID], rcItem, State);
    finally
      Canvas.Handle := 0;
      Canvas.Unlock;
      RestoreDC(hDC, SaveIndex);
    end;
  end;
  Message.Result := 1;
end; }

{procedure TWMThumbnailList.DrawItem(Item: TListItem; Rect: TRect; State: TOwnerDrawState);
var
  Rx, Ry: Double;
//  Width, Height, TH: Integer;
  DrawRect: TRect;
//  TempPic, Pic: TIPicture;
  Bitmap: TBitmap;
  B, R, S: TRect;
  CW, CH: Integer;
  Format: UINT;
  FontHeight: Integer;
  TimeText: String;

  function DestRect: TRect;
  var
    W, H: Integer;
  begin
    W := FThumbnailProperty.Width - 2;
    H := FThumbnailProperty.Height - FThumbnailProperty.CaptionBarHeight - 2;
    with Result do
    begin
      Left := 0;
      Top := 0;
      Right := W;
      Bottom := H;
    end;
  end;

begin
  if (odSelected in State) and FShowSelection then
  begin
    Canvas.Brush.Color := clHighlight;
    Canvas.Pen.Color := clHighlight;
//    Canvas.Font.Color := clHighlightText;
//    Canvas.Pen.Width := 2;
//    Canvas.Rectangle(ARect.Left,ARect.Top,ARect.Right,ARect.Bottom);
  end
  else
  begin
    Canvas.Brush.Color := Color;
    Canvas.Pen.Color := Color;
//    Canvas.Font.Color := Font.Color;
//    Canvas.Pen.Width := 2;
//    Canvas.Rectangle(ARect.Left,ARect.Top,ARect.Right,ARect.Bottom);
  end;

  // Make sure the focus rect. is redrawn
{  Canvas.MoveTo(ARect.Left,ARect.Top);
  Canvas.LineTo(ARect.Right,ARect.Top);
  Canvas.LineTo(ARect.Right,ARect.Bottom);
  Canvas.LineTo(ARect.Left,ARect.Bottom);
  Canvas.LineTo(ARect.Left,ARect.Top);
//  Canvas.FrameRect(ARect);

  InflateRect(Rect, -(2), -(2));

  if (Item.Index >= 0) and (Item.Index < FThumbnails.Count) then
  begin
    with FThumbnails.Items[Item.Index] do
    begin
      Bitmap := TBitmap.Create;
      try
        Bitmap. TransparentColor := Color;
        Bitmap.TransparentMode := tmAuto;
        Bitmap.Transparent := True;
        Bitmap.Width := FThumbnailProperty.Width - 2;
        Bitmap.Height := FThumbnailProperty.Height - FThumbnailProperty.CaptionBarHeight - 2;
//        Bitmap.Canvas.Brush.Style := bsSolid;
//        Bitmap.Canvas.Brush.Color := FThumbnailProperty.Color;

//        ShowMessage(IntToStr(Picture.Width));
//        ShowMessage(IntToStr(Picture.Height));
        B.Left := 0;
        B.Top := 0;
        B.Right := Bitmap.Width;
        B.Bottom := Bitmap.Height;
        if (Picture.Width > 0) and (Picture.Height > 0) then
        begin
//      StretchBlt(Bitmap.Handle, 0, 0, Bitmap.Width, Bitmap.Height,
//      Picture.Bitmap.Canvas.Handle, 0, 0, Picture.Width, Picture.Height, SRCCOPY);
        Bitmap.Transparent := False;
//          Bitmap.Canvas.StretchDraw(Rect(0, 0, Bitmap.Width, Bitmap.Height), Picture.Graphic)
          Bitmap.Canvas.StretchDraw(B, Picture.Graphic)
        end
        else Bitmap.Canvas.FillRect(B);
//        Application.ProcessMessages;


        CW := Rect.Right - Rect.Left;
        CH := Rect.Bottom - Rect.Top;
        R.Left := Rect.Left;
        R.Top  := Rect.Top;
        R.Right := Rect.Left + FThumbnailProperty.Width;
        R.Bottom := Rect.Top + FThumbnailProperty.Height;
        OffsetRect(R, (CW - FThumbnailProperty.Width) div 2, (CH - FThumbnailProperty.Height) div 2);

//        Canvas.StretchDraw(R, Picture.Graphic);
        Canvas.Draw(R.Left + 1, R.Top + 1, Bitmap);

//        ShowMessage(IntToStr(ItemHeight));
        if FThumbnailProperty.CaptionBarHeight > 0 then
        begin
          S := R;
          InflateRect(S, -1, -1); // Border
          S.Top := S.Bottom - FThumbnailProperty.CaptionBarHeight;

          Canvas.Brush.Color := FThumbnailProperty.CaptionBarColor;
          Canvas.FillRect(S);
          Canvas.Pen.Color := FThumbnailProperty.CaptionBarDivColor;
          Canvas.MoveTo(S.Left, S.Top);
          Canvas.LineTo(S.Right, S.Top);

          Format := DT_SINGLELINE or DT_VCENTER;
          Format := Format or DT_CENTER;
{          case Alignment of
            taLeftJustify:
              Format := Format or DT_LEFT;
            taCenter:
              Format := Format or DT_CENTER;
            taRightJustify:
              Format := Format or DT_RIGHT;
          end;
//          Canvas.Brush.Style := bsClear;
//          Canvas.Font.Assign(Self.Font);
          FontHeight := Canvas.TextHeight('W');
          with S do
          begin
            Inc(Left, 2);
            Top := ((Bottom + Top) - FontHeight) div 2;
            Bottom := Top + FontHeight;
            Dec(Right, 2);
          end;
          TimeText := SampleTimeToTimeCode(SampleTime);
          DrawText(Canvas.Handle, PChar(TimeText), Length(TimeText), S, Format);
        end;

        Frame3DBorder(Canvas, R, FThumbnailProperty.ColorHighLight, FThumbnailProperty.ColorShadow, 1);
      finally
        Bitmap.Free;
      end;
    end;
  end;

  InflateRect(Rect, (2), (2));
  if odFocused in State then DrawFocusRect(Canvas.Handle, Rect);
end; }

{function TWMThumbnailList.CustomDraw(const ARect: TRect; Stage: TCustomDrawStage): Boolean;
begin
{  Canvas.Brush.Color := Self.Color;
  Canvas.FillRect(ClientRect);
  inherited CustomDraw(ARect, Stage);
end; }

procedure TWMThumbnailList.CustomDrawItem(Sender: TCustomListView;
                             Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
var
  Rx, Ry: Double;
//  Width, Height, TH: Integer;
  DrawRect: TRect;
//  TempPic, Pic: TIPicture;
  Bitmap: TBitmap;
  B, R, S: TRect;
  BR: TRect;
  CW, CH: Integer;
  Format: UINT;
  FontHeight: Integer;
  TimeText: String;
//  Rect: TRect;
  I, J: Integer;
  BlendFunction: TBlendFunction;
  IWidth, IHeight: Integer;
function GetMixColor (c1, c2: TColor): TColor;
begin
// calculating the middle of the red, blue and green values
// of the colors c1 and c2:
Result := rgb (
(GetRValue (c1) + GetRValue (c2)) div 2,
(GetGValue (c1) + GetGValue (c2)) div 2,
(GetBValue (c1) + GetBValue (c2)) div 2
);
end;
begin
  if Assigned(FOnCustomDrawItem) then FOnCustomDrawItem(Sender, Item, State, DefaultDraw);

  if not DefaultDraw then exit;
  DefaultDraw := False;
{  TCustomDrawState = set of (cdsSelected, cdsGrayed, cdsDisabled, cdsChecked,
    cdsFocused, cdsDefault, cdsHot, cdsMarked, cdsIndeterminate); }
{  Rect := Item.DisplayRect(drIcon);
  Canvas.Pen.Color := clBlack;
  Canvas.Rectangle(Rect);
  Rect := Item.DisplayRect(drLabel);
  Canvas.Pen.Color := clRed;
  Canvas.Rectangle(Rect);
  Canvas.Font.Color := clBlack;
  Canvas.TextOut(Rect.Left, Rect.Top, IntToStr(Rect.Bottom - Rect.Top)); }
//  Canvas.TextOut(Rect.Left, Rect.Top, IntToStr(Rect.Top));//[Item.Index].Rect.Bottom));

//  InflateRect(Rect, -(2), -(2));

  if (Item.Index >= 0) and (Item.Index < FThumbnails.Count) then
  begin
//    Canvas.FillRect(Item.DisplayRect(drBounds));
{    if FViewMode = vmThumbDetail then
    begin
      R := Item.DisplayRect(drIcon);
      Frame3DBorder(Canvas, R, FThumbnailProperty.ColorHighLight, FThumbnailProperty.ColorShadow, 1);
      R := Item.DisplayRect(drLabel);
      Frame3DBorder(Canvas, R, FThumbnailProperty.BarColorHighLight, FThumbnailProperty.BarColorShadow, 1);
      exit;
    end; }

    if Item.Data = nil then exit;
    with TWMThumbnailItem(Item.Data) do
//    with FThumbnails.Items[Item.Index] do
    begin
      if (FViewMode = vmThumbDetail) and (Columns.Count <= 0) then exit;

      case FViewMode of
        vmThumbLargeIcon:
          begin
            IWidth := LargeImages.Width;
            IHeight := LargeImages.Height;
          end;
        vmThumbSmallIcon,
        vmThumbList,
        vmThumbDetail:
          begin
            IWidth := SmallImages.Width;
            IHeight := SmallImages.Height;
          end;
      end;

      Bitmap := TBitmap.Create;
      try
        Bitmap.Canvas.Brush.Color := FThumbnailProperty.Color;
        Bitmap.Width := IWidth;
        Bitmap.Height := IHeight;
        if Assigned(Picture) and (Picture.Width > 0) and (Picture.Height > 0) then
          Bitmap.Canvas.StretchDraw(Rect(0, 0, Bitmap.Width, Bitmap.Height), Picture.Graphic)
        else Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));

        R := Item.DisplayRect(drIcon);
        CW := R.Right - R.Left;
        CH := R.Bottom - R.Top;
        BR := Rect(R.Left, R.Top, R.Left + Bitmap.Width, R.Top + Bitmap.Height);
        OffsetRect(BR, (CW - Bitmap.Width) div 2, (CH - Bitmap.Height) div 2);

        if FViewMode = vmThumbLargeIcon then OffsetRect(BR, 0, 2)
        else if (FViewMode = vmThumbDetail) then
        begin
          if Columns[0].Width < BR.Right + 2 then
          begin
            BR.Right := Columns[0].Width - 3;
            Bitmap.Width := BR.Right - 1;
          end;
        end;


        if (cdsSelected in State) or (Item.Selected) {or (cdsGrayed in State)} then
        begin
          Canvas.Font.Color := clHighLightText;
{          if cdsSelected in State then }Canvas.Brush.Color := clHighLight;
//          else Canvas.Brush.Color := clBtnFace;
          Canvas.FillRect(BR);
          with BlendFunction do
          begin
            BlendOp := AC_SRC_OVER;
            BlendFlags := 0;
            // 이 값이 블랜드될 양입니다. 0~255까지.
            SourceConstantAlpha := 127;
            AlphaFormat := AC_SRC_OVER;
          end;
          Alphablend(Canvas.Handle, BR.Left, BR.Top, BR.Right - BR.Left, BR.Bottom - BR.Top,
                     Bitmap.Canvas.Handle, 0, 0, Bitmap.Width, Bitmap.Height, BlendFunction);
        end
        else Canvas.CopyRect(BR, Bitmap.Canvas, Rect(0, 0, Bitmap.Width, Bitmap.Height));
//        Canvas.StretchDraw(R, Picture.Graphic);
        InflateRect(BR, 1, 1);
        Frame3DBorder(Canvas, BR, FThumbnailProperty.ColorHighLight, FThumbnailProperty.ColorShadow, 1);
      finally
        Bitmap.Free;
      end;

      R := Item.DisplayRect(drLabel);
      if FViewMode = vmThumbLargeIcon then
      begin
        R.Left := BR.Left;
        R.Right := BR.Right;
      end
      else if (FViewMode = vmThumbDetail) then
      begin
        // ListView bug
        if Index = 0 then R.Top := R.Top - 1;

        if Columns[0].Width < R.Left + 2 then exit;
        if Columns[0].Width < R.Right + 2 then
          R.Right := Columns[0].Width - 2;
      end
      else
      begin
        // ListView bug
        R.Right := R.Right - 1;
      end;

{    if not (cdsSelected in State) and (cdsFocused in State) then
      Frame3DBorder(Canvas, R, FThumbnailProperty.BarColorShadow, FThumbnailProperty.BarColorHighLight, 1)
    else }
      Frame3DBorder(Canvas, R, FThumbnailProperty.BarColorHighLight, FThumbnailProperty.BarColorShadow, 1);

      if (cdsSelected in State) or (Item.Selected) then
      begin
        Canvas.Font.Color := clHighLightText;
        Canvas.Brush.Color := clHighLight;
      end
      else
      begin
        Canvas.Font.Color := Self.Font.Color;
        Canvas.Brush.Color := FThumbnailProperty.BarColor;
      end;

      InflateRect(R, -1, -1);
      Canvas.FillRect(R);
//      InflateRect(R, -1, 0);
      Format := DT_SINGLELINE or DT_VCENTER or DT_WORD_ELLIPSIS;
      if (FViewMode = vmThumbLargeIcon) or
         (FViewMode = vmThumbSmallIcon) then Format := Format or DT_CENTER;
      TimeText := Item.Caption;// SampleTimeToTimeCode(SampleTime);
{  TCustomDrawState = set of (cdsSelected, cdsGrayed, cdsDisabled, cdsChecked,
    cdsFocused, cdsDefault, cdsHot, cdsMarked, cdsIndeterminate); }
{    TimeText := '0';
    if cdsSelected in State then TimeText := TimeText + '1';
    if cdsGrayed in State then TimeText := TimeText + '2';
    if cdsDisabled in State then TimeText := TimeText + '3';
    if cdsChecked in State then TimeText := TimeText + '4';
    if cdsFocused in State then TimeText := TimeText + '5';
    if cdsDefault in State then TimeText := TimeText + '6';
    if cdsHot in State then TimeText := TimeText + '7';
    if cdsMarked in State then TimeText := TimeText + '8';
    if cdsIndeterminate in State then TimeText := TimeText + '9';
    if Item.Selected then TimeText := TimeText + 'A'; }
//      SetBkColor(Canvas.Handle, Canvas.Brush.Color);
      SetBkMode(Canvas.Handle, TRANSPARENT);
      DrawText(Canvas.Handle, PChar(TimeText), Length(TimeText), R, Format);

//      Canvas.FrameRect(Item.DisplayRect(drBounds));
      if (cdsFocused in State) then
      begin
//      Canvas.FrameRect(Item.DisplayRect(drBounds));
//        R := Item.DisplayRect(drIcon);
//        InflateRect(R, -10, -10);
//        InflateRect(BR, -2, -2);
//        InflateRect(R, 1, 1);
        DrawFocusRect(Canvas.Handle, R);
//        Canvas.DrawFocusRect();
      end;
    end;
{        if ViewMode = vmThumbDetail then
        begin
          // ListView bug
          SetFocus;
        end; }
  end;


//        ShowMessage(IntToStr(ItemHeight));
{        if FThumbnailProperty.CaptionBarHeight > 0 then
        begin
          S := R;
          InflateRect(S, -1, -1); // Border
          S.Top := S.Bottom - FThumbnailProperty.CaptionBarHeight;

          Canvas.Brush.Color := FThumbnailProperty.CaptionBarColor;
          Canvas.FillRect(S);
          Canvas.Pen.Color := FThumbnailProperty.CaptionBarDivColor;
          Canvas.MoveTo(S.Left, S.Top);
          Canvas.LineTo(S.Right, S.Top);

          Format := DT_SINGLELINE or DT_VCENTER;
          Format := Format or DT_CENTER;
{          case Alignment of
            taLeftJustify:
              Format := Format or DT_LEFT;
            taCenter:
              Format := Format or DT_CENTER;
            taRightJustify:
              Format := Format or DT_RIGHT;
          end;
//          Canvas.Brush.Style := bsClear;
//          Canvas.Font.Assign(Self.Font);
          FontHeight := Canvas.TextHeight('W');
          with S do
          begin
            Inc(Left, 2);
            Top := ((Bottom + Top) - FontHeight) div 2;
            Bottom := Top + FontHeight;
            Dec(Right, 2);
          end;
          TimeText := SampleTimeToTimeCode(SampleTime);
          DrawText(Canvas.Handle, PChar(TimeText), Length(TimeText), S, Format);
        end;

        Frame3D(Canvas, R, FThumbnailProperty.ColorHighLight, FThumbnailProperty.ColorShadow, 1);
      finally
        Bitmap.Free;
      end;
    end;
  end; }

//  InflateRect(Rect, (2), (2));
{  if (odSelected in State) and FShowSelection then
  begin
    Canvas.Brush.Color := clHighlight;
    Canvas.Pen.Color := clHighlight;
//    Canvas.Font.Color := clHighlightText;
//    Canvas.Pen.Width := 2;
//    Canvas.Rectangle(ARect.Left,ARect.Top,ARect.Right,ARect.Bottom);
  end
  else
  begin
    Canvas.Brush.Color := Color;
    Canvas.Pen.Color := Color;
//    Canvas.Font.Color := Font.Color;
//    Canvas.Pen.Width := 2;
//    Canvas.Rectangle(ARect.Left,ARect.Top,ARect.Right,ARect.Bottom);
  end;

  // Make sure the focus rect. is redrawn
{  Canvas.MoveTo(ARect.Left,ARect.Top);
  Canvas.LineTo(ARect.Right,ARect.Top);
  Canvas.LineTo(ARect.Right,ARect.Bottom);
  Canvas.LineTo(ARect.Left,ARect.Bottom);
  Canvas.LineTo(ARect.Left,ARect.Top);
//  Canvas.FrameRect(ARect);

  InflateRect(Rect, -(2), -(2));

  if (Item.Index >= 0) and (Item.Index < FThumbnails.Count) then
  begin
    with FThumbnails.Items[Item.Index] do
    begin
      Bitmap := TBitmap.Create;
      try
        Bitmap. TransparentColor := Color;
        Bitmap.TransparentMode := tmAuto;
        Bitmap.Transparent := True;
        Bitmap.Width := FThumbnailProperty.Width - 2;
        Bitmap.Height := FThumbnailProperty.Height - FThumbnailProperty.CaptionBarHeight - 2;
//        Bitmap.Canvas.Brush.Style := bsSolid;
//        Bitmap.Canvas.Brush.Color := FThumbnailProperty.Color;

//        ShowMessage(IntToStr(Picture.Width));
//        ShowMessage(IntToStr(Picture.Height));
        B.Left := 0;
        B.Top := 0;
        B.Right := Bitmap.Width;
        B.Bottom := Bitmap.Height;
        if (Picture.Width > 0) and (Picture.Height > 0) then
        begin
//      StretchBlt(Bitmap.Handle, 0, 0, Bitmap.Width, Bitmap.Height,
//      Picture.Bitmap.Canvas.Handle, 0, 0, Picture.Width, Picture.Height, SRCCOPY);
        Bitmap.Transparent := False;
//          Bitmap.Canvas.StretchDraw(Rect(0, 0, Bitmap.Width, Bitmap.Height), Picture.Graphic)
          Bitmap.Canvas.StretchDraw(B, Picture.Graphic)
        end
        else Bitmap.Canvas.FillRect(B);
//        Application.ProcessMessages;


        CW := Rect.Right - Rect.Left;
        CH := Rect.Bottom - Rect.Top;
        R.Left := Rect.Left;
        R.Top  := Rect.Top;
        R.Right := Rect.Left + FThumbnailProperty.Width;
        R.Bottom := Rect.Top + FThumbnailProperty.Height;
        OffsetRect(R, (CW - FThumbnailProperty.Width) div 2, (CH - FThumbnailProperty.Height) div 2);

//        Canvas.StretchDraw(R, Picture.Graphic);
        Canvas.Draw(R.Left + 1, R.Top + 1, Bitmap);

//        ShowMessage(IntToStr(ItemHeight));
        if FThumbnailProperty.CaptionBarHeight > 0 then
        begin
          S := R;
          InflateRect(S, -1, -1); // Border
          S.Top := S.Bottom - FThumbnailProperty.CaptionBarHeight;

          Canvas.Brush.Color := FThumbnailProperty.CaptionBarColor;
          Canvas.FillRect(S);
          Canvas.Pen.Color := FThumbnailProperty.CaptionBarDivColor;
          Canvas.MoveTo(S.Left, S.Top);
          Canvas.LineTo(S.Right, S.Top);

          Format := DT_SINGLELINE or DT_VCENTER;
          Format := Format or DT_CENTER;
{          case Alignment of
            taLeftJustify:
              Format := Format or DT_LEFT;
            taCenter:
              Format := Format or DT_CENTER;
            taRightJustify:
              Format := Format or DT_RIGHT;
          end;
//          Canvas.Brush.Style := bsClear;
//          Canvas.Font.Assign(Self.Font);
          FontHeight := Canvas.TextHeight('W');
          with S do
          begin
            Inc(Left, 2);
            Top := ((Bottom + Top) - FontHeight) div 2;
            Bottom := Top + FontHeight;
            Dec(Right, 2);
          end;
          TimeText := SampleTimeToTimeCode(SampleTime);
          DrawText(Canvas.Handle, PChar(TimeText), Length(TimeText), S, Format);
        end;

        Frame3D(Canvas, R, FThumbnailProperty.ColorHighLight, FThumbnailProperty.ColorShadow, 1);
      finally
        Bitmap.Free;
      end;
    end;
  end;

  InflateRect(Rect, (2), (2));
  if odFocused in State then DrawFocusRect(Canvas.Handle, Rect); }
end;

procedure TWMThumbnailList.Data(Sender: TObject; Item: TListItem);
begin
  if Assigned(FOnData) then
  begin
    FOnData(Sender, Item);
    exit;
  end;

  if Item.Index > FThumbnails.Count - 1 then exit;

  with FThumbnails[Item.Index] do
  begin
    Item.Caption := SampleTimeToTimeCode(SampleTime, FFrameRate);
    Item.Data    := FThumbnails[Item.Index];
  end;
  if not (csDesigning in ComponentState) then FEraseBkgndFlag := True;
end;

procedure TWMThumbnailList.CreateParams(var Params: TCreateParams);
const
//  BorderStyles: array[TBorderStyle] of DWORD = (0, WS_BORDER);
  Orientations: array[TWMThumbnailOrientation] of DWORD = (WS_HSCROLL, WS_VSCROLL);
begin
  inherited CreateParams(Params);
//  Params.Style := Params.Style or LVS_OWNERDRAWFIXED;
//  Params.Style := Params.Style or Orientations[FOrientation];

{  inherited CreateParams(Params);
  with Params do
  begin
    Style := Style or BorderStyles[FBorderStyle];
    if NewStyleControls and Ctl3D and (FBorderStyle = bsSingle) then
    begin
      Style := Style and not WS_BORDER;
      ExStyle := ExStyle or WS_EX_CLIENTEDGE;
    end;
  end; }
end;

function TWMThumbnailList.GetThumbnailProperty: TWMThumbnailProperty;
begin
  Result := FThumbnailProperty;
end;

procedure TWMThumbnailList.SetThumbnailItems(const Value: TWMThumbnailItems);
begin
  FThumbnails.Assign(Value);
end;

procedure TWMThumbnailList.SetOrientation(const Value: TWMThumbnailOrientation);
var
  Style: Integer;
begin
  if FOrientation <> Value then
  begin
    FOrientation := Value;
    case Value of
      toVertical: IconOptions.Arrangement := iaLeft;
      toHorizontal: IconOptions.Arrangement := iaTop;
    end;
    Invalidate;
  end;
end;

procedure TWMThumbnailList.SetThumbnailProperty(const Value: TWMThumbnailProperty);
begin
  FThumbnailProperty.Assign(Value);
end;

procedure TWMThumbnailList.SetViewMode(const Value: TWMThumbnailViewMode);
begin
  if FViewMode <> Value then
  begin
    FViewMode := Value;
    case Value of
      vmThumbLargeIcon: ViewStyle := vsICon;
      vmThumbSmallIcon: ViewStyle := vsSmallICon;
      vmThumbList: ViewStyle := vsList;
      vmThumbDetail: ViewStyle := vsReport;
    end;
    Invalidate;
  end;
end;

procedure TWMThumbnailList.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TWMThumbnailList.EndUpdate;
begin
  if FUpdateCount > 0 then
  begin
    Dec(FUpdateCount);
    if FUpdateCount = 0 then BuildItems;
  end;
end;

procedure TWMThumbnailList.BuildItems;
var
  I: Integer;
  ListItem: TListItem;
  W: Integer;
begin
  if csLoading in ComponentState then
    Exit;

  if csDestroying in ComponentState then
    Exit;

  if FUpdateCount > 0 then
    Exit;

{  while Items.Count > FThumbnails.FThumbnailCount do
  begin
    Items.Delete(Items.Count - 1);
  end;

  while Items.Count < FThumbnails.FThumbnailCount do
  begin
    ListItem := Items.Add;
    ListItem.Caption := SampleTimeToTimeCode(FThumbnails[ListItem.Index].SampleTime);
//    L.Caption := 'asdasdasdasdasdasdasdasdasasdadasfsafasdfasfasfoj;sjfkdjsa;lfjjflsafj;lasjflk;s';
//    L.Top := L.Top - 30;// DisplayRect
//    L.SetPosition(Point(L.DisplayRect(drBounds).Left, L.DisplayRect(drBounds).Top - 20));
//    L.SetPosition(Point(L.DisplayRect(drBounds).Left, L.DisplayRect(drBounds).Top - 100));
//    L.Caption := IntToStr(L.Index);
  end;

//  UpdateHorzScroll;
//  SetThumbnailSize(FThumbnailSize);

//ShowMessage(IntToStr(Items.Count)); }

  Items.Count := FThumbnails.Count;
//  Invalidate;
end;

procedure TWMThumbnailList.WMLButtonDown(var Message: TWMLButtonDown);
var
  Item: TListItem;
  ShiftState: TShiftState;

  HitTests: THitTests;
  P: TPoint;
  R: TRect;
begin
{  ShiftState := KeysToShiftState(Message.Keys);
  HitTests := GetHitTestInfoAt(Message.XPos, Message.YPos);
  if htNowhere in HitTests then
  begin
    if not (FViewMode = vmThumbList) and (FViewMode = vmThumbDetail) then
    begin
      P := Point(Message.XPos, Message.YPos);
      Item := GetNearestItem(P, sdAll);
      if Item <> nil then
      begin
        R := Item.DisplayRect(drBounds);
        if (Message.XPos >= R.Left) and (Message.XPos <= R.Right) and
           (Message.YPos >= R.Top) and (Message.YPos <= R.Bottom) then
        begin
          Message.XPos := Item.DisplayRect(drIcon).Left;
          Message.YPos := Item.DisplayRect(drIcon).Top;
          if (ssCtrl in ShiftState) and Item.Selected then FCtrlSelected := True
          else FCtrlSelected := False;
        end;
      end;
    end;
  end;
    if not (FViewMode = vmThumbList) and (FViewMode = vmThumbDetail) then
    begin
      Item := GetItemAt(Message.XPos-50, Message.YPos);
      if Item <> nil then
      begin
        Item.Selected := not Item.Selected;
      end;
    end;      }

  // vmThumbDetail bug
  if FViewMode = vmThumbDetail then
  begin
    Item := GetItemAt(Message.XPos, Message.YPos);
    if (Item <> nil) then Invalidate;
  end;
  inherited;
end;

procedure TWMThumbnailList.WMLButtonUp(var Message: TWMLButtonUp);
var
  Item: TListItem;
  ShiftState: TShiftState;

  HitTests: THitTests;
  P: TPoint;
  R: TRect;
begin
  inherited;
{  ShiftState := KeysToShiftState(Message.Keys);
  if (ssCtrl in ShiftState) and FCtrlSelected then
  begin
    HitTests := GetHitTestInfoAt(Message.XPos, Message.YPos);
    if htNowhere in HitTests then
    begin
      P := Point(Message.XPos, Message.YPos);
      Item := GetNearestItem(P, sdAll);
      if Item <> nil then
        if Item.Selected then Item.Selected := False;
    end;
  end; }
end;

procedure TWMThumbnailList.WMNotify(var Message: TWMNotify);
var
  Col: TListColumn;
  P: TPoint;
  hChildWnd: HWND;
  WndClass: String;
  hdhti: THDHitTestInfo;
begin
  inherited;
{  with Message.NMHdr^ do
    case code of
      HDN_ENDTRACK: Invalidate;;
      HDN_ENDDRAG:
      HDN_DIVIDERDBLCLICK:
      NM_RCLICK:
    end; }
end;

procedure TWMThumbnailList.WMSize(var Message: TWMSize);
var
  NewItemHeight: Integer;
begin
  inherited;
{  SendMessage(Handle, LB_SETCOLUMNWIDTH, (FThumbnailProperty.Width + FIdent), 0);
  if not (csLoading in ComponentState) then
  begin
    NewItemHeight := FThumbnailProperty.Height + FIdent;
    if NewItemHeight > 0 then ItemHeight := NewItemHeight;
  end; }
//  Invalidate;
end;

{procedure TWMThumbnailList.WMNCHitTest(var Message: TMessage);
begin
  DefaultHandler(Message);
end; }

{procedure TWMThumbnailList.CMCtl3DChanged(var Message: TMessage);
begin
  if NewStyleControls and (FBorderStyle = bsSingle) then RecreateWnd;
  inherited;
end; }

procedure TWMThumbnailList.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  if FEraseBkgndFlag then
  begin
    Message.Result := 0;
    FEraseBkgndFlag := False;
  end
  else
  begin
    Message.Result := 1;
    inherited;
  end;
end;

procedure TWMThumbnailList.WMHScroll(var Message: TWMHScroll);
begin
  FEraseBkgndFlag := False;
  inherited;
end;

procedure TWMThumbnailList.WMVScroll(var Message: TWMVScroll);
begin
  FEraseBkgndFlag := False;
  inherited;
end;

procedure TWMThumbnailList.WMMouseWheel(var Message: TWMMouseWheel);
begin
  FEraseBkgndFlag := False;
  inherited;
end;

{ TWMTrayIcon }

{ Create the component. At run-time, automatically add a tray icon
  with a callback to a hidden window. Use the application icon and title. }
constructor TWMTrayIcon.Create(Owner: TComponent);
begin
  inherited Create(Owner);
  FIcon := TIcon.Create;
  FIcon.OnChange := IConChanged;
  FIcon.Assign(Application.Icon);
  if not (csDesigning in ComponentState) then
  begin
    FillChar(FData, SizeOf(FData), 0);
    FData.cbSize := SizeOf(FData);
    FData.Wnd := AllocateHwnd(OnMessage);
    FData.hIcon := Icon.Handle;
    StrPLCopy(FData.szTip, Application.Title, SizeOf(FData.szTip)-1);
    FData.uFlags := Nif_Icon or Nif_Message;
    if Application.Title <> '' then
      FData.uFlags := FData.uFlags or Nif_Tip;
    FData.uCallbackMessage := WM_TRAYICON_MESSAGE;
    if not Shell_NotifyIcon(Nim_Add, @FData) then
      raise EOutOfResources.Create('Cannot create shell notification icon');
    { Replace the application's minimize and restore handlers with
      special ones for the tray. The TrayIcon component has its own
      OnMinimize and OnRestore events that the user can set. }
    Application.OnMinimize := AppMinimize;
    Application.OnRestore := AppRestore;
  end;
end;

procedure TWMTrayIcon.IConChanged(Sender: TObject);
begin
  if Icon.Handle <> 0 then
  begin
    FData.hIcon := Icon.Handle;
    Changed;
  end;
end;

{ Remove the icon from the system tray.}
destructor TWMTrayIcon.Destroy;
begin
  FIcon.Free;
  if not (csDesigning in ComponentState) then
    Shell_NotifyIcon(Nim_Delete, @FData);
  inherited Destroy;
end;

{ Whenever any information changes, update the system tray. }
procedure TWMTrayIcon.Changed;
begin
  if not (csDesigning in ComponentState) then
    Shell_NotifyIcon(Nim_Modify, @FData);
end;

{ When the Application is minimized, minimize to the system tray.}
procedure TWMTrayIcon.AppMinimize(Sender: TObject);
begin
  Minimize;
end;

{ When restoring from the system tray, restore the application. }
procedure TWMTrayIcon.AppRestore(Sender: TObject);
begin
  Restore;
end;

{ Message handler for the hidden shell notification window.
  Most messages use WM_TRAYICON_MESSAGE as the Msg ID, with
  WParam as the ID of the shell notify icon data. LParam is
  a message ID for the actual message, e.g., Wm_MouseMove.
  Another important message is Wm_EndSession, telling the
  shell notify icon to delete itself, so Windows can shut down.

  Send the usual Delphi events for the mouse messages. Also
  interpolate the OnClick event when the user clicks the
  left button, and popup the menu, if there is one, for
  right click events. }

procedure TWMTrayIcon.OnMessage(var Msg: TMessage);
  { Return the state of the shift keys. }
  function ShiftState: TShiftState;
  begin
    Result := [];
    if GetKeyState(Vk_Shift) < 0 then
      Include(Result, ssShift);
    if GetKeyState(Vk_Control) < 0 then
      Include(Result, ssCtrl);
    if GetKeyState(Vk_Menu) < 0 then
      Include(Result, ssAlt);
  end;

var
  Pt: TPoint;
  Shift: TShiftState;
begin
  case Msg.Msg of
  WM_QUERYENDSESSION:
    Msg.Result := 1;
  WM_ENDSESSION:
    if TWMEndSession(Msg).EndSession then
      EndSession;
  WM_TRAYICON_MESSAGE:
    case Msg.lParam of
    WM_MOUSEMOVE:
      begin
        Shift := ShiftState;
        GetCursorPos(Pt);
        DoMouseMove(Shift, Pt.X, Pt.Y);
      end;
    WM_LBUTTONDOWN:
      begin
        Shift := ShiftState + [ssLeft];
        GetCursorPos(Pt);
        DoMouseDown(mbLeft, Shift, Pt.X, Pt.Y);
        FClicked := True;
      end;
    WM_LBUTTONUP:
      begin
        Shift := ShiftState + [ssLeft];
        GetCursorPos(Pt);
        if FClicked then
        begin
          FClicked := False;
          Click;
        end;
        DoMouseUp(mbLeft, Shift, Pt.X, Pt.Y);
      end;
    WM_LBUTTONDBLCLK:
      begin
      ShowWindow(Application.Handle, SW_RESTORE);
      SetForeGroundWindow(Application.Handle);
      if (Application.MainForm <> nil) and (Application.MainForm.HandleAllocated) then
        Application.MainForm.Show;
      DblClick;
      end;
    WM_RBUTTONDOWN:
      begin
        Shift := ShiftState + [ssRight];
        GetCursorPos(Pt);
        DoMouseDown(mbRight, Shift, Pt.X, Pt.Y);
      end;
    WM_RBUTTONUP:
      begin
        Shift := ShiftState + [ssRight];
        GetCursorPos(Pt);
        DoMouseUp(mbRight, Shift, Pt.X, Pt.Y);
        DoMenu;
      end;
    WM_RBUTTONDBLCLK:
      DblClick;
    WM_MBUTTONDOWN:
      begin
        Shift := ShiftState + [ssMiddle];
        GetCursorPos(Pt);
        DoMouseDown(mbMiddle, Shift, Pt.X, Pt.Y);
      end;
    WM_MBUTTONUP:
      begin
        Shift := ShiftState + [ssMiddle];
        GetCursorPos(Pt);
        DoMouseUp(mbMiddle, Shift, Pt.X, Pt.Y);
      end;
    WM_MBUTTONDBLCLK:
      DblClick;
    end;
  end;
end;

{ Set a new hint, which is the tool tip for the shell icon. }
procedure TWMTrayIcon.SetHint(const Value: String);
begin
  if FHint <> Value then
  begin
    FHint := Value;
    StrPLCopy(FData.szTip, Value, SizeOf(FData.szTip)-1);
    if Value <> '' then
      FData.uFlags := FData.uFlags or Nif_Tip
    else
      FData.uFlags := FData.uFlags and not Nif_Tip;
    Changed;
  end;
end;

{ Set a new icon. Update the system tray. }
procedure TWMTrayIcon.SetIcon(Value: TIcon);
begin
  FIcon.Assign(Value);
  Changed;
end;

{ When the user right clicks the icon, call DoMenu.
  If there is a popup menu, and if the window is minimized,
  then popup the menu. }
procedure TWMTrayIcon.DoMenu;
var
  Pt: TPoint;
begin
  if (FPopupMenu <> nil) and IsWindowEnabled((Owner as TWinControl).Handle) then{and not IsWindowVisible(Application.Handle)} //then
  begin
    GetCursorPos(Pt);
    SetForegroundWindow((Owner as TWinControl).Handle);
    FPopupMenu.Popup(Pt.X, Pt.Y);
    PostMessage((Owner as TWinControl).Handle, WM_USER, 0, 0);
  end;
end;

procedure TWMTrayIcon.Click;
begin
  if Assigned(FOnClick) then
    FOnClick(Self);
end;

procedure TWMTrayIcon.DblClick;
begin
  if Assigned(fOnDblClick) then
    fOnDblClick(Self);
end;

procedure TWMTrayIcon.DoMouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FOnMouseMove) then
    FOnMouseMove(Self, Shift, X, Y);
end;

procedure TWMTrayIcon.DoMouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FOnMouseDown) then
    FOnMouseDown(Self, Button, Shift, X, Y);
end;

procedure TWMTrayIcon.DoMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FOnMouseUp) then
    FOnMouseUp(Self, Button, Shift, X, Y);
end;

{ When the application minimizes, hide it, so only the icon
  in the system tray is visible. }
procedure TWMTrayIcon.Minimize;
begin
  Application.Minimize;
//  ShowWindow(Application.Handle, Sw_Hide);
  if Assigned(fOnMinimize) then
    fOnMinimize(Self);
end;

{ Restore the application by making its window visible again,
  which is a little weird since its window is invisible, having
  no height or width, but that's what determines whether the button
  appears on the taskbar. }
procedure TWMTrayIcon.Restore;
begin
  Application.Restore;
//  ShowWindow(Application.Handle, Sw_Restore);
  if Assigned(FOnRestore) then
    FOnRestore(Self);
end;

{ Allow Windows to exit by deleting the shell notify icon. }
procedure TWMTrayIcon.EndSession;
begin
  Shell_NotifyIcon(Nim_Delete, @FData);
end;

{ TWMHistogramGraph }

constructor TWMHistogramGraph.Create(Owner: TComponent);
begin
  inherited Create(Owner);
  DoubleBuffered := True;

  FHistogramDrawType := dtLine;
  FMaxData := 1;
end;

destructor TWMHistogramGraph.Destroy;
begin
  inherited Destroy;
end;

procedure TWMHistogramGraph.SetHistogramDrawType(AValue: THistogramDrawType);
begin
  if FHistogramDrawType <> AValue then
  begin
    FHistogramDrawType := AValue;
    Repaint;
  end;
end;

procedure TWMHistogramGraph.SetHistogramDrawKinds(AValue: THistogramDrawKinds);
begin
  if FHistogramDrawKinds <> AValue then
  begin
    FHistogramDrawKinds := AValue;
    SetMaxData;
    Repaint;
  end;
end;

procedure TWMHistogramGraph.SetHistogram(AValue: THistogram);
begin
  FHistogram := AValue;
  SetMaxData;

  Repaint;
end;

procedure TWMHistogramGraph.SetMaxData;
var
  I: Integer;
begin
  FMaxData := 1;
  with FHistogram do
    for I := 0 to 255 do
    begin
      if (hkBlue in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
        if FMaxData < B[I] then FMaxData := B[I];
      if (hkGreen in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
        if FMaxData < G[I] then FMaxData := G[I];
      if (hkRed in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
        if FMaxData < R[I] then FMaxData := R[I];
      if (hkLight in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
        if FMaxData < L[I] then FMaxData := L[I];
    end;
end;

procedure TWMHistogramGraph.Paint;
var
  I, X, Y: Integer;
  DrawData: array[0..257] of TPoint;

  function GetXPos(AX: Integer): Integer;
  begin
    Result := Round(AX * (Width / 255));
  end;

  function GetYPos(AY: Integer): Integer;
  begin
    Result := Height - Round(AY * (Height / MaxData));
  end;

begin
  inherited;

  DrawData[0].X := 0;
  DrawData[0].Y := Height;
  DrawData[257].X := Width;
  DrawData[257].Y := Height;

  if (hkBlue in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
  begin
    Canvas.Pen.Color := clBlue;
    Canvas.Brush.Color := clBlue;
    for I := 0 to 255 do
    begin
      DrawData[I + 1].X := GetXPos(I);
      DrawData[I + 1].Y := GetYPos(Histogram.B[I]);
    end;
    if FHistogramDrawType = dtLine then Canvas.Polyline(DrawData)
    else if FHistogramDrawType = dtArea then Canvas.Polygon(DrawData);
  end;

  if (hkGreen in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
  begin
    Canvas.Pen.Color    := clGreen;
    Canvas.Brush.Color  := clGreen;
    for I := 0 to 255 do
    begin
      DrawData[I + 1].X := GetXPos(I);
      DrawData[I + 1].Y := GetYPos(Histogram.G[I]);
    end;
    if FHistogramDrawType = dtLine then Canvas.Polyline(DrawData)
    else if FHistogramDrawType = dtArea then Canvas.Polygon(DrawData);
  end;

  if (hkRed in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
  begin
    Canvas.Pen.Color    := clRed;
    Canvas.Brush.Color  := clRed;
    for I := 0 to 255 do
    begin
      DrawData[I + 1].X := GetXPos(I);
      DrawData[I + 1].Y := GetYPos(Histogram.R[I]);
    end;
    if FHistogramDrawType = dtLine then Canvas.Polyline(DrawData)
    else if FHistogramDrawType = dtArea then Canvas.Polygon(DrawData);
  end;

  if (hkLight in FHistogramDrawKinds) or (hkAll in FHistogramDrawKinds) then
  begin
    Canvas.Pen.Color    := clBlack;
    Canvas.Brush.Color  := clBlack;
    for I := 0 to 255 do
    begin
      DrawData[I + 1].X := GetXPos(I);
      DrawData[I + 1].Y := GetYPos(Histogram.L[I]);
    end;
    if FHistogramDrawType = dtLine then Canvas.Polyline(DrawData)
    else if FHistogramDrawType = dtArea then Canvas.Polygon(DrawData);
  end;
end;

procedure TWMHistogramGraph.InitHistogram;
begin
  FillChar(FHistogram, SizeOf(THistogram), #0);
  Repaint;
end;

{ TWMScrollControl }

constructor TWMScrollControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FKind := sbVertical;

  FColor := clSilver;
  FSize := ScrollDelta;
  FDeltaSize := ScrollDelta;

  FDownOnScroller := False;
  FDownPos := 0;
  FDownScrollPos := 0;

  FDownOnClient := False;

  FScrollRange := 0;
  FScrollExtra := 0;
  FScrollPosition := 0;
  FScrollPageSize := 0;

  Width := FSize;

  if (AOwner is TWinControl) then
    Parent := TWinControl(AOwner);

//  SetWindowPos(Handle, HWND_TOP, 0, 0, 0, 0,
//    SWP_NOMOVE or SWP_NOSIZE or SWP_FRAMECHANGED or SWP_NOACTIVATE);
end;

destructor TWMScrollControl.Destroy;
begin
  if (FRepeatTimer <> nil) then
    FreeAndNil(FRepeatTimer);

  inherited Destroy;
end;

function TWMScrollControl.GetScrollBox: TWMScrollBox;
begin
  Result := nil;
  if (Assigned(Parent)) and (Parent is TWMScrollBox) then
    Result := (Parent as TWMScrollBox);
end;

procedure TWMScrollControl.SetColor(const AValue: TColor);
begin
  if (AValue <> FColor) then
  begin
    FColor := AValue;
    Repaint;
  end;
end;

procedure TWMScrollControl.SetThumbColor(const AValue: TColor);
begin
  if (AValue <> FThumbColor) then
  begin
    FThumbColor := AValue;
    Repaint;
  end;
end;

procedure TWMScrollControl.SetScrollBarKind(const AValue: TScrollBarKind);
begin
  if (AValue <> FKind) then
  begin
    FKind := AValue;

    if (FKind = sbVertical) then
      Width := FSize
    else
      Height := FSize;

    ScrollBox.UpdateScrollControl;
  end;
end;

procedure TWMScrollControl.SetSize(const AValue: Integer);
begin
  if (AValue <> FSize) then
  begin
    FSize := AValue;

    if (FKind = sbVertical) then
      Width := FSize
    else
      Height := FSize;

    ScrollBox.UpdateScrollControl;
  end;
end;

procedure TWMScrollControl.SetScrollRange(const AValue: Integer);
begin
  if (AValue <> FScrollRange) then
  begin
    FScrollRange := AValue;

    ScrollBox.UpdateScrollRange;
  end;
end;

procedure TWMScrollControl.SetScrollPosition(AValue: Integer);
var
  Form: TCustomForm;
  OldPos: Integer;
begin
  if (csReading in ScrollBox.ComponentState) then
    FScrollPosition := AValue
  else
  begin
    if (AValue > FCalcRange) then AValue := FCalcRange
    else if (AValue < 0) then AValue := 0;

    if (AValue <> FScrollPosition) then
    begin
      OldPos := FScrollPosition;
      FScrollPosition := AValue;
      if (Kind = sbHorizontal) then
        ScrollByEx(OldPos - AValue, 0, True)
      else
        ScrollByEx(0, OldPos - AValue, True);

      if (csDesigning in ScrollBox.ComponentState) then
      begin
        Form := GetParentForm(ScrollBox, False);
        if (Form <> nil) and (Form.Designer <> nil) then Form.Designer.Modified;
      end;
    end;

    Repaint;
  end;



exit;
  if (AValue <> FScrollPosition) then
  begin
    FScrollPosition := AValue;

    ScrollBox.UpdateScrollRange;
//    ScrollBox.UpdateScrollControl;
  end;
end;

procedure TWMScrollControl.CalcAutoRange;
var
  I: Integer;
  NewRange: Integer;
  AlignMargin: Integer;

  ScrollHeight: Integer;
  ExtraSize: Integer;

  procedure CalcVert(Control: TControl);
  begin
    if (Control.Visible) and (not (Control is TWMScrollControl)) then
      case Control.Align of
        alTop, alNone:
          if (Control.Align = alTop) or (Control.Anchors * [akTop, akBottom] = [akTop]) then
            FScrollRange := Max(FScrollRange, FScrollPosition + Control.Top + Control.Height);
        alBottom: Inc(AlignMargin, Control.Height);
      end;
  end;

  procedure CalcHorz(Control: TControl);
  begin
    if (Control.Visible) and (not (Control is TWMScrollControl)) then
      case Control.Align of
        alLeft, alNone:
          if (Control.Align = alLeft) or (Control.Anchors * [akLeft, akRight] = [akLeft]) then
            FScrollRange := Max(FScrollRange, FScrollPosition + Control.Left + Control.Width);
        alRight: Inc(AlignMargin, Control.Width);
      end;
  end;

begin
  FScrollRange := 0;

  for I := 0 to ScrollBox.ControlCount - 1 do
  begin
    if (Kind = sbVertical) then
      CalcVert(ScrollBox.Controls[I])
    else
      CalcHorz(ScrollBox.Controls[I]);
  end;

  ScrollBox.UpdateScrollRange;

  exit;

  if (NewRange > 0) then
  begin
    if (Kind = sbVertical) then
      ScrollHeight := ScrollBox.ClientHeight - Size
    else
      ScrollHeight := ScrollBox.ClientWidth - Size;

    if (ScrollHeight > 0) and (NewRange > ScrollHeight) then
    begin
      FScrollPageSize := Round(ScrollHeight * (ScrollHeight / NewRange));

      if (FScrollPageSize < 20) then
      begin
        FScrollExtra := Round(((20 - FScrollPageSize{ + Size}) / ScrollHeight) * NewRange);
        NewRange := NewRange + FScrollExtra;
//      FScrollPageSize := Round(H * (H / FScrollRange));
        FScrollPageSize := 20;

        ExtraSize := Round(((NewRange - ScrollHeight - FScrollExtra) / NewRange) * ScrollHeight);

        if ((ExtraSize + FScrollPageSize) > ScrollHeight) then
          FScrollPageSize := ScrollHeight - ExtraSize;

      end
      else
        FScrollExtra := 0;

      if ((FScrollPosition + ScrollHeight) > NewRange) then
      begin
        if (Kind = sbVertical) then
          ScrollByEx(0, (FScrollPosition + ScrollHeight - NewRange), True)
        else
          ScrollByEx((FScrollPosition + ScrollHeight - NewRange), 0, True);

        FScrollPosition := NewRange - ScrollHeight;
      end;

      if ((FScrollPosition + FScrollPageSize) > NewRange) then
        FScrollPosition := Max(0, NewRange - FScrollPageSize);
    end
    else
    begin
      FScrollPosition := 0;
      FScrollPageSize := 0;
    end;

  end;
    ScrollRange := NewRange;
//        GetParentForm(Self).Caption := Format('%d, %d, %d, %d', [FScrollPosition, FScrollPageSize, FScrollRange, ScrollHeight]);
end;

procedure TWMScrollControl.UpdateScrollRange(ADeltaSize: Integer);
var
  ExtraSize: Integer;
begin
  FDeltaSize := ADeltaSize;

  FScrollHeight := 0;
  FCalcRange := 0;


  if (FScrollRange > 0) then
  begin
//    FScrollRange := FScrollRange + FDeltaSize;

    if (Kind = sbVertical) then
      FScrollHeight := ScrollBox.ClientHeight - FDeltaSize
    else
      FScrollHeight := ScrollBox.ClientWidth - FDeltaSize;

    FCalcRange := FScrollRange - FScrollHeight;
    if (FCalcRange < 0) then FCalcRange := 0;

    if (FScrollHeight > 0) and (FScrollRange > FScrollHeight) then
    begin
      FScrollPageSize := Round(FScrollHeight * (FScrollHeight / FScrollRange));

      if (FScrollPageSize < 20) and (ScrollBox.AutoScroll) then
      begin
        FScrollExtra := Round(((20 - FScrollPageSize{ + Size}) / FScrollHeight) * FScrollRange);
        FScrollRange := FScrollRange + FScrollExtra;

//      FScrollPageSize := Round(H * (H / FScrollRange));
        FScrollPageSize := 20;

        ExtraSize := Round(((FScrollRange - FScrollHeight - FScrollExtra) / FScrollRange) * FScrollHeight) - 1;

        if ((ExtraSize + FScrollPageSize) > FScrollHeight) then
          FScrollPageSize := FScrollHeight - ExtraSize;
      end
      else
        FScrollExtra := 0;

      if ((FScrollPosition + FScrollHeight) > FScrollRange) then
      begin
{        if (Kind = sbVertical) then
          ScrollByEx(0, (FScrollPosition + ScrollHeight - FScrollRange), True)
        else
          ScrollByEx((FScrollPosition + ScrollHeight - FScrollRange), 0, True);

        FScrollPosition := FScrollRange - ScrollHeight;  }

        SetScrollPosition(FScrollRange - FScrollHeight);
      end{
      else if ((FScrollPosition + FScrollPageSize) > FScrollRange) then
//        FScrollPosition := Max(0, FScrollRange - FScrollPageSize);
        SetScrollPosition(Max(0, FScrollRange - FScrollPageSize)); }
    end
    else
    begin
      if (FScrollPosition > 0) then
      begin
{        if (Kind = sbVertical) then
          ScrollByEx(0, FScrollPosition, True)
        else
          ScrollByEx(FScrollPosition, 0, True);  }
        SetScrollPosition(0);
      end;

//      FScrollPosition := 0;
      FScrollPageSize := 0;
    end;
  end;

  Repaint;
end;

procedure TWMScrollControl.ScrollByEx(DeltaX, DeltaY: Integer; AInvalidate: boolean);
var
  I: Integer;
  Control: TControl;
begin
  if (ScrollBox <> nil) then
  begin
    with ScrollBox do
    begin
      for I := 0 to ControlCount - 1 do
      begin
        Control := Controls[I];
        if (Control is TWMScrollControl) then continue;

         if not (Control is TWinControl) or (TWinControl(Control).Handle = 0) then
        begin
          Control.Left := Control.Left + DeltaX;
          Control.Top := Control.Top + DeltaY;
        end
        else
        begin
          with Control as TWinControl do
          begin
            SetWindowPos(Handle, HWND_TOPMOST, Left + DeltaX, Top + DeltaY,
              Width, Height, SWP_NOZORDER + SWP_NOACTIVATE);
          end;
        end;
      end;
//      Realign;

      Repaint;
    end;
  end;
end;

procedure TWMScrollControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  ScrollPos: Integer;

  Delta: integer;
begin
  inherited;

  if (ScrollBox <> nil) and (ssLeft in Shift) then
  begin
    if (FDownOnScroller) and (FScrollRange > 0) then
    begin
      if (Kind = sbVertical) then
      begin
        Delta := Y - FDownPos;
        FDownPos := Y;
      end
      else
      begin
        Delta := X - FDownPos;
        FDownPos := X;
      end;

      FDownScrollPos := FDownScrollPos + Delta;

      ScrollPos := Round((FDownScrollPos / FScrollHeight) * FScrollRange);

      if (ScrollPos < 0) then
        ScrollPos := 0
      else if (ScrollPos > (FScrollRange - FScrollHeight - FScrollExtra)) then
        ScrollPos := FScrollRange - FScrollHeight - FScrollExtra;

      if (ScrollPos <> FScrollPosition) then
      begin
{        if (Kind = sbVertical) then
          ScrollByEx(0, -(ScrollPos - FScrollPosition), True)
        else
          ScrollByEx(-(ScrollPos - FScrollPosition), 0, True);

        FScrollPosition := ScrollPos;
        Repaint;}

        SetScrollPosition(ScrollPos);

//        GetParentForm(Self).Caption := Format('%d : %d: %d : %d', [FScrollPosition, H, FScrollRange, FScrollPageSize]);
      end;
    end;
  end;
end;

procedure TWMScrollControl.MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
var
  APos: integer;
begin
  inherited;

  if (ScrollBox <> nil) and (Button = mbLeft) then
  begin
    if (Kind = sbVertical) then
    begin
      APos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (Y >= APos) and (Y <= APos + FScrollPageSize) then
      begin
        FDownOnScroller := True;
        FDownPos := Y;
        FDownScrollPos := APos;
      end
      else
      begin
        FDownOnClient := True;
        PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

        if (FRepeatTimer = nil) then
          FRepeatTimer := TTimer.Create(Self);

        FRepeatTimer.OnTimer := TimerExpired;
        FRepeatTimer.Interval := ScrollInitRepeatPause;
        FRepeatTimer.Enabled  := True;
      end;
    end
    else
    begin
      APos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (X >= APos) and (X <= APos + FScrollPageSize) then
      begin
        FDownOnScroller := True;
        FDownPos := X;
        FDownScrollPos := APos;
      end
      else
      begin
        FDownOnClient := True;
        PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

        if (FRepeatTimer = nil) then
          FRepeatTimer := TTimer.Create(Self);

        FRepeatTimer.OnTimer := TimerExpired;
        FRepeatTimer.Interval := ScrollInitRepeatPause;
        FRepeatTimer.Enabled  := True;
      end;
    end;
  end;
end;

procedure TWMScrollControl.MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
begin
  inherited;

  if (Button = mbLeft) then
  begin
    FDownOnScroller := false;
    FDownOnClient := False;

    if (FRepeatTimer <> nil) then
      FRepeatTimer.Enabled := False;
  end;
end;

procedure TWMScrollControl.Paint;
var
  APos: Integer;
begin
  if (ScrollBox <> nil) and (FScrollRange > 0) then
  begin
    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);

    Canvas.Pen.Color := ThumbColor;
    Canvas.Brush.Color := Canvas.Pen.Color;

    if (Kind = sbVertical) then
    begin
      APos := Round((FScrollPosition / FScrollRange) * (ScrollBox.ClientHeight - FDeltaSize));
      Canvas.Rectangle(0, APos, FSize, APos + FScrollPageSize);
    end
    else
    begin
      APos := Round((FScrollPosition / FScrollRange) * (ScrollBox.ClientWidth - FDeltaSize));
      Canvas.Rectangle(APos, 0, APos + FScrollPageSize, FSize);
    end;
  end;
end;

procedure TWMScrollControl.TimerExpired(Sender: TObject);
var
  P: TPoint;
begin
  FRepeatTimer.Interval := ScrollRepeatPause;
  if (FDownOnClient) and (MouseCapture) then
  begin
    try
      GetCursorPos(P);
      P := ScreenToClient(P);
      PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(P.X, P.Y));
    except
      FRepeatTimer.Enabled := False;
      raise;
    end;
  end;
end;

procedure TWMScrollControl.WMRepeatScroll(var Message: TMessage);
var
  X, Y: Integer;
  YPos: integer;
  ScrollPos: Integer;

  Delta: integer;
begin
  inherited;

  ScrollPos := FScrollPosition;

  if (ScrollBox <> nil) and (FDownOnClient) and (FScrollRange > 0) then
  begin
    X := LoWord(Message.LParam);
    Y := HiWord(Message.LParam);

    if (Kind = sbVertical) then
    begin
      YPos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (Y >= 0) and (Y < FScrollHeight) and
         (not ((Y >= YPos) and (Y <= YPos + FScrollPageSize))) then
      begin
        if (Y < YPos) then
          Delta := YPos - FScrollPageSize
        else
          Delta := YPos + FScrollPageSize;

        ScrollPos := Round((Delta / FScrollHeight) * FScrollRange);
      end;
    end
    else
    begin
      YPos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (X >= 0) and (X < FScrollHeight) and
         (not ((X >= YPos) and (X <= YPos + FScrollPageSize))) then
      begin
        if (X < YPos) then
          Delta := YPos - FScrollPageSize
        else
          Delta := YPos + FScrollPageSize;

        ScrollPos := Round((Delta / FScrollHeight) * FScrollRange);
      end;
    end;

    if (ScrollPos < 0) then
      ScrollPos := 0
    else if (ScrollPos > (FScrollRange - FScrollHeight - FScrollExtra)) then
      ScrollPos := FScrollRange - FScrollHeight - FScrollExtra;

    if (ScrollPos <> FScrollPosition) then
    begin
{          ScrollByEx(0, -(ScrollPos - FScrollPosition), True);

      FScrollPosition := ScrollPos;
      Repaint; }

      SetScrollPosition(ScrollPos);

//        GetParentForm(Self).Caption := Format('%d : %d: %d : %d', [FScrollPosition, H, FScrollRange, FScrollPageSize]);
    end;
  end;
end;

procedure TWMScrollControl.WMEraseBkgnd(var Message: TWmEraseBkgnd);
begin
//  Message.Result := 1;
  inherited;
end;

procedure TWMScrollControl.WMPaint(var Message: TWMPaint);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  dbl: boolean;
  p: TPoint;
  i: integer;
begin
  inherited;
  exit;
  if Assigned(Parent) then
  begin
    DC := Message.DC;
    if DC <> 0 then
    begin
      dbl := Parent.DoubleBuffered;
      {$IFDEF DELPHI_UNICODE}
      if (Parent is TCustomForm) then
      {$ENDIF}
        Parent.DoubleBuffered := false;

      i := SaveDC(DC);
      p := ClientOrigin;
      Winapi.Windows.ScreenToClient(Parent.Handle, p);
      p.x := -p.x;
      p.y := -p.y;
      MoveWindowOrg(DC, p.x, p.y);
      SendMessage(Parent.Handle, WM_ERASEBKGND, DC, 0);
      SendMessage(Parent.Handle, WM_PAINT, DC, 0);
      //if (Parent is TAdvStringGrid) then
      //  (Parent as TAdvStringGrid).PaintCtrls(DC, nil);
      RestoreDC(DC, i);
      Parent.DoubleBuffered := dbl;
    end;
  end;

  if not FDoubleBuffered or (Message.DC <> 0) then
  begin
    if not (csCustomPaint in ControlState) and (ControlCount = 0) then
      inherited
    else
      PaintHandler(Message);
  end
  else
  begin
    DC := GetDC(0);
    MemBitmap := CreateCompatibleBitmap(DC, ClientRect.Right, ClientRect.Bottom);
    ReleaseDC(0, DC);
    MemDC := CreateCompatibleDC(0);
    OldBitmap := SelectObject(MemDC, MemBitmap);
    try
      DC := BeginPaint(Handle, PS);
      Perform(WM_ERASEBKGND, MemDC, 0);
      Message.DC := MemDC;
      WMPaint(Message);
      Message.DC := 0;
      BitBlt(DC, 0, 0, ClientRect.Right, ClientRect.Bottom, MemDC, 0, 0, SRCCOPY);
      EndPaint(Handle, PS);
    finally
      SelectObject(MemDC, OldBitmap);
      DeleteDC(MemDC);
      DeleteObject(MemBitmap);
    end;
  end;
end;

{ TWMScrollProperty }

constructor TWMScrollProperty.Create(AOwner: TWMScrollBox);
begin
  FScrollBox := AOwner;

  FColor := clBtnFace;
  FSize := ScrollDelta;

  FParentColor := True;
  FThumbColor := clSilver;

  FVertVisible := True;
  FHorzVisible := True;
end;

destructor TWMScrollProperty.Destroy;
begin
  inherited;
end;

procedure TWMScrollProperty.Assign(Source: TPersistent);
begin
  if (Source is TWMScrollProperty) then
  begin
    Color := TWMScrollProperty(Source).Color;
    Size := TWMScrollProperty(Source).Size;
    VertVisible := TWMScrollProperty(Source).VertVisible;
    HorzVisible := TWMScrollProperty(Source).HorzVisible;
  end
  else inherited Assign(Source);
end;

function TWMScrollProperty.IsRangeStored: Boolean;
begin
  Result := not FScrollBox.AutoScroll;
end;

procedure TWMScrollProperty.SetColor(AValue: TColor);
begin
  if (FColor <> AValue) then
  begin
    FColor := AValue;

    if (ScrollBox <> nil) then
    begin
      with ScrollBox do
      begin
        if (VertScrollControl <> nil) then VertScrollControl.Color := FColor;
        if (HorzScrollControl <> nil) then HorzScrollControl.Color := FColor;
      end;
    end;

    FParentColor := False;
  end;
end;

procedure TWMScrollProperty.SetParentColor(AValue: Boolean);
begin
  if (FParentColor <> AValue) then
  begin
    if (AValue) then Color := FScrollBox.Color;

    FParentColor := AValue;
  end;
end;

procedure TWMScrollProperty.SetThumbColor(const AValue: TColor);
begin
  if (FThumbColor <> AValue) then
  begin
    FThumbColor := AValue;

    if (ScrollBox <> nil) then
    begin
      with ScrollBox do
      begin
        if (VertScrollControl <> nil) then VertScrollControl.ThumbColor := FThumbColor;
        if (HorzScrollControl <> nil) then HorzScrollControl.ThumbColor := FThumbColor;
      end;
    end;
  end;
end;

procedure TWMScrollProperty.SetSize(AValue: Integer);
begin
  if (FSize <> AValue) then
  begin
    if (AValue <= 0) then
      AValue := ScrollDelta;

    FSize := AValue;

    ScrollBox.UpdateScrollControl;
  end;
end;

procedure TWMScrollProperty.SetVertVisible(AValue: Boolean);
begin
  if (FVertVisible <> AValue) then
  begin
    FVertVisible := AValue;

    ScrollBox.UpdateScrollControl;
  end;
end;

procedure TWMScrollProperty.SetVertRange(AValue: Integer);
begin
  if (FVertRange <> AValue) then
  begin
    FVertRange := AValue;

    if (ScrollBox <> nil) then
    begin
      with ScrollBox do
      begin
        FAutoScroll := False;

        if (VertScrollControl <> nil) then VertScrollControl.ScrollRange := FVertRange;
      end;
    end;
  end;
end;

procedure TWMScrollProperty.SetVertPosition(AValue: Integer);
begin
  if (FVertPosition <> AValue) then
  begin
    FVertPosition := AValue;

    if (ScrollBox <> nil) then
    begin
      with ScrollBox do
      begin
        if (VertScrollControl <> nil) then
        begin
          VertScrollControl.ScrollPosition := FVertPosition;
          if (VertScrollControl.ScrollPosition <> FVertPosition) then
            FVertPosition := VertScrollControl.ScrollPosition;
        end;
      end;
    end;
  end;
end;

procedure TWMScrollProperty.SetHorzVisible(AValue: Boolean);
begin
  if (FHorzVisible <> AValue) then
  begin
    FHorzVisible := AValue;

    ScrollBox.UpdateScrollControl;
  end;
end;

procedure TWMScrollProperty.SetHorzRange(AValue: Integer);
begin
  if (FHorzRange <> AValue) then
  begin
    FHorzRange := AValue;

    if (ScrollBox <> nil) then
    begin
      with ScrollBox do
      begin
        FAutoScroll := False;

        if (HorzScrollControl <> nil) then HorzScrollControl.ScrollRange := FHorzRange;
      end;
    end;
  end;
end;

procedure TWMScrollProperty.SetHorzPosition(AValue: Integer);
begin
  if (FHorzPosition <> AValue) then
  begin
    FHorzPosition := AValue;

    if (ScrollBox <> nil) then
    begin
      with ScrollBox do
      begin
        if (HorzScrollControl <> nil) then
        begin
          HorzScrollControl.ScrollPosition := FHorzPosition;
          if (HorzScrollControl.ScrollPosition <> FHorzPosition) then
            FHorzPosition := HorzScrollControl.ScrollPosition;
        end;
      end;
    end;
  end;
end;

{ TWMScrollBox }

procedure TWMScrollBox.CreateMetroScrollers;
begin
  if (FVertScrollControl = nil) then
  begin
    FVertScrollControl := TWMScrollControl.Create(Self);
    FVertScrollControl.Parent := Self;
    FVertScrollControl.Visible := ScrollProperty.VertVisible;
    FVertScrollControl.Kind := sbVertical;
    FVertScrollControl.Color := ScrollProperty.Color;
    FVertScrollControl.ThumbColor := ScrollProperty.ThumbColor;
    FVertScrollControl.Size := ScrollProperty.Size;

    FVertScrollControl.FScrollRange := ScrollProperty.VertRange;
    FVertScrollControl.FScrollPosition := ScrollProperty.VertPosition;
  end;

  if (FHorzScrollControl = nil) then
  begin
    FHorzScrollControl := TWMScrollControl.Create(Self);
    FHorzScrollControl.Parent := Self;
    FHorzScrollControl.Visible := ScrollProperty.HorzVisible;
    FHorzScrollControl.Kind := sbHorizontal;
    FHorzScrollControl.Color := ScrollProperty.Color;
    FHorzScrollControl.ThumbColor := ScrollProperty.ThumbColor;
    FHorzScrollControl.Size := ScrollProperty.Size;

    FHorzScrollControl.FScrollRange := ScrollProperty.HorzRange;
    FHorzScrollControl.FScrollPosition := ScrollProperty.HorzPosition;
  end;
end;

procedure TWMScrollBox.DestroyMetroScrollers;
begin
  if (FVertScrollControl <> nil) then
  begin
    FVertScrollControl.Visible := False;
    FreeAndNil(FVertScrollControl);
  end;

  if (FHorzScrollControl <> nil) then
  begin
    FHorzScrollControl.Visible := False;
    FreeAndNil(FHorzScrollControl);
  end;
end;

procedure TWMScrollBox.CalcAutoRange;
begin
  if (VertScrollControl <> nil) then
  begin
    if (AutoScroll) then
    begin
      VertScrollControl.CalcAutoRange;
      ScrollProperty.FVertRange := VertScrollControl.ScrollRange;
    end
    else
    begin
      VertScrollControl.FScrollRange := ScrollProperty.FVertRange;
    end;

//    VertScrollControl.FScrollPosition := ScrollProperty.VertPosition;
  end;

  if (HorzScrollControl <> nil) then
  begin
    if (AutoScroll) then
    begin
      HorzScrollControl.CalcAutoRange;
      ScrollProperty.FHorzRange := HorzScrollControl.ScrollRange;
    end
    else
    begin
      HorzScrollControl.FScrollRange := ScrollProperty.FHorzRange;
    end;

//    HorzScrollControl.FScrollPosition := ScrollProperty.HorzPosition;
  end;
end;

procedure TWMScrollBox.UpdateScrollRange;
begin
  UpdateScrollControl;

  if (VertScrollControl <> nil) then
  begin
    if (HorzScrollControl <> nil) and
//       (HorzScrollControl.ScrollRange > ClientWidth) and (ScrollProperty.HorzVisible) then
       (HorzScrollControl.Visible) then
      VertScrollControl.UpdateScrollRange(ScrollProperty.Size)
    else
      VertScrollControl.UpdateScrollRange;
  end;

  if (HorzScrollControl <> nil) then
  begin
    if (VertScrollControl <> nil) and
//       (VertScrollControl.ScrollRange > ClientHeight) and (ScrollProperty.VertVisible) then
       (VertScrollControl.Visible) then
      HorzScrollControl.UpdateScrollRange(ScrollProperty.Size)
    else
      HorzScrollControl.UpdateScrollRange;
  end;
end;

procedure TWMScrollBox.UpdateScrollControl;
var
  RangeSize: Integer;
begin
  if (FHorzScrollControl <> nil) and (FVertScrollControl <> nil) {and (FVertScrollControl.HandleAllocated)} then
  begin
    with FVertScrollControl do
    begin
//      Color := ScrollProperty.Color;
//      ThumbColor := ScrollProperty.ThumbColor;
//      ShowMessage(IntToStr(FHorzScrollControl.Height));
//
//      exit;

      if (FHorzScrollControl <> nil) then RangeSize := FHorzScrollControl.Height
      else RangeSize := 0;

      if (ScrollRange > (ScrollBox.ClientHeight - RangeSize)) and (ScrollProperty.VertVisible) then
      begin
        Size := ScrollProperty.Size;
        Visible := True;
      end
      else
      begin
        Size := 0;
        Visible := False;
      end;

//        FSize := ScrollProperty.Size;
//        FVertScrollControl.Width := FSize;
//      Visible := (ScrollRange > Self.ClientHeight) and (ScrollProperty.VertVisible);


      SetBounds(ScrollBox.ClientWidth - FVertScrollControl.Width, ScrollBox.ClientRect.Top, FVertScrollControl.Width, ScrollBox.ClientHeight - FHorzScrollControl.Height);
//
      SetWindowPos(FVertScrollControl.Handle, HWND_TOP, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_FRAMECHANGED or SWP_NOACTIVATE);

      FVertScrollControl.Repaint;
//      FVertScrollControl.BringToFront;

    end;
  end;

  if (FVertScrollControl <> nil) and (FHorzScrollControl <> nil) then
  begin
    with FHorzScrollControl do
    begin
//      Color := ScrollProperty.Color;
//      ThumbColor := ScrollProperty.ThumbColor;

      if (FVertScrollControl <> nil) then RangeSize := FVertScrollControl.Width
      else RangeSize := 0;

      if (ScrollRange > (ScrollBox.ClientWidth - RangeSize)) and (ScrollProperty.HorzVisible) then
      begin
        Size  := ScrollProperty.Size;
        Visible := True;
      end
      else
      begin
        Visible := False;
        Size := 0;
      end;

      SetBounds(ScrollBox.ClientRect.Left, ScrollBox.ClientHeight - Height, ScrollBox.ClientWidth - FVertScrollControl.Width, Height);
//
      SetWindowPos(FHorzScrollControl.Handle, HWND_TOP, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_FRAMECHANGED or SWP_NOACTIVATE);

      FHorzScrollControl.Repaint;
//      FHorzScrollControl.BringToFront;

//      ShowMessage(IntToStr(ScrollRange) + ' : ' + IntToStr(Self.ClientWidth) + ' : ' + BoolToStr(ScrollProperty.HorzVisible, True));
//      FHorzScrollControl.Visible := (ScrollRange > Self.ClientWidth) and (ScrollProperty.HorzVisible);
//      ShowMessage(BoolToStr(Visible, True));
    end;
  end;

{  if (FVertScrollControl <> nil) then
  begin
    FVertScrollControl.CalcAutoRange;
    FVertScrollControl.Visible := (FVertScrollControl.FScrollRange > ClientHeight);
    FVertScrollControl.SetBounds(ClientWidth - FVertScrollControl.Width, Top, FVertScrollControl.Width, ClientHeight);
    FVertScrollControl.Invalidate;
  end;

  if (FHorzScrollControl <> nil) then
  begin
    FHorzScrollControl.CalcAutoRange;
    FHorzScrollControl.Visible := (FHorzScrollControl.FScrollRange > ClientWidth);
    FHorzScrollControl.SetBounds(Left, ClientHeight - FHorzScrollControl.Height, ClientWidth, FHorzScrollControl.Height);
    FHorzScrollControl.Invalidate;
  end; }
end;

constructor TWMScrollBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FAutoScroll := True;
  FScrollProperty := TWMScrollProperty.Create(Self);

  inherited AutoScroll := False;
//  CreateMetroScrollers;
end;

destructor TWMScrollBox.Destroy;
begin
//  DestroyMetroScrollers;

  FreeAndNil(FScrollProperty);

  inherited Destroy;
end;

procedure TWMScrollBox.CreateWnd;
begin
  inherited;

  CreateMetroScrollers;

  CalcAutoRange;
  UpdateScrollRange;
end;

procedure TWMScrollBox.DestroyWnd;
begin
  DestroyMetroScrollers;

  inherited;
end;

procedure TWMScrollBox.Resize;
begin
  inherited;

//  CalcAutoRange;
//  UpdateScrollRange;
end;

procedure TWMScrollBox.CreateParams(var params: TCreateParams);
begin
  inherited;
//  params.Style := params.Style or WS_VSCROLL or WS_HSCROLL;
end;

procedure TWMScrollBox.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);

  if (not (csDestroying in ComponentState)) and
     (not (AComponent is TWMScrollControl)) then
    CalcAutoRange;
end;

procedure TWMScrollBox.AlignControls(AControl: TControl; var ARect: TRect);
begin
  if (not (AControl is TWMScrollControl)) then
    CalcAutoRange;

  inherited AlignControls(AControl, ARect);
end;

function TWMScrollBox.GetScrollProperty: TWMScrollProperty;
begin
  Result := FScrollProperty;
end;

procedure TWMScrollBox.SetAutoScroll(const AValue: Boolean);
begin
  if (FAutoScroll <> AValue) then
  begin
    FAutoScroll := AValue;

    if (AValue) then CalcAutoRange
    else
    begin
      ScrollProperty.FVertRange := 0;
      ScrollProperty.FVertPosition := 0;

      ScrollProperty.FHorzRange := 0;
      ScrollProperty.FHorzPosition := 0;

      if (VertScrollControl <> nil) then
      begin
        VertScrollControl.ScrollRange := 0;
        VertScrollControl.ScrollPosition := 0;
      end;

      if (HorzScrollControl <> nil) then
      begin
        HorzScrollControl.ScrollRange := 0;
        HorzScrollControl.ScrollPosition := 0;
      end;
    end;
  end;
end; 

procedure TWMScrollBox.SetScrollProperty(const AValue: TWMScrollProperty);
begin
  FScrollProperty.Assign(AValue);
end;

procedure TWMScrollBox.HandleScrollbar(var msg: TWMSCROLL; bar: Integer);
var
  si: TScrollInfo;
begin
  msg.result := 0;
  si.cbSize := Sizeof(TscrollInfo);
  si.fMask := SIF_ALL;
  GetScrollInfo(Handle, bar, si);
  si.fMask := SIF_POS;
  { For simplicities sake we use 1/10 of the page size as small scroll
         increment and the page size as large scroll increment }
  case msg.ScrollCode of
    SB_TOP: si.nPos := si.nMin;
    SB_BOTTOM: si.nPos := si.nMax;
    SB_LINEUP: Dec(si.nPos, si.nPage div 10);
    SB_LINEDOWN: Inc(si.nPos, si.nPage div 10);
    SB_PAGEUP: Dec(si.nPos, si.nPage);
    SB_PAGEDOWN: Inc(si.nPos, si.nPage);
    SB_THUMBTRACK, SB_THUMBPOSITION: si.nPos := msg.Pos;
    SB_ENDSCROLL: Exit;
  end;
  si.fMask := SIF_POS;
  if si.nPos < si.nMin then
    si.nPos := si.nMin;
  if si.nPos > si.nMax then
    si.nPos := si.nMax;
  SetScrollInfo(Handle, bar, si, true);
  { Fire a scroll notification off here to allow client to scroll content of panel }
end;

procedure TWMScrollBox.KeyDown(var Key: Word; Shift: TShiftState);

  procedure Scroll(scrollcode, message: Cardinal);
  begin
    Perform(message, scrollcode, 0);
  end;

const
  scrollkind: array[Boolean] of Cardinal = (WM_VSCROLL, WM_HSCROLL);
begin
  inherited;
  { Ignoring shift state for arrow keys here for simplicities sake }
  case Key of
    VK_UP: Scroll(SB_LINEUP, WM_VSCROLL);
    VK_LEFT: Scroll(SB_LINEUP, WM_HSCROLL);
    VK_DOWN: Scroll(SB_LINEDOWN, WM_VSCROLL);
    VK_RIGHT: Scroll(SB_LINEDOWN, WM_HSCROLL);
    VK_NEXT: Scroll(SB_PAGEDOWN, scrollkind[ssCtrl in Shift]);
    VK_PRIOR: Scroll(SB_PAGEUP, scrollkind[ssCtrl in Shift]);
    VK_HOME: Scroll(SB_TOP, scrollkind[ssCtrl in Shift]);
    VK_END: Scroll(SB_BOTTOM, scrollkind[ssCtrl in Shift]);
  end;
  Key := 0;
end;

procedure TWMScrollBox.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if (Button = mbLeft) and CanFocus and not Focused then
    SetFocus;
end;

procedure TWMScrollBox.WMGetDlgCode(var msg: TWMGetDlgCode);
begin
  msg.result := DLGC_WANTARROWS;
end;

procedure TWMScrollBox.WMHScroll(var msg: TWMSCROLL);
begin
  HandleScrollbar(msg, SB_HORZ);
end;

procedure TWMScrollBox.WMSize(var Msg: TWMSize);
begin
  inherited;

  CalcAutoRange;
  UpdateScrollRange;
end;

procedure TWMScrollBox.WMVScroll(var msg: TWMSCROLL);
begin
  HandleScrollbar(msg, SB_VERT);
end;

end.
